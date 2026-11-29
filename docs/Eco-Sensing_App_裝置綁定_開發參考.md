# Eco-Sensing App 裝置綁定（Eco-Agent 掃碼）— Claude Code 開發參考

> 本檔是 App 端實作「掃碼綁定 Eco-Agent」所需的**單一任務脈絡**，節錄自下列權威文件並對照現行程式碼整理（2026-11-29）：
>
> - `docs/Eco-Sensing_專案context文件_v33.md` §4.4.2（綁定流程）、§4.5（QR 統一 URI）、§8.3／§8.4（App 現況與雙 token）
> - eco-agent repo `docs/Eco-Agent_後端串接進度表.md`（端點封包、端到端測試步驟）
> - 後端 `eco_sensing_backend/modules/eco_agent/router.py`、`schema.py`（實際行為）
> - `docs/Eco-Sensing_App_驗證機制_開發參考.md`（App 身份驗證，本功能直接沿用）
>
> 若本檔與 v33 語意衝突，以 v33 為準；端點形狀以後端程式碼為準。

---

## 0. 一句話定位

員工在電腦上開啟 Eco-Agent → Agent 顯示綁定 QR → 員工用**已登入的 App** 掃碼 → App 呼叫 `POST /api/agent/bind`（只帶 `code`，身份由 Bearer token 解出）→ 後端把「這個人」和「這台電腦」配對。之後 Agent 自己向後端領 token，**App 不碰 Agent 的任何 token**。

---

## 1. 整體流程與 App 的分工

| 步驟 | 執行者 | 動作 | App 要做嗎 |
|------|--------|------|-----------|
| 1 | Agent | `POST /api/agent/binding-code` 取得 `code`（5 分鐘效期）與 `device_secret` | 否 |
| 2 | Agent | 把 `ecosensing://bind?code=<code>` 編成 QR，顯示在本機綁定網頁上 | 否 |
| **3** | **App** | **相機掃 QR，解析 URI，判定為綁定動作** | **是** |
| **4** | **App** | **`POST /api/agent/bind`，Bearer = App access token，body `{code}`** | **是** |
| 5 | 後端 | 驗 App token 得 `employee_id`、查 `code` 得 `device_id` → 建 `device_binding`、核銷碼 | 否 |
| 5.5 | Agent | 帶 `code` + `device_secret` 輪詢 `GET /api/agent/binding-code/{code}/token`，`consumed` 後領走雙 token | 否 |
| 6 | Agent | Refresh Token 存系統金鑰庫，轉背景常駐；綁定網頁自動顯示「已綁定」 | 否 |

**App 不需要**輪詢綁定結果，也拿不到 Agent 的 token。②回 200 就表示綁定成功；Agent 那邊會在數秒內自己完成領取。

選做（同一組端點，見 §3.2、§3.3）：「我的裝置」頁面，列出本人綁定的電腦並遠端撤銷。

---

## 2. 硬性約束（不可違反）

1. **body 只帶 `code`，絕不帶 `employee_id`**（v33 §4.4.2 步驟 4、§8.5 [A3]）。身份只能從 `Authorization: Bearer` 解出；若 client 能指定 `employee_id`，任何人都能把碳排與獎勵掛到別人名下。這條也是 §8.4 A6（「歸戶請求 body 不帶 `employee_id`」）的一部分。
2. **一律走 `ApiClient`**（`lib/core/network/api_client.dart`，經 `apiClientProvider` 取得）。它會自動帶 Bearer，收到 401 時換發 token 並重送一次，換發被拒時觸發強制登出。**不要自己用 `http` 另寫一套帶 token 的請求。**綁定是第一個用 `ApiClient` 的功能頁面。
3. **只在 App 內相機掃碼**（v33 §4.5 [D2]）。電腦螢幕顯示 QR、手機 App 主動掃，App 本來就開著；不需要靠 `app_links` deep link 喚起 App。不必在 Android/iOS 註冊 `ecosensing://bind` intent filter 或 URL scheme（若日後想支援用系統相機掃，再另議）。
4. **URI 解析以 host 分流**（v33 §4.5）。全系統的 QR 和 NFC 都用 `ecosensing://<host>?...`。綁定是 `host == "bind"`；其他 host（例如垃圾桶）走各自的流程。寫解析器時預留分流點，不要寫死成「掃到就綁定」。

---

## 3. 端點規格（依後端 `modules/eco_agent/router.py`，prefix `/api/agent`）

### 3.1 ② 掃碼核銷 — `POST /api/agent/bind`

- Header：`Authorization: Bearer <App access token>`（由 `ApiClient` 自動帶）
- Request：`{"code": "<code>"}`
- Response 200：`{"status": "consumed"}`

| 狀態碼 | 意義 | App 呈現建議 |
|--------|------|-------------|
| 200 | 綁定成功 | 「已綁定這台電腦」；電腦端綁定網頁會自動更新 |
| 404 `Binding code not found or expired` | 碼不存在、已過期、已被使用，或並發時被另一次請求搶先 | 「綁定碼已失效，請在電腦上重新整理綁定頁後再掃一次」。Agent 會在碼到期時自動換新碼，重掃即可 |
| 401 | App 登入失效 | `ApiClient` 會先自動換發重送；換發也失敗就拋 `SessionExpiredException` 並導回登入頁，頁面不需另外處理 |
| 422 | body 格式錯誤 | 屬程式 bug，不應出現 |

後端行為補充（影響 UX 文案）：
- **重新綁定會頂掉舊綁定**：後端核銷前會先撤銷該裝置現有的 active 綁定（`revoke_active_device_bindings_for_device`），一台電腦同時只有一筆 active 綁定（migration `0005`）。換人掃同一台電腦，就會把歸戶轉到新的人。
- **同一個碼只能核銷一次**：後端用條件式核銷擋並發，重複送出只會得到 404，不會建出兩筆綁定。App 端也應在請求進行中鎖住按鈕和掃碼，避免連續觸發。

### 3.2 列出本人綁定 — `GET /api/agent/device-bindings`

- Header：Bearer App access token
- Response 200（由新到舊）：

```json
[
  {
    "id": "<device_binding_id, UUID>",
    "device_id": "<UUID>",
    "status": "active | revoked",
    "bound_at": "<ISO datetime>",
    "last_seen": "<ISO datetime | null>",
    "revoked_at": "<ISO datetime | null>"
  }
]
```

- 不含 `id_token`、`refresh_token_hash`。也**沒有裝置名稱**，目前只能用 `bound_at`／`last_seen` 區分（例如「2026-11-29 綁定・最後上線 3 小時前」）。若需要電腦名稱，要先請後端加欄位。

### 3.3 遠端撤銷 — `POST /api/agent/device-bindings/{device_binding_id}/revoke`

- Header：Bearer App access token；無 body
- Response 200：`{"revoked": true}`；`{"revoked": false}` 表示本來就已撤銷
- 404：不存在，或**不是本人的綁定**（現階段只能撤銷自己的；企業端／IT 撤銷他人裝置待企業端認證定案）
- 撤銷後的效果：Agent 下次上傳（最晚約 `maxAge` 24 小時，前提是電腦有開機）收到 401/403，會自行清除憑證、停止上傳，系統匣顯示「已撤銷」並提供重新綁定。**App 端文案應說明撤銷不是立即生效**，例如「該電腦下次連線時將停止上傳」。

### 不屬 App 的端點（不要呼叫）

`POST /api/agent/binding-code`（①）、`GET /api/agent/binding-code/{code}/token`（③）、`POST /api/agent/token/refresh`（④）、`POST /api/agent/unbind`（Agent 自行解綁，用的是 Agent token）、`GET /api/agent/sensor_config`、`POST /api/agent/digital-usage/batch`：這些都由 Agent 呼叫。

---

## 4. QR 內容格式

- Agent 產生方式（eco-agent `internal/enroll/enroll_http.go`）：`"ecosensing://bind?code=" + code`，code 直接接在後面、未另外 URL 編碼。
- App 解析：`Uri.parse(raw)`，檢查 `scheme == "ecosensing"`、`host == "bind"`，再取 `queryParameters["code"]`；缺少或為空字串就視為無效 QR。
- 掃到非 `ecosensing://` 的內容或未知 host 時，提示「這不是 Eco-Sensing 的 QR Code」，不要送出任何請求。
- 碼效期 5 分鐘（`bindingCodeTTL`；測試設定可能縮到 1 分鐘）。Agent 綁定頁在碼到期時會立即換新碼，所以過期問題只會發生在「掃到之後隔很久才送出」。掃到後應**立即送出**，不要多一個確認步驟讓員工停留。

---

## 5. App 現況與可沿用的程式碼（`main` 分支）

| 項目 | 位置 | 說明 |
|------|------|------|
| 帶身份的 HTTP 入口 | `lib/core/network/api_client.dart`、`api_client_provider.dart` | `get`／`post(path, body:)`／`patch`／`delete`；401 換發＋重放一次；換發被拒拋 `SessionExpiredException` 並遞增 `forcedLogoutProvider` |
| 登入／token | `lib/features/auth/`（`auth_api.dart`、`auth_bootstrapper.dart`、`session_controller.dart`）、`lib/core/utils/auth_storage.dart` | 已完成，直接沿用（細節見《App 驗證機制開發參考》） |
| 掃描頁 | `lib/features/carbon_actions/presentation/employee/scan_screen/scan_page.dart` | 已有 `camera` 套件的相機預覽（垃圾桶 demo 的 `_WasteCameraScanOverlay`），**但目前不解碼 QR** |
| 個人 > 設定 | `lib/features/user/presentation/employee/profile_screen/widgets/settings_tab.dart` | 適合放「我的裝置」入口 |
| deep link | `main.dart` 的 `app_links`（目前仍是已停用的電梯 NFC 邏輯） | 綁定**不需要**，不要掛在這裡 |

**缺口**：`pubspec.yaml` 目前只有 `camera`、`image_picker`、`qr_flutter`（產生 QR 用），**沒有 QR 解碼套件**。需要新增一個（例如 `mobile_scanner`），或自行接 `camera` 影像串流再解碼。選定後順便評估能否讓垃圾桶掃碼共用同一個掃碼元件（但垃圾桶在 v32 已改為 NFC 感應，不必為它多花工）。

### 建議實作切分

1. **URI 解析器**（純 Dart、可單元測試）：`ecosensing://` → 依 host 回傳型別化結果（`BindAction(code)`／未知）。
2. **`AgentBindingApi`**：包住 §3 三個端點，回傳型別化的成功／錯誤結果（把 404 轉成「碼失效」）。透過 `apiClientProvider` 注入，測試時可替換。
3. **掃碼 UI**：掃描頁新增「綁定電腦」入口（或在統一掃碼器裡依 host 分流）→ 掃到 `bind` 就立即呼叫 ② → 顯示成功或失敗。
4. **（選做）我的裝置頁**：`GET device-bindings` 列表＋撤銷按鈕（撤銷前要確認）。

---

## 6. 驗收與端到端測試

### 單元測試
- URI 解析：正確的 bind URI、缺少 code、空 code、錯誤 scheme、未知 host、非 URI 字串。
- `AgentBindingApi`：用假的 `http.Client` 驗證請求 **body 正好是 `{"code": ...}`，沒有任何其他欄位**（硬性約束 §2.1）；200／404／`{"revoked": false}` 的對應結果。

### 端到端（沿用 eco-agent 進度表的步驟）
1. 後端本機啟動（`http://127.0.0.1:7860`）或使用 HF Space（第一次請求可能因冷啟動很慢）。
2. 電腦端啟動 Eco-Agent（`ECO_AGENT_PROFILE=testing`），從系統匣「開始綁定」打開綁定頁，畫面出現 QR。
3. App 以測試帳號登入 → 掃 QR → 應顯示成功；電腦端綁定頁在數秒內變成「已綁定」，系統匣狀態跟著更新。
4. 失效碼：等碼過期後（或用同一個碼）再送一次 → App 顯示「綁定碼已失效」。
5. 重新綁定：同一台電腦用另一個帳號再掃一次 → 第一個帳號的 `GET device-bindings` 中該筆變成 `revoked`。
6. 撤銷：App「我的裝置」撤銷 → 觸發 Agent 上傳（或等下一次觸發）→ Agent 收到 401/403、系統匣顯示已撤銷；用其他帳號撤銷同一筆應回 404。

> Agent 端的「解綁、撤銷、重新綁定」手動測試（eco-agent `docs/Eco-Agent_系統匣UI規劃.md` U3.V）正在等 App 綁定完成，第 3–6 步可以和 Agent 端一起驗。

---

## 7. 不在本次範圍

- Agent 端任何改動（Agent 已實作完成 ①③④ 和綁定網頁）。
- 企業端（Vue 後台）撤銷他人裝置：等企業端認證定案。
- 綁定時上報印表機 HOST／OID（v33 §4.4.2 列為可選，尚未有端點）。
- 用系統相機或 deep link 喚起 App 綁定（見 §2.3）。
