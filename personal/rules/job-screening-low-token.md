# 求職篩選與網頁擷取 3 層省 Token 升級規則 (Personal-Only)

> [!NOTE]
> 本規範僅適用於**個人端**（私人 Codex CLI / App 與 Antigravity CLI / App）進行求職職缺篩選與企業徵才背景查詢；**公司端環境嚴禁載入或同步本文件**，以維持單向防火牆（個人求職不進公司端）。

適用範圍：個人端進行求職職缺篩選、企業徵才頁與技術背景查詢時，一律嚴守以下順序（禁止安裝或掛載大型瀏覽器 MCP／付費爬蟲外掛；維持零正式 05/09 與 schema2 變動）：

1. **L1 / L2 起手路徑**：
   - **(a) 未知網址先走 L2 原生搜尋定位，已知網址再進 L1**。
   - **L1（0-Token 前置擷取）**：執行共用腳本 `python "$HOME/.agents/tools/job_fetch_lite.py" <URL>`（Windows 若 `PATH` 缺 `python`，改用本機 Python 3.12 路徑；Antigravity 亦可搭配原生 `read_url_content`）。採 **Asia/Taipei 同日日曆日**本地 SQLite 快取（輸出必含 `observed_at` 與 `cache_hit`，僅供腳本內部使用），優先抽 `<script type="application/ld+json">` 的 `JobPosting`，次選 `trafilatura` 潔淨正文（上限放寬至 `6000`–`8000` 字元，預設 `7000`，保留職務內容、技術責任、必備／加分條件與出差輪班資訊）。**同日未變更職缺依賴本地快取不重讀。**
   - **L2（原生搜尋）**：用於定位未知網址及補充公司背景、技術棧或最新招募資訊（Codex 預設 `[tools.web_search] context_size = "low"`，單次即時搜尋使用 `codex --search`；Antigravity 使用 `search_web`）。
2. **狀態分流與斷路**：
   - **`SOURCE_BLOCKED`（斷路）**：HTTP `401`／`403`／`429` 或反爬／登入驗證牆一律回傳 `status: "SOURCE_BLOCKED"`，立即停止該來源，**嚴禁升級 L3 瀏覽器繞過**。
   - **`NEED_BROWSER`（受控升級 L3）**：僅在合法公開頁屬空殼 SPA 或動態分頁缺失時回傳 `status: "NEED_BROWSER"`，才允許升級至 L3：
     - **Codex**：`playwright-cli --raw`（**(c) 必須搭配指定 DOM 區域或欄位擷取**，如 `snapshot <selector> --depth 4`、`find` 或 `eval` 指定節點，避免整份快照進主模型；`auth-state*.json` 與 `.playwright-cli/` 嚴禁入庫或讀取輸出）。
     - **Antigravity**：優先依授權於終端呼叫 `playwright-cli --raw`（Headless，限定區域擷取）；不可用時才依專案規則及授權委派 `/browser` Flash Subagent，不繞過安全斷路。
3. **證據與上下文紀律**：
   - **(b) `JobPosting` JSON-LD、HTTP 200、hash 未變或快取命中，皆不可單獨當作 Live 或 Exact Apply 驗證證據。**
   - 長批篩選每完成一個段落，檢查上下文用量；在 Antigravity 善用 `/compact` 釋放視窗。
