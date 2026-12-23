# CHANGELOG.md

バージョンは「メジャー.マイナー.パッチ」（例 1.2.0）。決め方は `AGENTS.md` の「バージョン」にある。

## [Unreleased]

## [2.11.23] - 2026-12-23

- ミニコンのカードの「GPU / CPU」の行の値が画面ではみ出して見切れていた（ユーザーの指摘。「見切れているので、数値だけにして」）。行の題名が「GPU / CPU」なので、値は「GPU 57 % / CPU 43 %」の代わりに「57 % / 43 %」の数値だけにした。GPU の割合が 90 % 未満のあいだは GPU 側の数値を警告色にする（前はバッジだと幅が広すぎて見切れていた）

## [2.11.22] - 2026-12-23

- ミニコンでローカルモードの会話すると返事が出ず、声も出ていなかった（ユーザーの指摘。「ローカルにしたら声が出なくなりました」）。原因はミニコン（8 GB）のメモリ不足で、Ollama の qwen2.5:3b が読み込めないこと（`cudaMalloc failed: out of memory`）。ブリッジの Ollama リクエストに `num_gpu: 16`・`num_batch: 64` を入れてメモリに収まるようにした（ミニコンで読み込み〜返答まで確認。読み込み 3 秒、返答は 1 文ずつ数秒）。Ollama は options が変わるとモデルを載せ直すため、常駐中のモデルともこの値で一致する

## [2.11.21] - 2026-12-23

- ミニコンのカードの「AI の部品」の「GPU / CPU」と「GPU / 全体」の行を、ネットモードのあいだ「ネット」と表示するようにした（ユーザーの指摘）。この2行は会話の AI（ミニコンの Ollama）にモデルが読み込まれているときだけ値が出るが、ネットモードの会話ではミニコンの AI を使わないため、会話したあとも「-」のままで見えることがあった。ネットモードのあいだは「ネット」（マウスをのせると説明）を出し、ローカルモードは今までどおり（読み込み中なら数値、そうでなければ「-」）

## [2.11.20] - 2026-12-23

- ミニコンのカードの「AI の部品」の欄を、未接続でも最後の値を表示し続けるようにした（ユーザーの指摘）。ミニコンの情報が 5 秒途切れると「声→文字」「会話の AI」「GPU / CPU」「GPU / 全体」「文字→声」の各行が「-」に戻っていたが、最後に受け取った値をそのまま出せるようにした（`renderAiRows` と `aiJetson` のフォールバック）。ミニコンが一度も届いていないときは今までどおり「-」。カードの題名の横の「未接続」と最後の受信からの秒数は今までどおりで、値が古いかはそこからわかる。「AI の部品」の下の注意書きにも書いた

## [2.11.19] - 2026-12-23

- ダッシュボードのボタンから装置の名前を省いた（ユーザーの指摘）。ラズパイのカードの「ラズパイを更新」「ラズパイを再起動」「ラズパイの電源を切る」とミニコンのカードの「ミニコンを更新」「ミニコンを再起動」「ミニコンの電源を切る」を「更新」「再起動」「電源を切る」にした。行の左のラベル（更新する・再起動する・電源を切る）とカードの名前（Raspberry Pi 5 / ミニコン）でどちらの装置かはわかる。画面の幅がせまいとボタンの文字が見切れていた（確認ダイアログとメッセージには装置の名前が残る）

## [2.11.18] - 2026-12-23

- Jetson のステータスレポータ（`jetson/status_reporter/jetson_status.py`）の `reboot_required` の判定を変えた。この機体の QSPI ブートローダは 36.4.3 のままで fwupd のカプセル更新が適用できず、`nvidia-l4t-bootloader` だけが理由の `/var/run/reboot-required` が再起動のたびに立ち上がる（2 回の再起動でも 36.4.3 のまま確認済み）。`/var/run/reboot-required.pkgs` を見て、理由が `nvidia-l4t-bootloader` だけの場合は再起動必要と報告しないようにした。他パッケージが理由のときは今までどおり再起動必要と報告する

## [2.11.17] - 2026-12-22

- `hardware/3d/verify_stl_dims.py` を追加した。STL そのものを測って、`cover.stl` / `cover_asm.stl` の LiDAR の切り欠きの壁面の頂点が半径 27.5 mm（Ø55 mm）の円周上にあること（古い 57 mm 角の形は縁の途中が 28.5 mm なので通らない）、`lid_lipo.stl` の LiDAR 取付柱の上面がふたの板の上面から 23 mm 上にあることを確かめる。期待値は SCAD と同じ変数を OpenSCAD に echo させて読むので、SCAD を変えれば追いつく。STL を再生成するたびに実行し、README の手順に書いた
- C1 ゴースト（`lidar_ghost()`）のベースの四隅を実測 CAD どおり半径 8 mm に丸めた（外形寸法はデータシート Figure 4-1 の 55.6 mm 角・ヘッド Ø51 mm・全高 41.3 mm・ベース高さ 23.1 mm のまま）。`check_interference.py` の「60x60 の四角は大まかな形」の注記は A1M8 ゴーストだけのものだとうことにも書いた。`g_lidar.stl` とゴーストが写るギャラリー画像 6 枚を再生成
- 光の高さ 95.2 mm（取付面 65.4 mm + 29.8 mm）の根拠を明記した: データシート Figure 4-1 の "Laser receiving and emitting height: 29.8 mm"。SCAD のコメントと hardware の README に書いた。あわせて PROJECT_STATUS に、印刷・実装後にカバーあり・なしで LiDAR の返る点の割合と最遠距離を比べて遮蔽がないことを実機で確認するタスク（未確認）を追加した

## [2.11.16] - 2026-12-22

- LiDAR の上面の切り欠きを丸にした（ヘッド Ø51 mm のまわりに約 2 mm の隙間のある Ø55 mm）。ふたの LiDAR 取付柱は 25 → 23 mm に下げ、ベースの上端（88.5 mm）を上面の裏（90 mm）より 1.5 mm 下に落として、ベースの四隅が切り欠きに届かないようにした。カバーの高さは変えない。取付面は天板から 65.4 mm、光の高さ（95.2 mm）はカバーの上面（92.4 mm）より約 2.8 mm 上で、スキャンはさえぎられない
- architecture.yaml の print3d の文と hardware の README を新しい寸法（柱 23 mm・取付面 65.4 mm・光の高さ 95.2 mm・丸い切り欠き Ø55 mm）に合わせて更新
- `cover.stl` / `lid_lipo.stl` / `cover_asm.stl` を再生成。干渉チェック（19 部品・171 組）は通過。ギャラリー画像 6 枚も新しい形で描き直し

## [2.11.15] - 2026-12-22

- 「3D プリント」タブのギャラリー画像を v2.11.13 の寸法に合わせて描き直し: `assembly_lipo` / `top_lipo` / `side_lipo` / `cover_assembly` / `cover_right` / `cover_rear`。カバーは裏 90 mm・外側 92.4 mm、LiDAR の柱 25 mm でヘッドが上面の 57 mm 角の抜きから出る高さ、カメラの切り欠き 47 mm。真上のは平行投影の真上図にした
- 三面図・立体図・組み立て図はブラウザで STL から描くため、新しい STL とともに自動的に上がる。`cover_hook` / `sw_outside` は形のかわりがないため描き直しなし

## [2.11.14] - 2026-12-22

- プロジェクト説明（ダッシュボードの「3D プリント」タブと PDF）の文を v2.11.13 のカバー・lidar 台の高さ上げに合わせて更新。カバーの高さ（裏 90 mm・外側 92.4 mm）、LiDAR の柱 25 mm・取付面 67.4 mm・光の高さ 97.2 mm、上面の抜き 57 mm 角（直角）、カメラの切り欠き 47 mm、印刷し直す部品（`lid_lipo`・`cover`）、プリンター欄のカバー外形（約 164 × 212 × 98 mm）。部品一覧の外形は STL から計算するため、新しい STL を配信すれば自動的に上がる

## [2.11.13] - 2026-12-22

- 上面カバーの全体の高さを 10 mm 上げた（上面の裏 80 → 90 mm、外側 92.4 mm）。ふたの LiDAR 取付柱も高さ 15 → 25 mm に上げて連動させる。取付面は天板から 67.4 mm、光の高さ（97.2 mm）はカバーの上面より約 4.8 mm 上で、スキャンはさえぎられない
- 前の壁のカメラの切り欠きの上の端を 40.4 mm から 47 mm まで上げた。Camera Module 3 Wide の基板の上の端（42.5 mm）が壁に隠れていなかったように
- LiDAR の上面の抜きを実測（底面 55 mm 角、ヘッド Ø51 mm）に合わせて縮めた。A1M8 のモーター側の出っ張りを含むもとの外形から、ベースの外形そのままの 57 mm 角（直角、約 1 mm の隙間。丸めた角ではベースの四隅が上面に当たる）へ。A1M8 の形ではもとの外形のまま
- `cover.stl` / `lid_lipo.stl` / `cover_asm.stl` を再生成。`box_lipo`・`lipo_tray`・`pi_base`・`bumper`・`cam_mount_lipo` は変わらない

## [2.11.12] - 2026-12-21

- IMU カードの磁気の補正の下に、まだ結果がないとき（補正ボタンを押す前・記録中など）「３０秒以内に車を1回転回してください。」を常に表示し、対応方法が画面で分かるようにする。結果や失敗理由が出ているときはそちらに差し換わる
- 磁気の補正のボタンを押したあとの確認ダイアログの案内も「３０秒以内に車を1回転回してください。」にそろえる（従来は「30 秒のあいだにゆっくり 1〜2 回まわしてください」）
- 補正の算法・API・パラメータは変えない

## [2.11.11] - 2026-12-21

- IMU カードの表は、画面幅が狭いときラベルや状態の文字が「…」で切れて読めなかった（磁気の強さ・向き・ゆれや、磁気の補正の「記録中 … まわった」表示が特に）。IMU カードだけは表の文字を折り返して、全文が常に見えるようにする
- 磁気の補正の結果と失敗理由（例「回った角度が 2° で足りません（360° 以上まわしてください）」）は、行にマウスを乗せたツールチップしかなかったので、カードの该行の下に常時表示する。補正の算法・API・パラメータは変えない
- 確認: 補正の記録中・失敗・成功の各状態で、切れた文字と理由がカード上で読めることを Raspberry Pi 反映後に実機で確かめる

## [2.11.10] - 2026-12-20

- リポ 12V 系から DROK で降圧した 5.2V / 5A 電源は USB-A → USB-C のため PD 通信がなく、ラズパイは既定で 3A の電源と見なしていた。DROK は 5A を出せるため、Raspberry Pi 公式の非 PD 5V/5A 電源向け設定 `PSU_MAX_CURRENT=5000` を bootloader EEPROM に入れる運用に変更。`usb_max_current_enable=1` は従来どおり使う
- Pi バックアップに `rpi-eeprom-config` の bootloader 設定を残し、この電源設定も後から確かめられるようにする
- 確認: 修正前は `/proc/device-tree/chosen/power/max_current` が 3000（3A）、`usbpd_power_data_objects` は 0 だけ（PD なし）だった。DROK の仕様は 5.2V / 5A、ラズパイ側ヒューズは 5A。設定反映後は Raspberry Pi の再起動が必要で、再起動後に device tree とダッシュボード表示を確かめる

## [2.11.9] - 2026-12-20

- 実機で上下逆に付けた Camera Module 3 Wide の映像が逆さまになるため、camera_ros / libcamera の `orientation` を 180°に設定。画像だけを回し、カメラの取付位置や LiDAR との左右の位置関係は変えない
- 確認: Raspberry Pi 5 の `camera_ros` が `orientation`（0 / 90 / 180 / 270、読み取り専用）に対応し、使用している Raspberry Pi 版 libcamera は 0.8系であることを確認。修正前の `/api/camera/snapshot` では人物と室内が上下逆に写ることを確認。静止時の IMU は z 加速度約 +9.6 m/s²、x/y は小さいことを実機で確認。修正後の画像の向きは Raspberry Pi 反映後に確認する

## [2.11.8] - 2026-12-20

- 印刷実機合わせで見つかったリポの台の不具合を修正。床下面のモーター取付ネジ逃げは、従来の浅い `motor_recess()` ではリポの台の床（下面 Z4 mm）へ効かず、ずれた肉抜きだけが残っていた。右側前後は従来のネジ範囲 29 × 29 mm に加え、図面の穴の中心 8 か所にも直径 7 mm の円形の逃げを床の中（天井 Z8 mm）まで掘り、ネジ頭が図面想定の 3 mm を超えていても当たりにくくした。床の上面 Z11 mmまで 3 mm残る
- リポの幅方向のすき間を片側 0.4 mmから 0.2 mmにし、内幅を 31.8 mmから 31.4 mmに詰めた。長さ方向は挿入しやすさを優先して片側 0.4 mmのまま。橋の下面は Z60 mmから Z58.8 mmへ下げ、リポ上面とのすき間を 2 mmから 0.8 mmに詰めた。面ファスナーで押さえる前提で、硬い壁でリポを強く締める形にはしていない
- 後ろ端の上下のぐらつきを抑えるため、ラズパイ台の右後ろの腕の上面（Z3 mm）に載る足を床の後ろ側へ追加。ラズパイ台との接触面は OpenSCAD の交差確認で約 328 mm²。前側は従来どおりバンパーの腕の下の舌で受ける
- 干渉チェックにモーター取付ネジ範囲のゴーストを追加し、リポの台については逃げの座標ではなく図面の穴中心から高さ 8 mmの余裕分も自動確認できるようにした
- 確認: OpenSCAD でリポ形・CIO 形をコンパイルし、`hardware/3d/check_interference.py` はリポ形 19 parts / 171 pairs / 0 problem(s)、CIO 形 18 parts / 153 pairs / 0 problem(s)。`lipo_tray.stl` は watertight・1 solid、外形 34.6 × 195.0 × 77.0 mm（bounds X117.9〜152.5・Y1〜196・Z0〜77 mm）。図面の穴中心のネジ頭（直径 6 mm・高さ 3〜8 mmの余裕分）をゴーストにした確認でもリポの台との重なりは空。実機印刷後の再確認はこれから

## [2.11.7] - 2026-12-20

- 縦置きリポの IMU（GY-BNO055）を、基板の長辺 20 mm を前後・短辺 12 mm を上下にした垂直置きに変更。橋の上の `imu_vertical_mast()` は上開きの枠で、基板中心は XY で従来どおり X143・Y40 mm、高さ方向の中心は Z70 mm。ピン列を上の長辺にすると、装着済みのまっすぐなピンが -X（Pi 側）へ水平に出るため、v2.11.6 で必要とした L字ピンヘッダーは不要になった
- IMU の基板・ピン・ジャンパー線のゴーストと配線経路を垂直置きに合わせ、`lipo_tray.stl` と `g_imu.stl` を再生成。枠の上端は Z77 mmでカバー裏 Z80 mmまで 3 mm、基板下端は橋の上面の 1 mm 上。CIO 形と `lipo_roll90=false` の平置き fallback では、従来の横向き基板・下向きピンの台を残す
- 実物の向きに合わせて URDF の IMU 位置・外形を更新し、BNO055 の axis remap を `axis_map_config 0x09` / `axis_map_sign 0x06` に変更。補正値は横向き基板のものと混ざらないよう `bno055_calibration_vertical.json` / `bno055_mag_calibration_vertical.json` に分けた。加速度の符号は実機組立後に確認する必要があるため、ダッシュボードの未確認事項にも明記。CIO 形・平置きリポ形へ戻すときは、ソフトも v2.11.6 以前へ戻すか従来の軸設定へ変更する注記を追加
- 3D README・HARDWARE_BOM・PROJECT_STATUS・ダッシュボードの 3D プリント説明と組立手順を更新。組立ては「ピン列を上・ピンを左（Pi 側）・基板の y 矢印を後ろ」に向けて枠へ上から入れ、薄い両面テープで 1 点留める手順にした。ギャラリーで同じ画像が二重に出ていた古い重複項目も削除
- 組み立て画像・上面図・側面図・リポの台の図・配線図 3 枚・寸法概念図を再生成し、垂直 IMU と横向き配線が見えるようにした
- 確認: OpenSCAD でリポ形・CIO 形をコンパイルし、`hardware/3d/check_interference.py` はリポ形 17 parts / 136 pairs / 0 problem(s)、CIO 形 17 parts / 136 pairs / 0 problem(s)。`lipo_tray.stl` は watertight・1 solid、外形 35.0 × 195.0 × 77.0 mm（bounds X117.5〜152.5・Y1〜196・Z0〜77 mm）。XML・YAML を構文確認し、ローカル表示サーバーで v2.11.7・垂直 IMU の説明・STL 由来の外形 35.0 × 195.0 × 77.0 mm・更新した概念図がダッシュボードに出ることを確認。実機での IMU 軸符号確認と印刷・実寸確認は未実施

## [2.11.6] - 2026-12-20

- リポバッテリーを長手方向の軸で 90°回した縦置き（31 × 170 × 47 mm）に再設計。`lipo_tray` の左右占有を細くし、Raspberry Pi の USB/LAN 側端面から台の左壁までの隙間を約 8 mm から約 24 mm に広げた。カバー後部の斜面をよけるためリポを 10 mm 前へずらし（最小隙間 約 3.8 mm）、前端の配線スペースはカバー前壁まで約 23.5 mm。リポ上面 Z58 mm と橋下面 Z60 mmの間は 2 mm、左右の高い壁は Y150〜155 mmの中間の橋でもつなぐ
- IMU（GY-BNO055）の基板位置（X143・Y40・下面 Z70 mm）と向きは変えず、ROS の TF / `imu.yaml` はそのまま。縦置きリポの上面を越える橋（下面 Z60・厚さ 3 mm）の上に IMU 台を立て、下向きピンの代わりに L字ピンヘッダー＋横向きジャンパー線を使う形にした。コネクタの見込み外形（基板端から 14 mm・基板下 6 mm）と配線ゴースト・配線図を更新
- `lipo_tray.stl`・組み立て用ゴースト `g_lipo.stl` / `g_imu.stl`、組み立て画像・配線画像を再生成し、縦置きの寸法図 `lipo_roll90_concept.png` を追加。3D README・ダッシュボードの 3D プリント説明・HARDWARE_BOM を更新し、L字ピンヘッダーと低背 L字 USB-A アダプタ（または短い延長ケーブル）が必要なことを明記
- 右後ろのバンパー固定ネジは、リポの台の後ろの壁に開けた直径 10 mm の穴から締める。`power="cio"` の旧形では IMU が従来の下向きピン用の高さに戻り、CC スイッチ台の支持柱から分離しないようにした
- 確認: OpenSCAD でリポ形・CIO 形の両方をコンパイルし、`hardware/3d/check_interference.py --power lipo` が 17 parts / 136 pairs / 0 problem(s)。`lipo_tray.stl` の外形は X117.5〜152.5・Y1〜196・Z0〜74.89 mm、リポのゴーストは X119.5〜150.5・Y13〜183・Z11〜58 mm。`lipo_roll90=false` の平置き fallback もコンパイル確認

## [2.11.5] - 2026-12-15

- APIキー保存時に前後の空白を取り、全角文字など HTTP ヘッダーで送れない文字は保存せず半角入力を案内する。読み取り専用の GET `/api/stackchan/status` で使えるか確かめ、正しければ「APIキーを保存しました。操作をもう一度押してください」、401 ならすぐ「API トークンが無効です」と出す。前の 401 表示が残ったままに見える問題を修正。実機ブラウザで、正しいキー・前後に空白のあるキー・まちがったキー・全角キーを確認（走行 POST なし）

## [2.11.4] - 2026-12-15

- 地図をえらぶ画面で API トークンが無い・まちがいのとき、サーバーのエラー文だけでなく「APIキーを入れる」ボタンを出す。押すと地図画面を閉じ、手動操作カードの APIキー入力欄へ移動して入力状態にする。`?token=` で開いたときは localStorage に保存したあと URL から token を消し、アドレス欄・履歴に残しにくくした。入力欄では手動操作キー（a / d / 矢印）をロボット操作に使わないようにし、APIキーに a・d が含まれても入力できるようにした。実機ダッシュボードで、疑似的な 401 表示・ボタン遷移・URL 除去を確認（実POSTは操作していない）

## [2.11.3] - 2026-12-03

- 「知覚と自律走行」タブで行動ルールと知覚フローが空だった画面バグを修正（`architectureData.autonomy` を見る）。ローカル表示では 9 件の行動ルールと 4 件の知覚フローが出ることを確認
- ソフトウェア構成に `robot_state_publisher` と `/tf_static` を追加し、`/tf` は動く座標系（map → odom、odom → base_footprint）、`/tf_static` は URDF の固定座標系という説明に修正。Nav2 は local/global costmap を含み `/scan` も見る説明にし、Topic グラフは主要 Topic、補助 Topic は一覧表に出す注記を追加
- `system_monitor_node` が `/cmd_vel` を購読して走行中だけ 5V 不足を見ることを構成説明と `dashboard.yaml` に追加。パトロール写真 API のプレースホルダーを `{pid}` / `{n}` にそろえた
- README・PROJECT_STATUS の残っていた古い説明を修正（SLAM は Level 2 で使う、壊れたバックアップ文言、dashboard_node / system_monitor_node の publish・subscribe・API 説明）

## [2.11.2] - 2026-12-03

- ダッシュボード総点検で見つかった説明と実装のずれを修正。AUTO 進入では障害物 stop を拒否せず、AUTO 走行中の段差では drive_mode_node が STOP にせず autonomy_node が下がって回る、という実装どおりの説明に `PROJECT_STATUS.md` と `drive_mode_node.py` のコメントを合わせた（走行・安全の動作自体は変更なし）
- 「ソフトウェア構成」の ROS ノード / Topic グラフを今の構成に更新。古い `motor_control_node` の座標をやめ、`motor_driver_node`・`encoder_odom_node`・`slam_toolbox`・Nav2（controller / planner）・LiDAR / camera watchdog を追加し、`/odom`・`/map`・`/pose`・`/tf`・`/nav_goal`・`/cmd_vel_nav`・`/plan`・`/motor_status` など Level 2 / Nav2 の Topic も出るようにした。dashboard_node・drive_mode_node・autonomy_node の publish / subscribe 表も実機に合わせた
- Web API 一覧に実装済みだった backup / restore / jetson_backup / jetson_restore / cliff 床補正・段差の印 / stackchan mode・写真・配信 / SLAM 地図の削除・写真を追加し、GET /api/status の内容説明を今のテレメトリに合わせた
- `/api/architecture` で slam_toolbox の resolution・max_laser_range・minimum_travel_distance・map_update_interval が空欄になっていたのを修正（dashboard.yaml だけでなく slam_toolbox.yaml も読む）
- カメラ画像は Jetson へ 960×540 で送る説明に修正し、LiDAR /scan は約 10 Hz、カメラは 960×540 30fps の古いコメントを修正。backup カードの壊れた文言「バックアップ_versionアップ」を修正。camera_watchdog_node の解説動画はラズパイにも PC の ai-car-videos にも無いことを確認し、無い動画への参照を外した（動画を作ったら戻す）

## [2.11.1] - 2026-11-22

- RPLIDAR C1 の取付柱を 48 → 15 mm に下げ、LiDAR 全体の高さを約 33 mm 低くした。48 mm の柱は前の A1M8 の「取付面より下に出るモーター（26.5 mm）」をかわす名残で、C1 は取付面より下に出る所がないため不要だった。取付面は天板から 57.4 mm（前 90.4 mm）、光の高さは 87.2 mm でカバーの上面（82.4 mm）より約 5 mm 上に保ちスキャンはさえぎられない。C1 のベースの下半分はカバーの LiDAR 開口の中に入る形になったので開口を少し広げた（角に約 1.7 mm の隙間）。`lid_lipo`・`cover` は印刷し直し。カメラの高さはカバーの穴との関係から固定（`scam_z1` をリポ形では絶対値にした）。URDF の `laser_h` を実測の発光部オフセット（取付面 +29.8 mm）で更新（0.175 → 0.159）。3D 組み立て図の `g_lidar.stl`・ギャラリー画像 5 枚も更新

## [2.11.0] - 2026-11-22

- 3D プリントの「立体図（回して見る）」の組み立て図に、置いてある購入品・電子部品の表示を追加。`battery_lidar_mount.scad` のゴーストモデル（Raspberry Pi 5 + HAT・RPLIDAR C1・Camera Module 3 Wide・IMU・リポバッテリー・DROK・電源スイッチ ×2・ToF センサー ×2）と上面カバーを組み立て座標の STL（`g_*.stl`・`cover_asm.stl`）として書き出し、天板・各部品を「表示:」行のボタンで個別に ON/OFF できるようにした（カバーは最初は OFF。箱を消すと中の DROK・スイッチが見える）

## [2.10.17] - 2026-11-22

- AGENTS.md: バックアップ運用をユーザーから任されたため、エージェントがラズパイ上で直接マージするときの手順を明文化 — マージ前に `scripts/ai-car-backup.sh` を実行し、ダッシュボードの自動ミラーが PC へ送って `~/mirror-pi.log` に `OK sha256` が出るのを確かめてからマージする

## [2.10.16] - 2026-11-22

- 全体の整合性を監査して矛盾を修正。`HARDWARE_BOM.md` の WAGO 一覧を配線図と一致させた（D は 3 つ穴でスイッチのあと＝DROK の＋と INA226 の VBUS、F は 2 つ穴でモータースイッチのあと。C・E がヒューズとスイッチの間の 2 つ穴）。`architecture.yaml` 組み立て図の注記を更新（箱の中は DROK・ヒューズ・WAGO・スイッチ、カバーは v2.10.9 の新しい形に印刷し直し）。`docs/IMPLEMENTATION_SUMMARY.md` が開発初期の計画スナップショットだと分かる注意書きを追加。`battery_lidar_mount.scad` の古いコメント（除去済みの通気スロット・CC スイッチの箱・USB スイッチの受けへの言及）を現行の構造に合わせて修正（形状の変更なし）

## [2.10.15] - 2026-11-22

- ダッシュボード: 「構成ブロック」の図を体系立った配置に整理。左列に入力（LiDAR・カメラ・ゲームパッド = USB・無線）、上段に拡張（AI HAT+）と電源（リポ → DROK / リポ → Motor HAT）、右列に駆動（Motor HAT → モーター）、下段にセンサー（IMU・ToF = I2C/GPIO）で、中央の Raspberry Pi 5 を囲む。グループごとに小さなラベルを付け、接続線が交差しないようにした

## [2.10.14] - 2026-11-22

- ダッシュボード: LiDAR の図（/scan）をスマホ・タブレットの 2 本指ピンチでも拡大・縮小できるようにした（開くと拡大＝範囲を小さく、閉じると縮小＝範囲を大きく。0.5〜12 m を 0.5 m 単位）。キャンバスは `touch-action: pan-x pan-y` にして、片指でのページスクロールは残しつつブラウザ側のピンチズームは無効化

## [2.10.13] - 2026-11-22

- ダッシュボード: LiDAR の図（/scan）をマウスホイールで拡大・縮小できるようにした。図の上でホイールを回すと表示範囲が 0.5 m ずつ変わる（0.5〜12 m、初期値 3 m。上に回すと拡大＝範囲を小さく、下に回すと縮小＝範囲を大きく）。1.5 m 以下では距離リングを 0.5 m 間隔に、8 m より上では 2 m 間隔にする

## [2.10.12] - 2026-11-22

- ダッシュボード: 「電源の配線」の図を 2 段表示に変更（ユーザーの指摘「ヒューズを列で合わせて 2 行で」）。上の段は共通部分 + ラズパイ側（リポ → XT60 → WAGO A・B → ヒューズ 5A → スイッチ → DROK → Pi 5）、下の段はモーター側（ヒューズ 7.5A → スイッチ → Motor HAT → モーター）で、ヒューズどうしが同じ列にそろう。分岐は WAGO の下からヒューズ 7.5A へ下ろす線（番号⑦）。描画側はカード・接続線の描画を関数化し、`parts2` / `wires2` / `row2_from` / `row2_offset` に対応（index.html）

## [2.10.11] - 2026-11-22

- ダッシュボード: 「電源の配線」の 2 枚の図（ラズパイ側・モーター側）を 1 枚に統合。リポ → XT60 → WAGO A・B の共通部分のあと、ラズパイ側 4 部品とモーター側 4 部品を 1 列に並べ、モーター側の分岐は WAGO A・B から図の下を回る線（bypass）で表現。隣り合うがつながらないカードのあいだの線を消す `noline` と、横幅を広げる `wide` を描画側に追加（index.html）

## [2.10.10] - 2026-11-22

- 3D: 電源箱の後ろの壁の通気スロットをリポの形では全廃（ユーザーの指摘「穴は最低限に」）。後ろの壁の開口は DROK の USB-A の穴と線の出口の切り欠きの 2 つだけ。組み立て図・箱内・スイッチ側の画像を描き直し

## [2.10.9] - 2026-11-22

- 3D: 電源箱をユーザーの指摘に沿って作り直し（複雑な形の見直し・中の有効活用・外からのスイッチ操作）。DROK 降圧コンバーターを箱の後ろの壁の外側（結束バンド固定）から、箱の中の床の台に寝かせる形に変え、前の隅 2 か所の爪で押さえる（USB-A 出力は後ろの壁の穴から出す）。ミニロッカーの電源スイッチ 2 個（Pi 用・モーター用）を箱の左の端の壁にスナップインで付け（穴のまわりは内側をえぐって 1.8 mm の薄さ）、上面カバーの左の壁に切り欠きを追加して、カバーを外さずに外から操作できるようにした。リポで要らない床の肉抜き・ストラップスロット・電池押し出し窓・残量表示の窓（ふた・カバー）・右の壁の CC スイッチの切り欠き 2 か所をなくし、箱の床は中実にして中の部品を面ファスナーで留めやすくした
- 3D: 箱とふた・カメラ板の一体化は見送り（箱の上面 65 × 68 mm の大きなブリッジか全面サポートが要り印刷が困難なため、ふた・カメラ板は別部品のまま）。SCAD の `power` の既定を `"lipo"` にし、ヘッダの出力コマンドを最終版に更新。`check_interference.py` に電源スイッチの形（`sw2_ghost`）を追加し、リポの形で重なり 0 件を確認
- 3D: `cover.stl` が変わった（印刷し直しが必要。印刷するのは `lipo_tray` / `box_lipo` / `lid_lipo` / `cam_mount_lipo` / `cover` の 5 部品）。`drok_holder.png`（外付けの図）を削除し `drok_inside.png`（箱の中の台とスイッチ）と `sw_outside.png`（カバーの左の壁の切り欠き）を追加、組み立て図・カバー図を新しい形で描き直し
- 説明: `hardware/3d/battery_lidar_mount/README.md`・`HARDWARE_BOM.md`・`architecture.yaml` の print3d を新しい箱の構成（DROK 内蔵・壁のスイッチ・カバーの切り欠き）に更新

## [2.10.8] - 2026-11-22

- 説明: ドキュメントをすべてリポの形の最終版に更新。`architecture.yaml` の「電源の配線」はリポ 1 個のラズパイ側・モーター側 2 系統のみにし、CIO バッテリー + USB スイッチ + PD トリガーの図 2 つを削除（ハードウェア構成図のバッテリー 2 箱もリポ 1 個の 2 系統に）。`HARDWARE_BOM.md` の部品表をリポ・ロッカースイッチ・ヒューズ・WAGO・INA226・アラーム・充電器・セーフティバッグの最終構成に、電源構成表をリポ配線に更新。`hardware/3d/battery_lidar_mount/README.md` の前半（CIO 形の記録・CC スイッチの箱の節）を削除してリポの形の説明に書き直し
- CIO 形のギャラリー画像（`assembly.png`・`top.png`・`side.png`・`battery_display.png`・`sensors.png`・`cc_switch.png`・`cc_switch_back.png`・`imu_mast.png`）と、VIN 端子台変更前の古い `docs/power/lipo_wiring.pdf` を削除（PDF は `lipo_wiring.html` を Chrome の「PDF に保存」で作り直す）
- 訂正: LiDAR の回転中心は前の形と同じ X 69 mm（`lidar_dx` は箱の中心からの差で、箱が左へ縮んだ分 −8 → 9.25 に変わっただけ）。従来の「付け替え時に laser_y・camera_offset_* を直す」記述を「変えなくてよい」に訂正

## [2.10.7] - 2026-11-22

- 説明: 3D プリントから CIO の形の部品を削除（最終版はリポの形）。`box.stl`・`lid.stl`・`cam_mount.stl`・`cc_holder.stl`・`cc_spacer.stl` を削除し、`architecture.yaml` の部品一覧と組み立て図（CIO の形の 3 図）・組み立て手順をリポの形に書き直した。部品一覧はリポの形の 4 部品 + 使い回す 4 部品（ラズパイ台・バンパー・カバー・試験台）だけになる。STL は SCAD から `power="cio"` で再生成でき、古い STL は Git の履歴にある
- `hardware/3d/battery_lidar_mount/README.md` のファイル表・STL 再生成コマンドを最終版に更新。冒頭に「前半は CIO の形の記録」と注記

## [2.10.6] - 2026-11-22

- 説明: 3D プリントの情報を「最終版」に更新。リポ化で印刷するのは「リポの形・予定」の 4 部品（`lipo_tray` / `box_lipo` / `lid_lipo` / `cam_mount_lipo`）だけで、ラズパイ台・前後バンパー・上面カバー・試験台は今のものを使うこと、付け替え後に外して使わなくなるのは箱（`box`）・ふた（`lid`）・カメラの板（`cam_mount`）・CC スイッチの箱と筒（`cc_holder`・`cc_spacer`、IMU はリポの台の橋へ移す）ことを、`architecture.yaml`（print3d の概要・部品ラベル・組み立て図の名前）、`HARDWARE_BOM.md`、`hardware/3d/battery_lidar_mount/README.md` に明記した。CIO の形の部品ラベルには「（CIO の形・リポ化後は外す）」を付けた

## [2.10.5] - 2026-11-22

- 説明: リポ化の部品リストを、届いた部品・実際に使う部品だけにそろえた。`HARDWARE_BOM.md` の表に、買ったものの名前（XT60 線つき Amass 5 ペア・WAGO 221・エーモン 3367・ミニロッカー 12V 20A・Alinan INA226・yueton 1-8S・BNTECHGO 18AWG）を記し、表題を「部品待ち」から「部品は届いた」にした。
- 使わなくなった部品を整理: XT60 の分岐ケーブル（XT60 → 2 本の Y 字）は、＋を WAGO A・−を WAGO B で分けるので使わない。CC スイッチの予定（基板・6 ピンスイッチ・C-C ケーブル）はリポ化で USB-C/PD トリガー自体を使わなくなるため、`architecture.yaml` の「電源の配線」からその予定図を削除。ラズパイ側・モーター側の予定図も XT60 線つき → WAGO A/B → ヒューズ → スイッチの実配線に更新
- リポの寸法（170×47×31 mm）は商品ページの値のまま正しい（クローラー版の購入一覧にある別のリポ HOOVO 5200mAh・133×43×27 mm との見間違いだった）

## [2.10.4] - 2026-11-22

- 説明: ダッシュボードの「3D プリント」タブに、**リポの形（予定）の 4 部品**を追加。リポ化部品が届いたのに、タブには CIO の形（`box.stl` など）しか出ていなかったため。
  - `lipo_tray.stl`（リポの台 + IMU の台。床の下と IMU の橋の下はサポートが要る）、`box_lipo.stl`（右を 34.5 mm 縮めた箱。中はヒューズ・WAGO の場所）、`lid_lipo.stl`（C1 の 43 × 43 mm 柱つき。右前のネジは 4 mm 後ろ）、`cam_mount_lipo.stl`（22 mm 細い板）
  - `assembly_views` に「組み立て図（リポの形・予定）」、ギャラリーに `assembly_lipo.png`・`top_lipo.png`・`side_lipo.png`・`lipo_tray.png` を追加
  - 注意書き: リポの形では LiDAR の位置が左へ変わる（`lidar_dx` −8 → 9.25）ので、付け替え時に URDF の `laser_y` と `dashboard.yaml` のカメラ位置の差（`camera_offset_*`）も直す

## [2.10.3] - 2026-11-22

- 説明: リポ化の配線を、DROK の DC ジャック（丸プラグ流用）から **VIN+/VIN− のねじ端子台**に変えた（部品到着・実機写真で端子台と裏面の印字を確認。DC ジャックと同じ入力）。`docs/power/lipo_wiring.html` の線⑧⑨⑩・つなぐ順番・「買った部品との対応」、`HARDWARE_BOM.md`・`architecture.yaml` を更新。PD トリガーケーブルは切らずに予備へ。あわせて、リポ側の XT60 がソケット（穴が 2 つ）側であることも写真で確かめ、分ける線にはピンが出ている側を使うと記した。`lipo_wiring.pdf` は実機配線の前に Chrome の「PDF に保存」で作りなおす
- （確かめた部品: BILRC 3S1P 11.1V 10000mAh 80C 111Wh = BOM のリポと同じ仕様）

## [2.10.2] - 2026-11-22

- 説明: ダッシュボードの映像が真っ黒なときの切り分けを README のカメラ節に追記した。2026-11-22 03:20 実機で、消灯時は平均輝度 1.7・最大 5・平均 RGB (1.7, 1.0, 5.7) が 20 枚すべて同じ（自動露出が上限のノイズだけの黒）、電気をつけたら平均輝度 140・最大 217・平均 RGB (138, 141, 136)、AI HAT+ の YOLO が `テレビ 0.889`（LiDAR 距離 0.516 m）を検出。
- 追加: `scripts/cam_brightness.py`（`/camera/image_raw/compressed` を 20 枚読んで平均輝度・最大・RGB 平均を出す。`--frames`、`--save`）。ラズパイで実走して数値を出した。
- 説明: `~/opt/rpicam/bin/cam` の v0.8.0+rpt20261104 は `-t` が廃止で、`-C`/`-F`/`--metadata` のスナップショットは SSH ヘッドレスで 5 通り試すべてヘルプが出て 1 枚も書けなかった（`cam -l` は動く）。映像確認はトピック見張りを使う、と明記。

## [2.10.1] - 2026-11-21

- 直した: ログの間引き（v2.10.0）が起動から 1 時間たったときにしか動かなかった。タマーを 60 秒ごとに回し、中で `log_cleanup_interval`（既定 3600 秒）まで待つようにした。起動 60 秒後に 1 回目、そのあと既定 1 時間ごと。

## [2.10.0] - 2026-11-21

- `system_monitor_node` に ROS 2 のログ（`~/.ros/log`）の見張りを足した。
  - 2026-11-20 実機で、止まった `camera_node` のログが 14 時間で 13.5 GB になった（1 秒に約 200 行 out していた）。v2.9.0 の `camera_watchdog_node` で勢いは止まるが、古い残骸（11-19 に落ち続けた camera_node の 0 バイトのログ 7150 個など）は片付かない。
  - `log_cleanup_interval`（既定 3600 秒）ごとに、ノード名ごとに新しい `log_keep_per_node`（既定 5）個と、動き中のノードが開いているログ（`/proc/<pid>/fd` を見て判定）を残し、0 バイトで `log_empty_age_h`（既定 24 時間）以上前のものと、合計が `log_max_total_mb`（既定 200 MB）をこえる古いものから消す。`enable_log_cleanup: false` で止められる。
  - 結果は `/system_status` と `/api/status` の `logs` に出す（`files`・`total_mb`・`deleted`・`freed_mb`・`at`）。画面のカードには出さない。

## [2.9.1] - 2026-11-21

- 文書: `camera_watchdog_node` を実機で確かめた結果を書いた（コードの変更はない）。
  - 2026-11-21 16:43 実機（ラズパイ・v2.9.0 を反映後）: `camera_node`（pid 322555）を SIGSTOP で固めて映像を止めた。20.3 秒後に `camera_watchdog_node` が「カメラ映像が 20.3 秒来ないので camera_node を起動し直します（1 回目）」、SIGTERM に応答できないので 3 秒後に SIGKILL、launch の respawn が `camera_node`（pid 323701）を起動。`/camera/image_raw/compressed` は 29.9 fps にもどり、`/api/status` の `camera` は `available: true`・`age_s: 0.02`・`kb: 51.9`。
  - 止まった `camera_node` の出していたログ（1 秒に約 200 行）は、見張りが 20 秒で起こすので、監視がないときのように 10 GB 台へ膨らまない。

## [2.9.0] - 2026-11-21

- カメラ映像の見張り `camera_watchdog_node` を足した（LiDAR の `lidar_watchdog_node` と同じ形）。
  - 2026-11-20 実機：21 時すぎに `camera_node` は動いたまま `/camera/image_raw/compressed` を出さなくなり（libcamera の `request cancelled`）、ダッシュボードのカメラ映像が消えた。プロセスが生きたままなので launch の `respawn` は起きず、映像が消え続けていることを誰も言わなかった（約 14 時間）。`camera_node` を起こすと 30fps で復帰した。
  - `image_timeout`（既定 20 秒）そのトピックが来ないと `camera_node` に SIGTERM、`kill_wait`（3 秒）たっても残っていれば SIGKILL。launch の `respawn`（5 秒おき）が起動し直す。`startup_grace`（20 秒）は起動直後と起動し直した後に待つ。
  - 起こし直しが `warn_after`（既定 3）回続いて映像が戻らないと、エラーで libcamera の soname・CMA・`~/.ros/log` の camera_node のログの大きさを伝え、起こす間隔を `retry_gap`（既定 300 秒）あける。止まった `camera_node` は 1 秒に約 200 行 out するので、監視がないと 14 時間で 13 GB のログになった。
  - `dashboard.launch.py` の `use_camera`（既定 true）でカメラと一緒に起動する（カメラのない機械では起動しない）。`camera_watchdog_node` による再起動はダッシュボードの「ノードと Topic」にもノードとして出る。
  - 実機確認（2026-11-21・ラズパイ）: 止まっていた `camera_node` を SIGTERM で起こし、`ros2 topic hz` が 30.0fps、`/api/status` の `camera.available: true`・`age_s: 0.02`・`kb: 45.9`、`/api/camera/snapshot` が 46.9 KB の新しい JPEG になることを確認。13.5 GB の `~/.ros/log/camera_node_1145_*.log` を消してディスク 72% → 60%。

## [2.8.3] - 2026-11-19

- ドキュメント: カメラの注意を今の状態に直した。apt の `ros-jazzy-camera-ros` が上がると要求する libcamera の soname（`libcamera.so.0.x`）も上がるので、`~/opt/rpicam` の Raspberry Pi 版は同じ soname の `+rpt` タグでビルドする必要がある。ずれると ROS 同梱の libcamera が読み込まれ、`no cameras available` で `camera_node` が落ち続けてダッシュボードに映像が出なくなる。2026-11-19、camera_ros 0.8.1（`libcamera.so.0.8`）に合わせ、実機の libcamera を v0.8.0+rpt20261104・libpisp を v1.8.0 に更新して復旧した

## [2.8.2] - 2026-11-06

- 3D: ふたの LiDAR の柱 4 本を RPLIDAR C1 の取付穴（43 x 43 mm、データシート Figure 4-1）に合わせた（`lidar_model = "c1"`）。回転中心と取付面の高さ（天板から 90.4 mm）は今と同じ。C1 は M2.5 を 4 mm より深く入れられないので、柱の上端を 5 mm にして M2.5 x 8 mm で 3 mm 入るようにした。`lid.stl`・`lid_lipo.stl` だけが変わる（カバーの抜きは A1M8 の形のままで C1 の柱も入るので、`cover.stl` はそのまま）。前の A1M8 の形は `-D 'lidar_model="a1m8"'` で出せる

## [2.8.1] - 2026-11-05

- バックアップのカードの説明を今の仕様に直した：ラズパイは `.git`・動画を入れない、Jetson は `open-webui-backup-0.6.14` を入れない、PC へのコピーはダッシュボードが自動でする、ラズパイの置き場所は SSD ではなく SD カード。行の数は変えていない（解説動画の行番号がずれないように）。

## [2.8.0] - 2026-11-05

- バックアップを作ったら、ダッシュボードが自動で PC へ送る（バックアップの改善案 4、ユーザーの OK）。前は手で `ai-backup-mirror.sh` を動かしていて、「作ったけれど PC にない」ことがあった。
  - 新しい `backup_mirror.py`：`AutoMirror.maybe_start()` は、バックアップの見張り（ラズパイ 5 秒・Jetson 30 秒）のたびに、manifest のある一番新しい tar が `~/mirror-{pi,jetson}.log` に `OK sha256` でなく、その機械でバックアップ中でなく、送っている途中でもなければ、`bash scripts/ai-backup-mirror.sh <pi|jetson> <名前>` を別のセッションで動かす。失敗したら同じものは 10 分あける。定時ではない（バックアップができたときだけ動く）。
  - `/api/backup/progress` に `mirror` を足した。カードの「バックアップ中の様子」の下に「PC へのコピー（ラズパイ／Jetson）：sha256 OK（時刻・どの分）」、送っている途中・NG も出す。
  - `dashboard.yaml` の `backup_auto_mirror: false` で止められる。ダッシュボードを再起動すると送っている途中のものは止まるが、次に起きたときに続きから送る。

## [2.7.2] - 2026-11-05

- ダッシュボードの「バックアップ中の様子」：終わった仕事（終わった・途中で終わった・見えない）は、**機械ごとに一番新しい 1 件だけ**残すようにした（`KEEP_ENDED_PER_HOST = 1`、前は 15 分のあいだ全部。15 分で消えるのは同じ）。前は、古いバックアップを読んだだけの短い仕事が何行も残っていた（ユーザーの指摘）。動いている仕事は全部出す。
- 各行の「すること」に、そのバックアップのバージョンを出すようにした（ファイル名から。ラズパイ `v2.6.0`、Jetson `L4T 36.4.7`）。
- グラフ（進み・速さ）を表の上に移した（ユーザーの指摘）。

## [2.7.1] - 2026-11-05

- Jetson のバックアップ（`scripts/ai-jetson-backup.sh`）から `open-webui-backup-0.6.14` を外した（バックアップの改善案 2 の半分、ユーザーの OK）。1.66 GB で、2026-10-04 から変わらない古い Open WebUI の控え（`webui.db`・`uploads`・`vector_db`・`cache`）。毎回同じものを入れていた。1 こ 3.41 GB → 約 1.75 GB。
  - PC の `Strata/Workspace/jetson-extra/open-webui-backup-0.6.14.tar.zst` に 1 こだけ置いた（sha256 を `.sha256` に）。
  - 聞き取りのモデル（`.cache/huggingface`、faster-whisper 約 2 GB）は残す。外すと、ネットがないときに戻せないため。

## [2.7.0] - 2026-11-05

- ラズパイのバックアップ（`scripts/ai-car-backup.sh`）から `AI-CAR_ws/.git`・`videos`・`videos_old_*` を外した（バックアップの改善案 1、ユーザーの OK）。1 こ 1.83 GB → 0.14 GB、作る時間 約 2 分 → 12 秒（2026-11-05 の実機）。前は 9 割がこの 3 つだった（動画 1.49 GB・`.git` 0.59 GB）。
  - コードは GitHub にあるので、`.git` の代わりに tierB に `git-head.txt`（コミット）・`git-remote.txt`・`git-status.txt`・`git-uncommitted.diff`（`git diff HEAD --binary`、まだコミットしていない変更）を入れる。まだ git に入っていないファイル（`calib/`・`models/` など）は、前と同じく tar に入る。manifest に `"excluded"` を足した。
  - 動画は `bash scripts/ai-backup-mirror.sh videos` で PC の `Strata/Workspace/ai-car-videos` へ送る（`rsync -a --partial`、新しい・変わったものだけ、PC 側は消さない。記録は `~/mirror-videos.log`）。
  - 復元スクリプトは変えていない。稼働 Pi の復元（R2）では今の `.git` が残るので、古いバックアップを戻したあとは `git-head.txt` のコミットに `git -C ~/AI-CAR_ws reset <コミット>` する（HEAD だけを動かし、戻したファイルはそのまま。`git checkout` は変更があると断られる）。新しい SD（R3）では先に `git clone` してから展開する（README に書いた）。

## [2.6.1] - 2026-11-05

- README の「ラズパイ系統：Pi SSD 内 `~/ai-car-backups/`」を「Pi の SD カード内」に直した。ラズパイのバックアップは、システムと同じ SD カード（`/dev/mmcblk0p2`、117 GB）にある。SD がこわれたときに助かるのは PC ミラーだけ。説明だけの変更。
- （リポジトリの外）PC の `ai-car-backups` にまちがって入っていた `jetson-20261028_085304-L4T36.4.7.manifest.json` を消した。`jetson-backups` に同じ中身のものがある（`cmp` で同じと確かめた）。

## [2.6.0] - 2026-11-05

- `scripts/ai-backup-mirror.sh` を足した（ユーザーの頼み：Devin を終えてもバックアップの PC へのコピーが終わるように）。ラズパイで super が手動で `bash scripts/ai-backup-mirror.sh pi|jetson [ファイル名.tar.zst]` と動かす（名前を省くと manifest のある一番新しいもの）。ラズパイから PC（WSL）へ直接 ssh で送る（Jetson の分は `ssh jetson … tail -c` をラズパイで受けて PC へ）。PC にとちゅうまであれば続きから、切れたら 6 回までやり直す。大きさが同じになったら manifest もコピーし、PC で `sha256sum` を manifest の `tar_sha256` と照合する。記録は `~/mirror-pi.log`・`~/mirror-jetson.log`。定時には動かさない。
  - 前は Devin の VM を通して送っていて、1 秒に約 1 MB で、Devin を終えると止まった。ラズパイから直接だと 1 秒に約 7〜16 MB（2026-11-05 の実機：Jetson の残り 1.8 GB が 4 分、ラズパイ・Jetson とも sha256 が合った）。
  - ラズパイの公開鍵を PC の WSL の `authorized_keys` に入れた（2026-11-05、ユーザーの OK）。

## [2.5.0] - 2026-11-05

- ダッシュボードの「バックアップ」カードに「バックアップ中の様子」を足した（ユーザーの頼み：バックアップ中は表と、様子がわかるモニターのグラフを出す）。
  - 表：機械（ラズパイ / Jetson）・すること（作る・PC へコピー（送り出し）・sha256 の照合・中身を読む）・ファイル・進み [GB]・%・速さ [MB/s]・経過・残り・状態（進んでいる / 止まっている？（60 秒増えない）/ 終わった / 途中で終わった）。
  - グラフ：上が進み [%]、下が速さ [MB/s]（横は時刻）。終わった仕事は 15 分のこる。
  - しくみ：新しい `ai_car_web/backup_progress.py`。`~/ai-car-backups`（ラズパイ）・`/home/jetson/jetson-backups`（Jetson、同じファイルを `ssh … python3 -` で送る）の `.tar.zst` を開いているプロセスを `/proc/<pid>/fd`・`fdinfo` の `pos` から見つける（書いている＝作る、`sha256sum`＝照合、それ以外の読み出し＝コピー）。manifest のない `.tar.zst` が 90 秒以内に大きくなっていても「作る」とする（root で動くサービスのときはプロセスが見えないため。全体は前のバックアップの大きさで「約」）。
  - ダッシュボードの見張りのスレッドが、ラズパイは 5 秒ごと、Jetson はふだん 30 秒・バックアップ中は 5 秒ごとに見る。`GET /api/backup/progress`（見るだけ）。
  - PC 側（WSL）で受けとる様子や、PC での sha256 照合は見えない（ラズパイ・Jetson から読み出した量で進みを出す）。root で動く復元（`ai-car-restore`・`ai-jetson-restore`）と、root のサービスの sha256 照合も、読み出しが見えないので出ない（root のサービスの「作る」は、manifest があとからできたら「終わった」になる）。
  - Jetson に SSH できなくなったら、動いていた仕事は「見えない（Jetson につながらない）」にして、15 分で消す。

## [2.4.2] - 2026-11-05

- `dashboard.yaml` の `telemetry_rate`・`scan_max_points` のコメントを今の値に合わせた（「画面更新 5Hz、LiDAR 点群は 360 点に間引き」→ 10 Hz・最大 720 点）。値は変えない。RPLIDAR C1 の `/scan` は 0.5° ごとの 720 点（Standard、5 kHz・10 Hz、2026-11-05 の実機）なので、720 で間引かずに全部 LiDAR の図に送っている。

## [2.4.1] - 2026-11-05

- ダッシュボードの Jetson のカードの「ミニコン／パソコン」の切りかえボタンを削除（ユーザーの依頼）。パソコンの GPU は v2.0.0 から AI に使っておらず、パソコンの表示は迷うもとだった（例: 「Ubuntu を更新」を押しても「全部 1」が消えない。残りは Windows のドライバー更新で、Ubuntu の更新では消えない）。
  - カードはいつもミニコンの様子を出す。前にパソコンを選んでいたブラウザ（`localStorage` の `jt_view`）も、ミニコンの表示になる。
  - 「更新」「再起動」ボタンはいつもミニコン（`/api/jetson/upgrade`・`/api/jetson/reboot`）。パソコンの「Ubuntu を更新」「Ubuntu を再起動」は画面から出せなくなった。
  - サーバーの `/api/mypc/*`（パソコンの pc-status.service が送る様子の受け取り）は変えない。

## [2.4.0] - 2026-11-05

- ダッシュボードのラズパイのカードに「ディスク [GB]」（`/` の使っている量 / 全体、%）を足した（ユーザーの依頼）。`system_monitor_node` は前から `memory.disk_used_gb`・`disk_total_gb` を送っていたが、画面に出していなかった。
- ミニコン（Jetson）のカードの「ディスク [GB]」にも % を足した。ラズパイ・ミニコンとも 90% 以上で黄色のバッジ（`diskText()`）。バックアップ（ラズパイは SD カード、Jetson は SSD に輪転で置く）がたまると、ここがいっぱいになる。2026-11-05 の実機: ラズパイ 39 / 117 G（35%）、ミニコン 135 / 866 G（17%）（`df -h`）。

## [2.3.0] - 2026-11-05

- 落下防止センサーの「床の補正」ボタン。水平な床に置いても、後ろの高さが -0.7〜-1.1 cm（前は 0 cm 前後）に出ていた（後ろの床までの距離が 10 秒の中央 0.092 m、設定は 0.082 m。段差のしきい -2.0 cm に近い）。ダッシュボードの落下防止センサーのカードの「床の補正」（`POST /api/cliff/floor_calibrate`、API トークンが必要）で、`cliff_node` の `/cliff/floor_calibrate`（std_srvs/Trigger）が 3 秒（`floor_calibration_s`）の前後の距離の中央値を平らな床の距離にし、`~/.ros/cliff_floor_calibration.json`（`floor_calibration_file`）に保存する。起動時はこのファイルを `front_floor_distance_m`・`rear_floor_distance_m` より優先する。設定の値から 3 cm（`floor_calibration_max_change_m`）より離れる・記録中のゆれが 2 cm（`floor_calibration_max_spread_m`）より大きい・測れない回がある・10 回より少ないときは使わない（平らでない所や持ち上げたままで押したとき）。`/cliff_status` に `floor_calibration`（記録中・残り秒・補正した日時・結果）。カードの「床の基準」に結果、マウスを乗せると前後の床の距離

## [2.2.0] - 2026-11-05

- LiDAR を RPLIDAR A1M8 から **RPLIDAR C1**（dTOF・最大 12 m・CP2102N）に交換。
  - apt の `ros-jazzy-rplidar-ros` 2.1.0（SDK 1.12）は C1 に対応せず、つながっても `Cannot start scan: 80008002` でスキャンが回らない。公式 rplidar_ros の ros2 ブランチ **コミット `24cc9b6dea97e045bda1408eaa867ce730fd3fc3`（2.1.4）** を `~/AI-CAR_ws/src/rplidar_ros` に clone して workspace 版を使う（README「LiDAR driver（RPLIDAR C1）」節）。パッケージ名・実行ファイル名（`rplidar_composition`）が apt 版と同名なので workspace 側が先に使われ、`dashboard.launch.py`・`lidar_watchdog_node` の `process_pattern` は変更不要。`src/rplidar_ros/` は `.gitignore` 済み（Pi で直接 clone する）。
  - `dashboard.yaml`: `serial_port` を C1 の by-id（CP2102N `7cd561565431f111820f935f30d20014`）・`serial_baudrate: 460800`・`scan_mode: "Standard"` に更新。`serial_port` が古い A1M8 のままだったため、watchdog が約 20 秒ごとに LiDAR の USB をつなぎ直し続けていた（ゲームパッドも数秒切れていた）。
  - **LiDAR の向き**: C1 の 0° は後ろ向きで、−1.7°（A1M8 の値）のままだとダッシュボードの LiDAR の図が 180° 回って、前の障害物が後ろに出ていた（前方の距離・停止の判断も後ろを見ていた）。カメラの真ん前 50 cm に置いた封筒が /scan の生の角度 176.2°（20 スキャンの平均、幅 163.5〜189.5°）・0.52 m に見えたので、`scan_angle_offset_deg`（dashboard / perception / autonomy の 3 か所）と URDF の `laser_yaw_deg` を **−176.2°** にした。取りつけ高さ・回転中心の位置は A1M8 の値のまま。
  - CAD（`battery_lidar_mount` の LiDAR 取付穴は A1M8 寸法）の作り直しは別作業。`slam_toolbox.yaml` の 12 m は C1 でもそのまま妥当。
  - `architecture.yaml`・README・`PROJECT_STATUS.md`・`HARDWARE_BOM.md` の「RPLIDAR A1M8」を C1 に更新。
  - 実機（2026-11-05 20:11 にダッシュボードを再起動）: workspace の `rplidar_composition` が動き、`/scan` は 10.0 Hz、1 回 720 点のうち 626 点が 0.15〜6.58 m を測れた。再起動のあと watchdog の USB のつなぎ直しは 0 回。

## [2.1.2] - 2026-11-03

- 説明: 配線図 `docs/power/lipo_wiring.pdf` に、充電するときの配線（6 ページ目）を足した。充電器ハイテック X2 AC プラス 200 の A の口に、XT60 とバランスの口（黒い線を右はし）をさす。設定は LiPo・Balance CHG・3S・5.0A、つなぐ順番（コンセント → XT60 → バランス）とはずす順番、袋の置き方、2 個目を同時に充電しない理由（AC は合計 100W）。

## [2.1.1] - 2026-11-03

- 説明: リポ 1 個にする予定のくわしい配線図 `docs/power/lipo_wiring.pdf`（A4 横 5 ページ。全体の図・線 ①〜㉔ の表・ラズパイの 40 ピン・流れる電気・つなぐ順番とテスターで見る値）を足した。元は `lipo_wiring.html`。
- 電圧センサー INA226 の GND は、リポの−ではなくラズパイの pin 14 だけにつなぐように直した（両方につなぐと、DROK の−の線がぬけたとき細い線に約 3A 流れる）。電気は pin 17（pin 1 は IMU）。DROK の丸プラグは、今の PD トリガーケーブルを切って使う。

## [2.1.0] - 2026-11-03

- 3D: 部品どうしのぶつかりを自動で調べる `hardware/3d/check_interference.py` を足した（`python3 hardware/3d/check_interference.py`）。
  - `battery_lidar_mount.scad` を include して、組み立てた位置の部品・買う部品の形・ネジの頭（ふたの M3、天板の M4）・リポを前から差し込む通り道を 2 つずつ `intersection()` し、重なりが 0.5 mm³ より大きい組を `x` にして終了コード 1 にする。面がふれるだけは ○。
  - CIO の形 136 組・リポの形 120 組（8 コアで約 3 分）。わざと重ねている 4 組は `ALLOWED` に重なりの上限と理由をつけて書いた（上限をこえたら失敗）。
  - 部品 33 こを先に 1 つずつ形にして、空の部品・知らないモジュールや変数・OpenSCAD の ERROR は `!` で失敗にする（重なりなしに見えてしまうのを防ぐ）。
  - v2.0.5 で直した「ふたの右前のネジの頭がカメラの耳の柱に当たる」は、このスクリプトで見つけた。

## [2.0.5] - 2026-11-03

- 3D（リポの形）: ふたの右前のネジ（`boss_pts[3]`）の頭が、カメラの板の右の耳の柱に約 0.6 mm 重なっていた（体積 7.9 mm³）。リポの形だけ、ネジを 4 mm 後ろ（Y 177.6）へ。`box_lipo.stl`・`lid_lipo.stl`・`top_lipo.png`・`assembly_lipo.png` を作り直した。CIO の形は変わらない。
  - 前後の壁から離したネジの柱（リポの形の右前・右後ろ）は、箱の右の口を切り抜くと底だけで立っていたので、壁まで板（はば 8 mm、高さは箱と同じ）でつないだ。

## [2.0.4] - 2026-11-03

- 3D: リポ 3S 10000mAh 1 個を天板の右はしに置く形（予定）を `battery_lidar_mount.scad` に足した（`-D 'power="lipo"'`。ふだんは今の CIO 2 個の形のままで、今の STL は変えていない）。
  - 新しい部品: `lipo_tray.stl`（リポの台 + IMU の台）、`box_lipo.stl`（右を 34.5 mm 縮めた箱。中はヒューズ・WAGO の場所）、`lid_lipo.stl`、`cam_mount_lipo.stl`（22 mm 細くした板）。
  - LiDAR の回転中心と IMU の位置・向きは今と同じなので、TF・設定は変えない。
  - ラズパイの USB・LAN の口とリポの台の間が約 8 mm になるので、USB は L 字のプラグにする。

## [2.0.3] - 2026-11-03

- 電源を「CIO のモバイルバッテリー 2 個」から「リポ 3S 11.1V 10000mAh 1 個」にする予定の配線と部品を書いた（説明だけ、コードは変えていない）。
  - `architecture.yaml` の `hardware.power_wiring` に予定 2 つ（ラズパイ側・モーター側）を点線で足した。1 個のリポを XT60 から 2 本に分け、それぞれヒューズ（5A・7.5A）とスイッチを通して DROK と Motor HAT へ。
  - `HARDWARE_BOM.md` に「予定：リポ 1 個」の部品一覧と、使わなくなる部品（PD トリガーケーブル・USB スイッチ・CC スイッチの予定の部品）を書いた。
  - 電圧センサー INA226（I2C 0x40）で電圧だけを測る予定。ダッシュボードの表示と低い電圧で止める仕組みは、部品が届いてから別の PR で作る。
  - 箱（`hardware/3d/battery_lidar_mount`）は、リポ（170×47×31 mm）が今の箱に入らないので、別の PR で作りなおす。

## [2.0.2] - 2026-11-01

- Jetson実機にあった `face_id`（顔認識 YuNet+SFace、unit `jetson-face.service`、稼働中）と `voice_chat`（Bluetooth声会話、サービス未登録）をリポジトリ `jetson/` に追加。大物の `models/`（onnx 38MB）と `data/`（顔ライブラリ）は `.gitignore` でgit外（owl_detector等と同運用）。READMEのJetson表・PROJECT_STATUS（履歴・機能）に反映。


## [2.0.1] - 2026-11-01

- PROJECT_STATUS.md の整合修正（docsのみ、コード変更なし）。
  - 機能説明の「root timer自動毎日04:00」「Jetson crontab毎日04:00」を現状（開発フック＋SSH手動）に修正。
  - 履歴の並びを v1.32.9 → v2.0.0 の追記順に並べ替え。
  - 更新日を 2026-11-01 に。
  - 開発環境のAI行（Cline + LM Studio + DeepSeek 32B）を現状（Devin・Strata／Jetsonミニコン）に。


## [2.0.0] - 2026-11-01

- パソコンの GPU のメモリを使う機能をやめた（パソコンの GPU 16GB を Strata・ComfyUI だけで使うため）。前の使い方ができなくなるのでメジャーを上げた。
  - スタックちゃん（`stackchan_bridge.py`）: パソコンの whisper large-v3（約 3.1GB）・qwen2.5:14b（約 9.5GB）で聞き取り・返事をする機能、「パソコンにして」「ミニコンにして」、パソコンのときの「ネット」（調べるだけ）、ミニコンが落ちたときのパソコンの控え（`--primary-url`）を消した。いつもミニコン（whisper small・qwen2.5:3b）で聞き取り・返事をする。`--pc-model`・`--primary-url`・`POST /backend` はなくなった。
  - 残したもの: パソコンの VOICEVOX（CPU、GPU のメモリは 0）の声（ずんだもんなど 43 人、ダッシュボードで選ぶ）と声ごとの話し方・性格。`voice_watch()` が 10 秒ごとに VOICEVOX を見て、だめならミニコンの Kokoro。`--pc-host` は VOICEVOX の行き先だけ。
  - ダッシュボード: `POST /api/stackchan/backend` を消した（声の選択はミニコンの表示のときに出す）。Jetson のカードの「ミニコン / パソコン」ボタンは、どちらの様子を出すかを選ぶだけ（表示だけ、ブラウザに覚える）。パソコンのときは AI の部品の欄を出さない。
  - パソコン: `pc/whisper-server.service`・`pc/ollama-override.conf`・`pc/pc-stackchan.service`・`pc/stackchan-portproxy.ps1` を消した。`pc/pc_status.py` は whisper・Ollama・VOICEVOX を見なくなった（`pc/voicevox.service` は残す）（温度・負荷率・メモリ・GPU・更新はそのまま）。
  - バックアップ・パソコンの再起動・Ubuntu の更新・`wsl-ubuntu-keepalive.vbs` はそのまま。

## [1.32.9] - 2026-10-30

- Jetson 復元スクリプト `scripts/ai-jetson-restore.sh`：復元の最後は、サービスを1つずつ再起動せず、Jetson ごと再起動する（15秒後、`systemd-run --on-active=15 … systemctl reboot`）。約3分で、電源を入れたときと同じ順番で全サービスが戻る。ダッシュボードの確認ダイアログの文も「最後に Jetson が再起動します（約5分止まります）」にした。
  - 前は jetson-*（カメラAIなど）を先に再起動していたため、GPUメモリが足りず、qwen2.5:3b が `cudaMalloc failed: out of memory` で載らなかった（ダッシュボードの復元ボタンの実機テストで発生。`ollama-preload` が activating のまま）。
  - 「LLMを先に載せてから jetson-* を起動」もためしたが、今度は `jetson-finder` が GPU メモリ不足で再起動をくり返した（8 GB でぎりぎり）。
  - 手で起動していた disabled のサービス（`jetson-owl` など）は、再起動のあとは止まったままになる。

## [1.32.8] - 2026-10-30

- PROJECT_STATUS.md の整合修正（コード変更なし）。
  - 最終更新の「バージョン」1.32.6→1.32.8、更新日 2026-10-28→2026-10-30。
  - 変更項目の順序：PR #345〜#349 が降順で #344 の前に混在していたのを、追記順（昇順 #345→#349）へ復帰。
  - 実機反映：ラズパイへ main を反映（docsのみ・ダッシュボード再起動なし）。Jetson反映なし。

## [1.32.7] - 2026-10-30

### Fixed
- バックアップカードの一覧（ラズパイ・Jetson両ドロップダウン）で、マニフェスト由来の名前・作成日時・版をHTMLにエスケープ（`esc()`）して表示。名前や版に記号が混じったマニフェストをダッシュボードが見ても、HTML・属性に混入できなくなった（表示上の注入防止）。

## [1.32.6] - 2026-10-30

### Fixed
- Jetson復元スクリプト `scripts/ai-jetson-restore.sh`：復元名へのシェル記号混入によるrootコード実行（コマンド注入）をスクリプト側で拒否（正規表現検証。ダッシュボード側の検証に続くroot側2番目の防御）。manifest読みを `python3 -c` の文字列埋め込みから argv 渡しへ変更。
- 復元時のサービスrestartを発動前に動いていたサービス（jetson-*・ollama）だけに限定。ふだん止めてあるサービスまで動き出す問題をなくした。

## [1.32.5] - 2026-10-30

### Fixed
- 復元ボタンに確認ダイアログ追加（ラズパイ・Jetson両カード）。二重押し防止：ボタンを1回押すと無効化（失敗時戻る）し、サーバー側にも発動窓を設ける（Pi復元8分・Jetson復元11分の間に再発動すると 409「復元はすでに実行中」）。Pi復元でダッシュボードが一度止まるため、Pi側の窓はダッシュボード再起動後自然にリセットされる。

## [1.32.4] - 2026-10-30

### Fixed
- ラズパイ復元スクリプト `scripts/ai-car-restore.sh`：ダッシュボード停止でスクリプトごと殺される問題を修正。逃げ道の `/sys/kernel/cgroup/procs` はこのPiに存在しない（ssh実測 procs=no、cgroup v2）。rootでルートcgroup（`/sys/fs/cgroup/cgroup.procs`）へ抜ける方式に変更し、抜けられないときは復元を進めず exit 3 で中断（部分復元を防ぐ）。
- 復元名へのシェル記号混入によるrootコード実行（コマンド注入）をスクリプト側で拒否（正規表現検証）。manifest 読みを `python3 -c` の文字列埋め込みから argv 渡しへ変更（sha256・pi_version の2か所）。



## [1.32.3] - 2026-10-30

### Fixed
- スタックちゃんの「AI-CARのようす」回答が電源行で壊れていたのを修正（`jetson/stackchan_bridge/stackchan_bridge.py` の `car_status`、電源文字列と電圧低下の括弧式の間のカンマ欠落。文字列呼び出しになり TypeError（'str' object is not callable）で回答不能）。v1.21.1（コミット 24a784a）から存在。PC上の再現ハーネスで修正前後を確認（修正前 TypeError、修正後 電源行「5V が 5.10 V、8.2 W、」＋電圧低下行が正しく出る）。


## [1.32.2] - 2026-10-29

### Changed
- AGENTS.md に「マージ前の品質チェック」を追加。自動レビューの赤い指摘（🔴・🟥）が 0 件になるまでマージしない。sudo・root・sudoers・systemd・復元・走行・安全チェック・API 認証の変更はセルフマージしない。ボタンや API を足したら実機で 1 回動かして PR に書く。1 PR 1 変更。

## [1.32.1] - 2026-10-29

### Fixed
- ダッシュボードのAPI認証：非ASCIIのトークンヘッダー（日本語混在）で `hmac.compare_digest` がTypeErrorを起こし500 internal server errorになっていた（POST /api/jetson_restore実測で検出）。`token.isascii()` を検証して401を返すようにした。

## [1.32.0] - 2026-10-29

### Added
- Jetson復元ボタン＋`POST /api/jetson_restore`（ユーザー指示）。ダッシュボード（Pi）からPi経由SSHでJetsonの `sudo -n /usr/local/bin/ai-jetson-restore <名前>` を発動。Jetson sudoersホワイトリスト `systemd/ai-jetson-restore.sudoers`（`jetson ALL=(root) NOPASSWD: /usr/local/bin/ai-jetson-restore`）をJetson側で1回導入（ユーザーパスワード必要）。新スクリプト `scripts/ai-jetson-restore.sh`（sha256照合→Tier A上書き復元→Tier B jetson-*ユニット・extlinux.conf・netplan再導入（復元前コピー残す）→jetson-*・ollama再起動。netplan applyはSSH切断リスクのため手動）。
- 語の統一：「スナップショット」→「バックアップ」（ダッシュボードカード・README・PROJECT_STATUS・CHANGELOG・AGENTS.md・backup/restoreスクリプト・sudoers・install_service.sh）。ユーザー指示。語の移り方は 快照→スナップショット（v1.30.5）→バックアップ（v1.32.0）。

### Removed
- 定時バックアップ：Pi `ai-car-backup.timer`（リポジトリから除去、install_service.shはtimer導入をやめ古いtimerをdisable+rm）、Jetson crontabの毎日04:00行（実機で削除）。作成タイミングはバージョンアップ時：PiはPRマージ前の開発フック、JetsonはPi deploy時にPi経由SSH＋手動SSH依頼。

## [1.31.9] - 2026-10-29

### Added
- バックアップカードのラズパイ系統に「選んだバックアップを復元」ボタン＋`POST /api/restore`（ユーザー指示の復元仕様変更）。ダッシュボードはバックアップ名を正規表現検証し、sudoersホワイトリスト（`sudo -n /usr/local/sbin/ai-car-restore ai-car-*`）で復元を発動。`scripts/ai-car-restore.sh` にcgroup escape追加（ダッシュボードから発動時、dashboard停止で復元プロセスが殺されない。root側 `/usr/local/sbin/ai-car-restore` への反映は `sudo bash systemd/install_service.sh` 再実行1回）。

### Removed
- カードの「選んだバックアップ」詳細表示行（ラズパイ・Jetson両方）。ラズパイ＝ドロップダウン＋復元ボタン、Jetson＝ドロップダウンのみ（復元は私に依頼）。

## [1.31.8] - 2026-10-29

### Removed
- ダッシュボードのバックアップカードからJetson系統のバックアップ作成も削除（作成ボタン `jb_make`＋`POST /api/jetson_backup`、ユーザー指示）。これでカードは2系統とも表示のみ（ドロップダウン・詳細・状態バッジ）。Jetson作成＝crontab毎日04:00＋SSH手動（`bash ~/ai-jetson-backup.sh`）。カード説明文・README・PROJECT_STATUSに反映。

## [1.31.7] - 2026-10-29

### Removed
- ダッシュボードのバックアップカードからラズパイ系統のバックアップ作成を削除（作成ボタン `bk_make`＋`POST /api/backup`、ユーザー指示）。ラズパイ作成＝毎日04:00のtimer＋SSH手動（`bash scripts/ai-car-backup.sh`）。Jetson系統の作成ボタン（ラズパイ経由SSH発動）は維持。カード説明文・README・PROJECT_STATUSに反映。

## [1.31.6] - 2026-10-28

### Fixed
- CHANGELOGの節順：[1.31.5]が途中（[1.30.5]と[1.30.4]の間、PR #337のアンカーミス）に入っていたため先頭（新しい順）へ移動。

## [1.31.5] - 2026-10-28

### Fixed
- CHANGELOGの「[1.30.3」節重複（PR #327のダッシュボードカード＝Added とsudoers再起動ホワイトリスト＝Changed が別節2つ）を1節に統合。
- PROJECT_STATUSの履歴にPR #326・#327・#328（v1.30.2〜v1.30.4）の項目追加（開発日記CHANGELOGとの対応統一。PR #324〜#336の対応確認済み）。

## [1.31.4] - 2026-10-28

### Changed
- 文書一致確認（プロジェクト資料＝開発日記）：READMEのバックアップ節を2系統化の現状に書き換え（ラズパイ/Jetsonの命名・輪転30・Jetson反映手順（CRLF対策）・復元方法・カード説明・PCミラー2フォルダ）。PROJECT_STATUS「実装済み機能」にバックアップカード項目追加（2系統・API・輪転30）。

## [1.31.3] - 2026-10-28

### Changed
- バックアップカードのラベルを2系統明示化：ラズパイ側を「ラズパイバックアップを作る/選ぶ/選んだラズパイバックアップ」、状態バッジを「ラズパイ 自動毎日 04:00」「Jetson 自動毎日 04:00」等に変更。題名に「（ラズパイ と Jetson の2系統）」注記。説明文もラズパイ表記へ統一。

## [1.31.2] - 2026-10-28

### Fixed
- Jetsonバックアップ一覧の旧manifest版表示で `v4.7` と出ていたのを `v36.4.7` に（REVISION に `36.` 接頭辞）。

## [1.31.1] - 2026-10-28

### Fixed
- Windowsミラー→Jetson scpでCRLFが混ざりbashが動かなかった問題（実測で検出）。AGENTS.md「Jetson への反映」に CR除去（`tr -d '\r'`）+ `bash -n` 構文確認の手順を追加。Jetson側の `~/ai-jetson-backup.sh` を修正し、テストバックアップで検証。
- Jetsonバックアップ一覧で、旧manifest（`jetson_version` なし）の版表示を L4T 文字列の REVISION から出すフォールバック追加。

## [1.31.0] - 2026-10-28

### Added
- Jetson バックアップを Pi と同一仕様に（輪転30個 `JETSON_BACKUP_KEEP` 既定30、命名 `jetson-日付_時刻-vL4T版`（REVISION動的抽出、fallback dpkg）、manifest に `jetson_version`）。Pi→Jetson SSH導入（Pi公開鍵を Jetson authorized_keys、ダッシュボードは `jetson@192.168.11.23` を accept-new）。
- ダッシュボードのバックアップカードを Pi / Jetson の2系統分離管理化。Jetson用の作成ボタン（Pi経由SSHでcrontabスクリプト発動・約10分）、Jetsonドロップダウン（30個）、詳細表示、状態バッジ（crontab導入/SSH疎通）。API `GET/POST /api/jetson_backup`。
- AGENTS.md に「Jetson への反映」（scp で `/home/jetson/ai-jetson-backup.sh`・2系統分離管理）と「承認を求めない」（ユーザー指示の作業での一斉・継続的承認要求禁止、単発質問のみ）節を追加。

### Changed
- PCミラーを2フォルダ分離（`ai-car-backups`＝Pi系統、`jetson-backups`＝Jetson系統）。

## [1.30.7] - 2026-10-28

### Changed
- バックアップカードのバックアップ一覧をドロップダウン選択に変更（30個表示時の縦空間削減）。選んだバックアップの詳細（日付・時刻・version・git SHA・サイズ・sha256・名前・復元コマンド）を下部に1項目表示。あわせて CHANGELOG・PROJECT_STATUS の v1.30.6 節に残っていた「快照」を「バックアップ」に統一。

## [1.30.6] - 2026-10-28

### Changed
- バックアップ輪転を Pi 側 7個→30個（`AI_CAR_BACKUP_KEEP` 既定30。Pi SSD空き95GBでバックアップ30個≈15GB）。ダッシュボードカードの一覧表示を読みやすい形に改良（日付・時刻・version・サイズ・sha12字の行＋バックアップ名を下段。30個まで表示）。Jetson側輪転はディスク規模を考慮し7のまま。

## [1.30.5] - 2026-10-28

### Changed
- 「快照」（中国語表記）を日本語「スナップショット」に統一（ダッシュボードカード・backup/restoreスクリプト・sudoers・install_service.sh・README・CHANGELOG・PROJECT_STATUS）。機能変更なし。（語はv1.32.0で「バックアップ」へ再統一）

## [1.30.4] - 2026-10-28

### Fixed
- root実行（timer・ダッシュボード発動）で `git: detected dubious ownership` によりバックアップ作成が失敗していた（exit 128）。`scripts/ai-car-backup.sh` の git 呼び出しを `git -c safe.directory="$WS"` に修正。ダッシュボードPOST→rootサービス発動（sudoersホワイトリスト）自体は成功確認済み（`{"ok":true}`）。root側のスクリプト（`/usr/local/sbin/ai-car-backup`）更新には `sudo bash ~/AI-CAR_ws/systemd/install_service.sh` の再実行（1回）。

## [1.30.3] - 2026-10-28

### Added
- ダッシュボード「バックアップ」カード：`GET /api/backup`（バックアップ一覧＝manifest読取＋sudoersホワイトリスト確認）、`POST /api/backup`（`sudo -n systemctl start --no-block ai-car-backup.service`、走行中は制限なし＝走行禁止対象外）。カードに最新のバックアップ・作成ボタン（sudoers未導入時はボタン無効＋理由）・一覧（新しい順7個）を表示。毎日04:00自動はそのまま。（PR #327）

### Changed
- `systemd/ai-car-backup.sudoers`：`systemctl restart ai-car-dashboard.service` をホワイトリスト追加。これによりデプロイ（Python変更時のダッシュボード再起動）がユーザーのパスワードなしで完結する（`install_service.sh` の sudo 実行がホワイトリスト導入の1回きり）。

## [1.30.2] - 2026-10-28

### Added
- Jetson用バックアップ `scripts/ai-jetson-backup.sh`（Pi仕様と同一設計）：Tier A＝`/home/jetson`のサービスコード群（stackchan_bridge・face_id・object_finder・oled_panel・owl_detector・health_log・objects・fw_clear等）＋`.ollama/models`＋`.cache`＋home直下ファイル、Tier B＝`jetson-*`ユニット（service/timer）、sudoers内容記録、`extlinux.conf`、netplan、aptマニフェスト、tailscale、crontab。zstd、Jetson側 `~/jetson-backups/` 輪転7、manifest（L4T・os/kernel・tar sha256）。T1実測成功（バックアップ3.41GB、sha256一致、Windows PCミラー照合）。
- sudoersは440でjetsonが読めないため、内容記録 `sudoers-content.md` をバックアップに同梱（新規設定時はvisudo検証＋440導入し記録へ反映）。

## [1.30.1] - 2026-10-28

### Changed
- PROJECT_STATUS.md をv1.30.0〜v1.30.1の実績（バックアップ・復元、T1/T4実測、残課題）で更新、更新担当をStrataに。
- PROJECT_RULES.md に混入していた指示文らしき行（「解説や挨拶文…」）を削除。

## [1.30.0] - 2026-10-28

### Added
- バックアップバックアップ `scripts/ai-car-backup.sh`：Tier A（homeデータ＝AI-CAR_ws（build/install/log除く）＋home直下のテストファイル・log・calib・patrols・.config/aicar）、Tier B（systemdユニット・udev rule・config.txt/cmdline.txt・aptマニフェスト・tailscale・crontab）、manifest.json（version・git SHA・os/kernel・tar sha256）。zstd圧縮、SSD内 `~/ai-car-backups/` に保存、Pi側輪転7個。super手動実行とrootサービス両対応。
- 毎日04:00のタイマー `ai-car-backup.timer`（Persistent）とrootサービス `ai-car-backup.service`。ダッシュボードから `sudo systemctl start --no-block ai-car-backup.service`（sudoersホワイトリスト）。
- 復元スクリプト `scripts/ai-car-restore.sh`（R2：稼働Pi全体復元）。sha256照合→dashboard停止→Tier A rsync上書き→Tier B（units/udev/config.txt、config.txtは復元前コピーを残す）→dashboard再起動。sudoersで `sudo /usr/local/sbin/ai-car-restore ai-car-*` ホワイトリスト。
- README に「バックアップと復元」節を追加。`install_service.sh` にバックアップ一式の導入を追加（sudo 1回）。

## [1.29.9] - 2026-10-25

### Fixed
- 3D: CC スイッチの箱（`cc_holder.stl`）に基板を入れると、USB-C のプラグが差せなかった（プラグの太い所が後ろの壁に当たり、金具が奥まで入らない）。後ろの壁に、プラグの穴（幅 7.3 × 高さ 13.2 mm、`cc_plug`）をあけた。基板の上と下は、今までどおり壁のみぞに入る。
- 3D: IMU の台の線のみぞを、下へ 8 mm 伸ばした（`cc_imu_wire`）。線を通しやすくするため。
- 3D: USB-C の金具は基板の片側の面にのる（厚さ 3.2 mm、実測）ので、後ろの壁の切れこみとプラグの穴を、金具の側（車の前）へ 2.35 mm ずらした（`cc_sh_dx`）。今までは基板のまん中と仮定していて、金具が壁に当たった。

## [1.29.8] - 2026-10-24

### Changed
- 3D: USB スイッチの受け（`sw_holder.stl`）を、CC スイッチの箱（`cc_holder.stl`）に置きかえた。PENGLIN の USB-C 基板 4 枚を立てて 10.5 mm おきにならべ（USB-C の口は Pi の側）、6 ピンのロック付きスイッチ 2 個のボタンをカバーの右の壁の切り欠きに出す。基板とスイッチは瞬間接着剤で留める。IMU の台は箱の後ろの柱の上に、同じ位置・形で残した。床の下に入れる筒（`cc_spacer.stl`、6 mm・2 mm）を足した。
- 3D: カバーの右の壁の USB スイッチの窓 2 つを、CC スイッチの切り欠き 2 つ（幅 9.6 mm、下の端から 30.3 mm まで開いている）に変えた。右後ろのフックを Y 72 → 44 mm、右の天板に載る受けを Y 60 / 84 → 30 / 92 mm へ移した。

## [1.29.7] - 2026-10-24

### Fixed
- じゅうたんのはしにまたがった所で、その場で回れなかった（0.4 rad/s の指令で出力 約 7 %。v1.29.4 の回る力は木の床で測った値で、じゅうたんの上の車輪は毛にひっかかって回れず、木の床の車輪は空回りした）。その場で回る指令なのに IMU で回る速さが指令の 0.3 倍より遅いあいだ、足す出力を 1 秒に 0.1 ずつ 0.3 まで上げる（`motor_driver_node.rotate_boost_rate` / `rotate_boost_max` / `rotate_boost_ratio`）。回れたら下げる（指令より速ければ 1 秒に 1.0、0.3〜1 倍なら 0.2）。`/motor_status` に `rotate_boost`。

## [1.29.6] - 2026-10-24

### Fixed
- パトロールで、その場で回れ（0.4 rad/s）を 60 秒以上出しても、車が回れず（IMU で 0°/秒）、うしろの車輪だけが空回りしていた。「動けない」の見張りは Nav2 のとき車輪で数えた位置で見ていたので、空回りで位置が動いて「進んでいる」とまちがえ、抜け出しが始まらなかった。その場で回るだけの指令のあいだは、向き（`/odom` の yaw = IMU）だけで見る（`nav_stuck_sec` 5 秒で 10° 回らなければ抜け出す）。

## [1.29.5] - 2026-10-24

### Fixed
- 段差センサーは、床より低い所しか見ていなかった。1.5 cm 浮き上がった所に車がのり上げて、抜け出せなくなった（センサーには見えていたが、止まらなかった）。床より 2 cm 以上高い所（盛り上がり、`cliff_node.bump_height_cm` 2.0）も段差と同じにあつかい、止まって下がり、赤い点を付ける。2 cm より低い所（ドアのしきいなど）は今までどおり通る。`/cliff_status` の `reason` は「前に盛り上がり」、センサーごとに `bump`。ダッシュボードの段差カードは「盛り上がり」と「-20 以下・+20 以上で段差」を出す。

## [1.29.4] - 2026-10-24

### Fixed
- 回るときにがくがくした。その場旋回で測ると、出力 6〜15 % で 0.34〜1.31 rad/s（IMU）回り、指令（0.15 rad/s）の約 9 倍の速さだった。Nav2 の 90° の向きかえで 25° 回りすぎ、パトロールの見回し（4 回）でくり返していた。`motor_driver_node.max_angular_speed` を 1.0 → 10.8（出力 100 % で回る速さ、測った傾き）にして、指令どおりの速さで回る。その場で回るときは、回り出さない弱い出力の分（`rotate_min_duty` 0.03。4 % では回らなかった）を足す。
- `dashboard_node` / `drive_mode_node` の `max_angular_speed` を 1.0 → 4.0（出力 15 % で 0.6 rad/s、1 秒に約 34°。今までの本当の速さ 1.3 rad/s の約半分）。`heading_kp` / `heading_kd` / `heading_max_correction` は、同じ強さになるよう 10.8 倍（2.7 / 0.54 / 0.54）。

### Added
- 4 輪の出力に加減速をつける（`motor_driver_node.accel_limit` 0.5 / `decel_limit` 1.5 [出力/秒]）。出力 15 % まで、上げるのは 0.3 秒、下げるのは 0.1 秒。向きが変わるときは、先に 0 まで下げる。`/cmd_vel` が途絶えたときは、今までどおりすぐ止める。

## [1.29.3] - 2026-10-24

### Changed
- ラズパイの 5V の不足は、車が走っているとき（`/cmd_vel` に動く指令が出ているときと、止めてから 3 秒）だけ数える。止まっているとき（SSH での作業など）の不足は数えない。CPU カードの「電源状態」は、止まっていて直近 10 分に不足がなければ「止まっているので見ていません」（灰色）。スタックちゃんは「走っているときの 3 秒以上」と言う。7 セグの `LoU` も同じ。

## [1.29.2] - 2026-10-24

### Fixed
- パトロールが「自動指令が途絶えたため停止」で止まった。v1.28.1 の抜け出しの状態を、autonomy_node の状態の送信が古い名前（`phase`）で読んでいて、抜け出しを始めた所で autonomy_node が落ちていた（v1.28.1 の抜け出しは、一度も動いていなかった）。
- 段差から下がっているあいだ、Nav2 の行き先があると「行き先へ」と「段差から後退」が 0.1 秒ごとに入れかわっていた（動く指令は「下がる」のままだが、ログと状態がばたつく）。下がる・回るのあいだは「行き先へ」にしない。
- スタックちゃん: パトロール中と地図作り中は、30 秒だまっても「じゃあ、またね。」と言わず、居眠りもしない（だまって呼びかけ待ちにもどる）。

## [1.29.1] - 2026-10-24

### Fixed
- ラズパイの電源の表示: 起動はむりをするので、ラズパイの起動から 2 分と、ダッシュボードの再起動から 2 分は、5V の不足を見ない（画面は灰色の「起動中」。回数にも数えない。スタックちゃん・7 セグの `LoU` も出さない）。
- 5V の不足は、1 秒ごとに見て 3 回（約 3 秒）つづいたときだけ数える（1 秒だけの不足は数えない）。
- 「5V が足りません」（赤）が出っぱなしになっていた。一度立つと消えない印（hwmon の `in0_lcrit_alarm`、get_throttled の「起動後にあった」）を「今足りない」として見ていたため。今は get_throttled の「今」の印だけを見る。CPU カードの「電源状態」も同じ数え方にする（「スロットリング」「起動後に低電圧発生」の印は使わない）。

## [1.29.0] - 2026-10-23

### Added
- パトロールで止まって見たとき、AI HAT+（YOLO）が見つけた物（人のほか。点数 0.5 以上）を、場所といっしょに覚える（`route.found`。同じ名前の物は 1.5 m 以内なら 1 つ、40 まで）。パトロールの結果にも残る。
- スタックちゃんが、パトロールのあいだ、見つけた物（「見る所 1 の近くで、椅子とテレビを見つけたよ」）と、自分の動き（「見る所 2へ行くよ」「見る所 2に着いたよ。まわりを見るね」「うしろへ下がって、抜け出すよ」「ホームへもどるよ」）を話す。終わりのまとめで、見つけた物の名前も言う。ミニコン/パソコン、ローカル/ネットのどれでも話す。
- パトロールのあいだは、いつもの自動運転の実況（「前に進みます」など）を止める（声が重ならないように）。

## [1.28.1] - 2026-10-23

### Fixed
- Nav2 で向かっているとき、車輪が回らない（前へ 0.045 m/s を出しても 4 分動かない）と、「前へ少し（20 秒）→ 90° 回る」を同じようにくり返して、抜け出せなかった。Nav2 のときも、車輪で数えた位置が 5 秒で 4 cm も動かなければ抜け出す。1 回に 1 つ、回ごとに方法を変える（1 回目 うしろへ約 12 cm・2 回目 横にずれる・3 回目 反対へ 60° 回る。うしろ・横は LiDAR・段差センサー・段差の印であいているときだけ）。3 回してもだめなら、その行き先はやめる（パトロールは、2 分待たずにとばして次へ）。
- パトロールの「見る所」が、段差の印（赤い点）から 14 cm の所に置かれて、つまった。赤い点から 60 cm 以上はなし、升の中で壁から 60・50・40 cm はなれていられる所をえらぶ（通れる所は今までどおり 25 cm で見る）。
- ホームに着いた向きが 45° くらいずれた。Nav2 の向きの許し（`yaw_goal_tolerance`）を 0.5（29°）→ 0.15（9°）にし、着いて 15° よりずれていたら、その場で回って合わせなおす（2 回まで）。
- 地図の × で「× の所をホームにする」ときの向きを、「車から × への向き」から「今の車の向き」にする（最初に「ここをホームにする」で決めたときと同じ）。

## [1.28.0] - 2026-10-23

### Added
- スタックちゃんの画面のふきだしに、運転のようすを出す: 「手動運転中」（手動で動かしているあいだ）・「自動運転中」・「〇〇へ移動中」（緑の点・ホーム）。手動で 5 秒止まると「止まっています」。パトロール・地図作りは今までどおり。ミニコン/パソコン、ローカル/ネットのどれでも同じ（bridge の `drive_banner()`）。

## [1.27.0] - 2026-10-23

### Added
- ダッシュボードのミニコンのカードに「ローカル」「ネット」ボタン（`POST /api/stackchan/mode?to=local|net` → bridge の `POST /mode`）。声の「ネットにして」「ローカルにして」と同じに切りかえる（聞きまちがいでネットにできないときに使う）。

## [1.26.1] - 2026-10-23

### Fixed
- スタックちゃん: 「ネットにして」が「レッドにして」と聞きまちがわれて、色の話になっていた。「レッド・ベッド・メット・ネッツにして」もネットへの切りかえにする。

## [1.26.0] - 2026-10-23

### Added
- スタックちゃん: 地図作り（「新しい地図を作る」）のあいだも、顔を青にして、画面のふきだしに「地図作り中 はし 3へ 見た 2」を出し、「はし 3へ行くよ」「とばすよ」「スタートにもどるよ」、LiDAR の注意、終わりのまとめを話す。ミニコン / パソコン、ネット / ローカルのどれでも。「止まって」で地図作りをやめる。地図作りのあいだは自動運転の実況をしない。

## [1.25.1] - 2026-10-23

### Changed
- 地図をクリックしてばってん（×）を付けてから「ここをホームにする」を押すと、その × の所をホームにする（ボタンの字が「× の所をホームにする」になる）。向きは車から × へ向かう向き。× がないときは今までどおり今の車の位置と向き。`POST /api/home {action: set, x, y, yaw_deg}` で場所を指定できる。

## [1.25.0] - 2026-10-23

### Added
- ホームポジション。ダッシュボードの「ホーム」の行の「ここをホームにする」か、スタックちゃんに「ここをホームにして」で、今の車の位置と向きをホームにする。地図ごとに保存した地図の `<id>.json` の `home` に書き、地図を読みこむともどる。地図にはオレンジの丸に H で出す。
- 「ホームへもどる」ボタンと、スタックちゃんの「ホームにもどって」「ホームに帰って」。Nav2 でホームの位置と向きへもどり、ふさがっていればまわり道をさがす（緑の点と同じく 3 回まで）。ほかを回っているときは、それをやめてもどる。着いたらスタックちゃんが「ホームに着いたよ」。
- `POST /api/home {action: set|go|cancel|clear}`、`/api/status` の `slam.home`。

### Changed
- パトロールの最後は、ホームがあればホームへもどる（なければ今までどおり、パトロールを始めた所）。

## [1.24.2] - 2026-10-23

### Fixed
- 「地図を保存」で付けた名前が使われず、地図の名前が `/home/super/AI-CAR_ws/maps/map` のようなファイルの場所になっていた（「使っている地図」で名前が分からない）。`save_map` が、名前の変数に .pgm / .yaml のファイルの場所を上書きしていた。v1.20.0 から

## [1.24.1] - 2026-10-23

### Changed
- 地図作りの最後に、スタートへもどるときは「出力」20 %（`MAP_HOME_SPEED_PERCENT`）にする（ユーザーの希望）。「はし」を回るあいだは今までどおり 10 %。終わったら元の出力にもどす
- 段差の印（赤い点）を手で置くとき、すぐ横に 2 個目を置くと 1 個目が消えた（30 cm 以内のクリックは「消す」だった）。点の上 10 cm 以内のクリックだけ消し、それより外なら置く（同じ所の 2 重は 5 cm まで）

### Fixed
- パトロールが、となりの部屋（通路・台所）に行かず、スタートにももどらなかった
  - 「見る所」は壁・不明から 0.35 m はなれた所だけに置いていた。幅 70 cm のドア口・1 m の通路では通れる所が残らず、見る所は部屋の中の 5 か所だけだった（x −0.9〜1.6 m）。`PATROL_CLEAR_M` を 0.25 m にした。さっきの地図では、見る所が 10 か所になり、x 5.3 m（となりの部屋）まで置く
  - 見る所を回ったあと、最後に「スタート」（パトロールを始めた所）へもどる。スタートでは見ない（写真・向きを変えない）
- ダッシュボードから始めたパトロールで、スタックちゃんの画面に「パトロール中 3/14」が出なかった（声の「パトロールして」のときだけ出していた）。ブリッジが 1 秒ごとに `/api/status` の `route` を見て、パトロールが動いていれば、声のときと同じ表示・顔・首ふり・報告をする。スタックちゃんが切れても、車のパトロールは止めない
- 地図作りで、せまい通路を通るときに尻を振った。`drive_mode_node` が「出力」の上限で、前後の速さと回る速さを別々に切っていたため。出力 10 % では前後 0.03 m/s・回る 0.1 rad/s が上限で、Nav2 の 0.15 m/s・0.1 rad/s は 0.03 m/s・0.1 rad/s になり、Nav2 の道より 5 倍きつく曲がっていた（曲がりぐあい 0.67 → 3.3 /m）。前後・左右・回る速さを同じ割合で落として、曲がりぐあいを変えないようにした（0.03 m/s・0.02 rad/s）

## [1.24.0] - 2026-10-23

### Added
- LiDAR のよごれチェック。地図作りで通路が細い線にしか出ず、調べると LiDAR はどの方向も 1.4〜1.8 m より遠くが見えていなかった（前と後ろ 2 m の段ボール箱も見えない。壁の電源 4.98 V・`scan_mode: Standard` でも同じ）。回る所のレンズを直接ふくと、返る点 約 450 → 569 / 720、いちばん遠い点 3.8 m にもどった
  - `dashboard_node`: 3 秒のスキャンで「返る点の割合」と「いちばん遠い点」をはかり、`/api/status` の `lidar` に出す。65% より少ないか 2.5 m より遠くが 1 点も見えないと「よごれ」とみる（`LIDAR_MIN_RATIO`・`LIDAR_FAR_M`）
  - 「新しい地図を作る」「パトロール」は、よごれのときは走り出さず「LiDAR のレンズをふいてください」を返す。走っているあいだ 30 秒続けて悪いと `route.lidar_warn` に出す（止めはしない）
  - ダッシュボードの LiDAR のカードに「見え方 79%・3.8 m」（悪いと赤で「レンズをふいて」）。地図作りの行にも出す
  - `stackchan_bridge`: 「探して」は、よごれのときは走らずに「LiDAR のレンズをふいてね」と言う。パトロール中に `lidar_warn` が出たら 1 回言う

## [1.23.6] - 2026-10-23

### Fixed
- 地図作りモードで、部屋のすみの同じ「はし」（x −2.61 y −1.53）へ 18 回（はし 12〜29）着いてはまた向かった。着いても物のかげで見えない所が残り、車の所からは「はし」なし → v1.23.5 のスタートからえらびなおしで、また同じ所がえらばれていた。着いた「はし」は `_seen` に入れて、そこから 0.6 m 以内は行き先にしない。スタートからえらびなおすときも、今の車のまわり 0.6 m はえらばない。床の地図（115×84 マス）で、その所をのぞくと、次の「はし」が同じ所にならないことを確かめた

## [1.23.5] - 2026-10-23

### Fixed
- 地図作りモードで、ドア口の「はし」（右前 30 cm のハンガーラックで LiDAR の安全停止）を 120 秒でとばすと、ほかに行ける「はし」がなくなり、通路・台所・玄関を見ないままスタートにもどった。行ける「はし」がなくなったら、スタートにもどる前に、とばした「はし」へもう一度だけ行ってみる（段差でとばした所は行かない）
- 車がせまい所（物の横）にいて、その場所から「はし」への道が出せないときは、スタートから「はし」をえらぶ。床の地図（135×67 マス）で、はし 8 の所からは「はし」なし → スタートからだとドア口（x 2.28 m）がえらばれることを確かめた

## [1.23.4] - 2026-10-23

### Fixed
- 地図作りモードで、玄関の段差の前から段差の奥（土間）へ向かいつづけた（約 80 秒、段差センサーで下がって回るのを 9 回）。LiDAR は段差の上から土間の床も見るので、地図ではそこも「行ける所」になっていた。段差センサーが反応したら（段差の印がふえたら）その「はし」はすぐとばす。「はし」をえらぶとき、段差の印のまわり `MAP_CLIFF_M` 0.5 m は通れない所とみて、印から 0.6 m 以内は行き先にしない（`frontier_goal(block=…)`）

## [1.23.3] - 2026-10-23

### Fixed
- 地図作りモードが、部屋の出口（ドア口 約 70 cm）の手前でもどってしまい、となりの通路（1 m）へ行かなかった。「はし」をえらぶときに壁からはなす `MAP_CLEAR_M` を 0.30 → 0.20 m にした（車の幅 33 cm）。床の 1 回目の地図で、通れる所がドア口の手前 x 2.42 m → 通路の奥 x 4.27 m まで広がり、はし 6 の所からドア口の先（x 2.57 m）が次の行き先になることを確かめた

## [1.23.2] - 2026-10-22

### Fixed
- 地図作りモードが、北をはかったあと走り出さずに「まだ見ていない所がない」で終わっていた。作り始めの地図は LiDAR の線のあいだがほとんど「見ていない」マスなので、`frontier_goal()` が「見ていない所から 0.30 m はなれた所」を通れる所にすると、車のまわりに通れる所が残らなかった。壁（占有マス）からだけ 0.30 m はなれるようにし、「はし」は見ていないマスのとなりにした（Nav2 は `allow_unknown: true`）。ラズパイの実際の地図（45×66 マス）で、0.52 m 先の「はし」が選ばれることを確かめた
- 最初から「はし」が見つからないときは「終わり」ではなく「失敗（車のまわりがせまい？）」と出す

## [1.23.1] - 2026-10-22

### Fixed
- ダッシュボードが開かない（v1.22.0 から）: `renderPlaces()` で `const key` を 2 回書いていて、ページの JS 全体が `SyntaxError: Identifier 'key' has already been declared` で動かなかった。パトロールの方を `pk` にした

## [1.23.0] - 2026-10-22

### Added
- 地図作りモード: 「新しい地図を作る」で今の地図を消し、10 秒止まって北をはかってから、車が自分で「まだ見ていない所のはし」を Nav2 で回って地図を作る（`POST /api/slam/mapping {action: go|cancel|north, deg}`）。はしは `patrol.frontier_goal()`（行ける所で、壁・不明から 0.3 m はなれ、不明のすぐ手前のかたまりのうち道のりがいちばん近い所）。もうなければスタートにもどって終わる（1 周して地図のずれを直す）。行けないはしはとばす。出力は 10% まで、15 分まで、はし 40 か所まで。「止まって」・手動・段差・LiDAR の止めは今までどおり。ようすは `/api/status` の `route`（`kind: explore`, `phase`）
- 北: 止まっているとき（始めの 10 秒と、はしに着いたあと 2 秒）、補正した磁気の向き（`mag.heading_deg`、磁気が「乱れ」でないときだけ）と地図の上の車の向き、偏角（`north_declination_deg: -7.3`、熊本）から、地図の上の北の向きをはかり、まん中の値を使う。地図といっしょに保存し、読みこむと元にもどる（`/api/status` の `slam.north`: deg・n・spread・adjust）。ダッシュボードの「北 −1°」「北 ＋1°」で手で直せる
- ダッシュボードの地図（SLAM のカード・「地図をえらぶ」の絵）を、北が分かれば北を上にして出し、右上に方位（N・E・S・W）を出す
- 地図のマス（5 cm）と slam_toolbox の設定は変えていない。まだ床では試していない

## [1.22.0] - 2026-10-22

### Added
- パトロール（Level 3）: 「パトロールして」かダッシュボードの「パトロールする」で、今の地図の全部を回って異常を見る。地図の通れる所（壁・不明から 0.35 m 以上はなれて、車から行ける所）を 1.5 m の升に分けて升ごとに「見る所」を 1 つ置き、緑の点もいっしょに、いちばん近い所から順＋2-opt で道のりが短くなる順に回る（最大 25 か所。多ければ升を大きくする）。新しい `ai_car_web/patrol.py`（ROS なしの計算）
- 見る所ごとに止まって、その場で 90° ずつ 4 回向きを変え、1.5 秒待ってから写真を 1 枚とって見る:
  - A. 人: AI HAT+ の YOLO（/obstacle_status の detections の「人」）。距離と向きから地図の上の場所を出す
  - C. 床の物: LiDAR の点のうち、保存した地図では空きだった所（壁から 2 マス以上はなれた所、2.5 m まで）に当たった点のかたまり。2 回以上見えた物だけ（LiDAR の高さの物だけ）
  - D. 新しい段差: パトロールのあいだに増えた段差の印（赤丸）
- 行けない所は、まわり道を 3 回までさがし（v1.21.1 と同じ）、それでもだめなら、とばして次へ（`skipped`）。1 か所 120 秒、全体 15 分でやめる。「止まって」・手動・段差・LiDAR の止めは今までどおり
- 結果は `~/patrols/<日時>/report.json` と写真（最新 10 回）。`GET /api/patrol`（結果）・`GET /api/patrol/plan`（回る所だけ。走らない）・`GET /api/patrol/<id>/<n>.jpg`・`POST /api/patrol {action: go|cancel}`。ようすは `/api/status` の `route`（`kind: patrol`, `look`, `anomalies`, `skipped`）
- ダッシュボード: 地図に見る所（青い点、見た所はうすく）と異常（黄色の四角）。「回る所を見る」「パトロールする」「やめる」と、前の結果（異常の場所と写真のリンク）
- スタックちゃん: 「パトロールして」「見回りして」。パトロールのあいだ顔の色をオレンジにし、画面のふきだしに「パトロール中 3/14 異常 1」を出す。見ているあいだ首を左右にふる。異常を見つけたらその場で（「見る所 2 の近くに、人がいるよ。」）、5 か所ごとに（「5 か所見たよ。あと 9 か所。」）、終わりに異常のまとめを話す
- まだ床では試していない。B（ふだんの写真とくらべる）は次の版

## [1.21.1] - 2026-10-23

### Changed
- 緑の点を回るとき、とちゅうでふさがって進めなくなっても（Nav2 の aborted）すぐには止めない。2 秒止まって、今いる所から道を考えなおして向かう（まわり道、1 つの点で 3 回まで。スタックちゃんが「ふさがっているから、まわり道をさがすね。」）。Nav2 が「道がない」（エラー 204・206・208）と言うか、3 回でも着かなければ、今までどおりそこで止まって手動にもどる。`/api/status` の `route.retries`
- 点に着いたときの向きを、次の点の方にする（最後の点は来た向き）。点ごとにその場で回りなおさない。道は今までどおり NavFn（Dijkstra）が地図の上でいちばん短い道を考える（壁から 0.3 m までは少し遠回りしてはなれる）

## [1.21.0] - 2026-10-23

### Added
- 地図の緑の点（名前つきの場所、例: 台所・玄関）。ダッシュボードの SLAM のカードで「緑の点」にチェックを入れて地図をクリックするか、「今の車の所に置く」で置いて名前を入れる（緑の点をクリックで消す。同じ名前は動かす）。点は地図ごとに `<id>.json` の `places` に保存し、地図をえらぶ画面にも出す。`GET/POST /api/places`
- 緑の点を書いた順に回る。「順に回る」の欄（一覧の名前を押すと足せる）か、スタックちゃんに「台所、玄関の順で移動して」「台所に行って」と話す。点ごとに Nav2 の `go` を送り、着いたら 2 秒止まって次へ。最後に着いたら止まって手動にもどる。行けない点（Nav2 の aborted・道なし・3 分で着かない）があれば、次へ行かずにそこで止まって手動にもどる。停止・手動・「止まって」でもやめる。知らない名前があれば走らない。`POST /api/route`、`/api/status` の `route`
- スタックちゃんに「ここを台所として覚えて」と話すと、今の車の所に緑の点を置く。回っているあいだ「台所に着いたよ。」「全部回ったから、止まるね。」「玄関に行けないから、止まったよ。」と話す

## [1.20.2] - 2026-10-23

### Changed
- 「電源の配線（バッテリー）」の図の箱に、端子の形を足した。各部品の「入」（青）と「出」（オレンジ）に、USB-C / USB-A のオス・メス、丸プラグ 5.5×2.5 mm（中が＋）、DC ジャック、端子台（ねじ）、基板のはんだの穴、スイッチの足を書く。`architecture.yaml` の `power_wiring.systems[].parts[]` に `in` / `out`（` / ` で改行）
## [1.20.1] - 2026-10-23

### Changed
- プロジェクト説明の「ハードウェア構成」に「電源の配線（バッテリー）」を足した。ラズパイ側（バッテリー 1 → USB スイッチ → PD トリガーケーブル 12V → DROK 5.2V → USB-A → USB-C → Pi 5）とモーター側（バッテリー 2 → USB スイッチ → PD トリガーケーブル 12V → Motor HAT の端子台 → M1〜M4）を別の図にし、つなぎ目ごとに端子の形（オス・メス、丸プラグの大きさ）・電圧・注意を表にした。CC（合図の線）も切るスイッチの予定（基板 A → 6 ピンスイッチ → 基板 B、VBUS・GND は直結）も点線の図で出す。中身は `architecture.yaml` の `hardware.power_wiring`
## [1.20.0] - 2026-10-23

### Added
- 地図に名前を付けて、部屋ごとに保存・選べるようにした。「地図を保存」で名前（例: アパート）を聞き、slam_toolbox の地図データ（`maps/slam_YYYYmmdd_HHMMSS.posegraph` / `.data`）に、`.json`（名前・車の位置と向き・段差の印・地図の大きさ）、`.png`（地図の絵）、`.jpg`（そのときのカメラの写真）を付けて残す。同じ名前は上書きし、ほかの名前の地図は消さない（前は、前の地図データを消していた）
- SLAM のカードに「地図をえらぶ」。保存した地図の一覧と、地図の絵に段差の印（赤丸）と車を置く所・向き（オレンジの矢印）、保存したときのカメラの写真を出す。「この地図で始める」で `/slam_toolbox/deserialize_map`（`START_AT_GIVEN_POSE`）で読みこみ、段差の印をその地図のものに入れかえる。走行中は読みこまない。名前を変える・消す・新しい地図を作る（地図をクリア）もできる。ダッシュボードを開いたとき、まだ地図を選んでいなければ 1 回だけ自動で開く
- API: `GET /api/slam/maps`、`GET /api/slam/maps/{id}/map.png`・`/photo.jpg`、`POST /api/slam/maps/load`・`/rename`・`/delete`、`POST /api/slam/save` に `name`

### Changed
- `slam_load_on_start` を `false` にした。起動したときは地図を読みこまず、ダッシュボードで選ぶ（`true` なら前と同じに、最後に使った地図を自動で読みこむ）
- いま使っていた地図（slam_20261022_043543）は「アパート」という名前にした

## [1.19.4] - 2026-10-23

### Fixed
- 解説動画で、1 文字の「値」を「ね」、Raspberry Pi を「パイ」と読んでいた。読み上げ文を「あたい」「ラズパイ」に直して、18 本を作り直した（動画は git に入れていない。ラズパイの `~/AI-CAR_ws/videos/`）

### Added
- `docs/VIDEO_GUIDE.md`: 解説動画の作り方と、読み上げのきまり（「値」→「あたい」、Raspberry Pi →「ラズパイ」、`.py` →「ドット・パイ」など）

## [1.19.3] - 2026-10-22

### Fixed
- スタックちゃんの「前に切れた理由」（AXP2101 の 0x21）は、読むだけで消していなかった。前の記録が残って同じに見えているのかを確かめるため、`stackchan-power-reason.patch` で読んだあとに 0x20・0x21 へ 0xFF → 0x00 を書いて消そうとし、残った値を `power.off_after_clear` に入れるようにした。橋わたしは「記録を消した」/「記録が消せなかった（0x..）」と記録する。2026-10-22 17:33 に入れたところ、0x20（中の電圧が下がった（DCDC））が残った。書いても消せない記録だと分かった
- 橋わたしの「起動のしかた」が、ESP32 の番号 11 以上（USB で起動し直した など）を「番号 11」と出していた。ESP-IDF 5.5 の 16 種類ぜんぶを日本語にした

## [1.19.2] - 2026-10-22

### Fixed
- 解説動画を開くと音量 100% で始まり、大きすぎた。開くたびに音量 20%（`player.volume = 0.2`）で始めるようにした（プログラム一覧・概要・システム構成・ハードウェア構成タブの動画すべて。動画の中の音量つまみで変えられる）

## [1.19.1] - 2026-10-22

### Fixed
- 説明の「Level 2 自律走行（Nav2）… 床ではまだ走らせていない」が古かった。v1.10〜v1.11 で床で試走して直しているので、「床で試走して、まだ行っていない所を回る探索に使っている」に直した（`architecture.yaml` の概要・次回作業、PROJECT_STATUS の現在作業中・未実装機能・次回作業）

## [1.19.0] - 2026-10-22

### Changed
- 物さがしは名前を言わなくてよくした。「覚えて」でカメラのまん中の物を覚え、物を動かしてから「探して」で最後に覚えた物を探す（見つけたら「見つけました」）。`object_finder` は `name` が空なら「覚えた物」で保存し、`objects.json` の `_last` に最後に覚えた物を残す。名前つき（「これは〇〇、覚えて」「〇〇を探して」）も使える

## [1.18.1] - 2026-10-22

### Changed
- AI HAT+ の YOLOv8m をまた動かす（`hef_path: /home/super/AI-CAR_ws/models/yolov8m.hef`）。カメラの絵に物の名前（テレビ・ボトルなど）を出すだけで、`living_guard: false` のまま（人・犬・猫で減速・停止はしない）

## [1.18.0] - 2026-10-22

### Added
- 声で覚えた物を探す（`jetson/object_finder`、`jetson-finder.service`）。NanoOWL の「画像で探す」で、カメラのまん中に置いた物の見た目を名前といっしょに覚える（場所は覚えない）。「〇〇を探して」で自動走行で部屋を回り、点 0.9 以上が 3 回中 2 回なら車を止めて、スタックちゃんが「〇〇を発見しました」と言う。5 分で見つからなければ止めて「見つかりませんでした」
- `stackchan_bridge`: 「これは〇〇、覚えて」「〇〇を探して」（`find_command`・`register_object`・`search_car`、`--finder-url`）。探すあいだも「止まって」で止まる

### Fixed
- `stackchan_bridge`: 声の「止まって」で `/api/stop` を GET で呼んでいて 405 になっていた。POST にした

## [1.17.1] - 2026-10-22

### Changed
- ユーザーの判断で、v1.17.0 の「人・犬・猫で早めにゆっくり・止まる」をやめた（`living_guard: false`、`hef_path: ""` で YOLO も止める）。AI HAT+ はまた何も動かさない。`drive_mode_node` の自動のときの減速（`living.enabled` が true のときだけ効く）は残してあるが、今は働かない

## [1.17.0] - 2026-10-22

### Added
- AI HAT+ で YOLOv8m をまた動かし（`hef_path: "/home/super/AI-CAR_ws/models/yolov8m.hef"`、`inference_rate` 15 → 10）、人・犬・猫・鳥を見つけたら早めにゆっくり・止まる `living_guard` を true にした（カメラの画面の中央半分に写り、LiDAR の距離が 1.5 m 以内で減速、0.6 m 以内で停止）。自動のときも減速が効くように、`drive_mode_node` が `/obstacle_status` の `living` が「減速」なら前進を半分にする（手動はこれまでどおり `speed_scale`）。実機（10/22、車は止めたまま）: perception_node は 1 コアの約 27 %（AI なし）→ 37 %（10 回/秒、実際 8.8 回/秒）、推論 約 32 ms。15 回/秒は約 45 %（実際 12.7 回/秒）。YOLOv8s も CPU は同じだった

## [1.16.0] - 2026-10-21

### Removed
- 使っていない 1 眼の奥行きの AI（SC-Depth v3）を消した。`ai_car_web/mono_depth.py`、`perception_node` の `/stereo/depth_status`・`/stereo/depth/compressed` を出す処理・低い障害物の判定（`stereo_*`・`mono_*` のパラメータ、`/obstacle_status` の `stereo`）・どこからも届かない `/stereo/depth_grid` の受け取り、`dashboard_node` の 2 つのトピックの受け取り・`stereo_depth`・`GET /api/camera/depth_stream`、ダッシュボードのカメラカードの「1眼の距離」の行・「距離の画像」ボタン・カメラ映像の低い物の印。`dashboard.yaml`・`architecture.yaml`（トピック・パラメータ・API・プログラム一覧）・README・PROJECT_STATUS・HARDWARE_BOM からも消した。`model_gops` は YOLOv8m の 78.9 にした

## [1.15.0] - 2026-10-21

### Added
- スタックちゃんが切れた理由を記録する。`firmware/stackchan-power-reason.patch`（stay-on のあと）で、起動のたびに電源の IC（AXP2101）の「前に入った理由（0x20）・前に切れた理由（0x21）」と ESP32 の起動のしかた（`esp_reset_reason`）を読み、`self.get_device_status` の `power` に入れる。橋わたし（stackchan_bridge）は電池の記録といっしょに、変わったときだけ「前に切れた理由: 電圧が下がった（VSYS）…」と日本語で記録する

## [1.14.2] - 2026-10-21

### Fixed
- 起動して保存した地図を読みこんだあと、段差の印（赤い点）が autonomy_node に届かず 0 個になることがあった（起動直後で、送った知らせを受け取る側がまだつながっていない）。印が autonomy_node の印に入るまで、2 秒ごとに送りなおす（最大 30 回）

## [1.14.1] - 2026-10-21

### Fixed
- 解説動画の「全画面」ボタンの記号（⛶）が、日本語フォントだけの環境で □ に化けるので、文字だけにする

## [1.14.0] - 2026-10-21

### Added
- プロジェクト説明の「概要」「システム構成」「ハードウェア構成」タブの右上に「▶ 解説動画」ボタンを出す。`architecture.yaml` の `overview` / `system` / `hardware` に `video: <名前>_yukkuri.mp4` を書き、ラズパイの `videos/` にファイルがあるときだけ出る（プログラム一覧と同じしくみ。ほかのタブも `video:` を書けば出る）。動画は霊夢と魔理沙のゆっくり解説 3 本
- 解説動画の画面に「⛶ 全画面」ボタンを足す（プログラム一覧の動画もふくめ全部）。押すと動画が画面いっぱいになり、もう一度押すか Esc でもどる

## [1.13.1] - 2026-10-21

### Changed
- プログラム一覧の全 49 本に解説動画を付けた（`video: <名前>_yukkuri.mp4`）。霊夢と魔理沙が会話する「ゆっくり解説」で、コードを画面に出して説明する（声は AquesTalk、絵は nicotalk のゆっくりキャラ素材。どちらも個人の非営利利用のみ）。`perception_node` も同じ形の版（`perception_node_yukkuri.mp4`）に入れかえた。動画はラズパイの `videos/` に置く（git には入れない）。ファイルがない行にはボタンが出ない

## [1.13.0] - 2026-10-21

### Added
- プロジェクト説明の「プログラム一覧」に「動画」の列を足した。`architecture.yaml` の `programs` に `video: <ファイル名>` を書き、そのファイルがラズパイの `videos/`（ワークスペースの直下、git には入れない）にあると「▶ 動画」ボタンが出る。押すと画面の中で再生する（`/videos/…` で配る。とばし見できる）。まずは `perception_node` の解説動画（`perception_node_kaisetsu.mp4`、9 分 53 秒）を試しに付けた

## [1.12.3] - 2026-10-21

### Changed
- スタックちゃんのファーム（`stackchan-stay-on.patch`、新しい）: 使わない時間で画面を消す（300 秒）・電源を切る（600 秒）を、USB があってもなくてもしない（`ShouldEnablePowerSave()` が いつも false、`OnShutdownRequest` は `PowerOff()` を呼ばずログだけ）。電源ボタンで切ったときだけ消える。2026/10/21 05:22 に切れたとき、15 分後の電池は 100%（充電中）で、電池が空になったのではなかった
- `jetson/stackchan_bridge/README.md`: ファームの作り方を StackChan `036eade` に固定（2026/10/20 の v1.6.0 では `xiaozhi-fallback-pc.patch`・`stackchan-camera-follow-server.patch` が通らない）。`StackChan/firmware/` の中の `git apply` は `main/…` のパッチを黙って飛ばすので、`patch -p1 <` にした

## [1.12.2] - 2026-10-21

### Added
- スタックちゃんの bridge: 5 分ごとに `self.get_device_status` で電池の量（%）と充電中かを聞いて、記録（「電池: 80%（充電中）」）と `/status` の `battery` に出す。Jetson の USB につないだまま電池がへって電源が切れていないかを見るため（2026/10/21 05:22:53、実況をしゃべっている途中で電源が切れた）

## [1.12.1] - 2026-10-21

### Changed
- `perception_node`: 1 眼の奥行きの AI（SC-Depth v3）を止めた（`mono_depth_hef: ""`）。減速・停止には使っておらず（`mono_depth_guard: false`）、表示だけなのに、1 枚 54 ms（JPEG をほどく・小さくする・奥行きの計算・色の画像）を 1 秒に約 5 回、CPU でしていた。車を止めて 60 秒ずつ測ると、`perception_node` 48% → 21%、ラズパイ全体 242% → 212%（400% のうち）。止めているとき、カメラカードの「1眼の距離」は「-」または「止まっている」になる。使うときは `mono_depth_hef` に `/home/super/AI-CAR_ws/models/scdepthv3.hef` を入れる

## [1.12.0] - 2026-10-20

### Added
- 保存した地図を、ダッシュボードの再起動・電源の入れ直しのあとも使う。「地図を保存」（`POST /api/slam/save`）で、今までの地図の絵（.pgm / .yaml）に加えて、slam_toolbox の地図データ（`/slam_toolbox/serialize_map` → `maps/slam_YYYYmmdd_HHMMSS.posegraph` / `.data`）と、`maps/slam_latest.json`（そのときの車の位置 = 最後の `/pose` に、そのあとの `/odom` の動きを足したもの・段差の印）を書く。前の地図データは消す
- dashboard_node は起動して `/map` が来たら 1 回だけ、`/slam_toolbox/deserialize_map`（`START_AT_GIVEN_POSE`、保存したときの車の位置）で読みこみ、段差の印を `/cliff_marks_edit` で autonomy_node に戻す。slam_toolbox は最初のスキャンを近くの地図と照合して位置を直すので、車は保存したときと同じ所・向き（だいたい 20 cm・20° 以内）に置いて起動する。`slam_load_on_start: false` で無効。SLAM のカードに「起動時の地図」を出す

## [1.11.7] - 2026-10-19

### Fixed
- slam_toolbox: `transform_timeout` 0.2 → 0.5 s。地図で選んだ行き先へ Nav2 で走ると、10 秒で 6 回「Lookup would require extrapolation into the future」（RPP の `transformPose`）／「Transform data too old when converting from map to odom」で止まった（エラー 102）。slam_toolbox は map→odom の時刻を `transform_timeout` だけ先にして出すが、止まっていても先にしている分は平均 0.10 s（0.03〜0.17 s）しか残っていなかった。走っているとラズパイが重く、さらに 0.03〜0.34 s 足りなくなる。v1.11.2 の Nav2 `transform_tolerance` 0.5 s は、この「未来の時刻」のときには効かない

## [1.11.6] - 2026-10-19

### Fixed
- ダッシュボードの地図: Nav2 の道（緑の線）と行き先（×）が、行き先をやめた（`canceled`「段差の印に近づいた」など）・着いた・行けなかったあとも出たままだった。`nav.state` が `planning` / `planned` / `sending` / `active` のときだけ出す。地図で選んだだけの行き先（`navPick`）は今までどおり出す

## [1.11.5] - 2026-10-19

### Fixed
- `perception_node`: せまい通路で、前（`front_angle_deg` 60° の中）に LiDAR の反射が 1 点もない（通路の先が遠い・黒い・ガラス）と、`front` が None になって「LiDAR データなし」（unknown）になり、自動が止まって入れなくなっていた（05:52〜05:53 に 3 回）。そのときも左右の壁（0.37〜0.41 m）は見えていた
  - LiDAR が動いているかは、scan が 1.5 秒以内で、反射が `scan_min_points`（100）点以上あるかで見る
  - 前に反射がないときは `slow`（「前に LiDAR の反射なし」）にする。`move` のすき間も出すので、`drive_mode_node` の最終段ガードはふつうに働く

## [1.11.4] - 2026-10-19

### Changed
- Nav2（RPP）: v1.11.3 の試走（22:38:36〜22:38:59）のとき、せまい通路（左右とも約 30 cm）を Nav2 で走っていて、車が左右にゆれた（尻振り）。0.5 秒ごとの記録を見ると、47 回中 23 回、向きが左右に入れかわっていた（1 回で 15〜35°、回る速さの平均は 39°/秒）。ふつうの前進のときは、入れかわりは 0 回で、回る速さは 5°/秒だった。また、controller は 10 Hz の予定だったが、4.3 Hz しか出ていなかった
  - `lookahead_dist` 0.4 → 0.6 m（`min` 0.25 → 0.45、`max` 0.6 → 0.8）
  - `rotate_to_heading_angular_vel` 0.6 → 0.5 rad/s
  - `controller_frequency` 10 → 5 Hz（出せる回数に合わせて、計算の間かくをそろえる）
- `autonomy_node`: Nav2 から来た回る速さを、上限 `nav_max_angular`（0.5 rad/s）までにしてから中継する

## [1.11.3] - 2026-10-19

### Fixed
- `autonomy_node`: v1.11.2 の試走（22:27:45）で、まだ行っていない所へ Nav2 で向かっている途中に、前の段差センサーが反応した。そのあと約 1 秒、behavior が「行き先へ」と「段差から後退・旋回・段差で動けない」のあいだを 0.1 秒ごとに入れかわった。Nav2 は段差の印を知らないので、段差のほうへ進もうとしていた。前に段差を見つけたら、向かっていた「はし」をやめて行けなかった所に入れ（`frontier_retry_sec`）、ふつうの「段差から下がって回る」だけをする

## [1.11.2] - 2026-10-19

### Fixed
- `nav2.yaml`: v1.11.1 の試走で、まだ行っていない所へ 3 回向かったが、3 回とも Nav2 が `TF_ERROR`（102）でやめた。`controller_server` が「Lookup would require extrapolation into the future」「Transform data too old when converting from map to odom」を出していた。走っているあいだはラズパイが重く、slam_toolbox の map → odom が 0.2 秒より遅れる。`transform_tolerance` を 0.2 → 0.5 秒にした（RPP の controller と、もう 1 か所）

## [1.11.1] - 2026-10-19

### Fixed
- `autonomy_node`: v1.11.0 の試走（ドアを開けて約 12 分。行ったマス 74）で、まだ行っていない所へ 3 回向かったが、3 回とも Nav2 が行けなかった。エラーは 208（道が見つからない）×2 と 102。行き先のうち 2 回は x -4.26, y -0.9 の 0.1 m 以内で、まわりの空きから行けないすき間の向こうだった（300 秒たって、またえらんだ）。車の所から、壁から `frontier_clear_m` 以上はなれた空きだけを 4 近傍でたどって行ける所だけを、行き先にする（`_reachable`）。行けなかった所は 1800 秒えらばない（`frontier_retry_sec` 300 → 1800）
- 今の地図で調べた: 行ったマスがないときは、ほかの部屋（x -5.31, y -0.05）をえらぶ。今の試走で行ったマスを入れると、行ける所はもう全部、通った所から 0.75 m 以内なので、行き先はなし（ふつうの走行のまま）

## [1.11.0] - 2026-10-19

### Added
- `autonomy_node`: まだ行っていない所へ Nav2 で行く（`frontier_*`）。v1.10.0 の試走で、小さい部屋を出たあと 5 分以上、右の部屋（約 2 × 2 m）の中をまわっていた（行ったマスの数が 28 → 30 しか増えない）。その場で見える向きから選ぶだけでは、角の向こうの遠い所は選べない。新しいマスに `frontier_stale_sec`（30 秒）入らなかったら、行き先を 1 つ決めて `navigate_to_pose` で向かう。行き先の候補は 2 つ: SLAM の地図（`/map`）の空きと不明のさかい（「はし」）と、LiDAR で見えていても通ったマスから `frontier_visited_m` より遠い空き。どちらも壁から `frontier_clear_m` 以上、段差の印から `cliff_avoid_m` + 0.2 m 以上の所だけで、その中のいちばん近い所を選ぶ。着いた・行けなかった・`frontier_timeout_sec` たった・段差の印の `cliff_avoid_m` 以内に近づいたら、ふつうの走行にもどる。行けなかった所は `frontier_retry_sec` えらばない。`/autonomy_status` に `frontier`・`frontier_goals`
- 今の地図で調べた: 壁から 0.25 m 以上の空き（1,724 マス）のうち、v1.10.0 の試走で通った所から 0.75 m より遠いのは 19 マスだけだった。左上の白い所は、家具のあいだがせまくて車が入れない。残っている「はし」は 1 か所（x -4.26, y -0.9）。ドアを開けて地図が広がると、そこへも行く

## [1.10.1] - 2026-10-19

### Fixed
- v1.10.0 の試走（約 8 分）で、AUTO が「LiDAR データなし」で 5 回止まった（`perception_node` の LiDAR の判定が 1.5 秒より古くなった）。止まる前に、slam_toolbox が「queue is full」で LiDAR を捨てていた。止まっていないときは、/scan は 7 Hz で来ていて、`/obstacle_status` も 0.2 秒ごとに出ていた。走っているときにラズパイが重くなるのが原因とみる（load average 約 9、`perception_node` 82%）。表示だけに使っている 1 眼の奥行きの AI を `mono_depth_rate` 15 → 5 Hz にした
- `perception_node` を `respawn=True` にした（ほかのノードと同じ。ダッシュボードを再起動しないで、`perception_node` だけ入れかえられる。ダッシュボードを再起動すると SLAM の地図が消えるため）
- `/obstacle_status` に `scan_age`（LiDAR の判定の古さ 秒）を足した。次に止まったら、どこでおくれたかを調べるため

## [1.10.0] - 2026-10-19

### Added
- `autonomy_node`: 細い通路の入口を探す（`explore_via`）。v1.9.2 の試走でも、左下の小さい部屋の出口（幅 約 0.70 m、長さ 約 1 m、部屋から 40° ななめ）の前で、まっすぐ 1 m 進める向きがなくて部屋にもどっていた。まっすぐ `explore_min_free` 進めない向きでも、入口の手前（前の物の `stop_distance` 手前、`explore_via_min_m` 以上）まで進み、そこから ±`explore_via_deg`（60°）のどれかに車の幅で 1 m 以上進めれば、曲がる先の候補にする（重み＝2 本の道の長さ × 2 本の道のマスの「まだ行っていない」度合いの 2 乗。段差の印は 2 本とも見る）。選んだら、その向きまで回ったあと `explore_via_sec`（10 秒）は向きを選びなおさず、入口の手前までまっすぐ進む。そこで止まって曲がる先を選ぶと、通路の向きが見える。`/autonomy_status` に `explore_via`
- 今の地図で車を動かして試した（5 分 × 10 回、部屋のまん中から）。部屋から最初に出るまでの時間: 中央値 44 秒 → 9 秒（10 回中 9 秒で出たのは 3 回 → 7 回）。部屋にいた時間: 平均 41% → 26%

## [1.9.2] - 2026-10-19

### Fixed
- `autonomy_node`: v1.9.1 の試走で、左下の小さい部屋（約 1.5 × 1.2 m）に入ったあと、約 2 分出られずに回っていた（行ったマスが 36 から増えない）。出口の通路は、車の幅の帯で 1 m 以上進める向きが 10〜15° の幅しかない。曲がる先を 15° ごとに調べていたので、出口の向きが候補の間に入って見えなかった。`explore_step_deg` を 5° に、曲がる先まで回るのをやめる `explore_reach_deg` を 5° にした。前 15° 以内を候補にしないのは `explore_min_turn_deg` に分けた
- 同じ部屋で、出口よりも、すぐ横の 1.1 m の行き止まりが選ばれやすかった（壁ぎわのマスは車が入れないので、ずっと「まだ行っていない」ままになる）。「まだ行っていない度合い」は、行ける所（前の物の `stop_distance` 手前）までのマスだけで数える。この部屋の記録から作ったデータで、出口の前で出口を選ぶ割合は 14〜19% → 30〜54%（ほかの向きの重みは出口の約 1/25）
- 前の試走で、右の部屋の入口（ドアのレールのみぞ）に前の段差センサーで段差の印ができ、入口がふさがった。印は手で消した。手で押したときと自動でまっすぐこえたときは、みぞは -1.1 cm・レールは +0.8 cm で、段差（-2.0 cm）にはならなかった

## [1.9.1] - 2026-10-19

### Fixed
- `autonomy_node`: 玄関で落ちて、車のまん中に段差の印を置いた。その上に車を戻すと、どの向きでも「前に段差」とみて、約 30 秒その場で回りつづけた（360° 以上）。車の前のはし（0.2 m）より手前の印は、前の段差とみない（`_cliff_ahead`）。その場の旋回で `turn_max_deg`（400°）回っても出口がなければ、`stuck` で止まる
- 前が 0.8 m くらいのとき、減速と前進が 0.1〜0.5 秒ごとに入れかわった（40 分で 71 回）。減速に入るたびに曲がる向きを選びなおしたので、あっちこっちへ向きを変えた。減速から前進にもどるのは `slow_distance + slow_hysteresis_m`（0.95 m）より空いてから。`slow_keep_sec`（3 秒）以内にまた減速したら、前と同じ向きに曲がる

## [1.9.0] - 2026-10-18

### Added
- ダッシュボードの SLAM 地図で、段差の印を手で置ける・消せる。「段差の印」にチェックを入れて地図をクリックすると、そこに印を置く。赤い点（0.3 m 以内）をクリックすると消す。横の段差センサーがないので、玄関など横から落ちやすい所は、走らせる前に印を置いておく（`POST /api/cliff_marks` → `/cliff_marks_edit` → `autonomy_node`。保存と使い方は自動の印と同じ）

## [1.8.1] - 2026-10-18

### Changed
- `autonomy_node`: v1.8.0 の試走で、玄関のふちにそって進み、その場で左へ回っている（1.2 秒で 44°）ときに、車の横から落ちた。前の段差センサーは前がふちにそった向きだったので「床あり」のままで、段差の印はできなかった（`tilted` で 1.2 秒後に止まった）。`tilted` で止まったときも、その所（車のまん中）を段差の印にして、同じ地図のあいだは 2 回目から近づかないようにした。横の段差を前もって見るには、横向きの段差センサーが必要

## [1.8.0] - 2026-10-18

### Added
- `autonomy_node`: v1.7.1 の走行中に、左の部屋の奥の段差から車が落ちた（そのあと roll 18°）。`/imu/data` の roll / pitch が AUTO に入ったときより `tilt_stop_deg`（15°）以上、`tilt_hold_sec`（0.5 秒）つづいたら、行動 `tilted`（停止・かたむいた）で止まる。AUTO に入り直すまで動かない
- `autonomy_node`: 前の段差センサーが反応した所（車の 0.2 m 前）を、SLAM の地図（map。`/pose` と `/odom` から map → odom を出す）の上で覚える（最大 50 か所、0.15 m 以内は 1 つ）。`cliff_file` に保存し、今の slam_toolbox が動きはじめてから保存したものだけ読む（地図は slam_toolbox の起動ごとに作り直すため）。ダッシュボードの「地図クリア」で消える（`/cliff_marks_clear`）
- `autonomy_node`: 覚えた段差は、まっすぐ前の車の幅の帯にあれば前の障害物と同じにみて、その手前で曲がる。360° の曲がる先は、段差の `cliff_avoid_m`（0.4 m）以内を通る向きを選ばない。横には段差センサーがないので、まん中へ寄る横移動・抜け出しの横移動も、段差のほうへはしない（玄関の段差から横に落ちたため）
- ダッシュボードの SLAM 地図に、段差の所を赤い点で出す
- `/autonomy_status` に `cliff_marks`（地図の上の段差の所）・`cliff_points`（覚えた段差の数）・`tilt_deg`（AUTO に入ったときからのかたむき）

### Fixed
- `autonomy_node`: 落ちたあと「動けない → 抜け出し」を 10 秒おきに 6 回くりかえしていた。抜け出しの回数を「30 秒以内のものだけ」数えていたので、10 秒おきだと 3 回目までにしかならず、止まらなかった。抜け出しのあと `unstick_window` 秒のあいだに動けないことがなければ数えなおす、にした（10 秒おきなら 3 回抜け出して 4 回目で止まる）

## [1.7.1] - 2026-10-18

### Changed
- `autonomy_node`: v1.7.0 の記録（自動 4 分 20 秒）で、右の部屋から左の部屋へ 1 回は行けたが、最後の約 2 分は右の部屋の上のほうで同じような輪をかいていた。「まだ行っていない所」を、曲がる先の 1 m 先の 1 マスだけで見ていたため。曲がる先の向きの 0.5 m 〜 3 m 先（進める所まで）のマスを全部見て、「まだ行っていない度合い」（1 / (1 + 入った回数) の平均、0〜1）を出し、重みを「進める距離 × その 2 乗」にした。何度も通った向きは、ずっと選ばれにくい
- `autonomy_node`: 360° の「進める距離」の計算を numpy にして軽くした（v1.7.0 は 24 向き × 720 点を Python でくりかえしていて、CPU を約 18% 使っていた）。記録の最後に、ラズパイが忙しいときに LiDAR のデータが 1.5 秒こなくて、安全のため自動が止まっていた
- 作った 2 部屋（部屋・通路・部屋）で 10 分走らせたとき（乱数 3 通り）、部屋のあいだを行き来した回数は 1 / 1 / 1 → 2 / 3 / 1

## [1.7.0] - 2026-10-18

### Added
- `autonomy_node`: 曲がる先を、左右の 2 つからではなく、まわり 360° を 15° ごと（`explore_step_deg`）に調べて選ぶ。車の幅で 1 m（`explore_min_free`）以上まっすぐ進める向きを候補にし、「遠くまで空いている × まだ行っていない」ほど選ばれやすいランダムで 1 つ選ぶ。行った所は /odom の 0.5 m マス（`explore_cell`）に入った回数で覚える。選んだ向きまで（あと 10° まで、最大 8 秒）回ってから進む。v1.6.1 では左右の向きはランダムになったが、前が少し空いたらすぐ回るのをやめていたので、せまい部屋の中を同じように回りつづけていた。/odom がないとき・候補がないときは v1.6.1 と同じ。`/autonomy_status` に `explore_target_deg`・`visited_cells`
- 作った部屋（4 × 3 m、中に箱）で 10 分走らせたとき、通ったマスは 44 マス中 34〜44 → 44（3 回とも全部）

## [1.6.1] - 2026-10-18

### Changed
- `autonomy_node`: せまい所（まわりが 2 m 以内）で、同じ所をくるくる回っていた。記録では 3 分で、左へ曲がる → 前へ 5 秒、をくりかえしていた。左右の両方が `random_side_distance` 0.4 m より空いているとき・左右の空きの差が 0.1 m 未満のとき（壁に正面から近づいたなど）は、曲がる向き（減速中に曲がりはじめる向き・止まって回る向き・抜け出しの向き）をランダムに選ぶ。旋回は 0〜`turn_random_sec` 0.8 秒ランダムに長くして、毎回少しちがう向きへ出る

## [1.6.0] - 2026-10-18

### Added
- `autonomy_node`: 動けないときの抜け出し。回ろうとして、下の物に乗り上げてタイヤは回るのに動けなかった（段差とみて下がろうとしたまま 15 秒動けなかった）。動く指令なのに `stuck_sec` 3 秒、LiDAR の距離が 4 cm も・向き（`/odom` の yaw、IMU）が 10° も変わらなければ、下がる（1.5 秒。下がっていて動けなかったときは前へ）→ 空いている横へずれる（1.5 秒）→ 反対へ 60° 回る、で抜け出す。30 秒に 3 回抜け出してもだめなら止まる（`stuck`、AUTO に入り直すまで）。`/autonomy_status` に `unstick` を足した
- `autonomy_node`: 障害物の近くまで行って止まってから回るのではなく、減速の帯（0.8 m → 0.35 m）に入ったら空いている側を 1 回だけ決め、近づくほど強くその側へ曲がる（`pre_turn_gain` 0.5、止まる直前で 0.3 rad/s）。止まって回るときも同じ向きへ回る。曲がっているあいだは、まん中へ寄る横の動きは出さない
- スタックちゃんの実況: 抜け出しを始めたとき「動けません。抜け出します。」、あきらめたとき「抜け出せません。止まります。」

## [1.5.0] - 2026-10-18

### Changed
- `autonomy_node`: ドア（幅 約 1 m）を通るとき、お尻を大きく左右に振っていたのを直した。減速中は、前の左右（±30°）の近いほうから離れるように ±0.18 rad/s で回っていて、ドアの両わきの柱で向きが入れかわり、19 秒で 25 回、左右に回っていた（自動の出力 15% では前に 4.5 cm/s しか進まないので、回る動きが大きく見えた）
  - 前の近さ（減速・旋回・旋回をやめる）は、車の幅の帯（`path_half_width` 0.20 m）の中の点だけで見る。帯の外のドアの柱では減速・旋回しない
  - 減速中の回る動きをやめた。かわりに、左右の両方が `center_range` 0.5 m より近いとき（ドア・廊下）、向きを変えずに横へずれて（`linear.y`、最大 `center_speed` 0.04 m/s）まん中を通る
  - `/autonomy_status` の `sectors` に `path`（帯の中の前の距離）・`side_left`・`side_right`（車の横の物までの距離）を足した

## [1.4.1] - 2026-10-18

### Fixed
- `encoder_odom_node`: 車輪が 1 カウントも動いていないあいだは、IMU の yaw が変わっても回っていないとみる（`imu_still_gate`）。v1.4.0 では、起動のあと IMU の yaw が磁気の向きへ寄っていく分（止めたままで約 1 分に約 -10°）が `/odom` に入っていた

## [1.4.0] - 2026-10-18

### Added
- `encoder_odom_node`: 回った向きを IMU（`/imu/data`、ジャイロ＋磁気）の yaw の変わった分から取るようにした（`yaw_source: imu`）。進んだ距離は今までどおり車輪から。メカナムのローラーはその場回転ですべる（車輪の向きは `yaw_scale` 1.42 で合わせていた）ので、`/odom`・SLAM の回った向きがずれにくくなる。IMU が 0.5 秒来ない（`imu_timeout`）・1 回で 4 rad/s を超えてとんだ（`imu_max_rate`、起動のとき磁気で合わせたとき）ときは、車輪にもどす

## [1.3.3] - 2026-10-18

### Fixed
- `imu_node`: 起動したときの yaw は 0 なので、`mag_gain` 0.05 の Mahony だけだと、磁北の向き（この置き場所で約 166°）に寄るまで約 2 分かかっていた（そのあいだ、止まっていても yaw が 1 秒に最大 2° 動く）。磁気が使えるようになった最初の 1 回は、傾きを直した磁気の向きに yaw を合わせる（`_align_yaw_to_mag`）

## [1.3.2] - 2026-10-18

### Changed
- IMU の磁気の補正をした（床で 743° まわして、ずれ x 48 / y 3 µT、強さ 40.3 µT、ゆれ 0.6 µT で「よい」）ので、`mag_gain` を 0 → 0.05 にして、磁気で yaw を直すようにした（yaw 0 = 磁北。磁気が「乱れ」のときは使わない）

## [1.3.1] - 2026-10-18

### Fixed
- IMU を USB スイッチの受けの上の台へ移したので、軸の設定を `axis_map_config: 0x21`・`axis_map_sign: 0x04` にした（基板の x が左・y が後ろ）。LiDAR が回っていても磁気のゆれは ±25 µT → 0.7 µT
- スタックちゃんのファーム（`stackchan-no-shutdown-on-usb.patch`）: 電池の表示を読む `GetBatteryLevel()` も、USB がささっているときは省電力タイマーを入れないようにした（ここだけ `power_save_timer_->SetEnabled(discharging)` を直接呼んでいた）

## [1.3.0] - 2026-10-18

### Changed
- スタックちゃんの声を文字にする所をまちがえにくくした。whisper-server（Jetson・パソコン）に Silero VAD（`--vad -vm models/ggml-silero-v5.1.2.bin`）を入れて、人の声の所だけを文字にする。記録では 3 日で 199 回のうち 23 回が 15 秒まで区切れず、音楽などが混ざっていた
- 雑音でよく出る「ご視聴ありがとうございました」を声でないとみなす（3 日で 6 回）。合図の聞きまちがい「ゲットにして」「ヘッドにして」→ネット、「ロータルにして」→ローカルも受けつける

## [1.2.1] - 2026-10-18

### Fixed
- スタックちゃんが、Jetson の USB につないでいても 10 分で電源が切れていた。Jetson の USB の電気だけでは足りず、電池も少し使う（discharging）ので、純正のファームが「電池で動いている」と思って、何もしない 600 秒（`idle_sec`）で切っていた。`jetson/stackchan_bridge/firmware/stackchan-no-shutdown-on-usb.patch` で、USB がささっているときは自分で電源を切らないようにした（「Power Saving」の「Allow auto power off while charging」を入にしたときだけ切る）

## [1.2.0] - 2026-10-18

### Changed
- 開発日記を速くした。1 件ずつ SQLite の DB（`~/.ros/ai_car_dev_diary.sqlite`、`diary_db`）にためて、新しい版が入ったら増えた分だけ足す（今までは版が変わるたび・再起動のたびに全部作り直して約 3.3 秒）。ダッシュボードの起動時にも裏で DB を合わせる
- `GET /api/dev_diary` は `days`（既定 7）・`before`（この日付より前）・`tag`（分類）で 7 日ずつ返す。画面は新しい 7 日分を出し、「もっと見る」で前の 7 日を足す。分類のタブも DB で絞る

## [1.1.1] - 2026-10-18

### Changed
- 3D: IMU の台を、ふたの上（LiDAR のヘッドの約 10 mm 下）から USB スイッチの受けの上（`sw_holder.stl`、ヘッドの中心から約 128 mm）へ移した。LiDAR のモーターの磁気のゆれから離すため。ふた（`lid.stl`）の台はなくした（今のふたはそのまま使える）。基板の向きが 90° 変わるので、付け直したら IMU の軸の設定を合わせ直す

## [1.1.0] - 2026-10-18

### Added
- IMU の磁気の補正: ダッシュボードの IMU のカードの「補正」を押して、30 秒のあいだ床でゆっくり 1〜2 回まわすと、`imu_node` が x / y のずれと倍率を求めて `~/.ros/bno055_mag_calibration.json` に保存する（`/imu/mag_calibrate`、`POST /api/imu/mag_calibrate`）。`/imu/mag` は補正をかけて 1 秒平均（`mag_average_s`）にした
- 磁気のゆれ（1 秒のあいだの強さのばらつき）と「よい / 乱れ / 未補正」を `/imu/mag_status` とカードに出す
- `mag_gain` を 0 より大きくすると、磁気が「よい」ときだけ磁気で yaw を直す（Mahony）。いまは 0（IMU が LiDAR の約 10 mm 下にあり、LiDAR が回ると磁気が 40〜126 µT でゆれるため。止めると ±1.5 µT）

## [1.0.0] - 2026-10-17

### Added
- バージョンを付けた（はじめは 1.0.0）。番号は `src/ai_car_web/package.xml` の `<version>` が元で、`setup.py` もそこから読む。ダッシュボードの上の段（題名の横）・プロジェクト説明の「概要」・PDF の表紙に「v1.0.0（公開日・git の版）」を出す。`GET /api/version` でも返す

### Fixed
- プロジェクト説明の PDF で、黒い字が暗い背景に重なって読めなかった所を直した: 3D 印刷の部品カード（`.p3dpart`）・GPIO の表の番号・プログラム一覧のファイル名のリンク・電源の色の字（5V / 3V3）

### Changed
- 落下防止センサーの画面の単位を cm → mm にした（前・後・しきい値。しきい値は -20 mm 以下で段差）。ノードが出す値（`height_cm`）は変えていない
- GPIO の表と Motor HAT の 3V3 / GND の表の「VL53L1X 前 / 後」を「落下防止センサー VL53L1X 前 / 後」にした
- 落下防止センサーを付け直したので、床の高さの基準（平らな床までの距離）を測り直した: 前 0.088 → 0.087 m、後ろ 0.085 → 0.082 m（20 秒・各 405 回の中央。`dashboard.yaml` と `cliff_node.py` の初期値）
- 組立図のカメラのフラットケーブル（茶色）の形を写真に合わせた: 折り返しを基板の下の端から 2 → 10 mm 下に（`wfpc_loop`）、板を越えたあと板のうしろで 20 mm 上へ立ち上がる（`wfpc_rise`）。経路は約 24 → 29 cm（30 cm のケーブルで残り約 1 cm）
- 組立図のカメラのフラットケーブルの通り道（`wfpc_pts`）を実物に合わせた: 下の端子から出て折り返し、板と基板の裏の間を上へ回して板の上を越える（経路は約 21 → 24 cm。30 cm のケーブルのまま）。組み立ての説明も「端子を上」→「端子を下」に直した
- カメラ（Camera Module 3 Wide）の位置を実物に合わせた: 実物はフラットケーブルの端子を下にして付けているので、設計（`wcam_fpc_down`）でも基板を上下逆にし、レンズの中心を天板から 40.4 → 28.1 mm（床から 0.112 → 0.100 m）にした。板の穴・印刷する部品（STL）は変わらない。URDF の `camera_h` と `mono_camera_height_m` も 0.100 m に、README の「映像をソフトで 180° 回す」を消した
- 上面カバー（`cover.stl`）: 前の壁のカメラの切り欠きの上にあった窓（`wcam_win()` の四角）をやめて壁にした。カメラの所は、幅 40 mm・壁の下の端から 40.4 mm までの切り欠きだけになる
- 上面カバー（`cover.stl`）: 中の柱（ふたの前後の縁をはさむリブ 4 本）を取った。前の壁はカメラの窓の下を、カメラの中心から左右 20 mm（幅 40 mm）で壁の下の端から窓の真ん中の高さ（40.4 mm）まで切り欠いた（実物のカメラが窓より下に見えたため。窓の下の飾りのスリット 2 本はこの中に入るので消した）。後ろの壁の下に線の出口の切り欠き（X 66〜90 mm・高さ 21 mm まで）を足した
- 前に物があって 360° の見張りが「止める」（`/obstacle_status` の level が stop）でも、自動に入れるようにした。入ると `autonomy_node` が空いている側へ回り、最終段のガードはその向きの動きだけ止める（前は「前方に障害物」で切替を断っていた。10/17、前 0.30 m で 4 回断られた）

### Docs
- 落下防止センサー（VL53L1X）を前後とも正規の位置に固定したので、床の上の距離を前 0.086〜0.090 m・後ろ 0.084〜0.085 m に書き直した（HARDWARE_BOM・PROJECT_STATUS）
- 機能の開発がひと区切りしたので、README・PROJECT_STATUS・HARDWARE_BOM・プロジェクト説明（`architecture.yaml`）・`gpio_pins.yaml`・`jetson/owl_detector/README.md` を今の main と実機に合わせた: 前後の VL53L1X は配線済み（「未配線」を消した）、YOLOv8m は `hef_path` を空にして止めていて AI HAT+ は SC-Depth v3 に使う、カメラは Camera Module 3 Wide、ゲームパッドは F710、Motor HAT とエンコーダーの配線は実配線（「暫定値」を消した、1 回転 1,408 カウント）、電源は PD 12V → DROK → USB-A の 1 本と Motor HAT の 12V、USB スイッチ 2 個・Jetson・スタックちゃん・パソコンを BOM に足した。README にノードの表・Jetson のサービスの表、`/drive_output`・`/motor_status` を足し、`use_seg_display` の既定（false）・`dashboard_node` の出す先（`/cmd_vel_manual`）・プロジェクト説明のタブ数（9）を直した。`architecture.yaml` の「LiDAR の横オフセットを直す」（URDF の `laser_y` 0.008 で直っている）を消し、`cliff_node` の `front_wired` / `rear_wired` を設定の表に足した。PROJECT_STATUS に 2026/10/17 の確かめ（VL53L1X・IMU・後ろ右のエンコーダー・ラズパイ / Jetson の記録）を足した

### Added
- ダッシュボードの SLAM の地図に「地図をクリア」ボタンを足した。押すと確かめてから、行き先をやめて slam_toolbox の `/slam_toolbox/reset` を呼び、地図を消して今いる所から作り直す（`POST /api/slam/clear`、`dashboard_node` の `slam_reset_service`）。保存した地図（`~/AI-CAR_ws/maps`）は消えない
- Level 2 自律走行（Nav2）: ラズパイに `ros-jazzy-navigation2` を入れ、`nav2.launch.py`・`config/nav2.yaml`（Regulated Pure Pursuit・NavFn・回る / 下がる / 待つ、車体の形 前後 ±0.133 m・左 0.198 m・右 0.127 m）を足した。`dashboard.launch.py` の `use_nav2`（既定 true）で、SLAM が active になる 40 秒後に起動する。地図と自己位置は slam_toolbox。ダッシュボードの地図をクリックすると道（緑の線）と行き先（赤の ×）を出し（車は動かない）、「ここへ行く」で自動にして向かう、「やめる」でやめる（`POST /api/nav` → `/nav_goal`）。`autonomy_node` は Nav2 の速度（`/cmd_vel_nav`）を AUTO のあいだだけ `/cmd_vel_auto` へ中継し、段差から離れる動きを先にする。着いた・行けない・やめたら止まって待ち、AUTO を抜けるか 5 秒たっても自動に入らないと行き先をやめる。`/autonomy_status` に `nav`（state・goal・path・残りの距離）を出す。実機（10/17、車は動かさず）: 4 つのノードが active、行き先 3 つで道を作れた（1.5〜3.1 m）。Nav2 の 5 プロセスで CPU 約 30 %（1 コア分）・メモリ約 250 MB
- スタックちゃんの自動運転の実況: 自動運転＆ミニコン＆ローカルのとき、`stackchan_bridge` が 1 秒ごとにダッシュボードを見て、動きが変わったら（前に進みます・前方障害物あり・段差発見 など）、同じ動きが続くと 6 秒ごとに様子を話す（`--no-car-talk` で止める）
- 「出力」の初めの値を 25 → 15 %（`output_percent`・`default_output`・画面のつまみ）
- 360° の見張りを、安全な向きなら動けるようにした: 動く向きのすき間は両どなりの向きを使わず、いちばん近い 5° の向きだけで見る（後ろに下がるとき、少し右にかたむいただけで、右にくっついた物で止まっていた）。ななめが止まっても、前後・横の空いている分だけ動く。車体の横にある物を「前にある」と数えていたのも直した。その場の回転は、角の円ではなく、左・右それぞれ 1° ずつ回して箱に点が入るか見て（`turn_center_m`・`turn_stop_deg` 5°、`turn_stop_gap` はやめた）、当たる向きだけ止める。`/obstacle_status` の `move.turn_gap` は `turn_free_deg {left, right}` になった。「出力」の初めの値を 50 → 25 %（`output_percent`・`default_output`）
- 360° の見張り: `drive_mode_node` の `obstacle_guard` が、前進だけでなく後退・横・ななめ・その場の回転でも、LiDAR で動く向きに物が近ければその動きを止める（車体の端から 0.25 m `move_stop_gap`、回ると角が当たる 0.03 m `turn_stop_gap`）。手動（ボタン・ゲームパッド・声）は 0.7 m（`move_slow_gap`）以内で半分の速さ。すき間は `perception_node` が車体の箱 `body_box_m` を 5° ごとの向きへ動かして求め、`/obstacle_status` の `move` に出す。止めた理由は `/drive_mode` の `guard`（ダッシュボードの運転モードの下に「障害物で止めた: …」、スタックちゃんの声の走行も「後ろ 0.20 m に物があるから、止まったよ。」）。LiDAR データなしのときは前進だけでなく前後左右の動きを止める。`dashboard_node` の前進だけの減速（`obstacle_guard`・`speed_scale`）は drive_mode_node へまとめた
- `motor_driver_node`: 旋回の指令が 0 で前後・左右に動くあいだ、IMU（`/imu/data`）の向きを動き始めの向きに保つように旋回を足す（`heading_hold` 既定 true、`heading_kp` 2.0・`heading_kd` 0.1・上限 0.3 rad/s）。手動の前進ボタン・ゲームパッド・自動走行のどれでも効く。IMU が 0.5 秒届かないときは足さない。`/motor_status` に `heading_hold`（ずれ deg・足した旋回）を出す。
- `motor_driver_node` の heading_hold で車が左右に大きく振れた（尻振り）ので弱くした: `heading_kp` 2.0 → 0.8・`heading_kd` 0.1 → 0.2・上限 0.3 → 0.15 rad/s、1° までのずれは直さない（`heading_deadband_deg`）。`heading_*` は実行中に `ros2 param set` で変えられる。
- heading_hold の強さを床で合わせた: `heading_kp` 0.8 → 0.25・`heading_kd` 0.2 → 0.05・上限 0.15 → 0.05 rad/s。旋回の指令 0.15 で車は約 1.3 rad/s 回り（約 9 倍）、前の強さでは 1 秒に約 3 回 ±5° ふれていた（回る速さの平均 0.9 rad/s）。新しい強さで 5 秒の前進・後退のずれは ±2° 以内、回る速さの平均 0.05〜0.29 rad/s。
- スタックちゃんに話して走る: `stackchan_bridge` が「前に 1 メートル進んで」「右に 90 度回って」「止まって」を聞き分け、ダッシュボードの `/api/cmd_vel` で動かす（進んだ量は odom、回った角度は IMU で見て止める。2 m・720°・10 秒まで、自動走行中は動かさない、「止まって」は呼びかけなしで `/api/stop`）。
- 配線詳細の「GPIO 40ピンヘッダー」の表の下に、Motor HAT の 3V3 power / Ground（各 6 本）の表を足した（番号・接続先・3V3 の色・GND の色・配線済みか・信号 / 備考）。エンコーダー M1〜M4（VCC 白・GND 黄、配線済み）と VL53L1X 前後（VIN 白・GND 黄、未配線）。`gpio_pins.yaml` の `hat_power` に書き、`/api/gpio` の `hat_power` で返す。部品の検索で一緒にしぼれる
- プロジェクト説明の「ソフトウェア構成」に「プログラム一覧」（動く所・名前・ファイル・役割・行数）を足した。`architecture.yaml` の `programs` にラズパイ・Jetson・パソコン・スタックちゃんのプログラム 47 こ（外部パッケージ 3 こをふくむ）を書き、行数は `/api/architecture` のたびに `dashboard_node` の `repo_dir` からファイルを数える（wc -l と同じ。リポジトリの外は数えない）。いちばん下に動く所ごとと全部の合計を出す。合計の行の左には、プログラムの本数（全部・外部パッケージの数・動く所ごと）も出す。名前をクリックすると、そのファイルの中身を行番号つきで重ねて出す（`GET /api/program?file=…`、一覧に登録したファイルだけ読む）
- ダッシュボードの IMU のカードに磁気（x / y / z・強さ µT・向き deg）を足した。`imu_node` の `operation_mode` を `0x07` AMG（生の値）にして `/imu/mag` を出し、向き（姿勢）は imu_node がジャイロ＋加速度で計算する（Mahony フィルター、止まっているあいだにジャイロのずれを引く）。IMU モード（`0x08`）では BNO055 の磁気センサーが止まっていて磁気を読めなかった。車の上は磁気が地磁気の 2〜3 倍あるので、磁気の向きは本当の北とずれる
- `imu_node`: BNO055 の補正（キャリブレーション）を保存して、次につないだときに書きもどす。BNO055 は電源が切れたりリセットされたりすると補正を忘れて 0 から始める。ジャイロ・加速度・磁気の補正が 3 になったら、補正値（`0x55`〜`0x6A` の 22 バイト）を CONFIG モードで読んで `calibration_file`（既定 `~/.ros/bno055_calibration.json`）に書き、`calibration_save_interval`（600 秒）ごとに書き直す。つないだときは NDOF に入る前に書きこむ。実機（10/13）: 止めた車で、LiDAR とラズパイのファンを止めても 40 秒で補正は 4 つとも 0 のまま（角速度のゆれ x 0.18・y 0.30・z 0.07 °/s）
- スタックちゃんのパソコンの声（VOICEVOX）を 5 人から 43 人にした。ダッシュボードの Jetson のカードの「声」は、ボタンをやめて、えらぶ欄（下に開く一覧）にした。番号は各キャラクターの最初のスタイル（ノーマル・ふつう など）。足した 38 人にも、名乗る名前・一人称・文の終わり・性格（`PC_PERSONAS`）を 1 人ずつ決めた（キャラクターの公式の設定とはちがうところがある）
- SLAM を `/odom` つきでふだんから動かす（`use_slam` 既定 true）。`slam_toolbox.yaml` の `minimum_travel_distance` / `minimum_travel_heading` を 0 → 0.2 m / 0.2 rad にした。
- エンコーダーのオドメトリ `encoder_odom_node` を追加。4 輪の A/B 相（`motor_hat.yaml` のピン）を libgpiod の両エッジで 4 逓倍に数え（ROS と取り合わないよう別プロセス）、メカナムの順運動学（x = (前左 + 前右 + 後左 + 後右) / 4、y = (−前左 + 前右 + 後左 − 後右) / 4、旋回 = (−前左 + 前右 − 後左 + 後右) / (4 × (0.11 + 0.12))）で `/odom` と odom → base_footprint の TF を 20 Hz で出す。1 回転 2,464 カウント（11 × 4 × 56）・半径 40.3 mm で 1 カウント 0.103 mm。`use_odom`（既定 true）。`use_slam:=true` のときは SLAM の固定の TF をやめて、この TF を使う。実機（10/12、タイヤを浮かせて前進 25 % を 1.5 秒）: x 0.263 m・y 0.006 m・向き 1.6°、4 輪のカウント 2,468〜2,655、CPU 約 8 %。後左は信号のゆれで読みとばしが多い（約 900 回）が、カウントは他の輪と同じくらい
- ダッシュボードの「出力」（10〜100 %）を、Web の操作だけでなくゲームパッドと自動走行の最大の速さにも使う。これまでは Web のボタンだけがブラウザの中で出力をかけ、ゲームパッド（`speed_scale` 0.5）と自動（巡航 0.15 m/s・旋回 0.6 rad/s）は出力と関係なく走っていた。出力は `POST /api/drive_output` で `dashboard_node` が持ち（初期値 `output_percent` 50、再起動で 50 に戻る）、`/drive_output`（Float32・transient local）で `drive_mode_node` へ送る。`drive_mode_node` はどのモードでも `|linear| ≤ 0.3 × 出力`・`|angular| ≤ 1.0 × 出力` に抑える（25 % なら 0.075 m/s・0.25 rad/s）。ゲームパッドは `speed_scale` 1.0 にして、倒しきり = 出力（RB も同じ）
- モーター制御ノード `motor_driver_node` を追加。これまで `/cmd_vel` を受けるノードがなく、ダッシュボードの「前進」などを押してもタイヤが回らなかった。`/cmd_vel` をメカナムの逆運動学（前左 = x − y − z、前右 = x + y + z、後左 = x + y − z、後右 = x − y + z、`max_linear_speed` 0.3 m/s・`max_angular_speed` 1.0 rad/s で 100 %）で 4 輪の出力にし、Motor HAT の PCA9685 を `/dev/i2c-1` から直接書いて回す（エンコーダーを使わないオープンループ）。M2・M4 は `motor_hat.yaml` の `reversed` で符号を反転。`/cmd_vel` が 0.5 秒届かないと止め、終了時も全部止める。`/motor_status` に 4 輪の出力を 5 Hz で出す。`use_motor`（既定 true）
- 1 眼の距離: 車の傾き（カメラの下向きの角度）を毎回出して、床の三角形の距離と高さに使う（`mono_auto_pitch`）。LiDAR が当たった物（0.3〜2 m）の、AI の値が LiDAR の所と 4 % 以内のまま下へ続く行の下のはし（床とのさかい目）を、カメラの高さ 11.2 cm と LiDAR の距離から出る行とくらべ、点ごとの差の中央値（最近 5 回）にする。AI は物の下のはしを床にとけこませるので、平らな床で出る -2.7° を引く（`mono_pitch_bias_deg`）。10 点より少ない・ばらつき 3° より大きいときは `mono_camera_pitch_deg`（0°）。`/stereo/depth_status` の `pitch`、ダッシュボードの「1眼の距離」のマウスの説明に出す。実機（10/12）: 平らな床で -0.5〜+0.3°。前輪の下に 7 mm を入れると -4.1〜-4.2°（映像の窓のずれ 26 px では -3.7°）。そのとき白い箱は、角度 0° のままだと 0.58 → 0.43 m（-26 %）と出たのが 0.60〜0.62 m（+3〜6 %）、袋は 0.41 → 0.30 m が 0.39 m。床の行の AI の値のかたむきから角度を出す方法は、7 mm でも +0.4° しか動かず使えなかった。LiDAR で AI の値を m に合わせる方法も、床で 2.1〜2.4 倍遠く出て使えなかった

### Changed
- 自動運転で前の落下防止センサーが段差を見たら、停止モードにせず、`autonomy_node` が `/odom` で 0.10 m 下がり（`cliff_backoff_m`）、LiDAR で空いている側へ 120° 回って（`cliff_turn_deg`）走行を続けるようにした。前後とも段差・`/odom` がないときはその場で止まる（`cliff_stuck`）。`drive_mode_node` は段差の向きの動きを 0 にする最終ガードはそのままで、AUTO に入るときだけ段差を理由に断る
- 落下防止センサーの段差の決まりを「測った距離が 0.15 m より遠い（床が約 4.5 cm 下がった所）」から「床を 0 cm とした高さが -2.0 cm 以下」にした（`cliff_height_cm` 2.0）。高さ = (平らな床の距離 - 測った距離) × cos 45°（`tilt_deg`）。平らな床の距離は前後で少しちがうので、正規の位置に固定したあとの実測で `front_floor_distance_m` 0.088 m・`rear_floor_distance_m` 0.085 m にした（`floor_distance_m`・`cliff_distance_m` は消した）。`/cliff_status` の各センサーに `height_cm`・`floor_distance_m`、全体に `tilt_deg`・`cliff_height_cm` を出す。ダッシュボードの落下防止センサーのカードは前・後・しきい値を cm（床 0.0）で出し、測った距離はマウスを乗せると出る
- 落下防止センサーの前（VL53L1X、0x30）も配線したので `cliff_node.front_wired` を true にした。false のままだと前のセンサーが XSHUT の引き上げで 0x29 で起き、同じ 0x29 の BNO055 が読めなくなって IMU が止まっていた（0x29 のモデル ID が VL53L1X の 0xEACC）
- 落下防止センサーの後ろ（VL53L1X、0x31）を配線したので `cliff_node.wired` を true、`front_wired: false`・`rear_wired: true` にした。`cliff_node` は配線したほうだけを起こし（未配線の側は `unwired`）、使う側の XSHUT をノードが動くあいだ L で握ったままにする（離すと基板の引き上げでセンサーが 0x29 で起き、同じ 0x29 の BNO055 が「CHIP_ID が不正」になる。つなぎ直しのときも離さない）
- 落下防止センサー（VL53L1X ×2）の配線色を決めた。前後とも VIN 白・GND 黄（Motor HAT のエンコーダーの電源と同じ）・SCL 灰・SDA 青・XSHUT 緑（前後で同じ色、XSHUT は前 pin 11・後 pin 13）。pin 3 は IMU と前後の青 3 本（IMU の SDA も白から青にそろえた）、pin 5 は灰 3 本を 3 又でまとめる。基板の 6 本のピンのうち GPIO1（INT）はつながない（`cliff_node` は使っていない）。`gpio_pins.yaml`・README の表に入れた
- `imu_node`: BNO055 の動作モードをパラメーター `operation_mode` にして、`dashboard.yaml` で IMU（`0x08`、ジャイロ＋加速度、磁気なし）にした。車の上では磁気が地磁気（約 46 µT）の 2〜3 倍（110〜150 µT）あり、止まっていても ±40 µT ゆれていて、NDOF ではジャイロの補正も 0 から進まなかった。実機（10/13）: 止めた車で NDOF は 35 秒 0 のまま、IMU モードはジャイロが 0.6 秒で 3。向き（yaw）は起動したときからの相対になる。補正値の保存は、IMU モードではジャイロ・加速度が 3 のとき（NDOF は磁気も 3 のとき）。OPR_MODE が `operation_mode` でなければ設定し直す
- SLAM の地図を細かくするため、`minimum_travel_distance` / `minimum_travel_heading` を 0.2 m / 0.2 rad → 0.1 m / 0.1 rad（約 6°）にした。地図に足すスキャンが約 2 倍になる。LiDAR は 1 回 720 点（0.5° おき）のうち約 85 % が有効

### Removed
- USB 2 眼カメラ（ELP 3D USB Camera）を今後使わないので、2 眼だけのものを消した: `stereo_camera_node`・`stereo_depth_node`・`stereo_calibrate`（`setup.py` の入口も）、キャリブレーションの資料と市松模様の PDF（`docs/calib`）、ダッシュボードの「撮影」の API（`POST /api/camera/calib_capture`）、`dashboard.launch.py` の `camera_type`・`use_stereo_depth`（カメラは `use_camera` で Camera Module 3 Wide の `camera_ros` だけ）、`dashboard.yaml` の `stereo_camera_node`・`stereo_depth_node` の設定、3D の 2 眼用の板・カバー（`cam_mount_stereo.stl`・`cover_stereo.stl`、`front_cam="stereo"`）。Camera Module 3 Wide 用の STL は形が変わらないことを確かめた（OpenSCAD で出し直して頂点が同じ）
- 1 眼の奥行きの AI（SC-Depth v3）が使う `/stereo/depth_status`・`/stereo/depth/compressed` と `stereo_guard` などの名前は、安全の判定を変えないようにそのまま残した。物の枠の距離のマス（`stereo_grid_topic`）は出すノードがないので空にした（物の枠の距離は今までどおり LiDAR）
- プロジェクト説明（`architecture.yaml`・`PROJECT_STATUS.md`・3D の README）とダッシュボードの「2眼の距離」の表示を、Camera Module 3 Wide と 1 眼の距離に直した

### Fixed
- `imu_node`: IMU の基板が x 後ろ・y 右（z 軸まわりに 180°）に付いていて、`/imu/data` の前後・左右が車とさかさまだった。BNO055 の軸の割り当て（`AXIS_MAP_CONFIG` 0x41・`AXIS_MAP_SIGN` 0x42）をパラメーター `axis_map_config` / `axis_map_sign` にして、`dashboard.yaml` で `0x24` / `0x06`（x・y の符号を反転）にした。加速度・角速度・向きのどれも imu_link（x 前・y 左・z 上）で出る
- `imu_node`: BNO055 が自分でリセットされて設定モード（OPR_MODE 0x00）にもどると、向きが 0 のまま出つづけていた。毎回 OPR_MODE を読み、NDOF でなければ設定し直す。
- スタックちゃんの会話の線（WebSocket）が切れたまま、電源を入れ直すまで会話できなくなることがあった（10/12 の 17:38・19:40）。ファームウェアに `xiaozhi-channel-watchdog.patch` を足した: 線が閉じた知らせなしに死んだ（120 秒何も来ない）まま「聞いている」状態なら 5 秒で閉じてつなぎ直す、つなぎ直しの時に「ひま」でなければ 1 秒ごとに待つ、1 分つながらなければ（画面をさわって止めたときも）つなぎ直し、3 分つながらなければ起動し直す、送りが固まって中の動き（1 秒ごとの時計）が 90 秒止まったら起動し直す。ミニコンへの TCP/8000 を 170 秒止めて試し、約 2 分でパソコンにつなぎ直し、戻すとミニコンに戻った。`stackchan_bridge` は「切れました」に WebSocket の閉じるコードと理由も書く
- ダッシュボードの「地図を保存」が失敗していた。`slam_toolbox` の `save_map` は `map_saver_cli` を別プロセスで起こし、`/map` を 2 秒しか待たないので、UDP だけの ROS 通信では見つける前に時間切れになっていた（`Failed to spin map subscription`）。`dashboard_node` が受けている最後の `/map` から、map_server の形（trinary・占有 ≥ 0.65・空き ≤ 0.196）の `.pgm` / `.yaml` を `map_save_dir` に直接書く。`slam_save_service` パラメーターは消した
- ダッシュボードの SLAM の地図が、車が止まると消えていた。`slam_toolbox` は動いてスキャンを足したときだけ `/pose` を出すので、`/pose` が 5 秒来ないと「途絶」にして地図を描かなかった。`/map`（2 秒ごと）が 5 秒以内に来ていれば動いているとみなし、最後の自己位置を出す。
- `/odom` の向きがその場回転で実際の約 0.7 倍だった（床で /odom 380° のとき実際 540°）。`encoder_odom_node` に `yaw_scale`（向きの変化の倍率）を足し、1.42 にした
- `/odom` の距離が実際の約 0.57 倍だった（床で 1.8 m 走って /odom 1.03 m、4 輪平均 約 10,000 カウント）。`counts_per_rev` を 2,464（11 × 4 × 56）から 1,408（11 × 4 × 32 相当）にした
- `encoder_odom_node` がエッジを約半分取りこぼし、床で前後 1 m 走ったのに `/odom` は 0.55 m だった（後左の読みとばし 8,526 回）。libgpiod v1 の Python は 1 本 16 個までしかエッジをためず、1 個ずつ読むのも遅いため。GPIO の v2 uAPI（`ioctl`）で 8 本を 1 つの要求にしてカーネルに 1,024 個までためさせ、48 バイトずつまとめて読むようにした。seqno の飛びを「取りこぼし」としてログに出す
- Motor HAT の出力故障（2026/09/25）: 同型品（Adafruit 2348）に交換し、M1〜M4 を 30% で回してモーターの向き（`reversed` どおり）とエンコーダー（1 秒で約 2,600〜2,800 カウント）を確認した。M2・M4 の Motor+/− と M3 の Encoder A の挿し間違いを直した。ソフト・配線表の変更なし

### Added
- スタックちゃん: パソコンの声のときは、会話の AI をそのキャラクターにする（「あなたは「ずんだもん」です」から始める `system_prompt`。前は「スタックちゃん」のまま話し方だけ足していて、「だれ？」に「スタックちゃん」と答えていた）。「だれ？」「誰の声？」には今の声の名前で答え、ネットでは調べない（`SELF_ASK`）。話し方の決まり（文の終わり・例）を強め、英語の言葉を日本語に言いかえさせ、中国語の文は読まない（`is_chinese`）。実機（10/10）: 5 人 × 6 問で全部その名前・話し方になった
- スタックちゃん: パソコンの「ネット」で調べる所を増やす。質問からパソコンの AI が検索ことばを作り（`search_words`）、Wikipedia の説明と右の表（現職・就任日）・DuckDuckGo・Google ニュースをいっしょに調べる（`wiki_info`・`ddg_info`）。調べた結果に答えがあれば言い切り、いちばん新しい日付のものを答えるようにプロンプトを直す。実機（10/10）: 「今のウクライナの首相は誰？」に約 2 秒で「セルヒー・コレツキー（2026年7月16日就任）」と答える（前は聞いた文のままニュースを検索して見つからなかった）
- スタックちゃん: ミニコンが落ちても、パソコンが直接聞き取り・返事をする。パソコン（WSL）でも `stackchan_bridge` を控えとして動かし（`--primary-url`、`pc/pc-stackchan.service`、whisper large-v3・qwen2.5:14b・VOICEVOX）、Windows の portproxy（`pc/stackchan-portproxy.ps1`）で LAN の 192.168.11.7:8000/8003 を通す。ファームウェアは、毎回ミニコンを先に試し、だめならパソコンにつなぐ（`xiaozhi-fallback-pc.patch`、カメラの送り先も今つないでいる所 `stackchan-camera-follow-server.patch`）。ミニコンがもどって約 30 秒たち、呼びかけ待ちなら、パソコンが切ってミニコンへ返す。ダッシュボードは、ミニコンの bridge が答えないときパソコンの bridge から様子を出す
- スタックちゃん: パソコンのときの「ネットにして」は XiaoZhi につながず、会話はパソコンの qwen2.5:14b のまま、天気（Open-Meteo）・ニュース（Google ニュースのトップと検索）だけミニコンが調べてプロンプトに足す（`web_info`・`pc_net`）。パソコンの声ごとに会話の話し方・性格を変える（`PC_PERSONAS`、ミニコンの Kokoro のときは足さない）。ダッシュボードの声のボタンを正式な名前にし、収まらなければ 2 行に折り返す。返事のキリル・ハングルなどの文字は消す（`FOREIGN_TEXT`）。実機（10/10）: 調べる 0.4〜1.0 秒、「今の日本の総理大臣は誰？」に調べた結果で正しく答える
- スタックちゃん: パソコンを使っているあいだの声を VOICEVOX（パソコンの CPU、`pc/voicevox.service`）にする。既定はずんだもん、ダッシュボードのパソコンのカードの「文字→声」の下のボタンで 四国めたん・春日部つむぎ・冥鳴ひまり・もち子さん にも変えられる（`POST /api/stackchan/pc_voice?speaker=` → bridge `POST :8003/pc_voice`、`pc_voice.txt` に覚える）。ネットの会話のときも、ネットの声は捨てて返事の文をこの声で読む（`relay_cloud` → `speak_own`）。パソコン・VOICEVOX が止まっていればミニコンの Kokoro。あわせて、ダッシュボードの「〜で動作中」を消し、パソコンの CPU 温度を LibreHardwareMonitor 0.9.6 の Web サーバー（localhost:8085）から読む。プロジェクト説明のシステム構成にミニコン・パソコンを足す
- ダッシュボード: Jetson / MyPC の切り替えボタンを Jetson のカードの 1 行目（タイトルの行）へ移し、MyPC を選ぶとカード全部（題名・温度・負荷率・メモリ・電源・AI の部品・動いている時間・ディスク・GPU・IP）をパソコンの値で出す（文字→声はいつも Jetson の Kokoro。更新・再起動・電源のボタンは Jetson のときだけ）。パソコンの `pc-status.service`（`jetson/stackchan_bridge/pc/pc_status.py`、Windows の値は PowerShell、GPU は nvidia-smi）が `POST /api/mypc/status` へ 1 秒ごとに送り、`/ws` の `mypc_host` で出す
- ダッシュボードの Jetson のカード「AI の部品」に「動かす所」の Jetson / MyPC ボタンを追加。スタックちゃんの聞き取りと返事を、選んだほうでする（`POST /api/stackchan/backend?to=jetson|pc` → Jetson の `stackchan_bridge` `POST :8003/backend`、`backend.txt` に覚える）。MyPC を選んでもパソコンにつながらないあいだは Jetson で動き、「MyPC につながらないので Jetson」と出す
- スタックちゃん: パソコン（WSL の Ubuntu、RTX 4080 SUPER）が動いているあいだは、聞き取りを whisper large-v3、返事を Ollama qwen2.5:14b でパソコンにさせ、止まっていれば Jetson（whisper small・qwen2.5:3b）にもどす（`stackchan_bridge` の `pc_watch`、`--pc-host`・`--pc-model`）。10 秒ごとにパソコンを見て、聞き取り・返事が 10 秒でつながらなければその回から Jetson にする。文字→声（Kokoro）は Jetson のまま。パソコン側の入れ方は `jetson/stackchan_bridge/pc/` と README。実機（10/10）: 聞き取り 0.53〜0.74 → 0.29〜0.44 秒、返事の速さ 約 16 → 約 62 文字片/秒、GPU のメモリ 16 GB のうち約 13.9 GB
- スタックちゃん: テレビの声で起きないように、呼びかけ待ちの「スタックちゃん」を「文の頭で名前を呼んだ」ときだけにする（`stackchan_bridge.is_call`）。whisper の音の注釈（「(音楽)」「(スタックちゃん)」）がある声、名前の前が 4 文字以上の声、名前のすぐあとが「の・は・が」などの声、whisper-server の `--prompt`（「台所、段ボール箱、スタックちゃん、AI-CAR。」）をそのまま返した声は呼びかけにしない。これまでの記録（呼びかけ待ちの聞き取り 348 回、うち起きた 29 回）で試すと、テレビ・雑音で起きた 16 回は 0 回になり、「スタックちゃん」「スタックちゃん。」「スタックちゃん1+1はいくつ」の 13 回はそのまま起きる
- 1 眼の低い物の表示を安定させる `mono_depth.ObjectTracker`。同じ物（横の範囲が重なり、距離の差が 0.08 m か 2 割まで）を前の枚と結び、0.5 秒に 2 回見えたら出し（`mono_confirm_count`・`mono_confirm_window_s`）、見えなくなっても 0.4 秒は前の値で出す（`mono_hold_s`、`held: true`）。距離は最近 5 回の中央値で、今の値のほうが近ければ今の値（近づいた物はすぐ近く出す）。まとめる前の値は `nearest_raw`。実機（10/9、30 秒・371 枚）: 薬の入れ物は 95 %・出たり消えたり 36 回 → 100 %・0 回、距離のゆれ（標準偏差）は 0.010 → 0.008 m。物が出るのは最大 1 枚（約 0.08 秒）おくれる。見えなくなった 0.4 秒のあいだは車が進んでも距離は変わらない（0.2 m/s で最大 8 cm 遠く出る。走行に使うときは車の進んだ量を引く）
- 物の名前を当てる YOLO（`yolov8m.hef`）を止め（`hef_path: ""`）、AI HAT+ は 1 眼の奥行きの AI だけに使う。`mono_depth_rate` 10 → 15（タイマー 0.02 秒刻みで実際は 12.5 回/秒）。YOLO がないときは AI HAT+ の負荷率を SC-Depth v3 の推論（10.7 GOP）から出す（`model_gops: 10.7`）。実機（10/9）: 1 眼の距離 約 8 → 12.5 回/秒、AI の推論 約 28 → 9 ms（前処理と見つけ方を入れて 約 21 ms）、perception_node は 1 コアの約 59 → 55 %、AI HAT+ の負荷率 4 %。薬の入れ物は 6 回中 4 回で 0.445〜0.454 m
- 1 眼の低い物: 物とする決まりを「行の床より 1.1 倍手前」から 1.07 倍にし、物の一番下を「物の下のはし（下 4 行）の奥行きに床が追いつく行」まで下げる（AI は小さい物の下のはしを床にとけこませ、上のほうしか物に見えないため）。実機の写真 8 枚（10/9、全体 102°）: 薬の入れ物（実測 0.43 m）を 8 枚とも 0.43〜0.45 m で検出（前は見つからなかった）、のりの棒（実測 0.30 m）は 0.25〜0.26 m（前は 0.30 m、近めに出る）。通り道の左右 ±0.3 m に床の誤検出は 0 回。右はしのカーテンのすそが約 0.65 m の物に出る（通り道の外）
- Camera Module 3 Wide: `camera_ros` の `sensor_mode` を `2304:1296`（2x2 まとめ・全体）に決める。決めないと 960×540 に 1536×864（真ん中だけ切り取り）が選ばれ、横の画角が 102° でなく約 79° になっていた（1 眼の距離が 0.675 倍に近く出る、YOLO の方位・LiDAR の重ねもずれる）。実機（10/9）: のりの棒 実測 0.30 m → 0.20 m だったのが 0.30 m、薬の入れ物 実測 0.43 m の床につく行も 0.43 m。30 fps のまま、camera_node は 1 コアの約 36 %。LiDAR の距離で SC-Depth の縮尺を合わせる案は、上（壁）と床で縮尺が約 3 倍ちがい、使えなかった
- 1 眼の奥行きの AI（Hailo Model Zoo の SC-Depth v3、`scdepthv3.hef`、320×256）で、床から出っぱった低い物（LiDAR の線 17.5 cm より低い物）を見つける `mono_depth.py`。`perception_node` が YOLO と同じ Hailo-8 を ROUND_ROBIN のスケジューラで分けて使い、10 回/秒で回す。AI の奥行きは縮尺がわからず遠くほど縮むので、同じ行の中央値（床）より 1.1 倍手前の所を物とし、物が床につく一番下の行を、カメラの高さ 11.2 cm と角度から床の距離に直す（1 m まで）。2 眼と同じ `/stereo/depth_status`・`/stereo/depth/compressed` に出す（`source: mono`）。実機（10/9）: のりの棒 0.20 m・薬の入れ物 0.32〜0.35 m を検出、推論 約 5.5 ms（YOLO と同時で 約 28 ms）、perception_node は 1 コアの約 59 %。`mono_depth_guard: false` で表示だけ
- 前方カメラを Camera Module 3 Wide（IMX708、`camera_ros`）に戻す。`dashboard.launch.py` の `camera_type` の既定を `picam` にし（2 眼の `stereo_camera_node`・`stereo_depth_node` は起動しない）、`perception_node` の横の画角を 102°（公称）、LiDAR から見たレンズの先を真ん前 63 mm（3D マウントの CAD 値）、URDF の `camera_link` も同じ位置にする。実機で 960×540・30.1 fps、1 枚 約 64 KB を確認
- Jetson: SSD（MAXIO MAP1202）の深いねむり（NVMe APST、0.1 秒で PS3）と Wi-Fi（RTL8822CE）の省電力を切る `jetson/power_saving`（`nvme_core.default_ps_max_latency_us=0` を extlinux.conf に、NetworkManager `wifi.powersave = 2`）。置いたままで止まる（ping は返るが SSH・AI が止まる）ことの対策の見込み。SSD は電源 20 回のうち 9 回が unsafe shutdown、Wi-Fi は 3 日 17 時間で 16 回切れていた。入れたあとの電力は 4.66 W → 4.65 W（変わらず）。
- ダッシュボード（`ai-car-dashboard.service`）の ROS の通信を UDP だけにする（`FASTDDS_BUILTIN_TRANSPORTS=UDPv4`、共有メモリ `/dev/shm` を使わない）。10/7 21:36・23:31、10/8 07:08 に、SSH が切れて 4〜11 秒後に rplidar が固まり（SIGINT で終わらず SIGKILL）、23:31 と 07:08 はそのまま CP2102 も固まった（`failed set request 0x12 status: -110`）。起動した 3 回分（約 71 時間）で SSH が切れた後 20 秒の中は合わせて約 25 分なのに、6 回の止まりのうち 4 回がその中だった。省電力は関係なし（LiDAR の USB は `power/control=on`・眠った時間 0、ASPM 切、電圧低下なし）。共有メモリの取り残しが原因かは見込み（SSH の `ros2 topic echo /scan` を SIGKILL・SIGSTOP・SIGHUP・SSH を切る、の 5 通りでは固まらなかった）。`lidar_watchdog_node` は、固まった rplidar に SIGKILL を送る前に、各スレッドの待ち先（`/proc/<pid>/task/*/wchan`）を記録する（つぎに固まったときに原因を見るため）
- スタックちゃん: 「ラズパイの温度は？」「車の前に何かある？」などに、ダッシュボード（ラズパイの `GET /api/status`、`--car-url`）の今の値で答える。`stackchan_bridge` の `car_status()` が走行モード・LiDAR の前の距離・障害物・ラズパイの CPU/温度/メモリ/電源・Jetson の CPU/GPU/温度/メモリなどを短い日本語の文にする。ローカルのときは、聞き取りに「ラズパイ」「車」「LiDAR」などが入っていたら Ollama の system に足し、ネットのときは MCP の道具 `self.car.status` を XiaoZhi に見せて呼ばれたら返す。読むだけで、走行・停止の API は使わない
- `lidar_watchdog_node`: USB をつなぎ直しても `/scan` が戻らなければ、4 回目から 2 回、USB の電気（VBUS）を 3 秒切って入れ直し（`systemd/ai-car-usb-power-cycle.sh` → `/usr/local/sbin/ai-car-usb-power-cycle`、uhubctl で xHCI の 4 つのハブを全部切る。ラズパイ 5 の USB の電気はひとまとめなので、ゲームパッドも数秒切れる）、7 回目でラズパイを再起動する（`sudo -n systemctl reboot`）。再起動は、この起動で `/scan` が一度でも来ていて、起動から 30 分（`reboot_min_uptime`）たっているときだけ。2026-10-08 07:08 に CP2102 が固まり（`failed set request 0x12 status: -110`）、USBDEVFS_RESET をくり返しても、ダッシュボードから再起動する 17:53 まで約 10 時間 45 分 `/scan` が来なかった（そのあいだ電圧低下はなく、ラズパイは CPU 約 85 % 空き）。sudoers は `systemd/ai-car-usb-power.sudoers`（`install_service.sh` で uhubctl と一緒に入れる）
- スタックちゃん: 呼びかけ待ちのあいだ、`stackchan_bridge` が 5〜10 秒ごとに首を動かす（純正の待ち受けの首ふり `IdleMotionModifier` の 4 種類をまねて MCP `self.robot.set_head_angles`）。呼びかけのためにスタックちゃんはいつも聞いている（listening）ので、純正の首ふり（待ち受け idle のときだけ動く）が止まっていた。動かしてから 1.2 秒は、モーターの音を声とまちがえないよう新しい声の区切りを始めない。居眠り中・会話中・撮影中は動かさない
- スタックちゃん: whisper に毎回 `no_context=true` を送る。前の聞き取りを手がかりにするので、一度まちがえると、どの声も「(スタックちゃん)」「チャンネル登録をお願いします」にしてしまっていた（起動し直して 4 分でまたなった）。whisper の見回りは「今日の天気はどうですか」も試し、呼びかけが出たら・かっこだけになったら起動し直す
- スタックちゃん: `stackchan_bridge` が 5 分ごとに Kokoro の「スタックちゃん」を whisper-server に聞き取らせ、呼びかけが出なければ whisper-server を止める（`Restart=on-failure` で約 15 秒で起動し直る）。06:06〜06:43 に whisper-server が、どの声も「(字幕を押して)」「チャンネル登録をお願いします」にして、呼んでも居眠りのままだった（起動し直すと同じ録音が「スタックちゃん」と聞き取れた）
- 3D: Camera Module 3 Wide の板（`cam_mount.stl`）の裏に M2 ナットの六角のくぼみ（二面幅 4.4 mm、深さ 1.8 mm）を 4 か所開け、ふた（上の 2 本）と箱（下の 2 本）の前の面にナットとネジの先の逃げ穴（Ø6.5、深さ 4 mm、`wcam_back_relief()`）を開ける。カメラのネジの先・ナットが板の裏から出ると、ふたを組み上げられなかったため。M2 x 10 mm とナットでも、ふた・箱と重ならない。システム構成（architecture.yaml）のカメラの板・カバーの窓・ネジ・組み立てを 2 眼カメラから Camera Module 3 Wide に直す
- スタックちゃんの居眠りと画面の明るさ: `stackchan_bridge` が「じゃあ、またね。」から 30 秒（`--doze-seconds`、0 で使わない）たつと居眠りの顔（`llm` の `emotion` `sleepy`）にして首をホーム（正面・水平）にもどし、呼ばれたらふつうの顔にもどす。見守りの映像の明るさ（1 分の中央値）で、60 秒ごとに画面の明るさ（MCP `self.screen.set_brightness`）を 10・35・75 の 3 段に変える（夜の暗い部屋で明るすぎないように）。ファームウェアの書き換えはいらない。`/status` の `dozing`・`light`・`screen`
- スタックちゃんの呼びかけを、ネットのときにも使い、つながったときから「呼びかけ待ち」にする。「スタックちゃん」と呼ぶと会話モード、最後に話してから 30 秒（`--awake-seconds`）だまると「じゃあ、またね。」と言って呼びかけ待ちにもどる。ネットのときは、呼びかけ待ちのあいだ声を XiaoZhi へ送らず、呼ばれた声を Opus にしなおして送ってから流す。XiaoZhi の聞き取り・話し終わりで会話モードをのばし、話している最中（歌など）は終わらせない。60 秒ごとの ping はネットのときも送る
- スタックちゃん: 会話が切れて（ランプが消えて）いると「スタックちゃん」と呼んでも聞こえないので、ファームウェアに `xiaozhi-auto-reopen.patch` を足し、会話が切れたら自分でつなぎ直す（3 秒後、失敗したら 6・12…最大 60 秒ごと、エラーの音なし）。画面をさわって止めたときはつなぎ直さない。AI Agent を開いたときも 2 秒後に自分でつなぐ。実機では 04:39 にネットのときの通信が切れて、ランプが消えたままになっていた
- スタックちゃんの呼びかけ（ローカルのとき）: `stackchan_bridge` が、画面をさわってから・最後に話してから 30 秒（`--awake-seconds`）たつと「呼びかけ待ち」（`/status` の `state` が `waiting`）にして、whisper の聞き取りに「スタックちゃん」（`--wake-words`、空で使わない）が入っているときだけ返事をする。名前だけなら「はい、なあに？」。スタックちゃんの 120 秒の時間切れで会話が切れないように 60 秒ごとに `{"type": "ping"}` を送る。ファームウェアの「Hi, Stack Chan」（WakeNet、英語の読み上げ声の見本）は日本語の発音で 30 秒に 0 回しか反応しなかったため。ファームウェアの書き換えはいらない。ダッシュボードのスタックちゃんのカードに「呼びかけ待ち」と、話しかける言葉に「スタックちゃん」を足す
- スタックちゃんの見守りとあいさつ: `stackchan_bridge` が 2 秒に 1 枚（`--watch-interval`、0 で止める）映像をもらって face_id で顔を見て、登録した人に「○○さん、こんにちは！」（朝は おはよう、17 時からは こんばんは）とあいさつする。同じ人は 30 分に 1 回。会話・撮影・切り替えの最中と、スタックちゃんがつながっていないときはあいさつしない。ファームウェアの書き換えはいらない（映像の送り係の問い合わせに「1」を返すだけ）。`/status` の `watch_on`・`watch`（`faces`・`names`・`error`）・`greet`。「撮影するよ」で数えるときの首を水平から 30 度上へ（`--shot-pitch`、MCP `self.robot.set_head_angles`）。ダッシュボードのスタックちゃんのカードは、IP アドレス・ネット / ローカル・聞き取り・返事・顔の登録（カメラの映像）だけにする（顔の絵・時刻・かかった時間・ファームウェア・会話の数・仕組みを消す）。名前の欄は写真がまだないときも出し、ボタンだけ押せなくする。顔の見分けはあいさつと表示だけに使い、鍵・走行・安全停止には使わない
- スタックちゃん: 「撮影するよ」「写真を撮って」と言うと、正面を向いて 5 秒数えて撮る。ファームウェアに `stackchan-countdown-shot.patch`（MCP `self.camera.countdown_photo`）を足し、数えている間は画面にカメラの映像と右上に 5〜1 の数字を出す（1 秒ごとにピッ）。数えるのは映像の送り係の task で、会話の動きは止めない。写真（320×240、品質 80）は bridge の `/camera/shot` に届き、Jetson の face_id で顔を見て「撮れたよ。ダッシュボードで名前を登録してね。」などと話す。ダッシュボードのカードの写真の下に、顔の様子と「名前」「名前を登録」（`POST /api/stackchan/enroll?name=` → bridge `POST /enroll` → face_id `/api/face/enroll`）を出す。ネットのときも同じ（撮っている間は XiaoZhi の声を流さない）。顔の見分けはあいさつ・表示だけに使う
- ダッシュボード: スタックちゃんのカードを、2 眼カメラで代わりに見る形（Jetson の face_id）から、本物のスタックちゃんの会話の様子に変える。Jetson の `stackchan_bridge` に `GET /status`（8003）を足し、`GET /api/stackchan/status`（API トークン）で 2 秒ごとに取って、今の様子（聞いている・考えている・話している・待ち受け）の顔、最後の会話（聞き取り・返事・かかった時間）、IP アドレス・ファームウェアの版・会話の数を出す。2 眼カメラを外したので `GET /api/stackchan/face`・`/api/stackchan/frame.jpg` と `face_id_url` は消す（行き先は `stackchan_bridge_url`）。カードに「カメラ（スタックちゃんの目）」を足す: 「写真を撮る」（`POST /api/stackchan/photo`）で、bridge が MCP の `self.camera.take_photo` を呼び、スタックちゃんが 320×240 の JPEG を bridge の `/vision` へ送る（ファームウェアはそのまま、実機で約 0.6 秒）。写真は `GET /api/stackchan/photo.jpg` で出し、Jetson にはいちばん新しい 1 枚だけを置く（保存しない）。さらに、スタックちゃんのファームウェアに `stackchan-camera-stream.patch` を足して、ダッシュボードを見ている間だけ映像を送り続ける（`/camera/frame`、320×240・品質 30・シャッターの音なし、会話とは別）。ダッシュボードは `GET /api/stackchan/frame.jpg` を 0.25 秒ごとに取って、写真の欄に映像と 1 秒あたりの枚数を出す（パッチなしのときは「写真を撮る」のまま）
- Jetson: スタックちゃん（純正ファームウェア 1.5.1 の AI Agent）を家の会話の AI につなぐ `jetson/stackchan_bridge`（`jetson-stackchan.service`）。XiaoZhi の OTA（HTTP 8003、WebSocket の行き先だけ返す）と WebSocket（8000）をまねて、声（Opus 16 kHz）→ whisper-server → Ollama qwen2.5:3b → Kokoro jf_alpha → Opus 24 kHz で返す。ファームウェアは公式のソースに `CONFIG_OTA_URL` を Jetson にする設定と、自動更新をやめるパッチだけを足す。実機で話し終わってから声が出るまで 約 1.6〜2.8 秒。返事の声はいちばん大きい所を -1 dB にそろえる（Kokoro のままだと -7 dB で小さかった）。走行・安全には使わない
- `stereo_camera_node`: 2 眼カメラの MJPG をそのまま受け取り（`CAP_PROP_CONVERT_RGB` 0）、`decode_reduce`（既定 1、dashboard.yaml は 2）分の 1 の大きさで展開する。映像は片目 640×360（前は 960×540）。`pair_scale` は元の大きさに対する割合のまま（片目 320×180）、キャリブレーションの撮影だけ元の大きさで展開する。電池（3 A）に切り替えた後、映像と物体検出が動くと Pi の電力が約 4.0 W・5V が 4.73 V まで下がり、電圧低下が出ていた（取り込みを止めると約 2.7 W・4.92 V で 0 回、距離の計算だけ止めても変わらず）。1 枚の処理は 約 25 → 約 8 ms、実機で Pi の CPU 45〜48 → 33〜34 %、電力 約 4.0 → 約 3.4 W、電圧低下は 50 秒に 0〜3 回 → 3 分に 1 回
- `lidar_watchdog_node`: 起動し直しても `/scan` が 2 回続けて戻らなければ、rplidar を止めた後に LiDAR の USB（CP2102、10c4:ea60）をつなぎ直す（`USBDEVFS_RESET`、`usb_reset_after`）。ラズパイの電池の電圧が下がった後、CP2102 が返事をしなくなり（`cp210x ttyUSB0: failed set request 0x12 status: -110`）、起動し直しを 33 分で 81 回しても戻らず、ラズパイの再起動でしか直らなかったため。書き込み権限は `systemd/99-ai-car-lidar-usb.rules`（`install_service.sh` で入れる）
- ダッシュボード: ラズパイの電池の電圧が下がったら、いちばん上に出す（今下がっている: 赤、起動後に下がった: 橙で回数と最後の時刻）。`system_monitor_node` は `hwmon rpi_volt` の `in0_lcrit_alarm` と `get_throttled` を 1 秒ごとに見て、`power.under_voltage`（`now` / `count` / `last`）を出す
- Jetson: 前の起動の記録をのこす設定（journald persistent）と、メモリ・温度・ファン・止まっているサービスを 1 分ごとに 1 行記録する `jetson-health.timer`（`jetson/health_log`）。放っておくと止まる原因を調べるため
- ダッシュボードの AI HAT+ の負荷率のバーと数字も、ほかの負荷率と同じ 5 色で色分けする（25 % 未満 青 / 50 % 未満 緑 / 70 % 未満 黄 / 90 % 未満 橙 / それ以上 赤）
- ダッシュボードのラズパイの CPU 全体、Jetson の CPU・GPU の負荷率のバーと数字も、コアのバーと同じ 5 色で色分けする（25 % 未満 青 / 50 % 未満 緑 / 70 % 未満 黄 / 90 % 未満 橙 / それ以上 赤）
- ダッシュボードの CPU のコアごとのバー（C0〜C3）と数字を、負荷率で色分けする（25 % 未満 青 / 50 % 未満 緑 / 70 % 未満 黄 / 90 % 未満 橙 / それ以上 赤、色は温度バーと同じ）
- 2 眼の距離の計算を軽くする: `stereo_camera_node` の `pair_scale` を 0.5 → 0.25（片目 640×360 → 320×180）、`stereo_depth_node` の視差を 128 → 64 px（近いほうは同じ約 0.10 m から）、`block_size` 5 → 3、`speckle_window` 100 → 25、`min_points` 40 → 10（同じ広さ）。つながりの穴うめとマスの点の間隔は画像の幅に合わせる。起動の約 5 分後に Pi の CPU の空きが約 6 % になり、SGBM が 1 回 約 300 ms・CPU コア約 1.4 個ぶんだった。320×180 では 1 回 約 25 ms、いちばん近い物の距離はほぼ同じ（1.52〜1.56 m）
- Jetson: Yahboom のケースの横の OLED（SSD1306 128×32、I2C 7 番 0x3C）に、大きな文字の 2 行で CPU・GPU の負荷率と温度 → メモリ・SSD → IP アドレスを 3 秒ごとに切り替えて出す `jetson/oled_panel`（`jetson-oled.service`）。ケースの RGB の光（0x0E）は、AI の負荷（GPU の負荷率の 5 秒平均）で呼吸の色と速さを変える（10 % より下 青・40 % より下 緑・70 % より下 黄・それ以上 赤）。CPU が 70 °C 以上でも赤。JetPack をそのまま入れ直したので、Yahboom のイメージの OLED のプログラムがなく、何も出ていなかった
- `lidar_watchdog_node`: `/scan` が 3 秒来ないと `rplidar_composition` に SIGTERM（3 秒で終わらなければ SIGKILL）を送り、launch の respawn（5 秒後）で起動し直させる。起動直後と起動し直した後は 15 秒待つ。LiDAR の USB（CP2102）が起動の約 1 分後に一度切れて ttyUSB0 → ttyUSB1 でつながり直したとき、rplidar は古いポートを握ったまま `/scan` を出さず、CPU を約 66 % 使い続けていた（`use_lidar` で一緒に起動）
- 2 眼の低い障害物で走る速さを変える: dashboard.yaml の `stereo_guard` を true にする。LiDAR（床から約 17.5 cm の線）に写らない低い物が 2 眼で 0.8 m 以内なら減速、0.45 m 以内なら停止。まちがって止まらないように、0.6 m より近い所の「いちばん近い物」（`nearest`）は、`objects` に残ったまとまり（40 点以上・横幅 2 cm 以上）から選ぶ（窓わくの細い線を 0.19 m の物とまちがえたことがある）
- ダッシュボードの LiDAR の図: カメラで見つけた物の名前・距離の吹き出しを消して点だけにする。2 眼の物（`/obstacle_status.stereo.objects`、なければいちばん近い 1 個）も白ふちの点で描く。色は距離（LiDAR の点と同じ危険・停止・減速・安全の距離帯）、点の直径は横幅の 2 倍（小さい物も見えるように）。`perception_node` は 2 眼の物ごとに横の位置 `lateral` と横幅 `width` も出す
- 2 眼の距離: 視差の幅 `num_disparities` を 64 → 96 px にして、約 0.21 m → 約 0.14 m まで近くを測れるようにする（床の約 0.15 m に置いた高さ約 5 cm の薬のびんが、64 px ではまちがった遠い距離になっていた）。左はしの 96 px は測れない。いちばん近い物の上下の向き（`depression_min_deg`・`depression_max_deg`）も出し、`perception_node` が前方カメラの映像の上の枠（`stereo.box`）にして、ダッシュボードの映像に「2眼 0.15 m 低い物」の枠を出す。前からの床の色の行は「低い障害物（床の色）」と名前を変える
- `perception_node` が 2 眼の距離（`/stereo/depth_status`）のいちばん近い物を、同じ方位の LiDAR の距離と比べる。LiDAR がそれより `stereo_low_margin` 0.15 m 以上遠い（または無い）と「低い障害物」とし、0.8 m で減速・0.45 m で停止と判定して `/obstacle_status` の `stereo` に出す。`stereo_guard: true` のときだけ `level`・`speed_scale` に反映する（既定は `false` で表示のみ）。`stereo_depth_node` は方位（`bearing_min_deg`・`bearing_max_deg`）も出す。ダッシュボードの「2眼の距離」の行に判定を出す
- 2 眼カメラで距離を出す `stereo_depth_node`（表示だけ）。`stereo_calib.yaml` で左右を平行にそろえ、SGBM で距離にして、通り道の中で床より 4 cm 以上高い物のいちばん近い距離を `/stereo/depth_status` に出す。`stereo_camera_node` は受けるノードがいるときだけ、左右を 640×360 の白黒にして `/stereo/pair_gray` に 3 Hz で出す（今の `/camera/image_raw/compressed` はそのまま）。ダッシュボードのカメラカードに「2眼の距離」の行と、映像を距離の色に切り替える「距離の画像」ボタン（`GET /api/camera/depth_stream`）を追加。launch に `use_stereo_depth`（既定 true）。走る・止まるの判断には使わない

### Changed
- Jetson `power_saving/install.sh`: SSD の APST・HMB を切る設定（`nvme_core.default_ps_max_latency_us=0`・`nvme.max_host_mem_size_mb=0`）を入れず、前に入れた分を extlinux.conf から消す。10/9、HMB を切っても起動から 43 分・17 分で SSD が返事をしなくなり、どちらも効かなかったため。Wi-Fi の省電力を切るのはそのまま
- ダッシュボード: カメラ映像の枠と距離の文字の色を、LiDAR の図の点と同じ距離の色（危険 赤 / 停止 橙 / 減速 黄 / 安全 水色、`scanBands`）にそろえる。1 眼・2 眼の低い物の枠（前は橙・灰色）と YOLO の枠（前は赤・緑）、LiDAR の図の YOLO の点も同じ。
- Jetson `power_saving/install.sh`: SSD に Jetson のメモリを貸す HMB も切る（`nvme.max_host_mem_size_mb=0`）。10/9、APST を切っても、SSD を差し直しても、SSD が起動から約 52・60 分で返事をしなくなった（ramoops に `I/O timeout` → `reset controller` → `CSTS=0x1`）ため、次の手として試す。
- プロジェクト説明「システム構成」の図: 3 台の箱の高さを、中の文字に合わせて伸ばす（Jetson の文字が箱の下からはみ出していた）。長い仕様の行は「 / 」で 2 行に分ける。スタックちゃんの「カメラ（GC0308）: …」が YAML で辞書になって「[object Object]」と出ていたのを直し、⑧ の説明が「Hi, StackChan」の「,」で切れていたのを今の呼び方（「スタックちゃん」）に直す
- ダッシュボードの手動運転のカードの API トークンの欄に「APIキー」と出し、ふだんは読むだけにする。「変更」→ 確認 → 入力 →「保存」（または Enter）で保存する（うっかり書き換えないように）
- ダッシュボードのスタックちゃんのカードの状態を「未接続」「接続中（呼び掛け待ち）」「接続中（会話モード）」「おやすみ中」の 4 つにする（`/status` の `connected`・`state`・`dozing`）。`stackchan_bridge` はつながったときに `dozing` をもどす
- ダッシュボード: Jetson カードの「更新・システム」で、セキュリティ更新・再起動・更新するの 3 行を IP アドレスの下へ移し、ラズパイのカードと同じ並びにする
- `stackchan_bridge`: ネットのとき、XiaoZhi の会話は「スタックちゃん」と呼ばれたときに開き、「じゃあ、またね。」で閉じる。呼びかけ待ちのあいだ開いたままだと、XiaoZhi が約 65 秒ごとに「お疲れさん！…じゃあな！」と言って切り、スタックちゃんがつなぎ直す、をくり返していた。XiaoZhi が切っても、スタックちゃんとの会話は切らない
- スタックちゃん: 撮影の言葉を「撮影して」にそろえる（ダッシュボードの案内・説明・コメント。スタックちゃんの返事は「撮影します。こっちを向いてね。」）。聞き分けは今までどおり「撮影」を含めば撮る
- ダッシュボード: スタックちゃんのカードの「聞き取り」を「聞取」にし、「聞取」「返事」の文字を項目名のすぐ右から左寄せで横いっぱいに出す（項目名の幅を 3 文字ぶんにして、長い文でも縦にのびにくくする）
- ダッシュボード: スタックちゃんのカードの「名前を登録」ボタンを「登録」にして、写真の時刻・顔の結果の 2 行の右に移す（名前の欄はその下）
- ダッシュボード: スタックちゃんのカードの「聞き取り」「返事」を、カードのいちばん下（横いっぱい）に移す
- ダッシュボード: スタックちゃんのカードから「映像を撮る」「写真を撮る」のボタンを消す。写真は「撮影して」と言って撮ったものだけを出す（`POST /api/stackchan/photo`・`/api/stackchan/stream` は残す）。撮影の首を 15 度から 30 度上へ（`--shot-pitch`）、数えているあいだ 1 秒ごとに送り直す
- ダッシュボード: いちばん上の電圧の警告を「ラズパイの 5V が足りない（電源の力不足）」にする（前は「電池の電圧」「電池の残りを見て」で、電池の残りと取りちがえやすかった）。直近 10 分の回数を出し、10 分出ていなければ橙をやめて灰色にする（`power.under_voltage.recent_10min`）。CPU カードの「PD対応（5A）」（設定 `usb_max_current_enable` を見ていただけ）を「電源の電流上限 [A]」にし、device tree の `chosen/power/max_current` と PD のやりとりの有無を出す（`power.supply`、5 A 未満は橙）
- 2 眼の低い物（0.6 m より近い `objects`）: 時々出るまちがいの物を 2 種類除く。(1) 右の目からは手前の物にかくれて見えない所（手前の物の視差 d の左 d 画素くらい）の、それより奥の点（`occlusion_shadow`）。のりの棒（0.18 m）の左のカーテンのふちが 0.33 m の物になっていた（20 回中 18 回）。(2) 左の目の明るさの変わり方（Sobel の |横|+|縦| の平均）が `near_objects_min_texture` 40 より小さいまとまり。もようのない床が 0.14 m の物になっていた（20 回中 9 回、値は 14〜22。のりの棒・入れ物は 110〜150）。0.6 m より近い所の `nearest` は今までどおり `objects` から選ぶので、まちがいで止まることも減る。計算は 1 回 約 4〜5 ms ふえる
- ダッシュボードのカメラ映像の枠の文字: 2 眼の枠は「低い物」「（2眼）」を消して距離の数字だけ（例 `0.18`）にする。物の枠も距離の「m」と出し方（「（2眼）」「（LiDAR）」）を消す（例 `person 1.20`）
- ダッシュボード: データが古い・届かない（未接続・途絶）ときは、全部のカードの値を「-」にする。LiDAR（`/scan`）・IMU・`/obstacle_status` は 2 秒、`/system_status` は 3 秒より古いと「-」（AI HAT+ の fps・TOPS・負荷率、物の枠も消す）。カメラは映像なしのとき解像度・fps・最終受信を「-」。SLAM は途絶中の位置と地図を出さない。スタックちゃんは画像が古いとカメラの画像を消す。ラズパイから 3 秒届かないときは、ラズパイのカードだけでなく全部のカードを「-」にし、映像も止める
- `drive_mode_node` の最終段ガード（`obstacle_guard`）: 障害物の stop 判定中だけでなく、LiDAR データなし（`level: unknown`）と `/obstacle_status` の途絶（`obstacle_timeout` 2 秒）のあいだも、手動・自動とも前進を 0 にする（後退と旋回はできる）。これまでは LiDAR が止まっていても手動では前に進めた
- ダッシュボードの LiDAR の図: `/scan` が 2 秒より古いときは点を描かない。LiDAR が止まった後も、最後の点（車の前 0.24 m の赤い点）が残って出ていた
- AI HAT+ の負荷率: 1 回の推論時間は CPU の混み具合で 30〜100 ms とばらつき、最新の 1 回で計算していたので 32〜110 % と大きく動いていた。最近 30 回の中央値で計算し、100 % で止める（`throughput.max_fps` / `max_tops` / `utilization` も中央値から）
- ダッシュボード: 「CPU使用率」「温度・使用率」「CPU 使用」「GPU 使用」を「負荷率」にそろえる
- 2 眼の低い物: 0.6 m より近い物は、画像の上でつながりごとに分けて全部（近い順に 5 個まで）映像に枠を出す（`/stereo/depth_status` の `objects`、`/obstacle_status` の `stereo.objects`）。横幅 2 cm より細いまとまり（窓わくの細い線を 0.19 m とまちがえた）は出さない。今までは、いちばん近い 1 個だけだった。減速・停止の判定（表示だけ）は、今までどおりいちばん近い物で決める
- 2 眼の低い物: 床からの高さの決まりを 4 → 2 cm、視差を 96 → 128 px にする。0.23 m 先の高さ約 3.4 cm の入れ物が床あつかいになり、0.12 m ののりの棒は近すぎて（96 px は約 0.14 m から）測れず、奥のカーテン 0.97 m を出していた。128 px で約 0.10 m から測れるが、左はしの測れない所は約 44° → 約 42° より左に広がり、計算は約 1.4 倍
- 映像の 2 眼の枠の文字を、物の枠と同じ「名前 距離 m（出し方）」の順と大きさ（32 px）にする: 「2眼 0.15 m 低い物」→「低い物 0.15 m（2眼）」（LiDAR にも見える物は「物 1.57 m（2眼）」）
- 物の枠（AI HAT+ の YOLO・Jetson）の距離: 2 眼で測れる所は 2 眼の距離、測れない所（左はし約 44° より左など）は LiDAR の距離にする（`distance_source` が `stereo` / `lidar`、画面に「（2眼）」「（LiDAR）」）。これまでは枠の方向の LiDAR の距離だけで、床から 17.5 cm の線が高い所のテレビ（約 1.5 m）に当たらず、手前の左の物の 0.43 m を出していた。`stereo_depth_node` が点を平行化する前の左目の画像に戻して、32×18 のマスごとの前方の距離（中央値、4 m まで）を `/stereo/depth_grid` に出す

### Removed
- カメラの床の色で低い障害物を見つける `floor_obstacle_node` を消した（`/floor_obstacle_status`・launch の `use_floor`・`perception_node` の `floor_*` と `/obstacle_status` の `floor`・ダッシュボードの「低い障害物（床の色）」の行と映像の足元の線）。窓の光が床に映って白く光るので、覚える床の色の幅が広くなり（明るさ ±59・黄色み ±15）、床の約 0.14 m に置いた白い薬のびんの胴を床とまちがえて、青いふたのふちを足元として 0.22 m と出していた。低い障害物は 2 眼の判定（`stereo`、表示のみ）だけにする

### Fixed
- 3D: バッテリー箱（`box.stl`）の開口側の後ろのボスの上の部分の下に、45° の補強があった（上の 5 mm より下には作らない）。45° の部分をなくし、上の 5 mm の中だけで、上から見て三角の板にして、壁の外側に 20 mm 沿わせた（壁と接する面は約 120 mm²）。柱の部分は壁の端から約 6.5 mm 空中に出るので、そこだけスライサーでサポートを付ける
- 3D: バッテリー箱（`box.stl`）の開口側の後ろのボスに、バッテリーに差す L 字の USB プラグが当たった。上下 5 mm だけ残して真ん中を抜き、上の部分は後ろの壁の端と外側（長さ 15 mm・厚さ 2 mm の板）につないで強くした。下は 45° で壁へつなぎ、サポートなしで印刷できる
- ダッシュボード: 画面の右に 1 列分の余白が残っていた（2 段目はラズパイ・Jetson の 3 列、3 段目はスタックちゃん・AI HAT+ の 3 列）。AI HAT+・IMU・落下防止センサーを 2 段目の右はしへ、スタックちゃんを SLAM の左へ移して、どの段も 4 列を使うようにした。SLAM の地図は幅 640 px までにして、スタックちゃんと高さをそろえる
- 3D: 2 眼カメラの板（`cam_mount.stl`）の四隅の M2 の下穴を Ø1.7 から Ø2.5 にした（Ø1.7 では印刷すると約 0.5 mm の細い穴になった）
- ダッシュボード: ラズパイが落ちても、各カードのタイトルの印が「接続中」のまま残っていた。3 秒データが届かないと、カメラ・LiDAR・ラズパイ・AI HAT+・IMU・落下防止センサー・スタックちゃんを「未接続」、Jetson を「不明」にし、ラズパイのカードの値（温度・CPU・電源・IP など）を「-」にして、WebSocket を張り直す（電源が急に切れると close が来ないことがあるため）。ポーリングのときも、戻ったら接続の表示を戻す
- ダッシュボードの IP アドレスで「（Wi-Fi）」が「Wi-」と「Fi）」の 2 行に分かれることがあったので、アドレスと名前の間だけで折り返すようにした
- ダッシュボードの「Raspberry Pi 5 — CPU」と AI HAT+ の温度・状態が「-」のままだった。「システム構成」タブの図を描く関数を同じ名前 `renderSystem` で足したので、テレメトリー表示の `renderSystem` が上書きされていた。図のほうを `renderSystemDiagram` に改名した

### Added
- ダッシュボードに「M5 スタックちゃん（CoreS3）」カード。本体が届くまでは AI-CAR の 2 眼カメラ（左目）を代わりに使い、Jetson の face_id の結果（だれか・近さ・登録している人・1 回の時間）、顔の枠を重ねたカメラの画像、画面の顔（笑顔・普通・眠る。目が顔のほうを向く）、首の向きの目安を出す。`GET /api/stackchan/face`・`/api/stackchan/frame.jpg`（API トークン）が Jetson の 8090 へ取りに行く（表示だけ）
- ダッシュボードの Jetson カードの「声→文字」「文字→声」に、使っている仕組みの名前を出す（例: `whisper.cpp small（GPU） / 稼働中`、`Kokoro TTS 1.0.0 / 稼働中`）。`jetson_status.py` が `whisper-server.service` の `-m` と Kokoro の `/openapi.json` から `stt_engine`・`tts_engine` を作って送る（60 秒ごとに見直す）
- ダッシュボードのラズパイと Jetson のカードに「電源を切る」ボタン（確認の画面あり、API トークンが必要）。ラズパイは `POST /api/system/poweroff`（走行中・自動運転中は断り、止めてから 10 秒後に `systemctl poweroff`。そのあいだに押した Jetson の再起動・電源を切ることも伝えてから）、Jetson は `POST /api/jetson/poweroff`（次の状態の返事の `poweroff` で `jetson_status.py` が `systemctl poweroff`）。`ai-car-reboot.sudoers`・`jetson-reboot.sudoers` に `systemctl poweroff` を足した。ラズパイの sudo の確かめは `sudo -n -l` の NOPASSWD の行で見るようにした。入れ直すのは本体の電源ボタンか電源のつなぎ直し

### Changed
- ダッシュボードのラズパイと Jetson のカードから「最後の自動更新」の行を消した（値は今も送っている）
- カメラの物の検出: 間隔を前の検出の「始まり」から数え、同じコマは 2 回検出しない（`inference_rate: 15` なのに、検出の時間と待ち時間が足されて実際は 1 秒に約 8 回だった）
- ダッシュボードの AI HAT+ のカード: PCIe の番地を消し、「負荷率」を横のバーで出す（1 秒のうち推論している時間の割合 = fps × 1 回の推論時間。Hailo-8 は NPU の使用率を返さないので推論レートから出す）
- ダッシュボードの LiDAR の図に、上から見た車体を本当の大きさで描く（天板 200 x 154 mm・前後のバンパー・カバー・メカナムホイール 4 つ・LiDAR・2 眼カメラのレンズ。寸法は battery_lidar_mount.scad と ai_car.xacro。車輪の左右の位置は見込み）。点群は車体の上に描く
- ダッシュボードの温度（ラズパイ・AI HAT+・Jetson の CPU/GPU）を、バーと数字の両方で温度ごとに色分けする（45℃ 未満 青 / 60℃ 未満 緑 / 70℃ 未満 黄 / 80℃ 未満 橙 / 80℃ 以上 赤）
- ダッシュボード: 「Raspberry Pi 5 — CPU」と Jetson のカードの 2 行目（タイトルの下）に OS の名前（`/etc/os-release` の `PRETTY_NAME`）を出す。マウスを当てると、ラズパイはカーネル、Jetson は L4T の版が出る。`system_monitor_node` が `/system_status` に `os`・`kernel` を足した（Jetson は前から `os` を送っている）
- ダッシュボード: 「ラズパイを更新」「Jetson を更新」のあいだ、「更新中」の横に進み具合（例: 「更新中 45 %」）を出す。更新スクリプトが `apt-get install -o APT::Status-Fd=3` の `dlstatus`（ダウンロード、0〜30 %）と `pmstatus`（インストール、30〜100 %）を `/run/ai-car-upgrade.progress`・`/run/jetson-upgrade.progress` に書き、`system_monitor_node`・`jetson_status.py` が `upgrade_percent`・`upgrade_phase` として送る。`apt-get update` のあいだは「更新の準備中」。いまダウンロードかインストールかは、印にマウスを当てると出る
- ダッシュボード: Jetson カードと同じように、カメラ・LiDAR・Raspberry Pi 5 — CPU・AI HAT+・IMU・落下防止センサーのカードのタイトルの横にも、つながっているかの印（接続中 / 途絶 / 未受信。カメラは映像なし、AI HAT+ は未検出・ドライバ未導入・無効、落下防止センサーは未配線・未接続も）を出す。LiDAR・IMU は 2 秒、`/system_status` は 3 秒届かないと途絶（`renderLinks`）
- 3D 部品（ふた `lid.stl`）: 2 眼カメラの板を留めるふたの前端の柱 2 本の M3 の穴を貫通にした。板の上の M2 のネジ 2 本の後ろに、M2 ナットの六角のくぼみ（二面幅 4.4 mm、深さ 2.5 mm）とネジの先の Ø2.4 の穴を開けた。IMU の台を LiDAR の後ろの柱 2 本の間（`imu_c` [90, 145] → [65, 122.3]）へ移して -90° 回し、ピンヘッダーの開いた側を Pi 側（後ろ）に向けた。ふたの後ろ端の結束バンドの受け（LiDAR とカメラの USB）は X 69 → 86 mm へずらした
- Jetson カードの「セキュリティ更新」の「全部」の数から、NVIDIA の部品（自動でもボタンでも更新しない、今は 48 個）を除いた
- ラズパイの再起動は、押してから 2 秒後ではなく 10 秒後にした。そのあいだに Jetson の再起動ボタンを押しても受け付け、Jetson に伝えてからラズパイを再起動する。前はラズパイ → Jetson の順に押すと、Jetson に伝わらなかった
- ダッシュボードの「Jetson」カードを、いちばん下から「Raspberry Pi 5 — CPU」の右へ移した（幅 2 列、中は 2 × 2）。ラズパイと Jetson の状態を同時に見られる。AI HAT+・IMU・落下防止センサーは、その右へ
- ラズパイの再起動は、Jetson への再起動の頼みが残っていれば、伝え終わるまで（最長 10 秒）待ってから再起動する。前は 2 秒後に再起動したので、ラズパイと Jetson を続けて押すと Jetson に伝わらなかった
- Jetson の状態を送る間隔を 5 秒から 1 秒にした（`jetson_status.py --interval` の既定）。「未接続」になるまでも 15 秒から 5 秒にした（`JETSON_STATUS_TIMEOUT`）。Jetson で 1 回集めるのに CPU 約 0.011 秒なので、1 秒ごとでも CPU 1 コアの約 1 %
- ダッシュボードの Jetson カードから「電源モード」「ファン」「物体検出」（NanoOWL、止めている）の行を消した。「会話の AI」を「qwen2.5:3b / 稼働中」（読み込み中のモデル / 状態）の順にし、セルが狭いときはモデル名を省略せずに折り返す（`td.v.wrap`）。Jetson から送る値はそのまま
- Jetson の会話の AI（`qwen2.5:3b`）を、いつもメモリに読み込んだままにした（`jetson/ollama/`: `voice.conf` に `OLLAMA_KEEP_ALIVE=-1`、電源を入れたときに読み込む `ollama-preload.service`）。5 分使わないと外れて、ダッシュボードの「会話の AI」にモデル名が出なかった。外れているときの表示は「稼働中 / なし」（短くして、文字が切れないようにした）
- ダッシュボードの Jetson カードの「会話の AI」を「稼働中 / qwen2.5:3b」（状態 / 読み込み中のモデル）の 1 行にし、その下に「GPU / CPU」（GPU と CPU で動く割合、`ollama ps` の PROCESSOR と同じ）と「GPU / 全体」（GPU に載っている量 / モデルの大きさ、GB）を足した。`jetson_status.py` は Ollama の `/api/ps` の `size`・`size_vram` の合計を `llm_size_mb`・`llm_vram_mb` で送る。GPU が 90 % 未満のときは黄色（CPU で動く分だけ返事が遅くなる）。「読み込み中」の行はなくした
- 2 眼カメラを 3D の板（`cam_mount`）に USB 端子を上にして付け替えたので、`stereo_camera_node` の `rotate_180` を true → false にした（ノードの既定も false）

### Added
- 2 眼カメラのキャリブレーションの道具。ダッシュボードのカメラカードの「キャリブレーション」の「撮影」（`POST /api/camera/calib_capture`、API トークンが必要）で、`stereo_camera_node` の `~/capture_calib`（std_srvs/Trigger）が、その時の左右の画像（片目 1280×720）で市松模様（内側の角 9×6）を探し、左右とも見つかれば `~/AI-CAR_ws/calib/stereo/pair_NNN_left.png` / `_right.png` に保存する。`ros2 run ai_car_web stereo_calibrate`（`ai_car_web/stereo_calib.py`）が左右のゆがみ・向きのずれ・レンズの間隔・画角を求めて `stereo_calib.yaml` に書く。印刷用の市松模様（A4、1 マス 24 mm）と手順は `docs/calib/`。距離の計算はまだしない
- ダッシュボードの「Raspberry Pi 5 — CPU」カードに、Jetson と同じ更新の行（「セキュリティ更新」「再起動」「最後の自動更新」）と「ラズパイを更新」ボタンを追加した。`system_monitor_node` が `apt-check` で 1 時間に 1 回（とボタンの更新のあと）数を調べ、`/system_status` の `updates` で送る。ボタンは `POST /api/system/upgrade`（走行中・自動運転中は断る）で `ai-car-upgrade.service`（`systemd/ai-car-upgrade.sh`、ROS 2 も含めて更新、消える部品があるときはやめる）を始める。sudo は `systemd/ai-car-upgrade.sudoers` でこのサービスを始めることだけ許す。自動のセキュリティ更新（unattended-upgrades、Ubuntu の既定、自動の再起動なし）は前から動いている
- ダッシュボードの Jetson カードに「Jetson を更新」ボタンを追加した。押したときだけ、NVIDIA の部品（JetPack）以外を更新する（`jetson/status_reporter/jetson-upgrade.sh`・`jetson-upgrade.service`・`jetson-upgrade.sudoers`）。更新中は「更新中」、終わると「前回は成功 / 失敗」と出る
- ダッシュボードの「Raspberry Pi 5 — CPU」と「Jetson」のカードに、IP アドレス（Tailscale・Wi-Fi など。lo・Docker は出さない）と「再起動」ボタンを付けた。押すと確認の画面が出る。ラズパイは `POST /api/system/reboot`（走行中・自動運転中は 409 で断り、止めてから 2 秒後に `sudo -n systemctl reboot`）、Jetson は `POST /api/jetson/reboot`（次に状態が届いたときの返事に `reboot: true` を入れ、`jetson_status.py` が再起動する）。どちらも API トークンが必要。パスワードなしで `systemctl reboot` だけを許す sudoers（`systemd/ai-car-reboot.sudoers`、`jetson/status_reporter/jetson-reboot.sudoers`）が要る。IP は `system_monitor_node` の `/system_status` の `ips`、`jetson_status.py` の `ips`（30 秒ごとに調べる）
- ダッシュボードに「Jetson Orin Nano Super — AI 担当」カードを追加。Jetson の新しい `jetson/status_reporter/jetson_status.py`（`jetson-status.service`、標準ライブラリだけ）が 5 秒ごとに温度（CPU・GPU）、CPU / GPU の使用率、メモリ・スワップ・ディスク、消費電力（INA3221 の `VDD_IN`）・電源モード・ファン、AI の部品（声→文字 whisper-server・会話の AI Ollama と読み込み中のモデル・文字→声 Kokoro・物体検出 NanoOWL）が動いているか、セキュリティ更新の残り（`apt-check`、1 時間に 1 回）・再起動が必要か・最後の自動更新の時刻を `POST /api/jetson/status`（API トークンが必要）へ送る。`dashboard_node` は最新の 1 件を覚えて `/api/status`・`/ws` の `jetson_host` に出し、15 秒届かないと「未接続」にする。表示だけで、速度や安全の判定には使わない。「システム構成」タブにも「状態」のやりとりを足し、Jetson の説明を今の状態（声の AI が稼働中、NanoOWL は停止中）に直した
- プロジェクト説明に「システム構成」タブを追加。AI-CAR（Raspberry Pi 5）・Jetson Orin Nano Super・M5 スタックちゃん・ブラウザ・家の人のつながりを図にし、やりとり（① カメラの画像 `GET /api/camera/snapshot` ② 物の名前・位置 `POST /api/jetson/detections` は稼働中、③ 声の命令 `POST /api/cmd_vel`・`/api/stop`、④⑤ スタックちゃんと Jetson の声・映像・返事は予定で点線）と機械ごとの役割を表にした。内容は `architecture.yaml` の `system`
- ラズパイ台の Pi 5 を左へ 32 mm 寄せた（`pi_cx` 79 → 47 mm）。カバーの左の壁に電源ボタンを押す穴（18 × 11 mm、Y 22〜40 mm）をあけ、カバーを付けたまま指先か細い棒で押せるようにした。右の USB / LAN の口からカバーの右の壁まで約 29 → 61 mm に広がり、ストレートの USB プラグも入る。穴をよけるため、カバーの後ろのフックを Y 30 → 54 mm、受けを Y 18 / 42 → 42 / 66 mm に移し、通気口も Pi に合わせて左へ移した。`pi_base.stl`・`cover.stl` を作り直した（ボタンの位置は図面に寸法がないので広めに見込み、実物では未確認）
- 3D プリント部品を作り直した（Pi のまわりをすっきりさせ、前方カメラを USB の 2 眼カメラにしたため）。Camera Module 3 の板・ボス・フラットケーブルの通り道と、液晶の台・カバーの液晶の窓をなくした。2 眼カメラ（基板 80 × 17 mm、レンズの間隔 約 60 mm）は、USB 端子を上にして、ふたの前（LiDAR のモーターの下）に立て、左右のレンズの真ん中を LiDAR の回転中心にそろえた。実測（レンズは基板から 26 mm・太さ 18 mm、四隅の M2 の穴の中心はふちから 1.5 mm、裏の部品 2 mm）に合わせ、新しい板（`cam_mount.stl`）の支柱 4 本に前から M2 × 6 mm で留め、板はふたの前端の面に当てて左右の耳をふたの柱に M3 × 8 mm で留める。L 字の USB-C プラグが入るように、基板の上端を LiDAR のモーターの下端から 15 mm 下げた（レンズの中心は天板から 40.4 mm）。レンズの先はカバーより 13.3 mm 前に出るので、カバーの前面にはレンズごとの窓（Ø18 mm + 片側 1.5 mm）を下の端から切り込み、左右の窓の間（基板の中央・USB 端子・チップ）は壁で守る。加速度センサー（GY-BNO055）の台は Pi の右からふたの上・LiDAR のヘッドの下へ移した（台の上端は天板から 72.3 mm、LiDAR の中央の基板の下まで約 10 mm）。カメラの位置に合わせて `camera_offset_x_m` 0.053 → 0.079・`camera_offset_y_m` −0.044 → 0.030・`camera_height_m` 0.128 → 0.112・`corridor_center_y_m` 0.036 → −0.038 と、URDF の `camera_link`・`imu_link` を CAD の値にした（実物ではまだ測っていない）。`lid.stl`・`pi_base.stl`・`cover.stl` を更新、`cam_mount.stl` を追加し、図を更新（`camera_back.png`・`camera_ribbon.png` は消した）。IMU の向きが変わったので、ROS の IMU の軸の補正はまだしていない。カメラは今の付け方のままなので `rotate_180` は true のまま（この板に付け替えたら false にする）
- USB の 2 眼カメラ（ELP 3D USB Camera、32e4:0035）を前方カメラとして使う `stereo_camera_node` を追加。左右横並びの 2560×720 MJPG を V4L2（OpenCV）で読み、上下逆さまに付けているので 180° 回し（左右の画像も入れ替わる）、左目を 960×540・JPEG 品質 80 にして、これまでと同じ `/camera/image_raw/compressed` に出す。ダッシュボード・`perception_node`（Hailo-8 YOLO）・`floor_obstacle_node`・Jetson はそのまま使える。`dashboard.launch.py` に `camera_type`（既定 `stereo`、`picam` で Camera Module 3 の `camera_ros` に戻せる）を追加。CPU は 30fps で約 108%、15fps で約 52% だったので 15fps にした（`CAP_PROP_BUFFERSIZE` を 1 にするとカメラが 15fps に落ちるので設定しない）。`camera_hfov_deg` は仮に 120°（`floor_obstacle_node` の縦は 88.6°）。広角でゆがみがあるので、画角・取り付け位置（`camera_offset_*`・`camera_height_m`）は実測して直す必要がある。2 眼カメラをつないだときの電源は、取り込み中 4.94〜5.0V・1.32A（つなぐ前 0.98A）、`get_throttled=0x0`
- LiDAR の図に、カメラの見える範囲（`camera_hfov_deg` 66° の扇形、カメラの取り付け位置から）と、カメラで見つけた物（Jetson は水色、YOLO は緑 / 赤）の位置・名前・距離（「段ボール箱 0.75m」）を重ねて表示。LiDAR の図は車の前がいつも上なので、写真と見比べやすくするため。距離が分からない物は方向だけ点線で表示。`/obstacle_status` に `camera_offset_x_m` / `camera_offset_y_m` を追加
- Jetson Orin Nano Super で AI-CAR のカメラ画像の物の名前を見分ける仕組みを追加（表示のみ、速度は変えない）。Jetson の `jetson/owl_detector/owl_detector.py` が `GET /api/camera/snapshot` の画像を NanoOWL（言葉で物を探す AI、`prompts.json`）にかけ、重なった枠を 1 つにまとめて `POST /api/jetson/detections`（API トークンが必要）へ送る。`dashboard_node` はそれを新しいトピック `/jetson_detections` に流し、`perception_node` が同じ方向の LiDAR の距離を付けて `/obstacle_status` の `jetson` に入れる。ダッシュボードのカメラ映像に水色の枠と「段ボール箱 0.61 m」のような名前・距離、表に「Jetson 検出」を表示。実機の画像（960 × 540）で袋 0.69・段ボール箱 0.62 を検出、1 枚約 35 ms。白い箱は「段ボール箱」（0.50）になり、色の言い分けは苦手
- LiDAR の画面の「前方」を前方カメラの正面に固定。実測（カメラの画面の真ん中のボトルが LiDAR で右 4°・0.47 m）から `scan_angle_offset_deg` を 0° → −1.7° にし、`dashboard_node`・`perception_node`・`autonomy_node` と URDF の `laser` の向き（`laser_yaw_deg`）を同じ値にした。前に入れた「カメラの正面で前方を合わせる」ボタン（`POST /api/lidar/align`、`~/.config/ai_car/lidar_calibration.yaml`）は使わないので消した。LiDAR 点群の表示範囲を自動から 3 m の固定にし、3 m より遠い点は描かない
- カメラと LiDAR の取り付け位置の差の補正を進めた。`perception_node` は LiDAR の点をカメラのレンズの位置（`camera_offset_x_m` 0.053 / `camera_offset_y_m` −0.044）に移し、方位だけでなく距離もカメラから前方への距離で返す（これまでは LiDAR の中心からの距離で、カメラより約 5 cm 遠く出ていた）。床の検出（`floor_obstacle_node`、カメラから前方への距離）と同じ基準になり、「低い障害物」の比較と人・動物の減速・停止の距離がずれない。画像の横位置から方位への変換を、比例（`(0.5 − x) × HFOV`）からピンホールの式（`atan((0.5 − x) × 2 tan(HFOV/2))`）に変え、`floor_obstacle_node` と同じにした（画面の 1/4 の位置で約 1.5° ずれていた）。URDF（`ai_car.xacro`）の `laser` と `camera_link` を仮の位置から CAD の位置に直した（天板の中心から LiDAR は前 43 mm・左 8 mm・床から 175 mm（光の高さは推定）、カメラは前 96 mm・右 36 mm・床から 128 mm）。SLAM の TF に使う
- SLAM（地図と自己位置）のソフトを用意。`slam_toolbox`（online async）を `slam.launch.py` で起動し、`dashboard.launch.py` の `use_slam:=true` でも読み込む（既定 false）。`robot_state_publisher` が URDF から `base_link → laser` の TF を出す。車輪のオドメトリ（`/odom`）がまだ無いので、`odom → base_footprint` は固定の TF（`odom_source:=none`）にして、位置は LiDAR のスキャンどうしの照合だけで出す（`minimum_travel_*` 0）。設定は `config/slam_toolbox.yaml`（5 cm / セル、12 m まで）。ダッシュボードに「地図と自己位置（SLAM）」カードを追加し、`/map` を PNG（`/api/slam/map.png`）にして自己位置（`/pose`）の矢印と表示、「地図を保存」（`/api/slam/save` → `/slam_toolbox/save_map`、`~/AI-CAR_ws/maps` に .pgm / .yaml）。ラズパイに `ros-jazzy-slam-toolbox` を入れた。地図の保存は `nav2_map_server` の `map_saver_cli` を使うので `ros-jazzy-nav2-map-server` も入れた（無いと save_map が result 255 で失敗する）。保存した地図（`maps/`）は git に入れない
- カメラで床の上の低い障害物（LiDAR の光が上を通る物）を見つける `floor_obstacle_node` を追加。カメラの高さ（`camera_height_m` 0.128 m）と向き（`camera_pitch_deg` 0°）から、画面の行ごとの床までの距離を計算する。通り道（車体の中心 ± 0.15 m、1.5 m 先まで）の中を各列の下から上へ見て、床の色（いちばん近い 0.35〜0.45 m の帯から覚える Lab の色）と違う所が 3 行続いた所を足元とし、幅 3 cm 以上・3 コマ中 2 コマで確定して `/floor_obstacle_status` に 5 Hz で出す。`perception_node` は同じ方向の LiDAR の距離がカメラより `floor_low_margin` 0.15 m 以上遠い（または無い）ときに「低い障害物」とし、0.8 m で減速、0.45 m で停止と判定して `/obstacle_status` の `floor` に出す。`floor_guard: true` のときだけ `level`・`speed_scale` に反映する（既定は `false` で表示のみ）。ダッシュボードの障害物の欄に「低い障害物」の行、カメラ映像に足元の線を表示。`use_floor`（既定 true）
- 人・動物（`living_labels`: 人・犬・猫・鳥）をカメラの AI 検出（YOLOv8m）で見つけたら、LiDAR より早めに減速・停止する判定を `perception_node` に追加。カメラの前方（画面の中央半分）に写り、LiDAR の同じ方向の距離が `living_slow_distance` 1.5 m 以内なら減速、`living_stop_distance` 0.6 m 以内なら停止。`/obstacle_status` の `living` に判定を出し、ダッシュボードの障害物の欄に「人・動物」の行を追加。`living_guard: true` のときだけ `level`・`speed_scale` に反映する（実機の準備ができるまでは `false` で表示のみ）
- Raspberry Pi 5 — CPU カードで、コアごとの使用率（C0〜C3）を表の下から、全体の CPU 使用率のバーのすぐ下へ移動
- 3D プリントタブの組み立て図 3 つ（組み立て図・カバー付き・カバー付き・試験台）に、天板の下の車輪・モーター・モーターの台（購入品、印刷しない）を表示。OSOYOO の図面の寸法で参考の形を作った（`hardware/3d/drivetrain/`、`wheels.stl`・`motors.stl`・`holders.stl`、天板と同じ座標）。`architecture.yaml` の `print3d.refs` に置き、組み立て図だけで使う（部品の一覧・ダウンロードには出さない）。組み立て図の凡例は、はみ出すときに折り返す。`setup.py` で `drivetrain/` の STL・SCAD もインストール
- Raspberry Pi 5 — CPU カードのファンの下に、メモリ（使用 / 合計 [GB] と使用率）と Swap 使用率を追加（`/system_status` の `memory` を表示）
- 車体を載せて車輪を浮かせる試験台を追加（`hardware/3d/test_stand/`、`test_stand.stl` 1 個、167.4 × 202 × 88 mm）。カバーとバンパーを付けたまま、天板の 4 隅の下面（25 × 15 mm）を床から 80 mm で受ける（車輪は約 10 mm 浮く）。車体とのすき間は 1 mm（カバーの左右の壁の外側に位置決めの壁、受け面の外側はカバーの壁の下端とバンパーから 1 mm 下げる）。4 隅の柱は厚さ 10 mm の床板でつなぎ、床板は外周の枠 8 mm と斜めの格子のリブ 5 mm の中抜き、柱の内側に三角の補強。3D プリントタブに部品と「組み立て図（カバー付き・試験台）」を追加（`setup.py` で `test_stand/` の STL・画像・SCAD もインストール）。車輪の寸法は仮の値
- 3D プリントタブの「組み立て図（カバー付き）」で、カバーが 20 mm 低く、前後が反転して表示され、カメラの板と LiDAR の柱がカバーを突き抜けて見えていた問題を修正。`cover.stl` は X 軸まわりの 180° 回転で上下を返しているので、立体図の配置に `rotate_x` を追加し、カバーを `rotate_x: 180`・`translate: [0, 205.5, 82.4]`（`cov_oy0 + cov_oy1`、`cov_oz`）で置く
- ふたの前端のカメラの板のネジ穴 4 か所を、M2 のねじ込み穴（深さ 6 mm）から、M2.5 のネジがボスと板を貫通する Ø2.9 の通し穴に変更（`cam_scr_m`）。カメラの前から M2.5 × 12 mm を通し、板の裏でナットで留める。下の 2 か所の裏のナット（Ø5.8）が補強リブに当たらないよう、板の幅を 28 → 32 mm にした（リブは両端のまま外へ 2 mm ずつ）。カバーのカメラの切り欠きも 30 → 34 mm に広がる。`lid.stl`・`cover.stl` と `camera_mount.png` を更新し、板の裏から見た `camera_back.png` を追加
- 上面カバーを 20 mm 高くした（`cov_top` 60 → 80 mm。上面の外側は天板から 82.4 mm、`cover.stl` の高さは 67.9 → 87.9 mm）。Pi の 3 段の上端から上面の裏までは 26 mm、Pi の支柱の長さは 31 mm まで使える。LiDAR のヘッドがカバーの上に出るよう、ふたの LiDAR 取付柱も 28 → 48 mm にした（取付面は天板から 70.4 → 90.4 mm、カバーの上面より 8 mm 上。`lid.stl` を更新）。柱の下の座ぐりが 48 mm の深さになるので、軸が Ø5 より細く長さ 50 mm 以上のドライバーで留める。後ろの斜面は上端が高くなった分だけ急になり、液晶の窓は上に長くなった。バッテリーの残量表示からカバーの上面までは約 47 mm。`cover.stl`・`lid.stl` と `assembly.png`・`side.png`・`wiring.png`・`wiring_front.png`・`cover_assembly.png`・`cover_right.png`・`cover_rear.png`・`battery_display.png` を更新
- 落下防止センサー（VL53L1X ×2、前後バンパー）をソフトの上で組み込んだ（配線はまだで、配線色は未定）。新しい `cliff_node` が前後の床までの距離を測り、段差の判定を `/cliff_status` に 20 Hz で publish する（距離が `cliff_distance_m` 0.15 m を超えるか床が見えない状態が 2 回続くと段差）。初期アドレス 0x29 が BNO055 と重なるので、XSHUT（前 GPIO17 / pin 11、後 GPIO27 / pin 13）を 1 台ずつ上げて 0x30 / 0x31 に変える。`drive_mode_node` は前が段差なら前進、後ろが段差なら後退を止め、自動運転は停止にする（`cliff_guard`）。未配線の間は `cliff_node.wired: false` で I2C / GPIO に触らず「未配線」だけを配信し、走行は止めない。ダッシュボードに「落下防止センサー」カード、`gpio_pins.yaml` に予定のピン（配線色は空欄）、プロジェクト説明にノード・トピック・安全機構を追加。`use_cliff`（既定 true）
- 3D プリントタブの「立体図（回して見る）」で、マウスのホイールを押したままドラッグすると、ブラウザの自動スクロールが始まってページ全体が上下に動いていた。立体図の上ではホイールのクリックで自動スクロールしないようにし、注視点の移動（右ドラッグと同じ）に使う
- 3D プリントタブの「立体図（回して見る）」で、ドラッグで回すときの中心を、押した所の部品の面の点にした（何もない所を押したときは、これまでどおり表示の中心）。これまでは部品全体の箱の中心のまわりに回っていたので、拡大して上下にドラッグすると、見ている所が画面の上下へ大きく動いた。また、大きさを最初の向きで決めて固定し、回すたびに拡大率が変わらないようにした
- 上面カバーの印刷用 STL（`cover.stl`）が、組立図を鏡に写した形になっていた（上面を下にするのに Z 方向の `mirror` を使っていた）ため、印刷すると「AI-CAR」の文字が裏から見た向きになり、充電口・カメラの切り欠き・液晶の窓も左右が逆になっていた。X 軸まわりに 180° 回す形に直した。カバーのフックを天板の前後の端から 30 mm（左右とも Y 30 / 170 mm、以前は 45 / 193 mm）へ移動。右前のフックは充電口の下の細い帯にあり、たわませる長さが取れないので、切れ目のない固定の爪にした（`cov_hook_fixed`）。天板の上面に載る受けは、フックの両隣（前後に 12 mm）と中央に置き直した（右 5 か所、左は液晶の台のベースをよけて 4 か所。以前は左右 3 か所ずつ）。`cover.stl` と `cover_assembly.png`・`cover_right.png`・`cover_rear.png` を更新
- 加速度センサー（GY-BNO055）の台の奥の長辺（Pi 側、-X）の壁の上端に、内側へ 3 mm・厚さ 3 mm の出っ張りを付けた（`imu_lip`・`imu_lip_t`）。これまでは基板を段に載せるだけで、上から押さえるものがなく固定できなかった。出っ張りの下面は基板の上面から 0.3 mm 上。基板は右の開いた側から斜めに入れ、Pi 側の縁を出っ張りの下に差し込んでから段に載せる。`pi_base.stl` と `sensors.png` を更新
- バッテリー箱の開口と反対側（左）の端の壁を、内側へ 2 mm 厚くした（`end_fill`、2.5 → 4.5 mm。外形は変えない）。実物では長手方向に約 2 mm のすき間があり、厚さ 2 mm のプレートを入れるとがたつきが止まったので、その厚さを箱に反映した。確認用のプレート（`bat_shim.stl`）はなくした。バッテリーが 2 mm 開口側へ寄るので、ふたとカバーの残量表示の窓も 2 mm 右へずらした。印刷し直すのは box.stl・lid.stl・cover.stl
- ラズパイ台の Pi 5 の受け 4 か所を、M2.5 の六角支柱（幅 5 mm）を差し込む丸い穴（Ø6.2、深さ 5 mm）に変えた。丸い穴なので、支柱を回して向きを合わせなくても入る。支柱は台の裏から M2.5 × 6 mm のネジで留める（ネジの頭は座ぐりに沈める）。ボスの高さは 6 mm のままで、太さは Ø6 から Ø9.4 にした。Pi の高さは、支柱の長さ `pi_so_l` から計算する（`pi_z`）。`pi_base.stl` と `sensors.png` を更新
- ラズパイ台の左側で、液晶の台のベース（`wing`）と後ろ左の 2 本の腕の間に残っていたすき間（ベースの右の縁の幅 1 mm の貫通したすき間 2 か所と、ベースの前後の角と腕の間の切れ込み 2 か所）をなくした。ベース・2 本の腕・Pi のボスの左の角を `hull()` で厚さ 3 mm の 1 枚の板にまとめた。外形の大きさは変えていない。`pi_base.stl` と `sensors.png`・組み立て図・配線図・`top.png` を更新
- 加速度センサー（GY-BNO055）の台の短い方向（X）を、ピンヘッダーの側で 2.56 mm 短くした（`imu_hdr`）。基板の下のピンヘッダーの列は +X 側の長辺に沿って全長にあり、その幅の分は台（前後の段）に当たって入らなかった。台は基板の Pi 側の縁から 9.44 mm までを受け、ピンヘッダーの列は台の外にはみ出す。`pi_base.stl` と `sensors.png` を更新
- 加速度センサー（GY-BNO055）の台で、溝の上側の押さえ（縁 1 mm）をなくした。基板の上面は縁までチップ抵抗・コンデンサーがあり、実物では押さえに当たって溝に入らなかった。基板は 3 辺の内側の段（`imu_ledge` 1 mm）に下から載せ、壁（基板の上面より 1.5 mm 高い）で横ずれを止める。上から入れて、右の縁をテープかホットボンドで留める。`pi_base.stl` と `sensors.png` を更新
- ラズパイ台の Pi 5 のボスを 2 mm 右（+X）へ移動（`pi_cx` 77 → 79）。Pi の -X 側の短辺と液晶スタンドの右端のすき間が 0.65 mm しかなく、実物では基板と PCIe のフラットケーブルがスタンドに当たって、ボスとスペーサーの位置がずれていた（すき間を 2.65 mm にした）。LAN 端子とのすき間を保つため、IMU の台と下の板も 2 mm 右へ移動（`imu_c` [134, 25.6]、`imu_pad` X 124〜141.5 mm）。`pi_base.stl` と `sensors.png`・組み立て図・配線図・`top.png`・`side.png` を更新
- 落下防止センサー（VL53L1X）の受けの窓を、実物の下面のレンズのカバー（12.2 × 7.4 mm、基板の中心から約 1.9 mm 片寄り、縁は基板の長辺まで）に合わせて変更。これまでの窓（22 × 7.7 mm、長辺の縁 1.5 mm で受ける）ではカバーが縁に当たり、基板が入らなかった。窓は幅 13.4 mm（`tof_win`）で長辺の方向は受けの穴いっぱいに開け、基板は左右の耳（丸穴の部分）で受ける。丸穴の部分の開口はなくした。`bumper.stl` と `bumper_under.png` を更新
- 加速度センサー（GY-BNO055）の台を、液晶の取り付けに干渉しないよう Pi の左側から右側（USB・LAN の側、`imu_c` = [132, 25.6]）へ移動。ピンヘッダーのある長辺をふさいでいた四方の壁をやめ、その長辺（+X）を開けて、残りの 3 辺の溝で基板の縁を上下から押さえる形にした（基板はジャンパー線を差したまま右から差し込む）。台の下に 3 mm の板（`imu_pad`）を足し、LAN 端子・天板の穴のネジ頭・後ろ右のモーターのネジをよける。IMU の配線は Pi の右後ろから上を通して GPIO ヘッダーへ（約 17 cm）。`pi_base.stl` と `sensors.png`・組み立て図・配線図・`top.png`・`side.png` を更新
- プロジェクト説明の「ハードウェア構成」の構成ブロック図とデバイス一覧で、バッテリーを 2 個に分けて表示（「バッテリー（Pi 5 用）」→ DROK、「バッテリー（モーター用）」→ Motor HAT）。`architecture.yaml` のデバイスに `feeds`（電源の供給先）を追加し、図の線はそこから引く
- ダッシュボードの「プロジェクト説明」の右に「開発日記」ボタンを追加。main の記録（PR のマージ・直接のコミット）を日付ごとに新しい順に並べ、PR へのリンク、CHANGELOG に追加した行、印刷し直す STL、分類（3D プリント / 配線 / ダッシュボード / ソフト / ドキュメント、変更したファイルから判定）を表示し、分類で絞り込める。`GET /api/dev_diary`（`ai_car_web/dev_diary.py`、HEAD が変わるまでキャッシュ）。読むリポジトリは `dashboard_node.repo_dir`（空ならインストール先を含むワークスペース）
- ダッシュボードの見出しの横と、プロジェクト説明の「概要」タブ・PDF の表紙に「開発者：ひらかわたかし（GitHub: github.com/hirakawa-takashi）」を表示（`architecture.yaml` の `overview.developer` / `developer_github`、GitHub はリンク）
- 天板の上に 3 mm 出ているモーター取付ネジ（28 × 28 mm の範囲 4 か所、左右の端から 7 mm・前後の端から 38 mm）をよけるため、上に載る部品の底に 29 × 29 × 3.5 mm のくぼみを付けた（`motor_scr_pts`・`motor_recess()`）。前の 2 か所は箱（床を 3 → 5 mm にし、フランジだけの部分に 5 mm の台を追加。箱・ふた・LiDAR・カメラが 2 mm 高くなる。左の結束バンドの受けを Y 128 / 168 mm へ移動）、後ろ左はラズパイ台の左側のベース（3 → 5 mm。IMU・液晶が 2 mm 高くなる）。後ろ右は上に部品がないので変更なし。`box.stl`・`pi_base.stl`・`cover.stl`（ふたの縁のリブと LiDAR の抜きの高さ）と `side.png` を更新し、`motor_recess.png` を追加。組み立て図のふたの高さを 38.4 mm に変更
- バッテリー本体の残量表示（%）をカバーの外から見られるよう、ふた（15 × 14 mm）と上面カバー（17 × 16 mm、縁は 1 mm 面取り）に窓を開けた。位置は上のバッテリーの表示の実測（ポートの短辺から 7〜20 mm、右の長辺から 9 mm〜）に合わせた（`bat_disp`）。窓の上を通っていたカメラのフラットケーブルは、ふたの上で 45° に 2 回折って左へ 30 mm ずらし（後ろ半分は X 75〜91 mm、`fpc_rx`）、ふたの後ろ端から下りたあと DROK の上で右へ戻す。ブリッジは Y 168 mm（前半）と X 83・Y 128 mm（後ろ半分）へ移動。ケーブルの必要な長さは約 22 cm → 約 28 cm（300 mm で足りる）。LiDAR の USB 変換基板はふたの上の左寄りに貼る。`lid.stl`・`cover.stl` と組み立て図・配線図・カバーの画像を更新し、`battery_display.png` を追加
- 印刷の材料を PLA に合わせて、バンパーの板ばねを 1.2 mm から 0.8 mm に薄くした（4 mm 逃げたときのひずみ 1.6 % → 1.1 %、PLA の降伏ひずみ約 2 % の半分ほど）。ストッパーは 6.8 mm、前面の板は 0.4 mm 後ろへ。カバーのフック（ひずみ約 0.9 %）はそのまま。`bumper.stl` を更新し、材料の説明を PLA に変更
- 天板の厚さを実測の 2 mm に変更（`plate_t`、以前は 3 mm と仮定）。カバーのフックの爪が天板の裏から 1.2 mm 離れてがたつかないよう、爪の掛かり面を天板の裏から 0.2 mm に合わせた。`cover.stl`・`cover_hook.png` を更新
- 落下防止センサー（VL53L1X）の傾きを 30° から 45° に変更。床を見る位置がバンパーの前面から 1〜3 cm 先から 4〜8 cm 先になり、0.3 m/s でも止まる余裕ができる。上から落とし込む穴が天板の角にかからないよう、受けを 4.5 mm 前へ出した（`tof_dy` 14 mm）。`bumper.stl` を更新し、視野の図 `tof_view.png` を追加
- 3D プリントタブの「立体図（回して見る）」で、右ドラッグ（または Shift ＋ドラッグ）で注視点（回転の中心）をずらせるようにした。部品の切り替え・「向き・位置を戻す」・ダブルクリックで元に戻る
- バンパーの衝撃がネジに集中しないよう、左右の腕の下に爪を追加。前は箱のフランジの前の縁、後ろはラズパイ台の腕の端（平らな端を追加）に当て、左右 2 か所の面で受ける。`bumper.stl`・`pi_base.stl` を更新し、断面図 `bumper_hook.png` を追加
- 検出物体の距離で、カメラと LiDAR の取付位置の差を補正。3D マウントではカメラが LiDAR の中心より右 44 mm・前 53 mm にあり、同じ位置とみなすと方位が 1 m で約 2.5°、0.3 m で約 8° ずれていた。LiDAR の点をカメラから見た方位に直して照合する（新パラメータ `camera_offset_x_m` 0.053 / `camera_offset_y_m` −0.044。距離は LiDAR からの値のまま）
- ラズパイ台の液晶スタンドの左の支えと枠がベースの左端（X 4 mm）からはみ出して浮いていたため、ベース（`wing`）を X 1 mm まで広げてスタンド全体を載せる。`pi_base.stl` と `sensors.png` を更新
- 3D プリントタブの STL・画像が、ラズパイで更新したあとも古いまま表示されることがある問題を修正。`/` と `/print3d/*` に `Cache-Control: no-cache` を付け、`/api/architecture` の `print3d.rev`（print3d のファイルの最終更新時刻）を URL に `?v=` として付ける
- ラズパイ台の加速度センサー（GY-BNO055）の台を実物の基板 12 × 20 mm に合わせ、四方を壁で囲む形に変更（Pi 側の壁にケーブル穴 13 × 19 mm）。液晶の枠の底の下を台まで埋めて浮かないように変更。上面カバーとバンパーの手で触る縁に 1 mm の面取りを追加（外形は不変）。`pi_base.stl`・`bumper.stl`・`cover.stl` と組み立て図・配線図・カバー・バンパーの画像を更新
- カメラ（Camera Module 3）の取付を実物に合わせて正立（フラットケーブルが基板の下）に変更。箱の前面のボスをやめ、ふたの前端に立てた板（補強リブ 2 枚、ケーブルを通す下の窓付き）に M2 × 6 ×4 で留める。ケーブルは基板の下から後ろへ水平に折ってふたの上のブリッジへ。映像の 180° 回転は不要。カバーのカメラの窓は上面から前面までの切り欠きに変更（左の飾り窓は廃止）。`box.stl`・`lid.stl`・`cover.stl` と組み立て図・配線図を更新し、`camera_mount.png`・`camera_ribbon.png` を追加
- 天板全体を覆う上面カバー（`cover.stl`）を追加。工具不要で、左右 4 個のフックを天板の端の裏に引っかけて留める。右側面の充電口からカバーを付けたままバッテリーを充電できる。カメラ・液晶の窓、Pi の上の六角の通気口、LiDAR を付けたまま真上へ抜ける上面の抜き、「AI-CAR」の文字付き。K1C で一体で印刷できる（約 164 × 212 × 69 mm）
- 3D プリントタブの「立体図（回して見る）」に「組み立て図（カバー付き）」を追加（`print3d.assembly_views` に複数の組み立て図を指定できる。`assembly_view` 1 件も引き続き使える）
- 3D プリントタブの「立体図（回して見る）」に「組み立て図」を追加（最初に表示）。天板と 4 種類・5 個の部品を組み立てた位置に色分けして重ね、回して見られる。配置は `architecture.yaml` の `print3d.assembly_view`（部品ごとの `translate` / `rotate_z` / `flip_z`）で指定し、ブラウザで各 STL を移動して描画
- ラズパイ台の加速度センサー（GY-BNO055）の受けを、ピンヘッダー下向きに合わせて高さ 25 mm の台（四隅の柱 + 上端の位置決め枠、四方開放）に変更。画面を隠さないよう IMU を液晶の前へ、液晶を後ろへ入れ替え（`imu_lift` 25、`imu_c` [18, 64]、`lcd_y` 24）。`pi_base.stl` と組み立て図・配線図を更新
- プロジェクト説明に「3D プリント」タブを追加（`architecture.yaml` の `print3d`）。部品一覧（外形は STL から計算）、STL / OpenSCAD ソースのダウンロード、部品ごとの三面図（平面・正面・側面、寸法線付き）と立体図、ドラッグで回せる 3D 表示、印刷設定、ネジ一覧、組み立て手順、組み立て図・配線経路の画像を表示。`hardware/3d/battery_lidar_mount` の STL・PNG・SCAD を `share/ai_car_web/print3d` にインストールし、`GET /print3d/{file}` で配信
- Motor HAT 接続図の配線表に 1 本ごとの「備考」列を追加（Motor+ / Motor− は基板印字 M+ / M−、VCC / GND はエンコーダー電源 3V3 / GND、Encoder A / B は A 相（S1）/ B 相（S2）。`/api/motor_hat` の `wires[].note`）。回転・ドライバ情報は「回転 / ドライバ」列に分離
- エンコーダー VCC / GND の接続先表記を「Motor HAT (3V3 power)」「Motor HAT (Ground)」に統一（ピン番号表記「HAT pin 17 (3V3)」などを廃止。`/api/motor_hat` の `dest`・接続図・BOM・設定コメント）
- モーター 6 本の配線色をエンコーダー基板のコネクタ印字に基づき修正: Motor+（M+）黒 / Motor−（M−）赤 / VCC 白 / GND 黄 / Encoder A（S1）橙 / Encoder B（S2）緑（旧: Motor+ 緑 / Motor− 橙 / VCC 黄 / GND 白 / A 赤 / B 黒）。`motor_hat.yaml`・`gpio_pins.yaml`・`HARDWARE_BOM.md` を更新
- モーター 6 本の配線色をエンコーダー基板印字（M+ / M− / VCC / GND / S1 / S2）に基づき確定: Motor+ 緑 / Motor− 橙 / VCC 黄 / GND 白 / Encoder A（S1）赤 / Encoder B（S2）黒（旧: Motor− 白 / VCC 青 / GND 黒 / A 緑 / B 黄）。`motor_hat.yaml`・`gpio_pins.yaml`・`HARDWARE_BOM.md` を更新（接続図・一覧表・GPIO 表は YAML から描画されるため自動反映）
- プロジェクト説明モーダルのタイトル横に「PDF（全タブ一括）」ボタンを追加。7 タブの内容（配線図カード含む）を目次リンク・章ごとの改ページ付きの 1 ページにまとめて新規タブで開き、ブラウザの印刷から PDF 保存できる（印刷時は白背景・図は元配色）
- 電源を 12V→5.2V/5A 降圧コンバータに変更して低電圧が解消したため、カメラ取り込み・MJPEG 30fps、推論 15Hz、テレメトリ 10Hz、LiDAR 点群 720 点に戻す（IMU 20Hz、autonomy / joy 10Hz、液晶 2Hz は維持）。`config.txt` に `usb_max_current_enable=1` を設定
- CPU 使用率 20% 以下を目標に周期を見直し: カメラ取り込み 15fps（`FrameDurationLimits`）、推論 5Hz、テレメトリ 5Hz・LiDAR 点群 360 点（新パラメータ `scan_max_points`）、IMU 20Hz、autonomy / joy 10Hz、液晶 2Hz
- CPU 負荷軽減のためカメラ解像度を 1280×720 → 960×540 に変更（camera_node の JPEG 圧縮負荷を削減。検出側はレターボックスで 640×640 に揃えるため入力サイズ非依存）
- CPU 負荷軽減のため推論レート上限を 15 Hz（YOLOv8m の実効約 12 Hz は不変）、MJPEG 配信を 15 fps に変更（カメラ取り込みは 30 fps のまま）
- カメラ物体検出を YOLOv8m に変更し推論レートを 30 Hz に引き上げ（推論タイマー 0.2 s → 0.02 s で `inference_rate` 上限が実際に効くよう修正。従来は実効 5 Hz 上限）
- ダッシュボードにネイビー×シアンの計器パネル風テーマを適用（CSS のみ。カードのガラス風背景・数値の等幅フォント・状態バッジの発光・接続ドット / AUTO バッジのパルス・カメラ / LiDAR 枠のコーナーマーカー。レイアウトと表示内容は不変）
- GPIO 40 ピンヘッダー / Motor HAT 接続図カードをメイン画面からプロジェクト説明「ハードウェア構成」タブへ移動
- LiDAR (/scan) 表示の距離リングに数値ラベル（m）を追加
- プロジェクト説明ボタンと7タブの全画面モーダルを追加（`architecture.yaml` / `/api/architecture` による構成・安全機構・API・開発状況表示、dashboard.yaml の実値と生存ノード / Topic を反映）
- 運転モード切替・手動指令の安全停止を修正し、手動指令ウォッチドッグと起動時ゼロ出力、自律走行の後方距離未受信時の後退抑止、ダッシュボードの停止動作と任意トークン認証を追加
- ZJY-IPS130-V2.0（ST7789 1.3 インチ 240×240 IPS 液晶、SPI0、7 ピン CS なし）用 `lcd_display_node` を追加（spidev + libgpiod + Pillow。運転モード・自律行動・前方距離・障害物・電圧・CPU 温度・パッド接続・IP を描画、`/display_state` は従来コード互換）
- `gpio_pins.yaml` に ZJY-IPS130 液晶の配線色（GND 黒 / VCC 赤 / SCL 橙 / SDA 黄 / RES 緑 / DC 青 / BLK 紫）を設定
- 運転モード管理ノード `drive_mode_node` を追加（手動 / 自動 / 停止。`/cmd_vel_manual` と `/cmd_vel_auto` のどちらか一方だけを `/cmd_vel` に中継。`/drive_mode` 状態、`/drive_mode_request` 切替要求、自動進入条件・指令途絶・ゲームパッド切断時の安全停止）
- Level 1 自律走行ノード `autonomy_node` を追加（LiDAR 反応型: 前進 → 減速 → 空いている側へ旋回。`/cmd_vel_auto`、`/autonomy_status`）
- ゲームパッド: START 長押し 2 秒で手動 ⇄ 自動、BACK（自動中は B も）で停止
- ダッシュボード: 運転モードバッジ・3 ボタン（`GET/POST /api/drive_mode`）と自律走行カードを追加。7 セグに `AUto` / `StoP` を追加

### Changed
- 液晶（ZJY-IPS130-V2.0、ST7789）を構成から消した。`lcd_display_node.py`・`setup.py` の入口・`dashboard.launch.py` の `use_lcd_display`・`dashboard.yaml` の `lcd_display_node`・`gpio_pins.yaml` の液晶の 7 本（pin 16/17/18/19/20/22/23）・`architecture.yaml` の機器 / ノード / マイルストーン / 技術スタック・ダッシュボードの図の液晶・README のセットアップ・HARDWARE_BOM の行を消した。ハードウェア構成図のカメラの線を CSI → USB に直した
- 液晶（ZJY-IPS130-V2.0）を取り外したので、`dashboard.launch.py` の `use_lcd_display` の既定を `false` にした。液晶を戻すときは `use_lcd_display:=true`。IMU（GY-BNO055）は付けたまま
- `autonomy_node` の `scan_angle_offset_deg` の既定値を 180° → 0° にした（dashboard_node・perception_node の既定値とそろえる。dashboard.yaml を読まずに起動したときも前後が逆にならない）
- LiDAR の向きの補正 `scan_angle_offset_deg` を 180° → 0° にした（dashboard_node・autonomy_node・perception_node）。3D マウントでモーター側を前に向けたため、以前の取り付け（前が車体の後ろ向き）の 180° 補正で、点群の表示と前方の判定が前後逆になっていた（実機で確認）
- 試験台の車輪と車軸の寸法を、部品リストの製品（OSOYOO FlexiRover 520 モーター版）の図面の値にした。車輪の直径 80 → 80.59 mm（幅 39.1 mm）、車軸は天板の前後の端から 56 → 52 mm（シャーシ 1 段目の図面のモーターの台の穴 Y 37 / 67 mm）。受け面の奥行き（車輪の手前 1 mm まで）は 15 → 10.7 mm に縮むので、左右の幅を 25 → 40 mm に広げた（天板の下のモーターの台は Y 32 mm から）。受け面の天板の 4 隅の穴（Ø4.4）の下に Ø12 × 深さ 12 mm のくぼみを付け、上の部品を留めるネジの先・ナットをよける。`test_stand.stl` と画像を更新
- 箱の開口側の角にあるふたのボス 2 本が、開口の切り抜きで内側 2.5 mm 欠けていた（M3 のねじ込み穴の壁が 0.25 mm）のを、欠けのない円柱（壁 2.75 mm）に戻した。ボスはバッテリーの通り道にかかるため、バッテリーはふたを外して上から出し入れする（説明と `architecture.yaml` を修正）。印刷し直すのは `box.stl`
- `perception_node` のカメラ推論を YOLOv8m（640x640 / 78.9 GOP）へ更新。レターボックス前処理でアスペクト比を維持し、検出枠を元画像座標へ復元。信頼度 0.5 と複数フレーム確認（履歴3フレーム中2回）で誤検出を抑制
- 状態表示器を TM1637 7 セグから ZJY-IPS130-V2.0 液晶へ置き換え（launch 既定 `use_lcd_display=true` / `use_seg_display=false`。`gpio_pins.yaml`・BOM・README の配線を pin 16/17/18/19/20/22/23 の液晶接続に更新）
- `dashboard_node` の手動指令出力を `/cmd_vel` から `/cmd_vel_manual` に変更（`/cmd_vel` は `drive_mode_node` が発行）
- Motor HAT 接続図・一覧表を 1 モーター 6 本（Motor+ / Motor− / VCC / GND / Encoder A / Encoder B）すべて明示する形に変更（`/api/motor_hat` に `wires`）。エンコーダー VCC / GND は Motor HAT 上の 3V3 / GND ピンへ（`motor_hat.yaml` `hat.encoder.power_board`）
- OSOYOO 520 モーターの配線色をメーカー資料どおり（赤 Motor+ / 白 Motor− / 青 VCC / 黒 GND / 緑 Encoder A / 黄 Encoder B）に修正し、車輪表記を進行方向基準の「M1 前左」形式に統一
- OSOYOO 520 モーターエンコーダー（A/B 相）の Pi GPIO 直結割り付けを `motor_hat.yaml`（`encoder`）と `gpio_pins.yaml` に追加し、Motor HAT 接続図・一覧表・GPIO ヘッダー図に表示
- ダッシュボードに Motor HAT 接続図カードを追加（`config/motor_hat.yaml` で M1〜M4 と車輪位置を割り付け、`GET /api/motor_hat` で取得）
- TM1637 4桁7セグメントLED用 `seg_display_node` を追加し、ロボット状態コードを表示
- GY-BNO055 用 `imu_node` を追加し、I2C（0x29）から `/imu/data` を publish
- `gpio_pins.yaml` の BNO055 配線色を SDA 白 / SCL 灰へ更新
- ai_car_description パッケージを新規作成
  - CMakeLists.txt (ament_cmakeベース)、package.xml
  - urdf/ai_car.xacro: メカナム4輪・LiDAR・カメラ・IMU を含むロボット記述
  - launch/view_robot.launch.py: robot_state_publisher / joint_state_publisher（use_gui・use_rviz・use_sim_time 引数）
  - rviz/ai_car.rviz: RobotModel / TF / LaserScan 表示設定
  - ディレクトリ構造: config/, launch/, meshes/, rviz/, urdf/
- ai_car_web パッケージを新規作成（FastAPI Webダッシュボード）
  - dashboard_node: `/cmd_vel` publish、`/scan`・`/imu/data`・`/odom` 購読
  - REST API: `/api/status`, `/api/cmd_vel`, `/api/stop`、WebSocket `/ws`
  - static/index.html: メカナム操作UIとテレメトリ表示
  - config/dashboard.yaml、launch/dashboard.launch.py
  - 無指令タイムアウトによる自動停止
- LiDAR (`/scan`) の360度スキャンを点群マップ（Canvas）で表示し、LiDAR カードをカメラの次に配置
  - `dashboard_node`: LaserScan を直交座標の点群（最大720点に間引き）へ変換して `/api/status` の `scan.points` で配信
  - `dashboard.launch.py`: `rplidar_ros`（`rplidar_composition`）を `use_lidar` 引数で起動
  - `config/dashboard.yaml`: RPLIDAR のシリアルポート（by-id）・ボーレート・`frame_id` を追加
- 障害物判定ノード `perception_node` を新規作成（LiDAR 主・カメラ/AI HAT+ 補助）
  - `/scan` の前方 ±30°（`front_angle_deg`）を左/中央/右セクターに分けて最近距離を算出し、`stop_distance`（0.35m）/`slow_distance`（0.8m）で 停止 / 減速 / 安全 / 不明 を判定
  - `/camera/image_raw/compressed` を Hailo-8（`yolov8n.hef`、HailoRT 4.24 Python バインディング）で推論し、前方に写る物体名を補足情報として付与（推論約8ms）
  - サーマルガバナ: CPU 70℃ / AI HAT+ 75℃ で推論レートを 40% に低下、CPU 78℃ / AI HAT+ 85℃ で推論停止（LiDAR による安全判定は継続）
  - 判定結果を `/obstacle_status`（std_msgs/String, JSON）で 5Hz publish。距離・推論レート・温度閾値は実行中にパラメータ変更可能
  - `dashboard_node` が `/obstacle_status` を購読して `/api/status` の `obstacle` で配信し、前進指令に `speed_scale` を適用（`obstacle_guard`）
  - index.html に「障害物判定（LiDAR 主 / AI HAT+ 補助）」カードを追加
  - `dashboard.launch.py` に `use_perception` 引数を追加
  - 検出物体の距離を LiDAR と連動して算出（画像の横位置を `camera_hfov_deg`（66°）で方位角へ変換し、その角度範囲の最近距離を採用）
  - カメラ映像に検出枠と距離をオーバーレイ表示。`danger_distance`（0.3m）以内は赤枠、それ以外は緑枠
  - LiDAR 点群マップで `danger_distance` 以内かつ前方セクター（`front_angle_deg` 60°）内の点のみ赤点で強調
  - `scan_angle_offset_deg`（既定0°）で LiDAR 取り付け向きを補正可能にし、点群マップに前方／後方／左／右のラベルを表示
- CPU カードに入力電圧（`EXT5V`）・入力電流・電源状態を追加。入力電流は PMIC が EXT5V の電流を出さないため各レールの合計電力から換算する。`vcgencmd get_throttled` の低電圧 / スロットリング / クロック制限 / 温度制限をバッジで表示し、現在発生中は赤・起動後に発生した場合は黄色で警告する（電源不足による突然の電源断を事前に気付けるため）
- `ai-car-dashboard.service` の停止シグナルを SIGINT にし、起動前に `/dev/ttyUSB0` の解放を待つようにした（`systemctl restart` 時に前回の `rplidar_composition` がポートを掴んだままで LiDAR 初期化がタイムアウトし、スキャンが流れなくなるため）
- 速度指令 (/cmd_vel) とオドメトリ (/odom) のカードを削除し、AI HAT+ カードと IMU カードを同じ列に縦積み（AI HAT+ は内容分の高さのみ）に変更
- 動体のぶれ（残像）低減のため、カメラの露光を手動 8ms 固定（`ExposureTimeMode: 1` / `ExposureTime: 8000`）＋アナログゲイン自動（`AnalogueGainMode: 0`）に変更。室内では AE が露光を 1 フレーム分（33ms）まで伸ばすため。高ゲイン時のノイズ対策に `NoiseReductionMode: 1`（Fast）も有効化
- 障害物判定カードを廃止し、内容（レベル＋前方距離、検出物体、左/中/右、速度制限、推論時間＋サーマル）をカメラカードに統合。受信フレーム数と1枚あたりサイズは fps 行のツールチップへ移動
- カメラカードに解像度・fps（ROS 受信の実測 / MJPEG 配信上限）・1枚あたりの JPEG サイズを表示。あわせて映像枠のアスペクト比を実解像度に追従させ、16:9 化で生じていた検出枠の縦ずれを解消
- 映像を滑らかにするためカメラを 1280x720 / JPEG 品質 80 に変更し、MJPEG 配信を 10fps から 30fps へ引き上げた。配信ループは同間隔スリープだと位相ずれで実効レートが半減するため、短周期監視＋送信間隔保持に変更
- 検出枠の追従を滑らかにするため推論を 4Hz → 10Hz、テレメトリを 5Hz → 10Hz、ポーリングフォールバックを 1s → 250ms に変更
- AI HAT+ カードに推論レート（現在 / 連続実行時）と実効 TOPS の推定値を表示。`perception_node` が `obstacle.throughput` として配信し、`model_gops`（既定 8.7 = YOLOv8n 640x640）× 推論レートで換算する。Hailo は実効 TOPS を報告しないため推定値
- CPU ファンの作動温度を 45/50/55/62℃ へ前倒しする `scripts/set_fan_curve.sh` と `systemd/ai-car-fan.service` を追加
- CPU カードにファン回転数と段階（`cpu.fan`）を表示
- カード内の表を1行固定にし（`table-layout: fixed` ＋ 省略記号）、障害物判定カードの項目名・値を短縮。検出物体は先頭1件＋「他N」表示とし全件は title に保持
- CPU カードのロードアベレージ表示を削除し、代わりに PD 対応（5A）の 〇 / × 表示を追加。`vcgencmd get_config usb_max_current_enable` を `power.pd_5a` として配信する
- AI HAT+ カードから PCIe リンク使用率・リンク速度の表示を削除し、温度をカード最上部に移動
- ダッシュボードの CPU / AI HAT+ の温度を横バーグラフ表示に変更（0–100℃ スケール、70℃ で警告色、85℃ で危険色）
- AI HAT+ (Hailo-8) のオンチップ温度を HailoRT C API `hailo_get_chip_temperature()`（ctypes 直接呼び出し）で取得し、ダッシュボードの温度欄に表示（ts0/ts1 の平均）
- system_monitor_node を新規作成（Raspberry Pi 5 / AI HAT+ 監視）
  - CPU使用率（全体・コア別）・クロック・温度・ロードアベレージ
  - メモリ・Swap・ディスク使用量
  - `vcgencmd pmic_read_adc` による電源レール別の電圧・電流・電力と合計消費電力
  - `vcgencmd get_throttled` のスロットリング状態（現在・過去）
  - AI HAT+ (Hailo-8) の PCIe 検出状態、`hailo_pci` ドライバ版数と PCIe リンク速度・幅、HailoRT 導入済みなら FW 版数・アーキテクチャ
  - `/system_status`（std_msgs/String, JSON）を 1Hz で publish
  - dashboard_node が `/system_status` を購読し、REST / WebSocket の `system` フィールドで配信
  - index.html に CPU / メモリ / 電源 / AI HAT+ のカードを追加
- プロジェクト管理ファイルを作成
  - PROJECT_RULES.md: 開発方針・禁止事項
  - PROJECT_STATUS.md: 実装状況・課題管理
  - CHANGELOG.md: 本ファイル
- `systemd/ai-car-dashboard.service` と `systemd/install_service.sh` を追加し、ダッシュボードを起動時に自動起動（`Restart=always`、USB デバイス待ちで10秒遅延）
- README に Ubuntu 24.04 向け AI HAT+ セットアップ手順（hailort-drivers v4.24.0 と HailoRT 4.24.0 のソース導入）を追記
- カメラ映像をダッシュボードに追加
  - `dashboard_node` が `/camera/image_raw/compressed`（`sensor_msgs/CompressedImage`）を購読
  - `GET /api/camera/snapshot`（JPEG）と `GET /api/camera/stream`（MJPEG）を追加
  - index.html にカメラカード（映像・状態・受信フレーム数・最終受信時刻）を追加
  - `dashboard.launch.py` に `use_camera` 引数を追加し、`camera_ros` があればカメラノードを起動。`~/opt/rpicam` の Raspberry Pi 版 libcamera を `LD_LIBRARY_PATH` に自動追加
  - README に Ubuntu 24.04 向けカメラ（IMX708）セットアップ手順（Raspberry Pi 版 libcamera / libpisp のビルド）を追記

### Changed
- AI HAT+ カードを Raspberry Pi 5 — CPU カードと同じ構成（使用率バー＋4行テーブル＋詳細グリッド）に統一。PCIe リンク使用率（現在幅/最大幅）とリンク速度（現在/最大）を追加し、デバイス・FW・ドライバ・PCIe アドレスを下部グリッドに表示
- 表記を AI-CAR に統一（旧 AT-CAR）
- ダッシュボードの表示順を Raspberry Pi 5 — CPU、AI HAT+ — Hailo-8 NPU の順に変更
- ダッシュボードのカード順を カメラ → LiDAR → CPU → AI HAT+ に変更し、カメラと LiDAR のカードを横幅 2 列分（`grid-column: span 2`、620px 以下では 1 列）に拡大
- 全体消費電力を CPU カードの温度の下に移動し、電源 (PMIC) とメモリ / ストレージのカードを削除（`/system_status` の `memory` / `power` 収集自体は継続）

### Fixed
- Jetson `owl_detector.py`: AI-CAR のダッシュボード再起動中に画像が途中で切れる（`http.client.IncompleteRead`）と、例外を拾えずに止まり、自動で戻らなかった。通信エラーとして扱い、1 秒後に取り直す
- ラズパイ台の液晶スタンドを実物に合わせた。溝の幅を 0.6 mm 広げ（基板 27.5 → 28.1 mm、`lcd_board`）、基板の下端の裏のピンヘッダーが台に当たらないよう、溝の底を 10 mm 上げた（`lcd_raise`、垂直方向）。枠と左右の支えも同じだけ長くし、上端は天板から約 52.5 mm。`pi_base.stl`・`sensors.png` を更新
- バッテリー箱の内寸を、バッテリーの実測（98.2 × 66.8 mm）に合わせた。前後のすき間が片側 1.7 mm あってがたついていたので、前後の壁を内側へ 1.3 mm 厚くして片側 0.4 mm にした（外形は変えない）。上のバッテリーが 1.1 mm 前へ寄るので、ふたとカバーの残量表示の窓もずらした。印刷し直すのは box.stl・lid.stl・cover.stl
- 「PDF（全タブ一括）」の「組み立て図・配線経路」で、画面に出ていない画像（遅延読み込み）が印刷時に空白になっていたのを修正（PDF では遅延読み込みをやめる）。あわせて、印刷時に画像の説明文が黒地に黒字で読めなかったのを白地に黒字にした
- LiDAR の取り付け向きに合わせて `scan_angle_offset_deg` を 180° に設定し、点群マップの前後反転と前方距離の誤りを解消
- カメラ検出物体の距離を、方位角範囲内の点を距離でクラスタリングして最も手前のまとまりの中央値から求めるようにし、単発の外れ点で極端に近い距離（例: 実距離約2.7mに対し0.17m）を表示しないようにした。スキャンが `scan_max_age`（1秒）より古い場合は距離を出さない
- カメラ / LiDAR ノードを `respawn` 対応にし、デバイス切断などで落ちても自動復帰するようにした
- Hailo の状態判定を `hailortcli` の有無ではなく `/dev/hailo0` の存在で行うように変更。AI HAT+ 非対応の温度取得呼び出しを削除
- WebSocket が利用できない環境（uvicorn に websockets/wsproto 未導入）では `/api/status` の1秒ポーリングへ自動フォールバックするようにした
