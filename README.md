# 注音ㄅㄆㄇ小教室（iPad Pro 版）

專為 **iPad Pro**（支援 Apple Pencil 與手指防誤觸）設計的原生 SwiftUI 注音符號學習 App，結合台灣教育部官方標準筆順、37 個真人標準錄音、語音辨識聲調分析與動態口腔舌位教學動畫。

## 主要功能

1. **教育部標準字詞與 37 個真人錄音**
   - 修正不自然詞彙（如 `ㄛ → 婆婆`、`ㄟ → 黑白`、`ㄉ → 蛋糕`、`ㄊ → 太陽`、`ㄎ → 恐龍`、`ㄏ → 喝水`、`ㄗ → 早安`、`ㄜ → 白鵝`、`ㄠ → 貓咪`、`ㄡ → 海鷗`、`ㄣ → 門牙`、`ㄤ → 陽光`、`ㄥ → 燈籠`）。
   - 內建全部 37 個 **教育部《國語注音符號手冊》官方真人標準 WAV 錄音**（`App/Audio/moe_01.wav`–`moe_37.wav`，音量已正規化至 `-1.1 dB`），不再依賴 TTS 唸單一注音符號。
   - 例詞與教學旁白預設使用 `Meijia`（`zh-TW`），可於語音設定頁試聽與調整語速。
2. **練習模式（一頁一個注音）**
   - 全部 37 個注音筆順皆經電腦視覺對齊字形並核對教育部標準筆順與筆畫數。
   - 寫字區高度固定不跳動，右側／旁側顯示本次與最高分數；寫完 **1 秒自動清空** 可連續練習。
   - **Apple Pencil 防誤觸**：偵測到 Apple Pencil 後自動鎖定「僅用筆」繪寫，手指仍可點擊選單與按鈕。
   - 支援標準 / 隨機順序、分類篩選（全部 / 聲母 / 介符 / 韻母）及快速跳轉列。
3. **考試模式（智慧抽題，四種題型）**
   - **聽音選字**、**看詞手寫**（純考試不提示，寫完直接計分）、**看字唸音**、**混合題型**。
   - 已熟練的注音仍維持低機率偶爾複習（可切換是否包含），並提供重置學習經驗。
   - **看字唸音**特色：
     - 啟用 Apple **Voice Processing I/O**（`.voiceChat` + `setVoiceProcessingEnabled(true)`）硬體降噪、回音消除與自動增益（AGC）。
     - 即時 **VAD 靜音偵測自動停止**（講完安靜約 0.85 秒自動停錄評分，3.5 秒無聲自動停止）＋ 動態音量條。
     - 回放後製：100 Hz 高通濾波、前後靜音裁切、柔性雜音閘門與峰值正規化，可對比 **「聽剛剛唸的」／「聽標準發音」／「再唸一次」**。
     - 透過 `CFStringTransform` 做帶聲調拼音分析，並啟用 `contextualStrings` 與多候選比對；針對 iPad 麥克風對 `ㄘ` 的收音誤差提供適度放寬。
     - **發音動畫教學**（作答後才出現）：側面口腔剖面動態示範嘴形、平舌／捲舌舌位與送氣氣流，按「聽標準發音」會先播教育部原音再口語唸出口型口訣。

## 專案結構

- `Package.swift` — `BopomofoCore` Swift Package
- `Sources/BopomofoCore/`
  - `BopomofoModels.swift` — 核心資料模型
  - `BopomofoData.swift` — 37 個注音、日常詞彙與教育部標準筆順
  - `BopomofoSnappedStrokes.swift` — 字形對齊筆順座標
  - `StrokeValidator.swift` — 筆畫起點、方向與形狀驗證
  - `MasteryStore.swift` — 熟練度紀錄（UserDefaults 持久化）與加權隨機出題
  - `PronunciationMatcher.swift` — 拼音／聲調分析、候選比對與 `contextualStrings`
- `Tests/BopomofoCoreTests/` — 單元測試
- `App/`
  - `Audio/` — 37 個教育部標準注音真人錄音（`moe_01.wav`–`moe_37.wav`）
  - `Services/` — `SpeechService`（教育部音檔 + `Meijia` 旁白）、`SpeechRecognitionService`（錄音、降噪、VAD 與辨識）
  - `Views/` — 首頁、練習、考試、發音動畫教學、語音設定、進度總覽、Pencil 觸控擷取等介面
- `project.yml` — XcodeGen 專案設定檔

## 建置與安裝至 iPad Pro

```bash
# 1. 產生 Xcode 專案（新增/移除檔案後執行）
xcodegen generate --spec project.yml

# 2. 編譯並安裝到已連接的 iPad Pro（請替換為你的裝置 UDID）
xcodebuild -project BopomofoKids.xcodeproj -scheme BopomofoKids \
  -configuration Debug -destination 'id=<YOUR_IPAD_UDID>' \
  -allowProvisioningUpdates -derivedDataPath .DerivedDataDevice build

xcrun devicectl device install app --device <YOUR_IPAD_UDID> \
  .DerivedDataDevice/Build/Products/Debug-iphoneos/BopomofoKids.app
```

> 若使用免費個人 Apple ID，簽署憑證每 7 天到期，重新執行上述編譯與安裝指令即可續簽。

## 音檔授權聲明

- `App/Audio/moe_01.wav`–`moe_37.wav` 音檔來源：**2017 © 教育部，國語注音符號手冊-開放部件**。
- 依「[創用 CC 姓名標示 4.0 國際版本](https://creativecommons.org/licenses/by/4.0/deed.zh_TW)」（CC BY 4.0）授權使用，檔案已轉為單聲道並進行音量正規化處理。
