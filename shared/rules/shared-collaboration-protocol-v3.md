# Antigravity × Codex Shared Collaboration Protocol (v3)

## 1. 宗旨與核心跨平台不變量 (Cross-Runtime Invariants)

本協定為 **Antigravity** 與 **Codex** 雙 Runtime 協作之核心規範，作為所有跨平台工作之唯一共通標準 (Shared Canonical Source)。

### 10 大核心不變量
1. **原生能力優先 (Native Capabilities First)**：各 Runtime 優先使用本機原生 Subagents、Worktrees、Skills、Permissions 與排程機制，不額外建立非必要的調度層或 Broker。
2. **共享核心，薄適配層 (Shared Core, Thin Adapters)**：共用核心 Rules 與 13 項 Global Core Skills，各平台僅維護薄適配層 (Thin Adapters)。
3. **有限委派與防遞迴 (Bounded Delegation / One-Hop)**：跨平台委派嚴格限制為最多一跳 (1-Hop)，杜絕遞迴調用風暴（例如：A ➔ B 合規；A ➔ B ➔ A 嚴禁）。
4. **單一寫入者 (One Active Writer Per Write-Set)**：支援多方唯讀分析與審查，但同一目標檔案集 (write-set) 同一時間僅允許單一 active writer 進行修改。
5. **嚴格安全與無 Secret 傳遞 (No Secret Transfer)**：禁止在 Prompt、封包、日誌或程式碼中傳遞任何 API Key、Token、Password、Cookie、OAuth Secret、SSH Key 或 `.env`。
6. **低干預與安全自動化 (Minimal Human Overhead)**：安全可回復操作全自動連續執行，不可逆高風險破壞性行為（刪除、覆寫、強制 Push）保留單一確認閘門。
7. **預設單一主力模型 (Default Single Strong Agent)**：一般任務預設由當前主力 Agent 直接執行，不進行無謂的角色包裝或前置委派。
8. **條件式並行 (Parallel Only Clean Workstreams)**：僅在任務可拆為無寫入衝突之獨立工作流時啟用並行 Subagents（預設最多 2 concurrent workers）。
9. **高門禁審查 (High-Risk Review Only)**：僅在涉及安全、權限、認證、資料庫遷移、公共 API 變更或使用者明確要求時調度 Reviewer。
10. **結構化跨平台交付 (Structured Cross-Runtime Contract)**：跨 Runtime 委派時遵循結構化通訊協定，一般單 Agent 任務無需載入封包規格。

### 效率與證據補充不變量
11. **重用最簡與精準讀取 (Reuse & Targeted I/O)**：先確認資料與呼叫路徑，依序優先重用既有實作、標準庫與原生能力，不為假想需求新增抽象或依賴；定錨後對已知獨立檔案在明確範圍內批次讀取必要區段，不足再擴讀，且不得為省回合而跳過人工核准閘門。
12. **完整證據與獨立驗收 (Evidence Integrity)**：工具輸出採先精簡或切片導航時，必須於安全工作區保留原始去敏紀錄與真實 exit code（管線不得掩蓋失敗）；warnings／skips 僅於工具可觀測時如實記錄（不可觀測標 `UNAVAILABLE`，不得一律寫 `0`）；切片行數僅為起始預算，遇警告、結果矛盾或高風險檢查應擴讀，不可將截斷輸出誤判為操作通過。

---

## 2. 漸進式細節引用 (Progressive Disclosure)

- **執行期能力與調度指南**：請參閱 `references/runtime-routing.md`。
- **跨平台任務與結果封包規格**：請參閱 `references/cross-runtime-packets.md`。
- **瀏覽器低用量預設原則**：合法 API／結構化資料先取欄位；免登入公開網頁與 localhost 優先 Playwright CLI Headless；需登入或既有登入狀態使用 BrowserOS neo。詳細路由及安全斷路請參閱 `references/neo-low-token-mode.md`。

## 3. 回應媒介選擇

只有在視覺化能實質改善理解時才使用圖表、流程圖或其他視覺形式；簡單回答不加圖。

### 跨帳號派工與資料邊界（v1.1）

- 公司資訊僅在使用者及組織授權範圍內流向個人端；私人行程、求職與財務不得進入公司帳號或共用交接區。公司端 Agent 存取公司資料與獲授權交接區以外的資源，須事先取得明確授權；提示文字不等於實際權限隔離。
- 工單與更新至少記錄任務 ID、階段、執行來源與必要成果連結；開發任務需標明 project_id、target_repo、target_drive，成果回寫目標專案。不得在共用交接中放入憑證或私人敏感資訊。
- Git 領單先同步預設分支，移動 OPEN 至 CLAIMED 並記錄來源與時間，正常推送成功後才開始執行。推送失敗或結果不明時停止並核對遠端；失敗原因不可直接假定為他人領單。Drive 移動本身不是原子鎖；未建立共同鎖前不可跨載體並行領取同一任務。
- 逾 48 小時未更新的 CLAIMED 應提醒人工檢查，DONE 滿 7 日可依既定歸檔規則處理；自動化或權限未經實測時不得宣稱已啟用。完成前須依實際成果與驗收證據判定，不以計畫或單一裝置操作代替跨裝置驗證。
## 4. Project Status & SSOT Resolution

When a user asks for project status or next steps, or an Agent resumes project work:

1. Start with the active workspace. Inspect its Git remote and PROJECT.yaml (when present) for project_id; cross-check the stable project_id, Drive Folder ID, repository remote, and Project Local Policy against existing mappings. Do not infer identity from names alone. Ask the user only when these sources cannot identify one project uniquely.
2. Resolve the existing Canonical / Current status entry through its registered identity and authority. Do not rank candidates by filename date, search order, or document length.
3. Verify the current Git branch, commit, pull request, tests, and delivery evidence that apply. Distinguish completed work, committed but unmerged work, pending work, and work awaiting approval.
4. Treat historical TODOs, old handoffs, and archived reports as historical evidence. They cannot override a verified current state.
5. Keep the status document date, verification date, evidence date, and folder Meaningful Activity Date distinct. A governance-only update does not by itself change the folder's Meaningful Activity Date.
6. Report `CONFLICT` when authoritative sources disagree and `UNVERIFIED` when the current state cannot be confirmed. Do not guess or claim completion without evidence.
7. Continue using the project's existing Current / README / SSOT identity. Do not require a same-named file or create a parallel authority. For cross-device resumption, use existing project progress and handoff records or context-pack-builder output; never synchronize native Session DBs, Cache, credentials, or tokens as project state.
8. When sharing project status with an external AI, provide only authorized information and traceable source links; include access limitations and unverified claims.

For Codex-specific loading conditions, see the Codex adapter's `AGENTS.md`. For Drive identity, scope, and date governance, apply V3.6 Stable and the existing Project Local Policy / Canonical Override module (95).

## 5. 求職篩選與網頁擷取 3 層省 Token 升級規則 (Job Screening Low-Token Escalation)

適用範圍：本地 **Codex CLI / App** 與 **Antigravity CLI / App** 進行求職職缺篩選、企業徵才頁與技術背景查詢時，一律嚴守以下順序（禁止安裝或掛載大型瀏覽器 MCP／付費爬蟲外掛；維持零正式 05/09 與 schema2 變動）：

1. **L1 / L2 起手路徑**：
   - **(a) 未知網址先走 L2 原生搜尋定位，已知網址再進 L1**。
   - **L1（0-Token 前置擷取）**：執行共用腳本 `python "$HOME/.agents/tools/job_fetch_lite.py" <URL>`（Windows 沙盒若 `PATH` 缺 `python`，改用 `C:\Users\Y6T2\AppData\Local\Programs\Python\Python312\python.exe`；Antigravity 亦可搭配原生 `read_url_content`）。採 **Asia/Taipei 同日日曆日**本地 SQLite 快取（輸出必含 `observed_at` 與 `cache_hit`，僅供腳本內部使用），優先抽 `<script type="application/ld+json">` 的 `JobPosting`，次選 `trafilatura` 潔淨正文（上限放寬至 `6000`–`8000` 字元，預設 `7000`，保留職務內容、技術責任、必備／加分條件與出差輪班資訊）。**同日未變更職缺依賴本地快取不重讀。**
   - **L2（原生搜尋）**：用於定位未知網址及補充公司背景、技術棧或最新招募資訊（Codex 預設 `[tools.web_search] context_size = "low"`，單次即時搜尋使用 `codex --search`；Antigravity 使用 `search_web`）。
2. **狀態分流與斷路**：
   - **`SOURCE_BLOCKED`（斷路）**：HTTP `401`／`403`／`429` 或反爬／登入驗證牆一律回傳 `status: "SOURCE_BLOCKED"`，立即停止該來源，**嚴禁升級 L3 瀏覽器繞過**。
   - **`NEED_BROWSER`（受控升級 L3）**：僅在合法公開頁屬空殼 SPA 或動態分頁缺失時回傳 `status: "NEED_BROWSER"`，才允許升級至 L3：
     - **Codex**：`playwright-cli --raw`（**(c) 必須搭配指定 DOM 區域或欄位擷取**，如 `snapshot <selector> --depth 4`、`find` 或 `eval` 指定節點，避免整份快照進主模型；`auth-state*.json` 與 `.playwright-cli/` 嚴禁入庫或讀取輸出）。
     - **Antigravity**：優先依授權於終端呼叫 `playwright-cli --raw`（Headless，限定區域擷取）；不可用時才依專案規則及授權委派 `/browser` Flash Subagent，不繞過安全斷路。
3. **證據與上下文紀律**：
   - **(b) `JobPosting` JSON-LD、HTTP 200、hash 未變或快取命中，皆不可單獨當作 Live 或 Exact Apply 驗證證據。**
   - 長批篩選每完成一個段落，檢查上下文用量；在 Antigravity 善用 `/compact` 釋放視窗。
