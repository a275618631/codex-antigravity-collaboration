# 能力分工與執行期路由

## 1. 通用決策

保留使用者指定的主模型與思考強度。按任務難度、風險、依賴及驗收成本選擇能力，原生選單及設定決定實際型號。

| 能力角色 | 適用工作 |
|---|---|
| 高速執行 | 範圍明確的 coding、測試、查詢、整理、文件及可回復同步。預設直接完成。 |
| 深度工程 | 跨模組重構、深層除錯、效能、複雜狀態與遷移。依證據升級。 |
| 旗艦總控 | 架構、重大取捨、複雜問題、最終驗收。預設評估分工，核心耦合、單一工作流或高交接成本時直接做。 |
| 獨立覆核 | 安全、權限、認證、DB 遷移、資料完整性、公共 API、高風險／不可逆工作或使用者要求。 |

- 先估計分工能否降低總成本（含子代理 Context、交接與驗收）。只有能獨立工作的範圍才派工；最多兩個並行、每個 write-set 單一寫入者。
- 高速主模型遇已知複雜工程可直接升級，或兩次有效且不同的診斷仍卡住時升級。子代理回報證據及剩餘範圍給父代理；不遞迴派工。父代理核對實際結果，接續驗收。
- 無合適模型／worker 時，在授權內由主模型完成，涉及能力或權限實質不足才停在具體卡點。
- 同一失敗假設最多重試兩次；有新證據時允許進一步擴讀及驗證。精簡輸出是起始預算，保留真實 exit code、必要去敏紀錄、warnings/skips 可觀測性。

## 2. 平台分工與目前設定入口

- Codex：工程實作、重構、測試及獨立覆核。現有 native worker 名稱及 profiles 是可替換的相容入口，實際型號及 effort 由其 TOML 設定管理；不用每次更新規則文本。原生未指定模型的 worker 可沿用主模型。使用者明確指定模型優先。
- Antigravity：總控、Google 生態、環境部署、瀏覽器及文件整合。原生 Orchestrator/模型選單可用時選適合的規劃與執行模型，使用者選擇及帳號實際支援優先。
- Claude Code：工程、除錯、重構、測試及本機自動化。依原生子代理能力與實際模型選單選擇。

## 3. 跨 Runtime 呼叫

僅在對方專長、獨立第二意見或使用者指定時，採已驗證官方 CLI 或既有 Bridge 單跳。透過 PATH/本機安裝資訊定位工具，以當前版本 help 確認非互動模式、stdin 結束、timeout、唯讀／寫入權限及輸出格式。寫入需授權與獨立 write-set；不得放寬沙盒、傳遞秘密、繞過登入或使用硬編碼的裝置路徑。跨端 Task/Result 規格依 `cross-runtime-packets.md`。

## 4. 官方參考

- [Codex agents instructions](https://learn.chatgpt.com/docs/agent-configuration/agents-md)
- [Codex subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents)
- [Antigravity models](https://antigravity.google/docs/models/)
- [Antigravity skills](https://antigravity.google/docs/skills/)
- [Claude Code memory](https://code.claude.com/docs/en/memory)
- [Claude Code subagents](https://code.claude.com/docs/en/sub-agents)
