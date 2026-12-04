# 跨電腦設定與復原

## 2026-12-04 Canonical 基準

| Canonical Repo | Branch | 基準 SHA |
| --- | --- | --- |
| `codex-antigravity-collaboration` | `main` | `6f9ba87601fa9e7cdcf2dc33de7d75fd13281cde` |
| `codex-settings-sync` | `master` | `012e4fc51127c6ee01f25ab492e4c1a107e3540a` |
| `antigravity-config` | `main` | `a6b985770f819e38e9dc7b2546468f3db543ed23` |

以上 SHA 是 2026-12-04 的設定基準；後續套用會依各 Repo 的遠端預設分支 fast-forward 更新。

## Windows PowerShell

先執行唯讀預檢：

```powershell
& "$HOME\.ai-agent-canonical\codex-antigravity-collaboration\scripts\apply_all.ps1" -DirectNetwork -PlanOnly
```

確認計畫後套用：

```powershell
& "$HOME\.ai-agent-canonical\codex-antigravity-collaboration\scripts\apply_all.ps1" -DirectNetwork
```

公司環境使用本機代理時，移除 `-DirectNetwork`，讓 Git 沿用目前代理設定。

## macOS / Linux Bash

先執行唯讀預檢：

```bash
bash "$HOME/.ai-agent-canonical/codex-antigravity-collaboration/scripts/apply_all.sh" --direct-network --plan-only
```

確認計畫後套用：

```bash
bash "$HOME/.ai-agent-canonical/codex-antigravity-collaboration/scripts/apply_all.sh" --direct-network
```

公司環境使用本機代理時，移除 `--direct-network`，讓 Git 沿用目前代理設定。

## 套用範圍與本機資料

腳本更新三個 Canonical Repo，依 `CANONICAL_MANIFEST.json` 與私有 Skills manifest 部署規則、Skills 和 Thin Adapters，並驗證 SHA-256。寫入前會備份清單內即將覆寫的檔案，最後輸出 `PASS`、`PARTIAL` 或 `FAIL` 驗收結果。

本機 `config.toml`、`settings.json`、Proxy 路徑、憑證、OAuth 與 Session 資料不會納入同步或備份。腳本不會覆寫這些本機資料。

## 網頁版同步與災難復原

網頁版 ChatGPT 與 Gemini 使用同帳號雲端同步。災難復原文件位於 Drive 資料夾 `2026-08-25_ChatGPT_Gemini_Antigravity_全域同步設定`。
