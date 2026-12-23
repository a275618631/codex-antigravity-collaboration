#!/usr/bin/env bash
set -u

usage() {
  printf '%s\n' 'Usage: apply_all.sh [--repo-root PATH] [--plan-only] [--direct-network] [--skip-personal] [--reviewed-drift]'
}

HOME_DIR=${HOME:?HOME must be set}
REPO_ROOT="$HOME_DIR/.ai-agent-canonical"
PLAN_ONLY=0
DIRECT_NETWORK=0
SKIP_PERSONAL=0
REVIEWED_DRIFT=0
while (($#)); do
  case "$1" in
    --repo-root) (($# >= 2)) || { usage; exit 2; }; REPO_ROOT=$2; shift 2 ;;
    --plan-only) PLAN_ONLY=1; shift ;;
    --direct-network) DIRECT_NETWORK=1; shift ;;
    --skip-personal) SKIP_PERSONAL=1; shift ;;
    --reviewed-drift) REVIEWED_DRIFT=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) usage; exit 2 ;;
  esac
done

command -v git >/dev/null 2>&1 || { printf '%s\n' 'RESULT=FAIL|git unavailable'; exit 1; }
command -v python3 >/dev/null 2>&1 || { printf '%s\n' 'RESULT=FAIL|python3 unavailable for manifest validation'; exit 1; }

repo_names=(codex-antigravity-collaboration codex-settings-sync antigravity-config)
branches=(main master main)
owners=(a275618631 a275618631 a275618631)
repo_urls=(
  https://github.com/a275618631/codex-antigravity-collaboration.git
  https://github.com/a275618631/codex-settings-sync.git
  https://github.com/a275618631/antigravity-config.git
)
repo_failed=0

git_quiet() {
  local dir=$1; shift
  git -C "$dir" -c http.sslVerify=true "$@" >/dev/null 2>&1
}
if ((DIRECT_NETWORK)); then
  git_quiet_direct() {
    local dir=$1; shift
    env -u HTTPS_PROXY -u https_proxy -u HTTP_PROXY -u http_proxy -u ALL_PROXY -u all_proxy \
      git -C "$dir" -c http.proxy= -c http.sslVerify=true "$@" >/dev/null 2>&1
  }
  git_clone_direct() {
    local branch=$1 url=$2 dir=$3
    env -u HTTPS_PROXY -u https_proxy -u HTTP_PROXY -u http_proxy -u ALL_PROXY -u all_proxy \
      git -c http.proxy= -c http.sslVerify=true clone --quiet --single-branch --branch "$branch" "$url" "$dir" >/dev/null 2>&1
  }
fi

for i in "${!repo_names[@]}"; do
  name=${repo_names[$i]}; branch=${branches[$i]}; dir="$REPO_ROOT/$name"
  if ((PLAN_ONLY)); then
    [[ -d "$dir/.git" ]] || { printf 'NOT_RUN|%s|PLAN_ONLY_REPO_MISSING\n' "$name"; repo_failed=1; continue; }
    printf 'NOT_RUN|%s|PLAN_ONLY\n' "$name"
    continue
  fi
  if [[ -e "$dir" ]]; then
    [[ -d "$dir/.git" ]] || { printf 'FAIL|%s|PATH_NOT_GIT\n' "$name"; repo_failed=1; continue; }
    dirty=$(git -C "$dir" status --porcelain 2>/dev/null) || { printf 'FAIL|%s|STATUS_FAILED\n' "$name"; repo_failed=1; continue; }
    [[ -z "$dirty" ]] || { printf 'FAIL|%s|LOCAL_REPO_NOT_CLEAN\n' "$name"; repo_failed=1; continue; }
    if ((DIRECT_NETWORK)); then
      git_quiet_direct "$dir" fetch --quiet origin || { printf 'FAIL|%s|FETCH_FAILED\n' "$name"; repo_failed=1; continue; }
    else
      git_quiet "$dir" fetch --quiet origin || { printf 'FAIL|%s|FETCH_FAILED\n' "$name"; repo_failed=1; continue; }
    fi
    if git -C "$dir" show-ref --verify --quiet "refs/heads/$branch"; then
      git_quiet "$dir" switch "$branch" || { printf 'FAIL|%s|BRANCH_SWITCH_FAILED\n' "$name"; repo_failed=1; continue; }
    else
      git_quiet "$dir" switch --track -c "$branch" "origin/$branch" || { printf 'FAIL|%s|BRANCH_CREATE_FAILED\n' "$name"; repo_failed=1; continue; }
    fi
    if ((DIRECT_NETWORK)); then
      git_quiet_direct "$dir" pull --ff-only --quiet origin "$branch" || { printf 'FAIL|%s|FF_ONLY_UPDATE_FAILED\n' "$name"; repo_failed=1; continue; }
    else
      git_quiet "$dir" pull --ff-only --quiet origin "$branch" || { printf 'FAIL|%s|FF_ONLY_UPDATE_FAILED\n' "$name"; repo_failed=1; continue; }
    fi
    printf 'PASS|%s|UPDATED\n' "$name"
  else
    mkdir -p "$(dirname "$dir")" || { printf 'FAIL|%s|REPO_ROOT_CREATE_FAILED\n' "$name"; repo_failed=1; continue; }
    if ((DIRECT_NETWORK)); then
      git_clone_direct "$branch" "${repo_urls[$i]}" "$dir" || { printf 'FAIL|%s|CLONE_FAILED\n' "$name"; repo_failed=1; continue; }
    else
      git -c http.sslVerify=true clone --quiet --single-branch --branch "$branch" "${repo_urls[$i]}" "$dir" >/dev/null 2>&1 || { printf 'FAIL|%s|CLONE_FAILED\n' "$name"; repo_failed=1; continue; }
    fi
    printf 'PASS|%s|CLONED\n' "$name"
  fi
done

if ((repo_failed)); then
  printf '%s\n' 'RESULT=FAIL|Repository update incomplete; no settings were deployed.'
  exit 1
fi

python3 - "$HOME_DIR" "$REPO_ROOT" "$PLAN_ONLY" "$SKIP_PERSONAL" "$REVIEWED_DRIFT" <<'PY'
import hashlib
import json
import os
import shutil
import sys
from datetime import datetime

home, repo_root, plan_only, skip_personal, reviewed_drift = sys.argv[1], sys.argv[2], sys.argv[3] == "1", sys.argv[4] == "1", sys.argv[5] == "1"
names = {
    "a275618631/codex-antigravity-collaboration": "codex-antigravity-collaboration",
    "a275618631/codex-settings-sync": "codex-settings-sync",
    "a275618631/antigravity-config": "antigravity-config",
}
blocked = (".env", "auth", "credential", "token", "secret", "session", "settings.json", "config.toml", "config.json", ".sqlite", ".db", "private-key", ".pem", ".p12", ".key")
rows, skipped, targets = [], 0, {}

def unsafe(path):
    p = path.replace("\\", "/").lower()
    return any(part == needle or part.startswith(needle + ".") for part in p.split("/") for needle in blocked)

def source_path(repo_name, rel):
    if repo_name not in names or os.path.isabs(rel) or ".." in rel.replace("\\", "/").split("/"):
        raise ValueError("unsafe source metadata")
    base = os.path.realpath(os.path.join(repo_root, names[repo_name]))
    path = os.path.realpath(os.path.join(base, rel))
    if os.path.commonpath((base, path)) != base or not os.path.isfile(path):
        raise ValueError("canonical source unavailable")
    return path

def normalized_sha(path):
    text = open(path, "r", encoding="utf-8-sig", newline="").read()
    data = text.replace("\r\n", "\n").replace("\r", "\n").encode("utf-8")
    return hashlib.sha256(data).hexdigest()

def add(repo, src, dst, expected, ident):
    global skipped
    if unsafe(src) or unsafe(dst):
        skipped += 1
        return
    if not isinstance(expected, str) or len(expected) != 64:
        raise ValueError("invalid hash metadata")
    if os.path.isabs(dst) or ".." in dst.replace("\\", "/").split("/"):
        raise ValueError("unsafe target metadata")
    dest = os.path.realpath(os.path.join(home, dst))
    if os.path.commonpath((os.path.realpath(home), dest)) != os.path.realpath(home):
        raise ValueError("target outside HOME")
    item = {"repo": repo, "source": src, "target": dst, "expected": expected.lower(), "id": ident}
    old = targets.get(dst)
    if old and old["expected"] != item["expected"]:
        raise ValueError("conflicting target hashes")
    targets[dst] = item

try:
    manifest_path = os.path.join(repo_root, names["a275618631/codex-antigravity-collaboration"], "CANONICAL_MANIFEST.json")
    private_path = os.path.join(repo_root, names["a275618631/codex-settings-sync"], "codex", "private-skills-manifest.json")
    with open(manifest_path, encoding="utf-8-sig") as f:
        manifest = json.load(f)
    with open(private_path, encoding="utf-8-sig") as f:
        private = json.load(f)
    for a in manifest.get("artifacts", []):
        repo = a.get("canonical_repo", "")
        if repo not in names:
            continue
        if skip_personal and a.get("scope") == "personal":
            for target in [a.get("restore_target"), *(a.get("additional_restore_targets") or [])]:
                if target and os.path.lexists(os.path.join(home, target.removeprefix("~/"))):
                    print("BLOCKED|STALE_PERSONAL_TARGET|" + target)
                    print("RESULT=FAIL|Resolve existing personal-only targets before company deployment.")
                    sys.exit(1)
            continue
        if a.get("restore_mode") == "manual_reference":
            skipped += 1
            continue
        src, dst, digest, ident = a.get("canonical_path", ""), a.get("restore_target", ""), a.get("sha256", ""), a.get("artifact", "artifact")
        if dst.startswith("~/"):
            dst = dst[2:]
        add(repo, src, dst, digest, ident)
        for extra in a.get("additional_restore_targets") or []:
            extra_dst = extra[2:] if extra.startswith("~/") else extra
            add(repo, src, extra_dst, digest, ident)
        if src.startswith("shared/skills/GLOBAL_CORE/"):
            rel = src[len("shared/skills/GLOBAL_CORE/"):]
            add(repo, src, ".gemini/config/skills/" + rel, digest, ident)
    for a in private.get("artifacts", []):
        repo = a.get("canonical_repo", "")
        for dst in a.get("targets", []):
            add(repo, a.get("canonical_path", ""), dst, a.get("sha256", ""), a.get("id", "private-skill"))

    plan = []
    for dst in sorted(targets):
        item = targets[dst]
        src = source_path(item["repo"], item["source"])
        actual = normalized_sha(src)
        if actual != item["expected"]:
            raise ValueError("canonical SHA-256 mismatch")
        full_dst = os.path.join(home, dst)
        parent = os.path.dirname(full_dst)
        probe = parent
        while probe.startswith(os.path.realpath(home)) and probe != os.path.dirname(probe):
            if os.path.islink(probe):
                raise ValueError("symlink target path rejected")
            probe = os.path.dirname(probe)
        if os.path.islink(full_dst):
            raise ValueError("symlink target rejected")
        plan.append((item, src, full_dst))

    if plan_only:
        report = ["PLAN|" + item["id"] + "|" + item["target"] + "|" + ("MISSING" if not os.path.isfile(dst) else "MATCH" if normalized_sha(dst) == item["expected"] else "DRIFT") for item, _, dst in plan]
        report.append("RESULT=PLAN_ONLY|artifacts=" + str(len(plan)) + "|protected_paths_skipped=" + str(skipped))
        print("\n".join(report))
        sys.exit(0)

    drift = [item for item, _, dst in plan if os.path.isfile(dst) and normalized_sha(dst) != item["expected"]]
    if drift and not reviewed_drift:
        for item in drift:
            print("DRIFT|" + item["id"] + "|" + item["target"])
        print("RESULT=FAIL|Review and preserve local changes before using --reviewed-drift. No settings were deployed.")
        sys.exit(1)

    stamp = datetime.now().strftime("%Y%m%d-%H%M%S")
    backup = os.path.join(home, ".ai-agent-backups", "ai-sync-" + stamp)
    report = ["RESULT|RUNNING", "BACKUP|allowlisted existing files only", "PROTECTED_STATE|config.toml, settings.json, credentials, sessions and databases are not read or copied", "PROTECTED_PATHS_SKIPPED|" + str(skipped)]
    for item, src, dst in plan:
        if os.path.isfile(dst):
            backup_path = os.path.join(backup, item["target"])
            os.makedirs(os.path.dirname(backup_path), exist_ok=True)
            shutil.copyfile(dst, backup_path)
    for item, src, dst in plan:
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copyfile(src, dst)
        status = "PASS" if normalized_sha(dst) == item["expected"] else "FAIL"
        report.append(status + "|" + item["id"] + "|" + item["target"])
    result = "FAIL" if any(row.startswith("FAIL|") for row in report) else ("PARTIAL" if skipped else "PASS")
    report[0] = "RESULT|" + result
    os.makedirs(backup, exist_ok=True)
    report_path = os.path.join(backup, "apply-report.txt")
    with open(report_path, "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(report) + "\n")
    print("\n".join(report))
    print("REPORT=" + report_path)
    sys.exit(1 if result == "FAIL" else 0)
except Exception:
    print("RESULT=FAIL|preflight, hash validation, or allowlisted file operation failed; protected files were not inspected")
    sys.exit(1)
PY
