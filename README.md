# InkCut — 阿羅剪記

**在你自己 Ubuntu 電腦上跑的影片剪輯器，附 AI 剪輯助手。**
緞帶介面＋首頁範本風格（參考 InkWord 視覺）、時間軸剪輯、FFmpeg 匯出、
一句話叫 AI 動手剪片。專案、素材、設定全部存本機；不連線、不訂閱（AI 除外）。

> 本專案為原創軟體，不含任何第三方遊戲/軟體的素材或程式碼。
> Windows / Android 版本在路線圖上，目前以 Ubuntu 為主。

> 介面截圖（首頁／編輯器／AI 設定／匯出／深色模式）隨交付包附上；
> 本機執行 `./run.sh` 即可看到完整畫面。

## 功能

- **首頁**（圖二風格）：問候語、快速動作、預覽縮放、五種範本一鍵開新專案、專案管理、最近檔案、深色模式
- **編輯器**（圖一風格）：App 列＋緞帶分頁（首頁/檔案/剪輯/插入/文字/匯出/設定）＋文件分頁＋狀態列
- **時間軸**：拖放排序、分割（S）、修剪、變速 0.25–4x、音量 0–2、淡入淡出、字幕疊字、全畫面字卡、復原/重做、每步自動儲存
- **預覽**：時間軸即時預覽（含變速/字幕/字卡）、播放點拖移、逐段跳躍
- **匯出**：FFmpeg H.264 + AAC MP4、解析度縮放、即時進度、中文字幕（fonts-noto-cjk）
- **AI 剪輯助手**：真的會動手 — 排片段、分割、修剪、變速、上字幕、加字卡、匯出，全部動作可復原
- **資料本機化**：`data/projects`、`data/media`、`data/exports`、`config.json`（權限 600，KEY 不外洩）

## 快速開始（Ubuntu）

```bash
sudo apt install ffmpeg fonts-noto-cjk python3-venv   # 系統依賴
./run.sh                                              # 一鍵啟動，自動開瀏覽器
```

開 `http://127.0.0.1:8765`。建議用 **Chrome / Chromium（含 codecs）/ Firefox**
（預覽需要 H.264 解碼；匯出用系統 FFmpeg，不受瀏覽器影響）。

手動啟動：

```bash
python3 -m venv .venv && .venv/bin/pip install -r requirements.txt
.venv/bin/python -m server.app --port 8765
```

## AI 助手（免費優先，自動接入）

啟動時會**自動偵測本機免費 AI**，找到就直接接入，不用任何設定：

| 路線 | 費用 | 設定 |
|---|---|---|
| **Ollama**（127.0.0.1:11434） | 完全免費、離線 | `curl -fsSL https://ollama.com/install.sh \| sh` 然後 `ollama pull qwen2.5:7b` |
| **LM Studio**（127.0.0.1:1234） | 完全免費、離線 | 安裝 LM Studio，開啟本機伺服器 |
| **Google Gemini** | 免費額度 | 用 Google 帳號到 [AI Studio](https://aistudio.google.com/apikey) 免費申請 KEY，貼進 AI 設定（建議 `gemini-2.5-flash`） |
| **Groq** | 免費額度 | [console.groq.com/keys](https://console.groq.com/keys) 申請 KEY |
| **任何 OpenAI 相容接口** | 依供應商 | AI 設定 → 自訂 base URL + API KEY + 模型（OpenAI / DeepSeek / OpenRouter / 自建…） |

- 大模型走**原生工具呼叫**；不支援工具呼叫的本機小模型自動退回 **JSON 動作模式**，一樣能剪。
- API KEY 只存本機 `data/config.json`（chmod 600），介面只顯示遮罩（`****xxxx`）。
- 設定入口：首頁「AI 供應商設定」或編輯器「設定」分頁。

### Google 帳號登入

基於安全，InkCut **不內建任何開發者憑證**。要啟用「Google 登入」：

1. 到 [Google Cloud Console](https://console.cloud.google.com/apis/credentials) 建立 OAuth 用戶端，類型選「**桌面應用程式**」
2. 已授權重新導向 URI 加入 `http://127.0.0.1:8765/api/auth/google/callback`
3. 把 Client ID / Client Secret 貼進 InkCut 的「AI 設定 → Google 帳號」，按「儲存並登入 Google」

只是想用 Google 的免費 AI？直接申請 Gemini KEY 更簡單（同一個 Google 帳號）。

## 快捷鍵

| 鍵 | 動作 |
|---|---|
| Space | 播放 / 暫停 |
| S | 在播放點分割 |
| Delete | 刪除選取片段 |
| Ctrl+Z / Ctrl+Y | 復原 / 重做 |
| Ctrl+E | 匯出 MP4 |
| Ctrl+O | 匯入影片/圖片 |
| ← / → | 播放點 ±1 秒 |

## 架構

```
server/            Flask 後端（Python 3.10+）
  app.py           API：專案/素材/操作/匯出/AI/Google OAuth
  timeline.py      時間軸模型：統一的 op 入口 + undo/redo（UI 與 AI 共用）
  media.py         FFmpeg：探測、縮圖、filter_complex 匯出（進度回報）
  ai.py            供應商抽象：Ollama/LM Studio/OpenAI 相容/Gemini/Groq
                   原生工具呼叫 + JSON 動作模式後備
  google_auth.py   OAuth 2.0 loopback（自備用戶端憑證）
web/               前端（無框架、無建置步驟）
  index.html / style.css / app.js
tests/             unittest（18 項：時間軸、實際匯出、AI 工具呼叫迴圈、API、KEY 遮罩）
```

API 一律 JSON；AI 的每個剪輯動作和使用者手動操作走**同一個** `POST /api/projects/<id>/op`，
所以 AI 做的事全部可復原、可自動儲存。

## 測試

```bash
python3 -m unittest discover -s tests -v
```

含真實 FFmpeg 匯出驗證（時長、字幕、字卡、變速），以及用 mock OpenAI 相容伺服器
驗證 AI 工具呼叫與 JSON 後備模式真的會改到時間軸。

## 資料與隱私

- 全部資料在 `data/`（已 gitignore）。刪掉 `data/` 就是全新開始。
- 只有在你啟用雲端 AI 時，對話與專案摘要才会送到你選的供應商；本機 Ollama/LM Studio 完全離線。

## 路線圖

- [x] Ubuntu（Linux）Web 原生版
- [ ] Windows 打包（同一套程式碼，之後處理）
- [ ] Android（之後評估）
- [ ] 多軌時間軸、轉場、音訊波形

## 授權

MIT（見 LICENSE）。
