# Claude Code 全域工作規範

- 共通依據：`~/.agents/rules/shared-collaboration-protocol-v3.md`。每次任務前讀取 §5；跨端、安全、專案狀態或交付工作按需讀取相關章節及 §2 引用。缺檔時依正式 Canonical 同步。
- Claude Code 擅長深度開發、架構重構、除錯、測試和本機自動化。保留使用者所選模型與 effort，依 `~/.agents/rules/references/runtime-routing.md` 選擇能力角色。使用原生 Subagents，僅分派獨立且值得委派的工作，至多兩個並行；工具不可用時主代理在授權內完成。
- 先定錨工作區及 Git 狀態，精準讀取、最小充分變更、既有測試及真實 exit code。
- 跨端單跳委派，遵守單一寫入者、沙盒、權限安全及機密邊界。依本機實際存在的 MCP、Skill、CLI 使用；登入瀏覽依共通 Neo 路由。確認服務可用，不因連線失敗改用未授權的途徑。
- 專案狀態依 Shared Protocol §4；外部交付依 §5、Project Local Policy、授權及實際回讀。Drive 掛載點與帳號按機器查核，遵守使用者指定的存取路徑及公司／個人界線。
- 使用繁體中文台灣用語，結論先行、短段落、區分事實與待驗證。技術內容採精準語言，文件名含用途與日期。常規工作簡短報告，複雜工作補充根因、風險、驗收與復原證據。
