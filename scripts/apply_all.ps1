[CmdletBinding()]
param(
    [string]$RepoRoot = (Join-Path $HOME '.ai-agent-canonical'),
    [switch]$PlanOnly,
    [switch]$DirectNetwork,
    [switch]$SkipPersonal,
    [switch]$ReviewedDrift
)

$ErrorActionPreference = 'Stop'
$HomePath = [IO.Path]::GetFullPath($HOME)
$RepoRoot = [IO.Path]::GetFullPath($RepoRoot)
$BackupRoot = Join-Path $HomePath '.ai-agent-backups'
$RepoSpecs = @(
    @{ Name = 'codex-antigravity-collaboration'; Branch = 'main'; Url = 'https://github.com/a275618631/codex-antigravity-collaboration.git' },
    @{ Name = 'codex-settings-sync'; Branch = 'master'; Url = 'https://github.com/a275618631/codex-settings-sync.git' },
    @{ Name = 'antigravity-config'; Branch = 'main'; Url = 'https://github.com/a275618631/antigravity-config.git' }
)
$RepoPaths = @{}
$Rows = New-Object 'System.Collections.Generic.List[string]'
$Failed = $false

function Test-ProtectedPath([string]$Path) {
    return $Path -match '(?i)(^|[/\\])\.env([./\\]|$)|(^|[/\\])(auth|credentials?|sessions?|tokens?|secrets?)([._/\\]|$)|settings\.json|config\.toml|\.sqlite|\.db([.-]|$)|config\.json|private[-_]?key|\.(pem|p12|key)$'
}

function Get-NormalizedSha256([string]$Path) {
    $text = [IO.File]::ReadAllText($Path, [Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
    $text = $text.Replace("`r`n", "`n").Replace("`r", "`n")
    $bytes = [Text.UTF8Encoding]::new($false).GetBytes($text)
    $sha = [Security.Cryptography.SHA256]::Create()
    try { return ([BitConverter]::ToString($sha.ComputeHash($bytes))).Replace('-', '').ToLowerInvariant() }
    finally { $sha.Dispose() }
}

function Invoke-GitQuiet([string]$Directory, [string[]]$GitArgs) {
    if ($DirectNetwork) { $null = & git -C $Directory -c http.proxy= -c http.sslVerify=true @GitArgs 1>$null 2>$null }
    else { $null = & git -C $Directory -c http.sslVerify=true @GitArgs 1>$null 2>$null }
    return $LASTEXITCODE
}

function Add-PlanTarget([System.Collections.Generic.List[object]]$Plan, [string]$RepoName, [string]$Source, [string]$Target, [string]$Expected, [string]$Id) {
    if ((Test-ProtectedPath $Source) -or (Test-ProtectedPath $Target)) { throw 'Protected path rejected' }
    if ($Expected -notmatch '^[0-9a-fA-F]{64}$') { throw 'Invalid SHA-256 metadata' }
    $Plan.Add(@{ Repo = $RepoName; Source = $Source; Target = $Target; Expected = $Expected.ToLowerInvariant(); Id = $Id })
}

foreach ($spec in $RepoSpecs) {
    $path = Join-Path $RepoRoot $spec.Name
    $RepoPaths[$spec.Name] = $path
    if ($PlanOnly) {
        if (-not (Test-Path -LiteralPath (Join-Path $path '.git'))) { $Rows.Add("NOT_RUN|$($spec.Name)|PLAN_ONLY_REPO_MISSING"); $Failed = $true; continue }
    } elseif (Test-Path -LiteralPath $path) {
        if (-not (Test-Path -LiteralPath (Join-Path $path '.git'))) { $Rows.Add("FAIL|$($spec.Name)|PATH_NOT_GIT"); $Failed = $true; continue }
        $dirty = & git -C $path status --porcelain 2>$null
        if ($LASTEXITCODE -ne 0 -or @($dirty | Where-Object { $_ }).Count -gt 0) { $Rows.Add("FAIL|$($spec.Name)|LOCAL_REPO_NOT_CLEAN"); $Failed = $true; continue }
        if ((Invoke-GitQuiet $path @('fetch', '--quiet', 'origin')) -ne 0) { $Rows.Add("FAIL|$($spec.Name)|FETCH_FAILED"); $Failed = $true; continue }
        $hasBranch = $false
        & git -C $path show-ref --verify --quiet ("refs/heads/" + $spec.Branch) 2>$null
        $hasBranch = ($LASTEXITCODE -eq 0)
        if ($hasBranch) {
            if ((Invoke-GitQuiet $path @('switch', $spec.Branch)) -ne 0) { $Rows.Add("FAIL|$($spec.Name)|BRANCH_SWITCH_FAILED"); $Failed = $true; continue }
        } elseif ((Invoke-GitQuiet $path @('switch', '--track', '-c', $spec.Branch, ("origin/" + $spec.Branch))) -ne 0) {
            $Rows.Add("FAIL|$($spec.Name)|BRANCH_CREATE_FAILED"); $Failed = $true; continue
        }
        if ((Invoke-GitQuiet $path @('pull', '--ff-only', '--quiet', 'origin', $spec.Branch)) -ne 0) { $Rows.Add("FAIL|$($spec.Name)|FF_ONLY_UPDATE_FAILED"); $Failed = $true; continue }
        $Rows.Add("PASS|$($spec.Name)|UPDATED")
    } else {
        if ($PlanOnly) { continue }
        New-Item -ItemType Directory -Path (Split-Path -Parent $path) -Force | Out-Null
        if ($DirectNetwork) { $null = & git -c http.proxy= -c http.sslVerify=true clone --quiet --single-branch --branch $spec.Branch $spec.Url $path 1>$null 2>$null }
        else { $null = & git -c http.sslVerify=true clone --quiet --single-branch --branch $spec.Branch $spec.Url $path 1>$null 2>$null }
        if ($LASTEXITCODE -ne 0) { $Rows.Add("FAIL|$($spec.Name)|CLONE_FAILED"); $Failed = $true; continue }
        $Rows.Add("PASS|$($spec.Name)|CLONED")
    }
}

if ($Failed) {
    $Rows | ForEach-Object { Write-Output $_ }
    Write-Output 'RESULT=FAIL; no settings were deployed.'
    exit 1
}

$manifestPath = Join-Path $RepoPaths['codex-antigravity-collaboration'] 'CANONICAL_MANIFEST.json'
$privateManifestPath = Join-Path $RepoPaths['codex-settings-sync'] 'codex/private-skills-manifest.json'
if (-not (Test-Path -LiteralPath $manifestPath) -or -not (Test-Path -LiteralPath $privateManifestPath)) {
    Write-Output 'RESULT=FAIL; manifest unavailable.'
    exit 1
}
$manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
$privateManifest = Get-Content -LiteralPath $privateManifestPath -Raw | ConvertFrom-Json
$repoLookup = @{
    'a275618631/codex-antigravity-collaboration' = 'codex-antigravity-collaboration'
    'a275618631/codex-settings-sync' = 'codex-settings-sync'
    'a275618631/antigravity-config' = 'antigravity-config'
}
$plan = New-Object 'System.Collections.Generic.List[object]'
$protectedSkipped = 0
try {
    foreach ($artifact in $manifest.artifacts) {
        if (-not $repoLookup.ContainsKey([string]$artifact.canonical_repo)) { continue }
        if ($SkipPersonal -and [string]$artifact.scope -eq 'personal') {
            foreach ($personalTarget in @($artifact.restore_target) + @($artifact.additional_restore_targets)) {
                if ($personalTarget -and (Test-Path -LiteralPath (Join-Path $HomePath ([string]$personalTarget -replace '^~/', '')))) {
                    Write-Output ('BLOCKED|STALE_PERSONAL_TARGET|' + $personalTarget)
                    $Failed = $true
                }
            }
            continue
        }
        if ([string]$artifact.restore_mode -eq 'manual_reference') { $protectedSkipped++; continue }
        $repoName = $repoLookup[[string]$artifact.canonical_repo]
        $source = [string]$artifact.canonical_path
        $primary = ([string]$artifact.restore_target) -replace '^~/', ''
        if ((Test-ProtectedPath $source) -or (Test-ProtectedPath $primary)) { $protectedSkipped++; continue }
        $artifactId = [string]$artifact.artifact
        Add-PlanTarget $plan $repoName $source $primary ([string]$artifact.sha256) $artifactId
        foreach ($extra in @($artifact.additional_restore_targets)) {
            $extraPath = ([string]$extra) -replace '^~/', ''
            if ($extraPath -and -not (Test-ProtectedPath $extraPath)) {
                Add-PlanTarget $plan $repoName $source $extraPath ([string]$artifact.sha256) $artifactId
            }
        }
        if ($source.StartsWith('shared/skills/GLOBAL_CORE/')) {
            $relative = $source.Substring('shared/skills/GLOBAL_CORE/'.Length)
            Add-PlanTarget $plan $repoName $source ('.gemini/config/skills/' + $relative) ([string]$artifact.sha256) $artifactId
        }
    }
    foreach ($artifact in $privateManifest.artifacts) {
        $repoName = $repoLookup[[string]$artifact.canonical_repo]
        foreach ($target in $artifact.targets) { Add-PlanTarget $plan $repoName ([string]$artifact.canonical_path) ([string]$target) ([string]$artifact.sha256) ([string]$artifact.id) }
    }
} catch {
    Write-Output 'RESULT=FAIL; manifest contains an invalid or protected deployment path.'
    exit 1
}

if ($Failed) { Write-Output 'RESULT=FAIL; resolve existing personal-only targets before company deployment.'; exit 1 }

$dedup = @{}
foreach ($entry in $plan) {
    if ($dedup.ContainsKey($entry.Target) -and $dedup[$entry.Target].Expected -ne $entry.Expected) { Write-Output 'RESULT=FAIL; conflicting artifacts target the same file.'; exit 1 }
    $dedup[$entry.Target] = $entry
}
$plan = @($dedup.Values | Sort-Object Target)
$verified = New-Object 'System.Collections.Generic.List[object]'
foreach ($entry in $plan) {
    $sourcePath = Join-Path $RepoPaths[$entry.Repo] ($entry.Source -replace '/', '\')
    $fullSource = [IO.Path]::GetFullPath($sourcePath)
    $repoPrefix = [IO.Path]::GetFullPath($RepoPaths[$entry.Repo]).TrimEnd('\') + '\'
    if (-not $fullSource.StartsWith($repoPrefix, [StringComparison]::OrdinalIgnoreCase) -or -not (Test-Path -LiteralPath $fullSource -PathType Leaf)) { Write-Output 'RESULT=FAIL; canonical source missing or outside its repository.'; exit 1 }
    if ((Get-NormalizedSha256 $fullSource) -ne $entry.Expected) { Write-Output 'RESULT=FAIL; canonical SHA-256 mismatch; no settings were deployed.'; exit 1 }
    $targetPath = [IO.Path]::GetFullPath((Join-Path $HomePath ($entry.Target -replace '/', '\')))
    $homePrefix = $HomePath.TrimEnd('\') + '\'
    if (-not $targetPath.StartsWith($homePrefix, [StringComparison]::OrdinalIgnoreCase)) { Write-Output 'RESULT=FAIL; target escaped HOME.'; exit 1 }
    if (Test-Path -LiteralPath $targetPath) {
        if ((Get-Item -LiteralPath $targetPath -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { Write-Output 'RESULT=FAIL; symlink target rejected.'; exit 1 }
    }
    $verified.Add(@{ Entry = $entry; Source = $fullSource; Target = $targetPath })
}

if ($PlanOnly) {
    foreach ($item in $verified) {
        $state = if (-not (Test-Path -LiteralPath $item.Target -PathType Leaf)) { 'MISSING' } elseif ((Get-NormalizedSha256 $item.Target) -eq $item.Entry.Expected) { 'MATCH' } else { 'DRIFT' }
        Write-Output ('PLAN|' + $item.Entry.Id + '|' + $item.Entry.Target + '|' + $state)
    }
    Write-Output ('RESULT=PLAN_ONLY|artifacts=' + $verified.Count + '|protected_paths_skipped=' + $protectedSkipped)
    exit 0
}

$drift = @($verified | Where-Object { (Test-Path -LiteralPath $_.Target -PathType Leaf) -and (Get-NormalizedSha256 $_.Target) -ne $_.Entry.Expected })
if ($drift.Count -gt 0 -and -not $ReviewedDrift) {
    $drift | ForEach-Object { Write-Output ('DRIFT|' + $_.Entry.Id + '|' + $_.Entry.Target) }
    Write-Output 'RESULT=FAIL; review and preserve local changes before using -ReviewedDrift. No settings were deployed.'
    exit 1
}

$timestamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$backupDir = Join-Path $BackupRoot ('ai-sync-' + $timestamp)
$report = New-Object 'System.Collections.Generic.List[string]'
$report.Add('RESULT|RUNNING')
$report.Add('BACKUP|allowlisted existing files only')
$report.Add('PROTECTED_STATE|config.toml, settings.json, credentials, sessions and databases are not read or copied')
$report.Add('PROTECTED_PATHS_SKIPPED|' + $protectedSkipped)
foreach ($item in $verified) {
    $rel = $item.Entry.Target -replace '/', '\'
    if (Test-Path -LiteralPath $item.Target) {
        $backupPath = Join-Path $backupDir $rel
        New-Item -ItemType Directory -Path (Split-Path -Parent $backupPath) -Force | Out-Null
        Copy-Item -LiteralPath $item.Target -Destination $backupPath
    }
}
foreach ($item in $verified) {
    New-Item -ItemType Directory -Path (Split-Path -Parent $item.Target) -Force | Out-Null
    Copy-Item -LiteralPath $item.Source -Destination $item.Target -Force
    if ((Get-NormalizedSha256 $item.Target) -ne $item.Entry.Expected) { $report.Add('FAIL|' + $item.Entry.Id + '|' + $item.Entry.Target); $Failed = $true }
    else { $report.Add('PASS|' + $item.Entry.Id + '|' + $item.Entry.Target) }
}
$result = if ($Failed) { 'FAIL' } elseif ($protectedSkipped -gt 0) { 'PARTIAL' } else { 'PASS' }
$report[0] = 'RESULT|' + $result
New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
$reportPath = Join-Path $backupDir 'apply-report.txt'
[IO.File]::WriteAllLines($reportPath, $report, [Text.UTF8Encoding]::new($false))
$report | ForEach-Object { Write-Output $_ }
Write-Output ('REPORT=' + $reportPath)
if ($result -eq 'FAIL') { exit 1 }
