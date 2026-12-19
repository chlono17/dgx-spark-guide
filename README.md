# DGX Spark 使用手冊

官方都配好了，照著按就能用的 DGX Spark：NVIDIA Sync、Model Launcher、OpenCode、AI Workbench、Open WebUI、Hermes Agent 的操作步驟、截圖與可下載的腳本。

- 閱讀：開啟 `index.html`（GitHub Pages 上線後就是首頁），方向鍵或左右滑動翻頁
- 存成 PDF：瀏覽器「列印 → 另存為 PDF」，每頁一張，圖片和程式碼都會印出來

## 檔案

| 路徑 | 內容 |
|---|---|
| `index.html` | 手冊本體（單一 HTML，不需要建置） |
| `img/` | 截圖（紅框標重點；帳號名稱已模糊處理） |
| `scripts/open-webui-launch.sh` | 貼進 NVIDIA Sync「Custom」的 Open WebUI 一鍵啟動腳本 |
| `scripts/hermes-api-server-setup.sh` | 開啟 Hermes 的 API server，讓 Open WebUI 能接上 |

## 環境

DGX Spark（GB10、128 GB 統一記憶體）、模型 Qwen3.8 27B NVFP4（Model Launcher）、Open WebUI 0.13.4、Hermes Agent v0.23.2。
