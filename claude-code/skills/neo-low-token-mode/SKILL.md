---
name: neo-low-token-mode
description: 瀏覽器自動化的路由決策與安全斷路規則。當任務需要讀取網頁、擷取線上文件、或操作需要登入的網站時使用，決定該用 HTTP API、Playwright Headless，還是 BrowserOS Neo。
---

# Neo Low-Token Mode

## 路由優先序（依序嘗試，不要跳過）

1. **HTTP REST API** — 目標網站/服務有公開 API 或可直接 fetch 的端點，優先使用
2. **Playwright Headless CLI** — 需要瀏覽器渲染但不需要登入態（例如讀取公開頁面的動態內容）
3. **BrowserOS Neo**（`http://127.0.0.1:9010/mcp`）— 僅限需要既有登入態的頁面（例如使用者已登入的 Google Drive、GitHub 私有頁面等）

**先確認 BrowserOS Neo 是否已啟動**，再嘗試連線：
```
C:\Users\Y6T2\AppData\Local\BrowserClaw\Application\chrome.exe
```
未啟動時提示使用者手動啟動，不要假設它一直在跑。

## 預設行為（省 token 原則）

- 不下載不必要的媒體（圖片、影片）
- 文字優先：先用 `get_page_text` / `read_page`，不要一開始就截圖
- 精確擷取目標內容，不整頁讀取
- 批次操作、重用既有 tab，不重複開新 tab
- 本機落檔後直接讀檔案，不重複讀網頁
- 絕不為了省 token 而犧牲正確性——寧可多花一點 token 把資料讀對

## 例外（可以用截圖/視覺檢查）

- 使用者明確要求看畫面或視覺確認
- 版面/排版問題需要視覺判斷
- 文字擷取失敗，必須用視覺方式確認內容

## SOURCE_BLOCKED 安全斷路（不可繞過）

收到 HTTP 401 / 403 / 429 時：
1. 立即標記該來源為 `SOURCE_BLOCKED`
2. **停止對該來源的所有嘗試**
3. 不得切換到另一種瀏覽器方式（HTTP→Playwright→Neo）試圖繞過同一個 403
4. 向使用者回報被擋的原因與來源，不要自行重試

這條規則的精神：403/401/429 代表對方明確拒絕，換個工具重試等同嘗試繞過存取控制，不可這樣做。
