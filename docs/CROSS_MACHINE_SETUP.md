# 跨電腦設定與復原

## 日常同步（本地 Agent 自主抓取優先）

使用者的日常方式是直接要求本地 Codex／Antigravity／Claude Code Agent 自行更新設定，不強制使用一鍵腳本。沿用 `codex-settings-sync` Skill：

1. 讀取三個 Canonical Repo 的最新正式預設分支、`CANONICAL_MANIFEST.json` 與 Codex 的 `codex/private-skills-manifest.json`；核對 owner、版本、LF SHA-256 與相依性（依 `restore_target` 及明確登記的額外目標，並略過 `restore_mode: manual_reference`）。**公司端環境必須略過 `scope: personal` 條目（例如私人求職規則）**。不得套用候選 PR；三個相依 PR 全部合併且跨倉 hash 通過後才部署。公司端需額外僅檢查所有 personal restore_target 是否已存在，若有舊副本依明確授權去敏備份後移出載入路徑並回讀；略過複製不代表已清除。
2. 比對最近共同採用基準、最新 Canonical、本地 checkout（含 dirty diff）與實際 Installed Copy。確認授權、保留本機修改及去敏備份，只更新已管理且可安全套用的檔案；不強制 pull、不使用 union、不碰憑證、裝置專屬設定及權限。
3. Antigravity 以 `~/.gemini/config/GEMINI.md` 為唯一 active global adapter；若舊 `~/.gemini/GEMINI.md` 已確認為重複副本，備份後移出載入路徑，若有本機獨立修改則先審查合併。依各平台 loader 投影規則與 Skills：共用技能由 Codex 讀取 `~/.agents/skills`，Antigravity 投影至 `~/.gemini/config/skills`；已存在的 Codex 同名舊副本依 sync Skill 確認及停用，重啟 fresh session 後驗證實際載入與瀏覽器分流：合法 API／結構化資料先取欄位，免登入公開網頁及 localhost 優先 Playwright CLI Headless，需要登入或明確指定 Neo 時才用 BrowserOS neo。維持原有 Local Policy 與安全斷路。
4. 回報實際變更、Hash、載入證據與未驗項；無法驗證標 UNVERIFIED。既有 `apply_all.ps1`／`apply_all.sh` 僅為可選備援，不是日常必經流程。

日常口令：「請依最新正式 Canonical Manifest 和 private-skills-manifest，自行抓取、比對、備份並更新本機 Codex／Antigravity／Claude Code 全域設定及 Skills，依 codex-settings-sync Skill 驗證實際載入；保留本機專屬設定，不強制執行一鍵腳本。」

## 2026-12-14 正式發布基準

| Canonical Repo | Branch | 設定基準 SHA |
| --- | --- | --- |
| `codex-antigravity-collaboration` | `main` | `Latest main (v1.2 修補；前基準 7d1d6d8)` |
| `codex-settings-sync` | `master` | `dd7522012eec4cc5992cb328bb327148a3ff4dad` |
| `antigravity-config` | `main` | `9caf9dffeeda1ab077767b2477397af1c64aa325` |

各 Manifest 管理的檔案（依明確登記的目標、跳過 `restore_mode: manual_reference`，以及公司端略過 `scope: personal`）須依遠端預設分支重新驗證 LF SHA-256。本機環境應完成 fresh session 實測後再標記驗收通過。

## 2026-12-07 歷史基準

| Canonical Repo | Branch | 設定基準 SHA |
| --- | --- | --- |
| `codex-antigravity-collaboration` | `main` | `72af502561f054adfefb3db57772411a3d28bbdd` |
| `codex-settings-sync` | `master` | `dd7522012eec4cc5992cb328bb327148a3ff4dad` |
| `antigravity-config` | `main` | `9caf9dffeeda1ab077767b2477397af1c64aa325` |

兩份 Manifest 管理的 30 項檔案已由遠端正式 commit 逐項重算 LF SHA-256，全部相符。CI 未回傳檢查結果，本機 fresh session 尚未驗收。上述 SHA 是設定發布收據，後續日常同步仍應核對最新正式預設分支。

## 2026-12-04 歷史 Canonical 基準

| Canonical Repo | Branch | 基準 SHA |
| --- | --- | --- |
| `codex-antigravity-collaboration` | `main` | `6f9ba87601fa9e7cdcf2dc33de7d75fd13281cde` |
| `codex-settings-sync` | `master` | `012e4fc51127c6ee01f25ab492e4c1a107e3540a` |
| `antigravity-config` | `main` | `a6b985770f819e38e9dc7b2546468f3db543ed23` |

以上 SHA 是 2026-12-04 的設定基準；後續套用會依各 Repo 的遠端預設分支 fast-forward 更新。

## 選用備援：Windows PowerShell

先執行唯讀預檢：

```powershell
& "$HOME\.ai-agent-canonical\codex-antigravity-collaboration\scripts\apply_all.ps1" -DirectNetwork -PlanOnly
```

預檢顯示 MATCH／MISSING／DRIFT。依共同基準審查變更並保留本機獨立修改；完全確認所有 drift 可覆換時，Windows 加上 `-ReviewedDrift`，macOS/Linux 加上 `--reviewed-drift`。若有需保留的差異，使用上文 Agent 逐項同步方式。確認計畫後套用：

```powershell
& "$HOME\.ai-agent-canonical\codex-antigravity-collaboration\scripts\apply_all.ps1" -DirectNetwork
```

公司環境加上 `-SkipPersonal`，有既有代理時移除 `-DirectNetwork`。

## 選用備援：macOS / Linux Bash

先執行唯讀預檢：

```bash
bash "$HOME/.ai-agent-canonical/codex-antigravity-collaboration/scripts/apply_all.sh" --direct-network --plan-only
```

預檢顯示 MATCH／MISSING／DRIFT。依共同基準審查變更並保留本機獨立修改；完全確認所有 drift 可覆換時，Windows 加上 `-ReviewedDrift`，macOS/Linux 加上 `--reviewed-drift`。若有需保留的差異，使用上文 Agent 逐項同步方式。確認計畫後套用：

```bash
bash "$HOME/.ai-agent-canonical/codex-antigravity-collaboration/scripts/apply_all.sh" --direct-network
```

公司環境加上 `--skip-personal`，有既有代理時移除 `--direct-network`。

## 備援腳本套用範圍與本機資料

腳本更新三個 Canonical Repo，依 `CANONICAL_MANIFEST.json` 與私有 Skills manifest 部署規則、Skills 和 Thin Adapters，並驗證 SHA-256。寫入前會備份清單內即將覆寫的檔案，最後輸出 `PASS`、`PARTIAL` 或 `FAIL` 驗收結果。

本機 `config.toml`、`settings.json`、Proxy 路徑、憑證、OAuth 與 Session 資料不會納入同步或備份。腳本不會覆寫這些本機資料。Claude Code 的 Manifest 手動 deny-rules 和實機 model/effort profiles 需按各機原生設定核對，經授權只合併必要權限規則，確認 deny 機制真實有效；不得將整份 settings／config 跨機覆寫。

## 模型更新與網頁版同步

能力角色依 [共通路由](../shared/rules/references/runtime-routing.md)，模型名稱留在各平台的原生模型選單、worker 定義／profile。新模型出現時以代表性任務驗證品質、耗時及用量後調整設定；保留使用者選定 effort，常駐治理規則無需同步改名。

ChatGPT／Gemini／Claude 網頁版可使用下列同一段全域指示（依 UI 實際支援自行設定；專案規則及權限獨立管理）：

> 使用繁體中文台灣用語，結論先行，區分已確認、推論及待驗證。保留我選定的模型與推理強度；一般工作直接完成，複雜任務充分推理。旗艦模式總控，僅在可獨立、安全且值得分工時使用原生工具或高速代理；核心工作可親自完成。先用可靠來源與精準工具，最新資訊優先官方查證。保護機密與公司／個人資料邊界；外部寫入與不可逆操作依授權。已授權任務自主持續至可驗收成果或實質卡點，回報必要證據、風險及下一步。不得聲稱已執行無工具支援的操作。

網頁版設定由帳號本人貼入並開新對話驗收；沒有可用 native worker 時依當前模型完成。

網頁版 ChatGPT 與 Gemini 使用同帳號雲端同步。災難復原文件位於 Drive 資料夾 `2026-08-25_ChatGPT_Gemini_Antigravity_全域同步設定`。
