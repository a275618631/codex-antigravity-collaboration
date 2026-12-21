# Runtime Routing Guidelines & Execution Profiles

## 1. Runtime 特長與分工

### Antigravity (Primary Coordinator / Host Runtime)
- **主要特長**：全域總控、環境安裝與部署、Google 生態系整合 (Drive, Gmail, Docs)、瀏覽器自動化 (Chrome DevTools / NeoBrowser)、大量文件整合檢索。
- **適用工作**：全域驗收、多任務平行調度、跨專案宏觀分析。

### Codex (Secondary Runtime / Engineering Specialist)
- **主要特長**：深度程式碼實作、Repo 重構、單元與整合測試、Build 排障、第二意見審查。
- **適用工作**：專案級別 Coding、Bugfix、複雜工程修改。

---

## 2. Codex Execution Profiles (Sol / Luna / Terra)

- **Sol (Sol Auto)**：規劃、架構決策、調度、最終交付判定、高門禁審查。
- **Luna (Luna Worker)**：快速任務、常規作業、小型修訂、非破壞性交付。
- **Terra (Terra Worker)**：深度程式碼實作、架構重構、工程除錯、嚴格測試驗證。

> **註**：以上為 Codex 專屬之 Execution Profiles。依使用者選用的模式，旗艦預設總控與有條件委派，高速模型預設直接執行。旗艦可親自處理核心耦合或單一工作流；原生 Worker 缺少時在已授權範圍內直接完成。每個平台保留所選模型與推理強度，不強制降階。跨平台委派最多一跳，同一 write-set 單一寫入者，並行最多 2 個 Worker。
