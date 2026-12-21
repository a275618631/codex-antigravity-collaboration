# Runtime Routing Guidelines & Dual-Tier Execution Profiles

## 1. Runtime 特長與跨端分工

### Antigravity (Primary Coordinator / Host Runtime)
- **主要特長**：全域總控、環境安裝與部署、Google 生態系整合 (Drive, Gmail, Docs)、瀏覽器自動化、1M Context 大量文件整合檢索與多子代理平行調度。
- **雙梯隊分工**：
  - **旗艦推理組**（`gemini-4-neon`、`gemini-4-carbon`、`claude-opus-5-5` Medium/High/XHigh）：負責架構設計、複雜跨模組推理、深層 RCA 與安全審查；單一核心工作流直接執行到底。
  - **高速執行組**（`gemini-helium-high`、`gemini-4-hydrogen`、`claude-sonnet-5-5`）：負責高頻編輯迴圈、多模組平行探勘、批次整理與驗證。
  - **混合自動分工**：可選用原生 `Orchestrator (Neon / Carbon)`，或由主代理透過 `invoke_subagent` 將平行唯讀檢索／獨立子任務委派高速子代理。

### Codex (Deep Engineering Specialist)
- **主要特長**：深度程式碼實作、Repo 重構、單元與整合測試、Build 排障、對抗性第二意見審查。
- **三層雙梯隊分工（解封印版）**：
  - **`Sol 6.2` (`gpt-6.2-sol`)**：架構規劃、深層推理決策、高門禁審查；**單一工作流或深層精準修改可直接讀寫改檔與執行驗證**；複雜跨模組重構優先派 `terra_worker`，常規平行工作與可回復交付派 `luna_worker`。
  - **`Terra 6.1` (`gpt-6.1-terra`)**：複雜跨模組重構、深層除錯、效能與遷移專責 Escalation Worker。
  - **`Luna 6` (`gpt-6-luna` High Fast)**：高速日常主力與常規 Worker；當主模型遇複雜跨模組或 2 種不同假設失敗時自動升級派 `terra_worker`。

### Claude Code (Local Deep Dev & CLI Automation)
- **主要特長**：本機深度開發、大型重構、終端機與 Git 自動化、對抗性審查。
- **雙梯隊分工**：`opus`（`Opus 5.5` Medium/High）負責長程自主重構與深層除錯；`sonnet` / `haiku` 負責高速常規編輯與輕量唯讀檢查。

---

## 2. 調度原則

- **手動選模與自動分工並重**：尊重使用者當次選定之模型與思考強度；主代理依任務是否具「無寫入衝突之平行子任務」或「跨模組複雜度升級門檻」決定親自完跑或派原生 Subagent。
- **跨 CLI 單跳互通**：跨平台 Headless CLI 呼叫一律遵循同目錄下之 `cli-interop-runbook.md`（嚴守 One-Hop 與 One Active Writer）。
