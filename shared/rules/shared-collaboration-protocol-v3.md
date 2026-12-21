# Antigravity × Codex Shared Collaboration Protocol (v3)

## 1. 宗旨與核心跨平台不變量 (Cross-Runtime Invariants)

本協定為 **Antigravity** 與 **Codex** 雙 Runtime 協作之核心規範，作為所有跨平台工作之唯一共通標準 (Shared Canonical Source)。

### 10 大核心不變量
1. **原生能力優先 (Native Capabilities First)**：各 Runtime 優先使用本機原生 Subagents、Worktrees、Skills、Permissions 與排程機制，不額外建立非必要的調度層或 Broker。
2. **共享核心，薄適配層 (Shared Core, Thin Adapters)**：共用核心 Rules 與 Global Core／平台專屬 Skills（以 `CANONICAL_MANIFEST.json` 為準），各平台僅維護薄適配層 (Thin Adapters)。
3. **有限委派與防遞迴 (Bounded Delegation / One-Hop)**：跨平台委派嚴格限制為最多一跳 (1-Hop)，杜絕遞迴調用風暴（例如：A ➔ B 合規；A ➔ B ➔ A 嚴禁）。
4. **單一寫入者 (One Active Writer Per Write-Set)**：支援多方唯讀分析與審查，但同一目標檔案集 (write-set) 同一時間僅允許單一 active writer 進行修改。
5. **嚴格安全與無 Secret 傳遞 (No Secret Transfer)**：禁止在 Prompt、封包、日誌或程式碼中傳遞任何 API Key、Token、Password、Cookie、OAuth Secret、SSH Key 或 `.env`。
6. **低干預與安全自動化 (Minimal Human Overhead)**：安全可回復操作全自動連續執行，不可逆高風險破壞性行為（刪除、覆寫、強制 Push）保留單一確認閘門。
7. **雙梯隊協同與主力直跑 (Flagship × High-Speed Synergy)**：支援「旗艦推理組（`Sol 6.2`、`Gemini Neon / Carbon`、`Claude Opus 5.5` Medium+）」與「高速執行組（`Luna High`、`Gemini Helium High / Hydrogen`、`Claude Sonnet / Haiku`）」靈活搭配。單一核心工作流預設由當前主力模型直接端到端完成，不進行無謂的角色包裝或強制前置轉包。
8. **條件式並行與本地分工 (Local Auto-Division & Clean Workstreams)**：當任務可拆為無寫入衝突之獨立子任務、多模組平行檢索、常規批次修改或跨模組重構升級時，由本地主代理自動調度對應原生 Subagents／Orchestrator 分工（Codex 預設最多 2 concurrent workers；Antigravity 依原生 Subagent／Orchestrator 調度）。
9. **高門禁審查 (High-Risk Review Only)**：僅在涉及安全、權限、認證、資料庫遷移、公共 API 變更或使用者明確要求時調度 Reviewer。
10. **結構化跨平台交付 (Structured Cross-Runtime Contract)**：跨 Runtime 委派時遵循結構化通訊協定，一般單 Agent 任務無需載入封包規格。

### 效率與證據補充不變量
11. **重用最簡與精準讀取 (Reuse & Targeted I/O)**：先確認資料與呼叫路徑，依序優先重用既有實作、標準庫與原生能力，不為假想需求新增抽象或依賴；定錨後對已知獨立檔案在明確範圍內批次讀取必要區段，不足再擴讀，且不得為省回合而跳過人工核准閘門。
12. **完整證據與彈性深度驗收 (Evidence Integrity & Adaptive Depth)**：工具輸出採先精簡或切片導航時，必須於安全工作區保留原始去敏紀錄與真實 exit code（管線不得掩蓋失敗）；warnings／skips 僅於工具可觀測時如實記錄（不可觀測標 `UNAVAILABLE`，不得一律寫 `0`）；30 行切片僅為起始導航預算，遇警告、結果矛盾、深層根因追蹤或高風險檢查應主動擴讀，不可將截斷輸出誤判為操作通過。同一錯誤假設最多盲試 2 次，但具備新診斷證據與不同假設時，允許旗艦推理模型持續迭代（最多 4~5 輪）排除根因。

---

## 2. 漸進式細節引用 (Progressive Disclosure)

- **執行期能力與調度指南**：請參閱 `references/runtime-routing.md`。
- **跨平台任務與結果封包規格**：請參閱 `references/cross-runtime-packets.md`。
- **瀏覽器低用量預設原則**：合法 API／結構化資料先取欄位；免登入公開網頁與 localhost 優先 Playwright CLI Headless；需登入或既有登入狀態使用 BrowserOS neo。詳細路由及安全斷路請參閱 `references/neo-low-token-mode.md`。

## 3. 回應媒介選擇

只有在視覺化能實質改善理解時才使用圖表、流程圖或其他視覺形式；簡單回答不加圖。

### 跨帳號派工與資料邊界（v1.2）

- **單向防火牆**：公司資訊僅在使用者及組織授權範圍內流向個人端；私人行程、求職與財務不得進入公司帳號、公司端環境或共用交接區（個人求職等專用規則僅於個人端載入，不置於共用核心）。
- **環境與存取限制**：環境未知（無法判定公司／個人、Win／Mac）時，**先詢問使用者確認再動作**。公司端 Agent（含 Muse）存取公司資料與獲授權交接區（`01_跨帳號協作與Agent交接`）以外的資源須事先取得明確授權，**公司端嚴禁存取 `a275618631` 個人 Drive 與個人 Mail**；提示文字不等於實際權限隔離。
- **SSOT 與工單摘要**：`agent-dispatch-hub` (Git) 為工程工單唯一派工鎖與狀態機 SSOT（無 `tasks/index.json`）；共用 Drive 僅於 **OPEN / 中途交接 Checkpoint / BLOCKED / DONE** 回寫 3 行摘要。工單與更新至少記錄任務 ID、階段、執行來源（統一尾端署名 `[來源：工具(帳號或環境)]`）與必要成果連結；開發任務需標明 `project_id`、`target_repo`、`target_drive`，成果回寫目標專案。不得在共用交接中放入憑證或私人敏感資訊。
- **領單鎖與生命週期**：Git 領單先同步預設分支，透過 `tools/ticket.py` 移動 `open` 至 `claimed` 並記錄來源與時間，正常推送成功後才開始執行。推送失敗或結果不明時停止並核對遠端；失敗原因不可直接假定為他人領單。Drive 移動本身不是原子鎖；未建立共同鎖前不可跨載體並行領取同一任務。
- **逾時、歸檔與驗收**：逾 48 小時未更新的 `CLAIMED` 應提醒人工檢查；`DONE` 滿 7 日可移入 `tasks/archive/`（Git）與 `90_歷史歸檔/`（Drive）。自動化或權限未經實測時不得宣稱已啟用；完成前須依實際成果與驗收證據判定，不以計畫或單一裝置操作代替跨裝置驗證。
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
