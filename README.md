# 🍃 Eco-Sensing 企業範疇三碳排 AI 智慧核算助理

![Flutter](https://img.shields.io/badge/Flutter-%2302569B.svg?style=flat&logo=Flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-%230175C2.svg?style=flat&logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/Riverpod-State_Management-blue)
![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=flat&logo=supabase&logoColor=white)
![Status](https://img.shields.io/badge/Status-Active_Development-brightgreen)

> **結合「數位與綠色雙軸轉型」，為企業打造的非侵入式範疇三碳盤查與員工減碳行為激勵 App。**

本 Repository 為 Eco-Sensing 系統的**員工端 Flutter App**，其他元件見下方「相關 Repository」。

## 🔗 相關 Repository (Related Repositories)

| Repository | 內容 |
|------------|------|
| **eco_sensing_app**（本 Repo） | 員工端 Flutter App |
| [eco_sensing_backend](https://github.com/UIE47061/eco_sensing_backend) | 後端 API（FastAPI + Supabase）：身份認證、碳排運算引擎、各模組資料端點 |
| [eco-agent](https://github.com/GuavaCode233/eco-agent) | Eco-Agent 桌面代理程式（Go）：收集電腦、印表機、雲端儲存用量並上傳 |

> 各 Repository 的 README 未必與最新進度同步，系統規格以本 Repo 的 [專案 Context 文件](docs/Eco-Sensing_專案context文件_v35.md) 為準。

---

## 📑 目錄

- [相關 Repository](#-相關-repository-related-repositories)
- [專案背景與痛點](#-專案背景與痛點-background--motivation)
- [研究與開發目標](#-研究與開發目標-core-objectives)
- [系統架構](#-系統架構-system-overview)
- [App 功能](#-app-功能-features)
- [技術棧](#-技術棧-tech-stack)
- [專案結構](#-專案結構-project-structure)
- [安裝與運行](#️-安裝與運行-installation)
- [開發進度](#-開發進度-current-progress)
- [文件](#-文件-documentation)
- [團隊與專題資訊](#-團隊與專題資訊-team)
- [AI 使用聲明](#-ai-使用聲明-ai-usage-statement)

---

## 📖 專案背景與痛點 (Background & Motivation)

在「綠色與數位雙軸轉型 (Twin Transition)」趨勢下，企業面臨國際合規壓力與供應鏈透明度要求。然而「範疇三 (Scope 3)」碳盤查長期存在以下困境：

1. **數據破碎、行政成本高**：員工通勤、差旅收據、辦公資源消耗多為非結構化單據，手動填報精準度低，且行政負擔容易讓員工排斥環保政策。
2. **分開激勵問題 (Split Incentive)**：員工不直接負擔能源成本，減碳缺乏實質誘因，淨零文化難以變成長久的行為習慣。
3. **現有 IoT 設備缺乏彈性**：市面設備多針對特定硬體（如智慧電表），無法適應不同部門（如常出差的業務部）各自不同的排放結構。

---

## 🎯 研究與開發目標 (Core Objectives)

### 🛠️ 技術維度

- **分眾虛擬感知器 (SVS)**：建構非侵入式感知架構，依部門業務特性（差旅、廢棄物、數位行為）動態配置感知模組。
- **自動化數據採集與轉換**：將員工行為數據自動轉為碳排放數據，降低手動採集負擔。
- **合規級數據輸出**：產出可供第三方稽核的即時碳足跡報表。

### 📊 管理維度

- **盤查帳／激勵帳分離**：盤查帳以公司為主體、收全部感測事件；激勵帳以員工為主體、只收員工主動歸戶的事件。
- **行為引導閉環**：獎勵綁「參與感測與歸戶」而非碳排量，透過遊戲化與利潤分享 (Shared Savings) 提升員工參與。

---

## 🧭 系統架構 (System Overview)

| 模組 | GHG 範疇 | 感測方式 | 與本 App 的關係 |
|------|----------|----------|-----------------|
| 商務差旅碳核算 | Scope 3 Cat. 6 | App 拍攝單據 → 後端 Azure AI Document Intelligence + GPT-4o 擷取 | 掃描頁拍照上傳、確認欄位 |
| 辦公室廢棄物辨識 | Scope 3 Cat. 5 | 智慧垃圾桶（樹莓派 + YOLO 分類） | 感應垃圾桶開啟投遞 session 並歸戶 |
| 數位能耗監測（Eco-Agent） | Scope 2／Scope 3 Cat. 1 | 桌面 Agent 收集電腦、印表機、雲端儲存用量 | 手機掃碼綁定裝置、手動上傳用紙量 |
| ~~電梯搭乘追蹤~~ | Scope 1/2 | — | 已停用 |

資料上行一律走 HTTPS / REST API，後端為 **FastAPI + Supabase (PostgreSQL)**。詳細規格請見 [專案 Context 文件](docs/Eco-Sensing_專案context文件_v35.md)。

---

## 📱 App 功能 (Features)

員工端採五分頁底部導覽：

| 分頁 | 內容 |
|------|------|
| **儀表板** | 碳排指標、等級／點數／碳幣、經驗值進度、每日減碳建議、月度碳排組成與趨勢 |
| **i 減碳** | 參與任務、商店（外觀、頭像框、點數換碳幣）、小生物養成、月結算 |
| **掃描** | 差旅單據掃描、智慧垃圾桶投遞、Eco-Agent 裝置綁定（QR Code 統一辨識） |
| **排行榜** | 部門內個人「綜合參與分」排名 |
| **個人** | 基本資料、成就展示櫃、設定、我的 QR Code |

另有：雙 token 身份認證（Access + Refresh，冷啟動靜默續期）。

> ⚠️ 遊戲化與獎勵機制目前為**概念階段的雛形**，數值為示意、機制未經實測，畫面上會標示「示意資料・機制未實測」。

---

## 💻 技術棧 (Tech Stack)

| 類別 | 技術 |
|------|------|
| 框架 | Flutter（Android / iOS / Web） |
| 狀態管理 | Riverpod 3 |
| 架構 | Feature-first（`lib/features/<模組>/{data, models, providers, presentation}`） |
| 網路 | `http` + 自建 `ApiClient`（自動帶 Bearer、401 時換發並重送） |
| 即時資料 | `supabase_flutter`（Realtime 訂閱垃圾桶投遞進度） |
| 安全儲存 | `flutter_secure_storage`（Refresh token） |
| 掃描／相機 | `mobile_scanner`、`camera`、`image_picker` |
| 圖表 | `fl_chart` |
| 其他 | `app_links`（deep link）、`qr_flutter`、`shared_preferences`、`device_preview` |

---

## 📂 專案結構 (Project Structure)

```text
lib/
├── core/            # 設定、網路、路由、QR 掃描、主題、共用工具
├── features/
│   ├── auth/            # 登入與雙 token
│   ├── carbon_actions/  # i 減碳、單據掃描、垃圾桶投遞、用紙量上傳
│   ├── dashboard/       # 儀表板
│   ├── device_binding/  # Eco-Agent 裝置綁定
│   ├── gamification/    # 小生物、商店、排行榜
│   ├── iot_sensing/     # IoT 感測整合（電梯 NFC，已停用待下線）
│   └── user/            # 個人資料、成就、設定
├── shared/          # 共用圖表與元件
└── main.dart
docs/                # 專案規格與開發參考文件
test/                # 單元與 widget 測試
```

---

## ⚙️ 安裝與運行 (Installation)

**需求**：Flutter SDK（Dart `^3.11.1`）

```bash
# Clone this repository
git clone https://github.com/GuavaCode233/eco_sensing_app.git
cd eco_sensing_app

# Install dependencies
flutter pub get

# Run the app（預設連線已部署的後端）
flutter run
```

### 環境變數（選用）

後端位址與 Supabase 設定可用 `--dart-define` 覆寫：

| 變數 | 用途 | 範例 |
|------|------|------|
| `API_BASE_URL` | 後端 API 位址 | `http://10.0.2.2:8000`（Android 模擬器連本機） |
| `SUPABASE_URL` | Supabase 專案網址 | `https://<project>.supabase.co` |
| `SUPABASE_PUBLISHABLE_KEY` | Supabase publishable key（**不可放 service_role key**） | — |

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
```

### 測試

```bash
flutter test
```

---

## 🚀 開發進度 (Current Progress)

- [x] Flutter 專案初始化、Riverpod 狀態管理與 feature-first 架構
- [x] 五分頁主框架與各頁 UI
- [x] 雙 token 身份認證（真實登入、冷啟動續期、401 換發、撤銷導回登入）
- [x] 智慧垃圾桶投遞 Demo 串接（`POST /trash/session` + Supabase Realtime）
- [x] Eco-Agent 裝置綁定
- [x] 遊戲化雛形（參與任務、小生物、商店、綜合參與分排行榜）
- [ ] 差旅單據上傳與後端辨識串接
- [ ] 垃圾桶 NFC 感應（取代 QR）
- [ ] 手動上傳用紙量串接
- [ ] 會議取代出差（避免排放）
- [ ] 儀表板改用真實資料
- [ ] 電梯 NFC 程式碼下線

> 除上方已串接的項目外，App 目前多數畫面仍使用前端模擬資料。

---

## 📚 文件 (Documentation)

| 文件 | 內容 |
|------|------|
| [專案 Context 文件 v35](docs/Eco-Sensing_專案context文件_v35.md) | 全系統規格與決策記錄（單一事實來源） |
| [App 驗證機制開發參考](docs/Eco-Sensing_App_驗證機制_開發參考.md) | 雙 token 認證實作細節 |
| [App 裝置綁定開發參考](docs/Eco-Sensing_App_裝置綁定_開發參考.md) | Eco-Agent 綁定流程 |
| [App 遊戲化 Mockup 開發計畫](docs/Eco-Sensing_App_遊戲化Mockup_開發計畫.md) | 遊戲化雛形範圍與分階段計畫 |
| [垃圾桶 session Demo](docs/trash_sessions_demo.md) | 垃圾桶投遞 Demo 資料流 |

---

## 👥 團隊與專題資訊 (Team)

本專案為大學畢業專題。

| 項目 | 內容 |
|------|------|
| 專題名稱 | Eco-Sensing 企業碳排自動核算助理 |
| 學校／系所 | 國立臺北科技大學 資訊與財金管理系 |
| 指導教授 | 翁頌舜 教授 |

**參與競賽：**

| 競賽 | 成果 |
|------|------|
| 2026 大專校院資訊應用服務創新競賽 | 入圍決賽 |
| 2026 第四屆臺北科技大學「資財之星」 | 入圍決選（進行中） |
| 2026 經濟部智慧創新大賞 | 參賽 |

| 成員 | GitHub | 負責項目 |
|------|--------|----------|
| 林于靖 | [GuavaCode233](https://github.com/GuavaCode233) | 專題題目制定與解決方案、系統功能發想、App 開發、後端系統架構規劃與 API 開發、資料庫結構規劃與資料表設計、前後端系統串接與整合測試、Desktop Agent（Eco-Agent）數位能耗監測程式開發、程式碼審閱 |
| 林佑亦 | [UIE47061](https://github.com/UIE47061) | 硬體系統設計（樹莓派邊緣運算結合 YOLOv8 廢棄物辨識）、App 使用者介面與碳排儀表板設計、研究海報設計與製作 |
| 鄭珮純 | [Chun050215](https://github.com/Chun050215) | 專題簡報規劃與製作、成果報告書撰寫與彙整、競賽文件撰寫與資料準備、成果影片製作、商業模式與訂閱制方案規劃、共同設計 App 使用者介面與碳排儀表板 |
| 林君霓 | — | 專題／競賽口頭報告與現場答辯、專題介紹影片及實體操作示範影片拍攝與剪輯、時程規劃 |

> 上述工作全程皆使用 AI 工具協助；本 App 的 AI 使用聲明見 [下方](#-ai-使用聲明-ai-usage-statement)。

---

## 🤖 AI 使用聲明 (AI Usage Statement)

### 一、開發過程中使用的 AI 工具

本專案在開發過程中使用了以下生成式 AI 工具作為輔助：

| 工具 | 提供者 |
|------|--------|
| GitHub Copilot | GitHub / Microsoft |
| Claude / Claude Code | Anthropic |
| ChatGPT | OpenAI |
| Cursor | Anysphere |

**使用範圍：**

- **程式碼撰寫與重構**：產生、修改與重構 Flutter / Dart 程式碼。
- **除錯與測試**：協助找出錯誤原因、撰寫單元與 widget 測試。
- **架構與規格討論**：討論系統設計與技術選型，整理專案規格文件。
- **文件與文字潤飾**：撰寫與潤飾 README、技術文件與 commit message。

**使用原則：**

1. 所有 AI 產出的程式碼與文字，都經團隊成員審閱、修改與測試後才採用。
2. 系統架構、設計決策與最終內容由團隊成員決定，並由團隊負完全責任。
3. 未將企業機密、真實員工個人資料或任何憑證（API key、密碼、token）提供給 AI 工具。

### 二、系統功能中使用的 AI

以下 AI 技術是 Eco-Sensing 系統**本身的功能**，與開發輔助工具不同：

| 功能 | 技術 | 執行位置 |
|------|------|----------|
| 差旅單據文字擷取 | Azure AI Document Intelligence（Tesseract OCR 為備援） | 後端 |
| 差旅單據語意解析 | OpenAI GPT-4o | 後端 |
| 廢棄物分類 | Ultralytics YOLO Classification | 智慧垃圾桶（樹莓派） |

AI 辨識結果僅作為輔助：差旅單據的辨識欄位需由員工在 App 確認畫面上核對後才送出；碳排量一律由後端碳排運算引擎依活動數據與排放係數計算，不直接採用 AI 輸出的數值。
