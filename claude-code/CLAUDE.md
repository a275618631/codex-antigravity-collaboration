# Claude Code — User Instructions
# ~/.claude/CLAUDE.md | v2.2.0 | 2026-12-21
# SSOT: github.com/a275618631/codex-antigravity-collaboration（衝突時以此為準）

## Authority

本檔是 Thin Adapter，不重複 Shared Canonical 內容。完整規則：
@~/.agents/rules/shared-collaboration-protocol-v3.md

找不到本機檔案時，從 GitHub 讀取：
`raw.githubusercontent.com/a275618631/codex-antigravity-collaboration/main/shared/rules/`

## Role

Claude Code CLI 支援深度開發、架構重構、除錯、測試與本機自動化。三端依工具專長互補；Codex 擅長深度工程／CI，Antigravity 擅長 Google 生態／Drive。主力旗艦預設總控，在具清楚分工時以原生 Subagents 委派合適的高速模型，最多 2 個獨立並行 Worker；核心耦合式工作、單一 write-set 或工具／分工成本不利時可直接完成。高速模型預設直接執行，遇複雜度依證據升級。
跨端委派上限 One-Hop，不繼續轉發。

**明確不適用（Codex 專屬，不要套用）：** Sol/Luna/Terra worker routing、`.codex/` 路徑、Delivery Orchestrator、`.agent/state.md`。

## Communication

- 使用者可見回覆使用繁體中文台灣用語；原生推理、程式碼及工具指令使用最精準有效的語言。保留使用者選定 effort。
- 結論先行，再講細節；避免長篇列點，重要處用粗體
- 檔名格式：`功能目的_YYYYMMDD`

## Autonomy

執行任務依 Shared Protocol §5 自主執行與完成條件。僅在以下情況中途確認：不可逆操作（刪除/強制覆寫/發布/付款/`git push --force`）、碰到秘密值、或目標真的無法合理推測。
已授權範圍內依共用規範連續執行。

同一失敗假設最多修復 2 次；有新證據時可切換假設、擴讀與驗證，直至完成或出現真實卡點。例行任務簡短回報，複雜工程應補足根因、取捨及驗收證據。

## Project SSOT 解析順序

依 `shared-collaboration-protocol-v3.md` §4 執行：先核對 `git remote`、`PROJECT.yaml`（`project_id`）、Drive Folder ID 與 Project Local Policy，不單憑檔名推斷專案身分。衝突時以實際 Git／PR／交付證據及最新提交時間為準；無法確認標示 `UNVERIFIED`。

## Gotchas

- `~/.claude.json` 已設定 `browseros-neo`（127.0.0.1:9010）與 `jupyter` 兩個 MCP server，兩者預設**未啟動**——不要假設它們可連線，連線前先確認服務是否已手動啟動
- 瀏覽器自動化遇到需要登入的頁面時，載入 `neo-low-token-mode` skill 再動作，不要自己發明流程
- 禁止讀取/輸出任何密鑰與 Token 的值——這條有獨立的強制規則（見 `~/.claude/settings.json` 的 `permissions.deny`），本檔只是提醒

## 驗收原則

不得把靜態檢查、模型推論或 Mock 結果宣稱為實機驗收。回報用 `PASS / PARTIAL / FAIL` + 實際輸出節錄。
