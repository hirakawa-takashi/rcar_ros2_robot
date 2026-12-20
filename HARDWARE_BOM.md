# HARDWARE_BOM.md — AI-CAR 部品構成表

## 概要
AI-CAR（自律走行ロボットカー）のハードウェア構成を記録する。

---

## 部品リスト

| No | 部品名 | 仕様・備考 | 接続方法 |
|----|--------|-----------|---------|
| 1 | **Raspberry Pi 5** | 8GB RAM（メインボード） | — |
| 2 | **Raspberry Pi AI HAT+** | Hailo-8・26TOPS NPU。YOLOv8m でカメラに写った物の名前を当てる（1 秒に 10 回。表示だけ） | Pi 5 GPIO ヘッダー |
| 3 | **Adafruit DC & Stepper Motor HAT**（Adafruit 2348） | モーター駆動制御（4ch、PCA9685 0x60 + TB6612 ×2）。2026/10/12 に同型品へ交換 | Pi 5 GPIO ヘッダー（I²C） |
| 4 | **Raspberry Pi Camera Module 3 Wide**（SC0874、IMX708） | 横の画角 102°。960×540・30fps・JPEG 品質 80（`camera_ros`） | CSI バス |
| 5 | **LiDAR（RPLIDAR C1）** | 2D レーザースキャナ（dTOF・最大距離12m・CP2102N 460800bps）。2026/11/5 に A1M8 から交換、driver は workspace の rplidar_ros 2.1.4 | USB シリアル |
| 6 | **9軸 IMU（GY-BNO055）** | 加速度・ジャイロ・地磁気融合。縦置きリポの台では基板を垂直に立て、ピン列を上の長辺にする。いま付いている 2.54 mm のまっすぐなピンが -X 側（Pi 側）へ水平に出る（L字ピンヘッダーは使わない） | I²C |
| 8 | **Logicool F710 ゲームパッド** | 手動操作（XInput モード、`/dev/input/js0`） | USB 無線レシーバー（2.4GHz） |
| 9 | **メカナムホイール駆動系** | オムニディレクショナル移動（4輪）。OSOYOO 520 エンコーダー付きモーター ×4（2024005900、Ø37 × 72 mm、軸 Ø4 D カット、56:1）、メカナムホイール Ø80.59 × 幅 39.1 mm（六角穴 6.5 mm）、37 mm モーター台 ×4（天板の下、穴 24 × 30 mm） | モーター HAT 経由（エンコーダーは Pi GPIO 直結） |
| 9a | **エンコーダー用ジャンパー線** ×2 | 25cm、2.54mm ピッチ、メス-メス 6ピン to 6ピン。OSOYOO 520 モーターエンコーダー↔Pi 接続専用。型番 2024006000 | モーター 6ピン → HAT M端子（M+/M−）と Pi ヘッダー（VCC/GND/A/B） |
| 10 | **リポバッテリー（BILRC 3S1P、B0HBWQDVC9、2 個入り）** | 3S 11.1V 10000mAh 80C、170×47×31 mm、580 g、放電 XT60・バランス XH 4 ピン（もう 1 個は予備）。天板の右はしのリポの台に、長手軸で 90°回した縦置き（31×170×47 mm）で置く | XT60 → WAGO A・B → ヒューズ・スイッチ → DROK 降圧コンバーター / Motor HAT |
| 10a | **DROK 降圧コンバーター**（B09JKHD3SH） | DC 9〜36V → 5.2V / 5A、USB-A 出力。基板 63×27 mm | VIN+・VIN− ねじ端子台（基板の裏に印字。DC ジャック・丸プラグは使わない）→ USB-A → Pi 5 USB-C |
| 10b | **落下防止センサー（Dovhmoh VL53L1X）** ×2 | ToF 測距、3〜5V。前後バンパーに真下から進行方向へ 45° 傾けて取付。I²C 初期アドレス 0x29（BNO055 と重なるため、`cliff_node` が XSHUT を 1 台ずつ上げて前 0x30 / 後 0x31 に変更）。**配線済み**（後ろ・前とも 2026/10/17。付け直したあと（同じ日）、床の上で前 0.087 m・後ろ 0.082 m（20 秒の中央）を読める。平らな床の目安は 0.095 m）。配線色は VIN 白・GND 黄（エンコーダーの電源と同じ）・SCL 灰・SDA 青・XSHUT 緑、GPIO1 はつながない。VIN・GND は前後とも Motor HAT (3V3 power / Ground)、XSHUT は前 pin 11 / 後 pin 13、SDA / SCL は pin 3 / 5 を共有 | I²C バス 1 ＋ XSHUT GPIO17 / GPIO27 |
| 10c | **スイッチ（ミニロッカー 2 ピン、配線済み）** ×2 | 12V 20A。箱の左の端の壁にスナップインで付け、カバーの左の切り欠きから外から押す。後ろ側が DROK（ラズパイ）、前側が Motor HAT（モーター）の電源の＋の線につける | WAGO A → ヒューズ → スイッチ → DROK / Motor HAT |
| 10d | **平型（ミニ）ヒューズホルダー（エーモン 3367、線つき）** ×2 | ヒューズはミニ平型セットから 5A（ラズパイ側）・7.5A（モーター側） | ＋の線だけ |
| 10e | **XT60 線つき（Amass 5 ペア、14AWG）** | リポ側はソケット（穴が 2 つ）と確認済みなので、ピン（棒）が出ている側を 1 本使う | リポの XT60 → WAGO A（＋）・B（−） |
| 10f | **WAGO 221（12 個入り）** | レバーでとめるコネクタ（はんだ不要）。A〜F の 6 個を使う | ＋を分ける A・−をまとめる B（3 つ穴）、ヒューズとスイッチの間の C・E（2 つ穴）、スイッチのあとの D（3 つ穴。DROK の＋と INA226 の VBUS）・F（2 つ穴） |
| 10g | **電圧センサー INA226 モジュール（Alinan）** | I2C（0x40）、36V まで | 電圧だけ測る（大きな電気は通さない）。VCC pin 17・GND pin 14・SDA pin 3・SCL pin 5。GND はリポの−にはつながない |
| 10h | **リポ アラーム（yueton 1-8S、ブザー）** | バランスの口（XH 4 ピン）にさす、1 セルごとの電圧が出るもの | ラズパイが止まっていても鳴る。どれか 1 セルが 3.5V より下がったら鳴るように合わせる |
| 10i | **リポ用の充電器（ハイテック X2 AC プラス 200、44349 ケーブル付きセット）** | 3S のバランス充電、AC 電源つき（2 口合計 100W）、XT60 の口、5A 以上（10000mAh を約 2 時間） | 充電時のみ車から外してつなぐ。つなぎ方と設定は `docs/power/lipo_wiring.html` の充電のページ |
| 10j | **燃えにくい袋（リポ セーフティバッグ）** | リポ 1 個が入る大きさ（170×47×31 mm 以上） | 充電と保管 |
| 10k | **2.54 mm まっすぐピンヘッダー（IMU に装着済み）** | 垂直に立てた IMU のピンは -X 側へ水平に出る。v2.11.6 で検討した L字ピンヘッダーは v2.11.7 では使わない | IMU → Pi GPIO |
| 10l | **低背 L字 USB-A アダプタまたは短い USB 延長ケーブル** | Pi の USB-A は LiDAR・F710 の 2 個。縦置きリポでポート面からリポの台まで約 24 mm。出っ張り 21 mm 程度・データ通信対応のものを選ぶ。F710 は短い延長でレシーバーを別の場所へ移してもよい | LiDAR / F710 → Pi USB-A |
| 11 | **配線ケーブル一式** | 18AWG の赤・黒（BNTECHGO シリコン）・熱収縮チューブ。ヒューズ・スイッチ・DROK・Motor HAT の間 | — |
| 12 | **シャーシ（ロボット車体）** | 機械構造。カバー・バッテリー箱・センサーの台などは 3D プリント（`hardware/3d/`） | — |

### AI-CAR の外の機械

| 機械 | 仕様・役割 | つながり |
|------|-----------|---------|
| **Jetson Orin Nano Super**（メモリ 8GB、JetPack 6.2、Yahboom ケース・OLED） | スタックちゃんの会話（whisper・Ollama qwen2.5:3b・Kokoro）・顔の見分け・状態の送信（`jetson/`） | Wi-Fi / Tailscale。ラズパイのダッシュボードへ状態・速度の指令 |
| **M5 スタックちゃん**（M5Stack CoreS3） | 話しかける顔・カメラ・首のサーボ | Wi-Fi で Jetson の `stackchan_bridge` |
| **パソコン**（Windows 11 + WSL、RTX 4080 SUPER） | 様子（温度・負荷率・メモリ・更新）をダッシュボードへ送る。声（VOICEVOX、CPU）。GPU は AI-CAR・スタックちゃんに使わない（Strata・ComfyUI 用） | Tailscale |

---

## システム構成図（論理）

```
┌─────────────────────────────────────────────┐
│              Raspberry Pi 5 (8GB)            │
│                                             │
│  ┌──────────┐   ┌──────────┐               │
│  │ ROS2     │   │ FastAPI  │               │
│  │ Jazzy    │   │ Server   │               │
│  │ SLAM     │   │ (8080)   │               │
│  │ Toolbox  │   └──────────┘               │
│  └──────────┘                               │
│                                             │
│  AI HAT+ (Hailo-8 26TOPS)                   │
└──┬───────┬──────────┬──────────┬───────┬────┘
   │       │          │          │       │
 CSIバス   I²C        USB        GPIO    I²C
   │       │          │          │       │
 カメラ   IMU      RPLIDAR    エンコーダー Motor HAT
 3 Wide  BNO055    C1         ×4      (0x60) → M1〜M4
        VL53L1X ×2（0x30 / 0x31）
```

Nav2（地図で行き先へ行く、Level 2）は ros-jazzy-navigation2 を入れて、ラズパイで動かしている（`nav2.launch.py`）。

---

## 電源構成

| 系統 | 供給元 | 供給先 |
|------|--------|--------|
| 5V（ラズパイ） | リポ 11.1V → XT60 → WAGO A → ヒューズ 5A → スイッチ → WAGO D → DROK 5.2V / 5A → USB-A → Pi 5 USB-C | Raspberry Pi 5（AI HAT+・カメラ・LiDAR・IMU・VL53L1X・エンコーダーの 3V3 はここから） |
| 12V（モーター） | リポ 11.1V → WAGO A → ヒューズ 7.5A → スイッチ → WAGO F → Motor HAT の電源端子（−は WAGO B） | Motor HAT → M1〜M4 |

> **注意**: 12V はモータードライバー専用で、ラズパイには直接つながない。ラズパイの USB-C には USB-A からつなぐので PD のやりとりはないが、DROK は 5.2V / 5A を出せる。bootloader EEPROM に `PSU_MAX_CURRENT=5000` を設定し、ラズパイには 5A の電源として見せる（`usb_max_current_enable=1` で USB 機器に 1.6 A まで流す）。
>
> つなぎ目ごとの端子の形と電圧の図は、ダッシュボードの「プロジェクト説明」→「ハードウェア構成」→「電源の配線（バッテリー）」にある（元は `src/ai_car_web/config/architecture.yaml` の `hardware.power_wiring`）。くわしい配線図（線 ①〜㉔・WAGO A〜F・つなぐ順番とテスターで見る値）は `docs/power/lipo_wiring.html`

### リポ 1 個の形（最終版）

前の CIO モバイルバッテリー 2 個（1 個 約 37Wh）に代わり、リポ 3S 11.1V 10000mAh 1 個（約 111Wh、2 個分の約 1.5 倍）でラズパイ側・モーター側の両方を動かす。リポ化で使わなくなった部品: PD トリガーケーブル 2 本（切らずに予備）、LOYELEY の USB スイッチ 2 個、CC スイッチの予定の部品（基板 4 枚・6 ピンスイッチ 2 個・C-C ケーブル 2 本。USB-C / PD トリガーを使わなくなったため不要）

- XT60 の分岐ケーブル（XT60 → 2 本の Y 字）は使わない。＋は WAGO A・−は WAGO B で分けるので、XT60 線つき 1 本で足りる（買ってあれば予備へ）
- 電圧: 12.6V（満充電）→ 11.1V → 9.9V（3 セルの合計）。Motor HAT（4.5〜13.5V）・DROK（9〜36V）とも入る
- 止める目安: INA226 は 3 セルの合計しか測れない。セルの電圧に差があると、合計が 9.9V になる前に 1 つのセルだけ 3.3V より下がることがある。なので 1 セルずつはリポ アラーム（3.5V で鳴る）で見張り、INA226 は合計 10.5V で知らせて 9.9V で止める「最後の守り」にする
- 確かめた（2026-11-22、部品到着・写真）: リポの XT60 はソケット（穴が 2 つ）側 → XT60 線つきはピンが出ている側を使う。DROK の VIN+/VIN− ねじ端子台（基板の裏に印字、DC ジャックと同じ入力）へ 18AWG で直結する
- リポは箱に入らないので、天板の右はしに置くリポの台を使う（`hardware/3d/battery_lidar_mount`）。印刷するのは 5 部品（リポの台 `lipo_tray`・電源箱 `box_lipo`・ふた `lid_lipo`・カメラの板 `cam_mount_lipo`・上面カバー `cover`。`lipo_tray` は v2.11.8 でネジ逃げ・リポのすき間・後ろ端の足を修正したので印刷し直す。カバーは左の壁にスイッチ用の切り欠きを足した v2.10.9 以降を使う）。箱の中には DROK（床の台に寝かせる）・ヒューズ・WAGO・電源スイッチ 2 個（左の端の壁にスナップイン、カバーの切り欠きから外から押せる）。付け替え後に外す部品: 箱 `box`・ふた `lid`・カメラの板 `cam_mount`・CC スイッチの箱と筒 `cc_holder`・`cc_spacer`（ラズパイ台・バンパー・試験台はそのまま使う）。ラズパイの USB は L 字のプラグにする

---

## Motor HAT モーター端子の割り付け（`src/ai_car_web/config/motor_hat.yaml`）

車輪の呼び方は進行方向基準で「**M1 前左**」のように端子名＋位置で統一する。モーター線は **黒 Motor+ / 赤 Motor−**（6 本の内訳は次節）。

| 端子 | 車輪 | Motor+ / Motor− | 回転 | TB6612 | PCA9685 ch (PWM / IN1 / IN2) |
|------|------|-----------------|------|--------|-------------------------------|
| M1 | 前左（front_left） | 黒 / 赤 | 正転 | #1 A | 8 / 10 / 9 |
| M2 | 前右（front_right） | 黒 / 赤 | 反転 | #1 B | 13 / 11 / 12 |
| M3 | 後左（rear_left） | 黒 / 赤 | 正転 | #2 A | 2 / 4 / 3 |
| M4 | 後右（rear_right） | 黒 / 赤 | 反転 | #2 B | 7 / 5 / 6 |

> 実配線（2026/10/12、Motor HAT 交換のときに 1 台ずつ回して確認）。右側の 2 輪（M2・M4）は `reversed: true`。

### モーター 1 台 6 本の接続先（`motor_hat.yaml` の `encoder` / `gpio_pins.yaml`）

各モーターの 6 ピン配線。配線色はエンコーダー基板のコネクタ横の印字 **S2 / S1 / GND / VCC / M− / M+**（線は順に 緑 / 橙 / 黄 / 白 / 赤 / 黒）で確認した（Motor+/− はテスターで黒-赤間 4Ω・手回しで発電も確認）。公式の色表（白 GND / 黄 C1 / 緑 C2 / 青 VCC）は本機のケーブルには適用せず、VCC / GND を逆に挿すとエンコーダーを壊す恐れがあるため、基板印字とコネクタのピン番号で確認する:

| 配線色 | ピン名称 | 役割 | 接続先 |
|--------|----------|------|--------|
| 黒 | Motor+ (M+) | モーター駆動電源（正極 DC 12V） | Motor HAT M端子 + |
| 赤 | Motor− (M−) | モーター駆動電源（負極） | Motor HAT M端子 − |
| 白 | VCC | エンコーダー用電源（DC 3.3〜5V） | Motor HAT (3V3 power) |
| 黄 | GND | エンコーダー用グランド | Motor HAT (Ground) |
| 橙 | Encoder A (S1) | A 相パルス出力 | Pi GPIO |
| 緑 | Encoder B (S2) | B 相パルス出力 | Pi GPIO |

> **注意**: 赤（Motor−）と黒（Motor+）はモーター端子の 2 本で、一般的な「赤 = 電源 + / 黒 = GND」ではない。どちらも Motor HAT の M 端子以外（Pi や電池の GND など）にはつながない。入れ替えても回転方向が逆になるだけで故障しない。

Adafruit Motor HAT にエンコーダー入力はないため、Motor+/Motor− は HAT の M 端子へ、VCC / GND は Motor HAT (3V3 power) / Motor HAT (Ground) へ、Encoder A / B は Pi GPIO へエンコーダー用ジャンパー線で接続する（OSOYOO の資料では PWM HAT 経由だが本機は Pi 直結）。

| モーター | Motor+ 黒 | Motor− 赤 | VCC 白 | GND 黄 | Encoder A 橙 | Encoder B 緑 |
|----------|-----------|-----------|--------|--------|--------------|--------------|
| M1 前左 | HAT M1 + | HAT M1 − | Motor HAT (3V3 power) | Motor HAT (Ground) | Pi pin 29 (GPIO5) | Pi pin 31 (GPIO6) |
| M2 前右 | HAT M2 + | HAT M2 − | Motor HAT (3V3 power) | Motor HAT (Ground) | Pi pin 33 (GPIO13) | Pi pin 35 (GPIO19) |
| M3 後左 | HAT M3 + | HAT M3 − | Motor HAT (3V3 power) | Motor HAT (Ground) | Pi pin 37 (GPIO26) | Pi pin 32 (GPIO12) |
| M4 後右 | HAT M4 + | HAT M4 − | Motor HAT (3V3 power) | Motor HAT (Ground) | Pi pin 36 (GPIO16) | Pi pin 38 (GPIO20) |

- VCC / GND は Motor HAT (3V3 power) / Motor HAT (Ground) を使う（`motor_hat.yaml` の `power_board: Motor HAT`）。VCC は **3V3**（4 台共通）。仕様上は 5V も可だが Encoder A/B 出力が GPIO 直結のため 5V は使わない
- I2C（pin 3/5）は避けている
- HAT の M 端子のネジの並びは、M1・M3 が左から 黒 / 赤、M2・M4 が左から 赤 / 黒（実配線。真ん中の GND には挿さない。`motor_hat.yaml` の `minus_left`）。こうすると、正転指令で左（M1・M3）は前進、右（M2・M4）は後退し（`reversed: true`）、エンコーダーのカウントは 4 台とも負になる（2026/10/12 確認）
- GPIO ヘッダー表（ダッシュボード）では VCC / GND のピンは Motor HAT 側に挿すため空き表示、Encoder A / B のみ使用中

> Pi 側のピン割り付けは実配線（2026/10/12 に M1〜M4 の A/B 相パルスを確認）。`encoder_odom_node` は 4 輪の A/B を GPIO v2 uAPI で両エッジとも数え（4 逓倍）、床で 1.8 m 走って合わせた **1 回転 1,408 カウント**（`counts_per_rev`）を使う。前進でカウントが負になる向きは `encoder_odom_node` で符号を合わせる。後ろ右は手で速く回しても数えそこね約 0.3 %（2026/10/17）。

---

## メモ
- カメラ解像度は 960×540 / 30fps・JPEG 品質80 に設定（CPU 負荷とダッシュボード表示の滑らかさのバランス）
- AI HAT+ は NPU 推論用（`perception_node` の YOLOv8m）
- GY-BNO055 は `/imu/data`（20 Hz）と `/imu/mag`（磁気は表示だけ、向きの制御には使わない）を公開
