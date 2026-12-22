// AI-CAR 3S リポ 1 個 + RPLIDAR C1 マウント（最終版。CIO 2 個・PD トリガーの形は -D 'power="cio"' で旧部品を出せる）
// 座標: 天板 154 x 200 mm の左下角が原点。X = 横幅方向、Y = 前後方向（Y=200 側が前 / LiDAR 側）
// 天板の穴位置は Y 方向に対称なので、前後どちら向きでも同じ穴に合う。
//
// 出力（リポの形・最終版）:
//       openscad -D 'part="lipo_tray"' -D 'power="lipo"' -o lipo_tray.stl battery_lidar_mount.scad（リポの台 + IMU の縦置きの台）
//       openscad -D 'part="box"' -D 'power="lipo"' -o box_lipo.stl battery_lidar_mount.scad（電源箱。中は DROK・ヒューズ・WAGO、左の端の壁に電源スイッチ 2 個）
//       openscad -D 'part="lid"' -D 'power="lipo"' -o lid_lipo.stl battery_lidar_mount.scad（ふた + C1 の柱）
//       openscad -D 'part="cam_mount"' -D 'power="lipo"' -o cam_mount_lipo.stl battery_lidar_mount.scad（カメラの板。裏を下にした向き）
//       openscad -D 'part="pi_base"' -o pi_base.stl battery_lidar_mount.scad（使い回し）
//       openscad -D 'part="bumper"' -o bumper.stl battery_lidar_mount.scad（前後共通、2 個。使い回し）
//       openscad -D 'part="cover"' -o cover.stl battery_lidar_mount.scad（上面カバー、上面を下にした向き。左の壁にスイッチ用の切り欠き）

part = "assembly"; // "box" | "lid" | "pi_base" | "cam_mount" | "bumper" | "cover" | "lipo_tray" | "assembly"（"cc_holder" | "cc_spacer" は CIO の形の部品・リポでは使わない）
show_cables = false;  // 組立図に配線経路の目安を描く
show_cover = false;   // 組立図に上面カバーを描く
power = "lipo";       // "lipo"（3S リポ 1 個を天板の右はしに置く最終版）| "cio"（以前の CIO 2 個の形）
lipo = power == "lipo";
lidar_model = "c1";   // "c1"（いまの RPLIDAR C1）| "a1m8"（前の RPLIDAR A1M8）
a1m8 = lidar_model == "a1m8";

$fn = 48;

// ---- 天板（ユーザー提供の CAD 図面）----
plate_w = 154;
plate_l = 200;
plate_t = 2;               // 実測
plate_holes = [[11, 11], [143, 11], [11, 189], [143, 189],
               [9, 90], [145, 90], [9, 110], [145, 110]];
mount_holes = lipo ? [[11, 189], [9, 110]] : [[11, 189], [143, 189], [9, 110], [145, 110]];  // リポの形では右の 2 つはリポの台が使う
mount_hole_d = 4.4;

// 天板の上に頭が出ているモーター取付のネジ（従来の見込み範囲: 28 x 28 mm が 4 か所、左右の端から 7 mm、前後の端から 38 mm、高さ 3 mm）
// 上に載る部品（前は箱、後ろ左はラズパイ台）の底にくぼみを付けて逃げる。リポの台は実機差異に備え、図面の穴中心（motor_hole_pts_r）も別途逃がす
motor_scr_sq = 28;
motor_scr_h = 3;
motor_scr_pts = [[7, 38], [plate_w - 7 - motor_scr_sq, 38],
                 [7, plate_l - 38 - motor_scr_sq], [plate_w - 7 - motor_scr_sq, plate_l - 38 - motor_scr_sq]];  // 各範囲の左後ろの角
recess_clr = 0.5;         // ネジとくぼみのすき間（横と上）
recess_roof = 1.5;        // くぼみの上に残す厚さ
recess_rim = 1.5;         // くぼみの周りの縁
recess_t = motor_scr_h + recess_clr + recess_roof;  // くぼみの上の部品の厚さ

module motor_recess() {
    for (p = motor_scr_pts) translate([p[0] - recess_clr, p[1] - recess_clr, -1])
        cube([motor_scr_sq + 2 * recess_clr, motor_scr_sq + 2 * recess_clr, 1 + motor_scr_h + recess_clr]);
}

module motor_recess_pad(pts) {
    m = recess_clr + recess_rim;
    for (p = pts) rrect(p[0] - m, p[1] - m, p[0] + motor_scr_sq + m, p[1] + motor_scr_sq + m, 2, recess_t);
}

// ---- ネジ穴 ----
// "tap": ネジを直接ねじ込んで、ネジ自身にねじ山を切らせる下穴（M2〜M3 のねじ山は FDM ではきれいに出ないため）
// "insert": 熱圧入インサート（真鍮）を入れる穴
screw_mode = "tap";
function tap_d(m) = m == 2 ? 1.7 : m == 2.5 ? 2.1 : 2.5;
function insert_d(m) = m == 2 ? 3.2 : m == 2.5 ? 3.6 : 4.0;
function nut_hole_d(m) = screw_mode == "insert" ? insert_d(m) : tap_d(m);
function clear_d(m) = m + 0.4;
function head_d(m) = m == 2 ? 4.4 : m == 2.5 ? 5.2 : 6.2;

// 入口を z = 0 とし、-Z 方向へ depth の深さのねじ込み穴（入口に面取り）
module screw_hole(m, depth, d = undef) {
    d = is_undef(d) ? nut_hole_d(m) : d;
    translate([0, 0, -depth]) cylinder(d = d, h = depth + 0.01);
    translate([0, 0, -0.6]) cylinder(d1 = d, d2 = d + 1.2, h = 0.61);
    cylinder(d = d + 1.2, h = 1);
}

// z = 0 から +Z 方向へ h の厚さを通す穴。cb > 0 なら下側から深さ cb の座ぐり（ネジ頭を中に沈める）
module clear_hole(m, h, cb = 0) {
    translate([0, 0, -1]) cylinder(d = clear_d(m), h = h + 2);
    if (cb > 0) translate([0, 0, -1]) cylinder(d = head_d(m), h = cb + 1);
}

// ---- バッテリー（CIO SMARTCOBY Pro SLIM 35W）x 2 段重ね ----
bat_x = lipo ? 63.9 : 98.2;   // 長辺（実測。X 方向に置く。ポートのある短辺が開口側を向く）。リポの形では箱を右から 34.5 mm 縮め、中はヒューズと WAGO の場所にする
bat_y = 66.8;   // 短辺（実測）
bat_z = 16.2;
bat_n = 2;
clr = 0.4;      // 前後の片側のすき間
clr_x = 0.3;    // 左右の片側のすき間

// ---- 箱 ----
wall = 2.5;
wall_y = 3.8;   // 前後の壁（外形 75.2 mm を保ち、内側へ厚くしてすき間を clr にする）
floor_t = recess_t;   // 前のモーターのネジの上に載るので、くぼみの分だけフランジより厚い
flange_t = 3;
flange_y0 = 104;
flange_y1 = 196;
flange_x0 = 3;
flange_x1 = lipo ? 101 : 151;
flange_r = 4;
open_end = "right";   // バッテリー出し入れ・ケーブル側: "right"(+X) / "left"(-X)
strap_w = 12;         // 面ファスナー / 結束バンド用スロットの高さ
strap_len = 3;        // スロットの幅（ストラップ厚み方向）

in_x = bat_x + 2 * clr_x;
in_y = bat_y + 2 * clr;
in_z = bat_n * bat_z + 1.0;
box_x = in_x + 2 * wall;
box_y = in_y + 2 * wall_y;
box_h = floor_t + in_z;
box_cx = lipo ? 59.75 : plate_w / 2;  // リポの形では箱の左端（X 25）をそのままにする
box_cy = (flange_y0 + flange_y1) / 2;
box_x0 = box_cx - box_x / 2;
box_y0 = box_cy - box_y / 2;
// 開口と反対側の端の壁を内側へ厚くする量（実物の長手方向のすき間 約 2 mm を 2 mm のプレートでふさいで確認）
end_fill = 2;
in_x0 = box_x0 + wall + (open_end == "right" ? end_fill : 0);  // バッテリーを入れる空間の左端

// 上のバッテリーの残量表示（ロゴの面を上、ポートを右にして入れる）
// ポートの短辺から 7〜20 mm、ロゴの面でポートを上にしたときの右の長辺から 9〜21 mm（21 は写真からの推定）
bat_disp = [7, 20, 9, 21];
disp_lid_m = 1;           // ふたの窓の余白
disp_cov_m = 2;           // カバーの窓の余白（斜めから見る分）
function disp_rect() = let(x1 = in_x0 + clr_x + bat_x, y0 = box_y0 + wall_y + clr)
    [x1 - bat_disp[1], y0 + bat_disp[2], x1 - bat_disp[0], y0 + bat_disp[3]];

// ふた固定用ボス（箱の外側 4 隅、M3 タッピング）
boss_d = 8;
boss_pts = [[box_x0 - boss_d / 2 + 1.5, box_y0 + 6],
            [box_x0 + box_x + boss_d / 2 - 1.5, box_y0 + (lipo ? 13 : 6)],  // リポの形では LiDAR の右後ろの柱（Y 115）から前へ離す
            [box_x0 - boss_d / 2 + 1.5, box_y0 + box_y - 6],
            [box_x0 + box_x + boss_d / 2 - 1.5, box_y0 + box_y - (lipo ? 10 : 6)]];  // リポの形ではカメラの板の右の耳の柱（Y 181.6 から前）から後ろへ離す
// 中を抜くボス（boss_pts の番号）。開口側の後ろの角は、バッテリーに差す L 字の USB プラグが当たるので、上下 boss_keep だけ残す
boss_open = lipo ? [] : [1];
boss_keep = 5;            // 残す高さ（下はフランジの上から、上は箱の上端から）
boss_tie_l = 20;          // 上の部分を、後ろ（前）の壁の外側に沿わせて留める長さ
boss_tie_t = 2;           // 壁の外側に足す厚さ

// ---- カメラの板の位置の基準 ----
// 板・ふたの前端の柱 2 本（M3）・ふたの M2 ナットのくぼみの位置は、前に付けていた USB 2 眼カメラ（基板 80 x 17 mm）の寸法から決めた。
// 今のカメラ（Camera Module 3 Wide、下の wcam_*）もこの位置を使うので、変えると板・ふた・カバーが動く
scam_board = [lipo ? 58 : 80, 17, 1.6];   // 幅 x 高さ（実測）x 厚さ（仮）
scam_lens_z = 0;              // 仮: 基板の上下の中心からレンズの中心まで
scam_hole_in = 1.5;           // 四隅の M2 の穴の中心の、基板のふちからの距離（実測）
scam_back_h = 2;              // 基板の裏の部品の高さ（実測）
scam_usb_room = 15;           // 基板の上端から LiDAR のモーターの下端まで（L 字の USB-C プラグの分）
scam_mnt_t = 2.5;             // 板の厚さ
scam_so = scam_back_h + 0.5;  // 板から基板の裏までの支柱の長さ
scam_so_d = 4.6;              // 支柱の太さ
scam_hole_d = 2.5;            // 支柱と板の M2 の下穴（1.7 では印刷で約 0.5 mm につぶれたため）
scam_ear_w = 8;               // 板の左右の耳（ふたの柱に M3 で留める）の幅
scam_lpost_d = 6;             // ふたの柱の奥行き

// ---- Camera Module 3 Wide（SC0874、横 102° / 縦 67°）: 2 眼と同じ板の位置に、FPC の端子を上にして（上下逆さまに）立てる ----
// 寸法は公式の図面 RP-008155-DS-1（camera-module-3-wide-mechanical-drawing）。届いたら、レンズの長さと裏の端子の高さを実測して直す
// M2 の穴 4 個で板の支柱に留める。FPC は基板の上の端の裏の端子から上へ出し、後ろへ折って板の上とふたの上を Pi へ通す
wcam_board = [25, 23.862, 1.12];  // 幅 x 高さ x 厚さ
wcam_hole_dx = 21;                // 左右の M2 の穴（Ø2.2）の間隔
wcam_hole_z = [2.0, 14.5];        // M2 の穴の中心の、基板の下の端（FPC と反対）からの高さ
wcam_lens_z = 14.4;               // レンズの中心の、基板の下の端からの高さ
wcam_lens_box = 10.8;             // レンズの台（四角）の幅
wcam_lens_box_l = 4.2;            // 基板の表からレンズの台の前まで（図面の 8.3 − 4.07）
wcam_lens_d = 6.95;               // レンズの先の太さ
wcam_lens_l = 8.3;                // 基板の表からレンズの先まで（図面の 8.3）
wcam_conn = [20, 3.0, 5.71];      // 裏の FPC の端子（幅は仮、高さは図面の 12 − 8.3 − 1.12 より大きめ、上下は図面の 5.71）
wcam_so = 4;                      // 板から基板の裏までの支柱の長さ（端子の高さ 3 mm + 1 mm）
wcam_hfov = 102;
wcam_vfov = 67;
wcam_win_clr = 1.5;               // カバーの窓の、レンズの先のまわりのすき間
wcam_win_deg = 4;                 // カバーの窓の、画角の線の外へ足す角度（片側）
fpc_w = 16;                       // フラットケーブルの幅（15 ピンの側）
wcam_nut_af = 4.4;                // 板の裏の M2 ナット（二面幅 4 mm、厚さ 1.6 mm）のくぼみの二面幅
wcam_nut_d = 1.8;                 // くぼみの深さ（ナットが板の裏から出ない）
wcam_relief_d = 6.5;              // 板の裏の M2 の後ろの、ふた・箱の逃げ穴の太さ（ナットの角 4.6 mm + すき間）
wcam_relief_l = 4;                // 逃げ穴の深さ（板の裏から後ろへ。M2 x 10 mm の先 2.4 mm も入る）

tie_w = 4.5;              // 結束バンド（幅 3.6 mm まで）を通すトンネル
tie_h = 2;

// ---- ラズパイ台（Raspberry Pi 5、天板の後ろ側）----
pi_mount_holes = [[11, 11], [143, 11], [9, 90], [145, 90]];
pi_cx = 47;               // 基板中心。電源ボタンの短辺（-X）をカバーの左の壁に寄せ、USB / LAN 側（+X）を広く空ける
pi_cy = 50;
pi_board = [85, 56];
pi_hole_dx = 58;
pi_hole_dy = 49;
pi_hole_off = 3.5;        // 電源ボタン側の短辺からの距離（USB / LAN は +X 側）
pi_btn_y = [0, 18];       // 仮: 電源ボタンを探す範囲（-X の短辺に沿って、USB-C の長辺（-Y）から）。カバーの左の壁の穴になる
pi_btn_z = [-2, 9];       // 仮: 穴の高さ（Pi の基板の下面から）
pi_so_hole_d = 6.2;       // 幅 5 mm の M2.5 六角支柱を差し込む丸い穴（六角の角と角の間 5.77 mm + 0.43 mm）
pi_so_in = 5;             // 支柱を差し込む深さ
pi_so_l = 5;              // 支柱の長さ（Pi の基板の下に出ている部分。仮の値で、Pi の高さの図とカバーの確認だけに使う）
pi_boss_d = pi_so_hole_d + 2 * 1.6;
pi_boss_h = 6;
pi_screw_cb = 2;          // 台の裏から支柱を留める M2.5 のネジの頭を沈める深さ
pi_base_t = 3;
pi_z = pi_base_t + pi_boss_h - pi_so_in + pi_so_l;   // Pi の基板の下面
pi_stack_h = 45;          // Pi 5 + AI HAT+ + Motor HAT の 3 段（実測。台のぶん高くなる側で見積もる）
pi_pts = [for (dx = [0, pi_hole_dx], dy = [0, pi_hole_dy])
          [pi_cx - pi_board[0] / 2 + pi_hole_off + dx, pi_cy - pi_hole_dy / 2 + dy]];

// ---- IMU（GY-BNO055）: リポの形では lipo_tray の橋の上の台（右うしろ）。LiDAR のモーターの磁気から離す ----
// 前はふたの上・LiDAR のヘッドの約 10 mm 下で、LiDAR が回ると磁気が ±25 µT ゆれた。ここはヘッドの中心から約 13 cm
imu_board = [12, 20];     // 実寸。縦置きリポでは長辺を Y（前後）に保ち、短辺 12 mm を Z（上下）に立てる
imu_c = [143, 40];        // 基板の中心（XY は前の形と同じ）
imu_z = 70;               // 縦置きでは基板の高さ方向の中心、平置きでは基板の下面
imu_wall = 1.6;
imu_hdr = 2.56;           // ピンヘッダーの列（長辺に沿って全長）の幅。台はこの分を受けずに外へ出す
imu_lip = 3;              // 平置き用: 閉じた長辺（+X 側）の壁から内側へ出して、基板の縁を上から押さえる出っ張りの幅
imu_lip_t = 3;            // 出っ張りの厚さ
// 縦置きリポ用: 基板は X 厚さ 1.6 mm・Y 20 mm・Z 12 mm。ピン列は上の長辺に来て、まっすぐなピンは -X（Pi 側）へ水平に出る
imu_board_t = 1.6;        // 基板自体の厚さ。BNO055 の SiP（高さ 1.1 mm）をふくむ実効厚は約 3 mm
imu_v_slot_t = 3.4;       // 縦置きの溝の厚さ（基板 + 部品 + すき間）
imu_v_clr = 0.3;
imu_v_end = 1.8;          // 前後の端を握る壁
imu_v_side = 5.5;         // 基板中心から枠の左右の端まで
imu_v_z0 = imu_z - imu_board[0] / 2;  // 64 mm。橋の上面 63 mm の 1 mm 上
imu_v_z1 = imu_z + imu_board[0] / 2;  // 76 mm。カバーの裏 80 mm まで 4 mm
imu_v_frame_z1 = imu_v_z1 + 1;


// ---- 前後バンパー + 落下防止センサー（VL53L1X、下向き）----
// 前は箱のフランジ、後ろはラズパイ台の腕に重ねて四隅の穴で共締め。後ろは前を 180° 回したもの
bump_t = 4;
bump_base_d = 19;         // 固定側の板の奥行き（天板の端から）
bump_travel = 4;          // 前面の板が後ろへ逃げられる量（ストッパーまで）
bump_face_t = 3;
bump_edge = 1;            // 手で触る縁の面取り
bump_drop = 15;           // 前面の板を天板上面から下へ伸ばす長さ
bump_arm_x = [[3, 18], [136, 151]];  // 箱のボスを避けた腕の範囲
bump_arm_y0 = 183;
// 腕の下の爪: 箱のフランジの前の縁（後ろはラズパイ台の腕の端）に当て、衝撃をネジではなく左右 2 か所の面で受ける
bump_hook_x = [[7.2, 18], [136, 146.8]];  // フランジの角の丸みを避けた平らな範囲
bump_hook_clr = 0.1;      // 爪と縁のすき間
bump_hook_y1 = plate_l + 4;  // 爪の前端（天板の前端より前まで伸ばして腕と板につなぐ）
// 板ばね: 横長の板の片端を固定側、反対の端を前面の板につなぐ（向きを交互にして前面の板を平行に動かす）
spring_x = [[7, 40], [41, 74], [80, 113], [114, 147]];  // 板ばねの左端と右端
spring_t = 0.8;           // 板厚（PLA でもひずみ約 1.1%。ノズル 0.4 mm の 2 周）
spring_h = 8;
spring_clr = 1;           // ストッパーで止まったときに残るすき間
post_w = 3;
stop_x = [4, 77, 150];
bump_gap = 2 * (bump_travel + spring_clr) + spring_t;
bump_out = bump_base_d + bump_gap + bump_face_t;
// 両端を固定した板ばね（一端がずれる）の曲げひずみ = 3 t δ / L²
spring_strain = 3 * spring_t * bump_travel / pow(spring_x[0][1] - spring_x[0][0] - post_w, 2);
tof_board = [25, 10.7, 1.6];  // VL53L1X 基板（Dovhmoh: 25 x 10.7、長辺を横幅方向に置く）
tof_cover = [12.2, 7.4];  // 下面のレンズのカバー（実測、写真から）。中心は基板の中心から 1.9 mm ピンと反対側へ寄り、縁は基板の長辺まで来る
tof_win = tof_cover[0] + 1.2;  // 窓の幅。長辺の方向は受けの穴いっぱいに開け、基板を左右の耳（丸穴の部分）で受ける
tof_tilt = 45;            // 真下から進行方向へ傾ける角度
tof_drop = 8;             // 受けの中心をバンパー下面から下げる量
tof_dy = 14;              // 受けの中心の天板の端からの距離（上から落とし込む穴が天板の角にかからない位置）
tof_face_t = 2;

// ---- ふた + LiDAR 台 ----
lid_t = 4;
lidar_tower_h = 23;     // LiDAR 取付柱の高さ。実機で全体の高さを 10 mm 上げたあと、2026-12-22 に上面の丸い切り欠きに
                        // はめるため 2 mm 下げた。取付面 65.4 mm、光の高さ（取付面 +29.8 mm。根拠はデータシート Figure 4-1 の
                        // "Laser receiving and emitting height: 29.8 mm"）はカバーの上面（92.4 mm）より約 2.8 mm 上。
                        // ベースの上端 88.5 mm は上面の裏 90 mm より 1.5 mm 下で、ベースの四隅は切り欠きに届かない
lidar_tower_d = 8.5;
lidar_floor = a1m8 ? 4 : 5;  // 柱の上端に残す厚さ。LiDAR 底面の M2.5 ねじ穴へ、ふたの裏から柱の中を通したネジで留める
                             // C1 は M2.5 x 8 mm で 3 mm 入る（C1 のデータシート: 4 mm より深く入れない）
lidar_motor_front = true; // LiDAR のモーター側（細い側）を前（+Y）に向ける
// RPLIDAR A1M8 取付穴（回転中心基準、データシート Figure 5-2）
//   ヘッド側 2 穴: 中心から 28 mm、間隔 56 mm / モーター側 2 穴: 中心から 42 mm、間隔 40 mm
a1m8_holes_rel = [[-28, 28], [28, 28], [-20, -42], [20, -42]];
// RPLIDAR C1 取付穴（回転中心基準、データシート Figure 4-1）: 底面 55.6 mm 角、M2.5 が 43 x 43 mm の 4 か所（深さ 4 mm）
lidar_holes_rel = a1m8 ? a1m8_holes_rel
                       : [[-21.5, 21.5], [21.5, 21.5], [-21.5, -21.5], [21.5, -21.5]];
// C1 の形（データシート Figure 4-1）。ヘッドの太さは図からの読み取り
c1_base = 55.6;
c1_base_h = 23.1;
c1_head_d = 51;
c1_h = 41.3;
c1_cable_front = true;  // ケーブルの出口を前（+Y）に向ける（0° が後ろ向き。scan_angle_offset_deg −176.2° で実測した向き）
lidar_dx = lipo ? 9.25 : -8;          // 左へ寄せる（ROS の TF と dashboard.yaml のカメラとの位置の差に反映済み。動かすときは両方を直す）
lidar_cx = box_cx + lidar_dx;
lidar_motor_d = 32;     // A1M8: 取付面より下に出るモーター（回転中心から 45.5 mm、取付面から 26.5 mm 下まで）
lidar_motor_off = 45.5; // A1M8 用（C1 では使わない。C1 は取付面より下に出る所がない）
lidar_below = a1m8 ? 26.5 : 0;
lidar_core_below = a1m8 ? 8 : 0;   // A1M8: ヘッドの下の基板部（約 60 x 60 mm）が取付面から下に出る量（図からの読み取り）
lidar_cy = box_cy + (lidar_motor_front ? -7 : 7);

function lidar_hole(p) = lidar_motor_front
    ? [lidar_cx + p[0], lidar_cy - p[1]]
    : [lidar_cx + p[0], lidar_cy + p[1]];

scam_cx = lidar_cx;                         // 左右のレンズの真ん中を LiDAR の回転中心にそろえる
scam_z1 = lipo ? box_h + lid_t + 6.5   // リポ形（C1）: カメラの高さは固定（カバーの穴とレンズの位置を変えない）
              : box_h + lid_t + lidar_tower_h - lidar_below - scam_usb_room;  // 基板の上端（組み立ての Z）
scam_z0 = scam_z1 - scam_board[1];          // 基板の下端。ふたの上面より下（箱の前）
scam_mnt_y0 = box_y0 + box_y + 2;           // 板の裏（ふたの前端の面に当てる）
scam_back_y = scam_mnt_y0 + scam_mnt_t + scam_so;  // 基板の裏
scam_lens_zc = scam_z0 + scam_board[1] / 2 + scam_lens_z;
scam_ends = [scam_cx - scam_board[0] / 2, scam_cx + scam_board[0] / 2];
scam_holes = [for (x = [scam_ends[0] + scam_hole_in, scam_ends[1] - scam_hole_in], z = [scam_z0 + scam_hole_in, scam_z1 - scam_hole_in]) [x, z]];
scam_mnt_x = [scam_ends[0] - 3.5, scam_ends[1] + 3.5];  // 板の左右の端（カバーのリブ X 21〜25 / 129〜133 の内側）
scam_ear_x = [scam_mnt_x[0], scam_mnt_x[1] - scam_ear_w];  // 耳の左端
scam_ear_top = scam_z1 + 9;
scam_ear_scr_z = scam_z1 + 5;               // 耳の M3 の高さ（支柱の M2 の頭とネジの頭が重ならない）
scam_tie = [77, 166];                       // カメラの USB ケーブルを留める結束バンドの受け（LiDAR の USB 変換基板の右）
rear_tie = [86, box_y0 + 7];                // LiDAR とカメラの USB ケーブルを留める受け（ふたの後ろ端、IMU の台と後ろ右の柱の間）
scam_nut_af = 4.4;                          // M2 ナット（二面幅 4 mm、厚さ 1.6 mm）を入れる六角のくぼみの二面幅
scam_nut_d = 2.5;                           // くぼみの深さ（柱の前の面から）

wcam_cx = lidar_cx;                         // レンズを LiDAR の回転中心の真ん前にそろえる
wcam_fpc_down = true;                       // 実物は FPC の端子を下にして付けている（板の穴は端子が上の向きで開けたまま）
wcam_hole_z0 = scam_lens_zc - wcam_lens_z;  // 板の穴の基準（端子が上の向きの基板の下の端。前の 2 眼カメラのレンズの高さから）
wcam_edge_z = wcam_fpc_down ? wcam_hole_z0 + wcam_hole_z[0] + wcam_hole_z[1] : wcam_hole_z0;  // 基板の端子と反対の端
wcam_lens_zc = wcam_edge_z + (wcam_fpc_down ? -1 : 1) * wcam_lens_z;  // レンズの中心の高さ
wcam_z0 = wcam_fpc_down ? wcam_edge_z - wcam_board[1] : wcam_edge_z;  // 基板の下の端
wcam_z1 = wcam_z0 + wcam_board[1];          // 基板の上の端
wcam_conn_z = wcam_fpc_down ? wcam_z0 : wcam_z1 - wcam_conn[2];  // 裏の端子の下の端
wcam_back_y = scam_mnt_y0 + scam_mnt_t + wcam_so;
wcam_front = wcam_back_y + wcam_board[2];
wcam_tip_y = wcam_front + wcam_lens_l;
wcam_pupil_y = wcam_tip_y - 1;              // 画角の線の出どころ（仮: レンズの先から 1 mm 奥）
wcam_holes = [for (x = [wcam_cx - wcam_hole_dx / 2, wcam_cx + wcam_hole_dx / 2], z = wcam_hole_z) [x, wcam_hole_z0 + z]];
wcam_plate_top = scam_z1 - 3;               // 板の真ん中の上の端（FPC はこの上を後ろへ越える）
// カバーの窓の、Y の位置での半分の幅・高さ（画角 + wcam_win_deg の線から wcam_win_clr 外）
function wcam_win(y) = let(d = y - wcam_pupil_y, r = wcam_lens_d / 2 + wcam_win_clr)
    [r + d * tan(wcam_hfov / 2 + wcam_win_deg), r + d * tan(wcam_vfov / 2 + wcam_win_deg)];

module rrect(x0, y0, x1, y1, r, h) {
    hull() for (x = [x0 + r, x1 - r], y = [y0 + r, y1 - r])
        translate([x, y, 0]) cylinder(r = r, h = h);
}

// 角丸の板の上下の縁を c だけ面取りしたもの（手で触る部品）
module crrect(x0, y0, x1, y1, r, h, c) {
    hull() for (x = [x0 + r, x1 - r], y = [y0 + r, y1 - r]) translate([x, y, 0]) {
        cylinder(r1 = r - c, r2 = r, h = c);
        translate([0, 0, c]) cylinder(r = r, h = h - 2 * c);
        translate([0, 0, h - c]) cylinder(r1 = r, r2 = r - c, h = c);
    }
}

// 結束バンドを下にくぐらせるブリッジ。ケーブルは Y 方向に沿って上に載せ、バンドは X 方向に通す
module tie_mount() {
    difference() {
        translate([-4, -3, 0]) cube([8, 6, tie_h + 1.4]);
        translate([-5, -tie_w / 2, -0.01]) cube([10, tie_w, tie_h]);
    }
}

tie_pts_box = lipo ? [[13, 128], [13, 168]] : [[13, 128], [13, 168], [134, 108]];  // 左の 2 個はモーターのネジのくぼみの前後

// DROK 降圧コンバーター（12V → 5.2V、B09JKHD3SH）。取付穴がないので、箱の後ろの壁に立てて結束バンドで留める
// リポの形では箱の中の床に寝かせる（後ろの寄り。USB-A の口は基板の短辺、後ろの壁の穴から出す）
drok_board = [63, 27, 1.6];   // 商品画像の寸法
drok_h = 13;                  // 基板の裏から部品の頂点まで（推定）
drok_gap = 3;                 // 基板の裏と壁のすき間（裏のピンの逃げ）
drok_cx = box_cx - 4;
drok_z0 = flange_t + 2.5;     // 基板の下端。フランジとの間に結束バンドを通す
drok_by = box_y0 - drok_gap;  // 基板の裏面
drok_tie_x = box_cx - 6;      // 結束バンドを通す位置（CIO の形の外付けマウント用。リポの形では使わない）
drok_rib_x = [box_cx - 18, box_cx + 18];

// リポの形: DROK を箱の中に寝かせる位置（基板の長辺を前後、短辺を左右、USB-A の端を後ろの壁へ）
drok_in_x = [59.5, 86.5];     // 基板の左右（後ろの寄り、スイッチの逃げより右。USB-A の中心は X 73 = 後ろの壁の穴）
drok_in_y0 = 116.5;           // 基板の後ろの端（後ろの壁の内側に沿わせ、USB-A の口を壁の穴に近づける）
drok_pad_t = 3;               // 床の上の台の高さ（基板の裏のピンの逃げ）
drok_usb = [15, 9];           // USB-A の口のための後ろの壁の穴（幅・高さ。仮。実物で確かめる）
drok_usb_z0 = 9;              // 穴の下端の高さ（台 + 基板の上の口に合わせる。仮）
drok_clip = [3, 3, 11];       // 基板の前の隅を押さえる爪（幅・奥行き・高さ）
// 後ろの壁の下の線の出口（モーターの線・センサーの線がラズパイ側へ出る切り欠き）
drok_wire_x = [40, 58];       // 切り欠きの左右
drok_wire_z = [floor_t, 13];  // 切り欠きの上下

// ---- 電源スイッチ（ミニロッカー 2 ピン、配線済み 12V 20A）: 箱の左の端の壁に 2 個 ----
// カバーの左の壁の切り欠きから指で押す。穴のまわりは薄くしてスナップインで留める
sw2_cut = [19.2, 13];        // ロッカーのパネル穴（高さ・幅。KCD1 系の代表的な寸法。届いたら実測して直す）
sw2_wall = 1.8;              // 穴のまわりに残す壁の厚さ（スナップインできる厚さ）
sw2_ys = [130, 156];         // 2 個の穴の中心の Y（後ろがラズパイ側、前がモーター側）
sw2_zc = 24;                 // 穴の中心の高さ
sw2_pocket = 3;              // 穴のまわりを薄くする範囲（各方向に足す幅）
// カバーの左の壁の切り欠き（Y0, Y1, Z0, Z1）。穴とそのまわりが見える大きさ
cov_sw2 = [sw2_ys[0] - sw2_cut[1] / 2 - 5, sw2_ys[1] + sw2_cut[1] / 2 + 5,
           sw2_zc - sw2_cut[0] / 2 - 5, sw2_zc + sw2_cut[0] / 2 + 5];

module drok_holder() {
    x0 = drok_cx - drok_board[0] / 2;
    x1 = drok_cx + drok_board[0] / 2;
    fy = drok_by - drok_board[2] - 0.4;
    difference() {
        union() {
            translate([drok_tie_x - 3.5, drok_by, drok_z0]) cube([7, drok_gap + 0.01, drok_board[1]]);
            for (x = drok_rib_x) translate([x - 1, drok_by, drok_z0]) cube([2, drok_gap + 0.01, drok_board[1]]);
            for (r = [[x0, drok_tie_x - 4.5], [drok_tie_x + 4.5, x1]])
                translate([r[0], fy - 1.2, flange_t - 0.01]) cube([r[1] - r[0], box_y0 - fy + 1.2, drok_z0 - flange_t + 0.01]);
            for (x = [drok_cx - 23, drok_cx + 7])
                translate([x, fy - 1.2, drok_z0 - 0.01]) cube([12, 1.2, 1.5]);
        }
        translate([drok_tie_x - tie_w / 2, box_y0 - tie_h, drok_z0 - 1]) cube([tie_w, tie_h + 0.01, drok_board[1] + 2]);
    }
}

// リポの形: DROK を箱の中に寝かせる台と前の隅の爪（基板は後ろの壁に沿わせ、USB-A の端は壁の穴へ）
module drok_in_mount() {
    y1 = drok_in_y0 + drok_board[0];
    translate([drok_in_x[0] - 1, box_y0 + wall_y, floor_t - 0.01])
        cube([drok_in_x[1] - drok_in_x[0] + 2, y1 + 0.5 - box_y0 - wall_y, drok_pad_t + 0.01]);
    for (x = [drok_in_x[0] - 1, drok_in_x[1] - drok_clip[0] + 1])
        translate([x, y1, floor_t - 0.01]) {
            cube([drok_clip[0], drok_clip[1], drok_clip[2] + 0.01]);
            translate([0, -2, drok_pad_t + drok_board[2] + 0.4]) cube([drok_clip[0], 2, 1]);
        }
}

// ふた固定用のボス。boss_open のものは上下だけ残し、上の部分を壁の端と外側に広くつなぐ
function boss_side(p) = [p[0] > box_cx ? 1 : -1, p[1] > box_cy ? 1 : -1];
function boss_wall(p) = let(s = boss_side(p), yo = s[1] > 0 ? box_y0 + box_y : box_y0)
    [s[0] > 0 ? box_x0 + box_x : box_x0, yo, yo - s[1] * wall_y];  // 壁の端の X、壁の外側と内側の Y
module boss_end_rect(p, z, h) {
    w = boss_wall(p);
    translate([min(w[0], w[0] - boss_side(p)[0] * 1.5), min(w[1], w[2]), z]) cube([1.5, wall_y, h]);
}
// 上の部分。上端から boss_keep の厚さだけで、上から見て三角の板にして壁の端と外側につなぐ（これより下には作らない）
module boss_top(p) {
    sd = boss_side(p);
    w = boss_wall(p);
    z1 = box_h - boss_keep;
    tx0 = min(w[0] - sd[0] * boss_tie_l, p[0]);
    tx1 = max(w[0] - sd[0] * boss_tie_l, p[0]);
    ty = sd[1] > 0 ? w[1] : w[1] - boss_tie_t;
    difference() {
        union() {
            hull() {
                translate([p[0], p[1], z1]) cylinder(d = boss_d, h = boss_keep);
                boss_end_rect(p, z1, boss_keep);
            }
            hull() {
                translate([p[0], p[1], z1]) cylinder(d = boss_d, h = boss_keep);
                translate([tx0, ty, z1]) cube([tx1 - tx0, boss_tie_t, boss_keep]);
            }
        }
        // バッテリーの入る側へははみ出さない
        translate([sd[0] > 0 ? w[0] - 1.5 - 60 : w[0] + 1.5, sd[1] > 0 ? w[2] - 60 : w[2], z1 - 1])
            cube([60, 60, boss_keep + 2]);
    }
}
module boss_body(i) {
    p = boss_pts[i];
    if (len(search(i, boss_open)) == 0) {
        translate([p[0], p[1], 0]) cylinder(d = boss_d, h = box_h);
        // 前後の壁から離した柱（リポの形の右の 2 本）は、壁まで板でつなぐ（開口側の壁は切り抜くので、柱だけ立たないように）
        front = p[1] > box_cy;
        wy = front ? box_y0 + box_y - wall_y : box_y0;
        if (front ? p[1] + boss_d / 2 < wy : p[1] - boss_d / 2 > wy + wall_y)
            hull() {
                translate([p[0], p[1], 0]) cylinder(d = boss_d, h = box_h);
                translate([p[0] - boss_d / 2, wy, 0]) cube([boss_d, wall_y, box_h]);
            }
    } else {
        translate([p[0], p[1], 0]) cylinder(d = boss_d, h = flange_t + boss_keep);
        boss_top(p);
    }
}

module box() {
    difference() {
        union() {
            rrect(flange_x0, flange_y0, flange_x1, flange_y1, flange_r, flange_t);
            translate([box_x0, box_y0, 0]) cube([box_x, box_y, box_h]);
            for (i = [0 : len(boss_pts) - 1]) boss_body(i);
            motor_recess_pad(lipo ? [motor_scr_pts[2]] : [motor_scr_pts[2], motor_scr_pts[3]]);
            for (p = tie_pts_box) translate([p[0], p[1], flange_t - 0.01]) tie_mount();
            if (!lipo) drok_holder();
        }
        // バッテリー収納部
        translate([in_x0, box_y0 + wall_y, floor_t]) cube([in_x - end_fill, in_y, in_z + 1]);
        // 開口側の端（全面開口）
        ox = open_end == "right" ? box_x0 + box_x - wall - 1 : box_x0 - 1;
        difference() {
            translate([ox, box_y0 + wall_y, floor_t]) cube([wall + 2, in_y, in_z + 1]);
            for (i = [0 : len(boss_pts) - 1]) boss_body(i);
        }
        // 反対側の端: 押し出し用の窓（リポの形では要らない。左の端の壁は電源スイッチの場所）
        if (!lipo) {
            cx = open_end == "right" ? box_x0 - 1 : box_x0 + box_x - wall - end_fill - 1;
            translate([cx, box_cy - 20, floor_t + 4]) cube([wall + end_fill + 2, 40, in_z - 8]);
        }
        // 固定用ストラップのスロット（上下バッテリーの境目の高さ、開口側寄り）。リポの形では要らない
        if (!lipo) {
            sx = open_end == "right" ? box_x0 + box_x - wall - 12 : box_x0 + wall + 12 - strap_len;
            for (y = [box_y0 - 1, box_y0 + box_y - wall_y - 1])
                translate([sx, y, floor_t + bat_z - strap_w / 2 + 0.5]) cube([strap_len, wall_y + 2, strap_w]);
        }
        // 通気スロット（長辺。リポの形では要らない — 後ろの壁の穴は USB-A の口と線の出口だけにする）
        if (!lipo)
            for (i = [-2 : 2])
                translate([box_cx + i * 12 - 2.5, box_y0 - 1, floor_t + 6]) cube([5, wall_y + 2, in_z - 12]);
        // 床の肉抜き。リポの形では床は中実にして、中の部品（ヒューズ・WAGO・INA226）を面ファスナーで留めやすくする
        if (!lipo)
            translate([box_x0 + wall + 12, box_y0 + wall_y + 10, -1]) cube([in_x - 24, in_y - 20, floor_t + 2]);
        if (lipo) {
            // 電源スイッチの穴 2 個（左の端の壁。中側のまわりを薄くしてスナップイン）
            for (y = sw2_ys) {
                translate([box_x0 - 1, y - sw2_cut[1] / 2, sw2_zc - sw2_cut[0] / 2])
                    cube([wall + end_fill + 2, sw2_cut[1], sw2_cut[0]]);
                translate([in_x0 - (wall + end_fill - sw2_wall), y - sw2_cut[1] / 2 - sw2_pocket, sw2_zc - sw2_cut[0] / 2 - sw2_pocket])
                    cube([wall + end_fill - sw2_wall + 1, sw2_cut[1] + 2 * sw2_pocket, sw2_cut[0] + 2 * sw2_pocket]);
            }
            // DROK の USB-A の口（後ろの壁）と線の出口（後ろの壁の下の切り欠き）
            let (u = drok_usb) translate([(drok_in_x[0] + drok_in_x[1]) / 2 - u[0] / 2, box_y0 - 1, drok_usb_z0])
                cube([u[0], wall_y + 2, u[1]]);
            translate([drok_wire_x[0], box_y0 - 1, drok_wire_z[0] - 0.01])
                cube([drok_wire_x[1] - drok_wire_x[0], wall_y + 2, drok_wire_z[1] - drok_wire_z[0] + 0.01]);
        }
        // 天板への取付穴
        for (p = mount_holes) translate([p[0], p[1], -1]) cylinder(d = mount_hole_d, h = flange_t + 2);
        // ふた固定用の下穴
        for (p = boss_pts) translate([p[0], p[1], box_h]) screw_hole(3, 12);
        motor_recess();
        wcam_back_relief(0);
    }
    // リポの形: DROK の台は中の空間を抜いたあとに足す
    if (lipo) drok_in_mount();
}

module lid() {
    lx0 = box_x0 - boss_d + 1.5;
    lx1 = box_x0 + box_x + boss_d - 1.5;
    difference() {
        union() {
            rrect(lx0, box_y0 - 2, lx1, box_y0 + box_y + 2, 4, lid_t);
            for (p = lidar_holes_rel) {
                q = lidar_hole(p);
                translate([q[0], q[1], 0]) cylinder(d = lidar_tower_d, h = lid_t + lidar_tower_h);
            }
            scam_lid_posts();
            translate([scam_tie[0], scam_tie[1], lid_t - 0.01]) tie_mount();
            // LiDAR のハーネスと USB ケーブルの固定（ふたの後ろ端）
            translate([rear_tie[0], rear_tie[1], lid_t - 0.01]) rotate([0, 0, 90]) tie_mount();
        }
        for (p = boss_pts) translate([p[0], p[1], 0]) clear_hole(3, lid_t);
        for (p = lidar_holes_rel) {
            q = lidar_hole(p);
            translate([q[0], q[1], 0]) clear_hole(2.5, lid_t + lidar_tower_h, lid_t + lidar_tower_h - lidar_floor);
        }
        scam_lid_post_cut();
        wcam_back_relief(box_h);
        // バッテリーの残量表示の窓（リポの形では要らない）
        if (!lipo) {
            d = disp_rect();
            translate([d[0] - disp_lid_m, d[1] - disp_lid_m, -1]) cube([d[2] - d[0] + 2 * disp_lid_m, d[3] - d[1] + 2 * disp_lid_m, lid_t + 2]);
        }
    }
}

// ふたの前端の柱（耳を M3 で留める）。ふたの座標
module scam_lid_posts() {
    for (x = scam_ear_x) translate([x, scam_mnt_y0 - scam_lpost_d, lid_t - 0.01])
        cube([scam_ear_w, scam_lpost_d, scam_ear_top - box_h - lid_t + 0.01]);
}

module scam_lid_post_cut() {
    for (x = scam_ear_x) translate([x + scam_ear_w / 2, scam_mnt_y0, scam_ear_scr_z - box_h]) rotate([-90, 0, 0])
        screw_hole(3, scam_lpost_d + 1);
    // 板の上の M2 の後ろ（ナットとネジの先）の逃げ
    for (h = scam_holes) if (h[1] > box_h + lid_t) translate([h[0], scam_mnt_y0, h[1] - box_h]) rotate([-90, 0, 0]) {
        translate([0, 0, -scam_nut_d]) rotate([0, 0, 30]) cylinder(d = scam_nut_af / cos(30), h = scam_nut_d + 0.01, $fn = 6);
        translate([0, 0, -scam_lpost_d - 1]) cylinder(d = clear_d(2), h = scam_lpost_d + 2);
    }
}

// Camera Module 3 Wide の板の裏の M2 の後ろ（ナットとネジの先）の逃げ。zoff は部品の Z の原点（ふたは box_h）
module wcam_back_relief(zoff) {
    for (h = wcam_holes) translate([h[0], scam_mnt_y0 + 0.01, h[1] - zoff]) rotate([90, 0, 0])
        cylinder(d = wcam_relief_d, h = wcam_relief_l + 0.01);
}

// カメラの板（組み立ての座標）。板は耳を M3 × 8 mm で 2 本
module wcam_mount() {
    y1 = scam_mnt_y0 + scam_mnt_t;
    zb = wcam_hole_z0 - 2;
    difference() {
        union() {
            translate([scam_mnt_x[0], scam_mnt_y0, zb]) cube([scam_mnt_x[1] - scam_mnt_x[0], scam_mnt_t, wcam_plate_top - zb]);
            for (x = scam_ear_x) translate([x, scam_mnt_y0, zb]) cube([scam_ear_w, scam_mnt_t, scam_ear_top - zb]);
            for (h = wcam_holes) translate([h[0], y1 - 0.01, h[1]]) rotate([-90, 0, 0]) cylinder(d = scam_so_d, h = wcam_so + 0.01);
        }
        for (h = wcam_holes) translate([h[0], wcam_back_y, h[1]]) rotate([-90, 0, 0]) screw_hole(2, wcam_so + scam_mnt_t + 1, scam_hole_d);
        for (h = wcam_holes) translate([h[0], scam_mnt_y0 - 0.01, h[1]]) rotate([-90, 0, 0]) rotate([0, 0, 30])
            cylinder(d = wcam_nut_af / cos(30), h = wcam_nut_d + 0.01, $fn = 6);
        for (x = scam_ear_x) translate([x + scam_ear_w / 2, scam_mnt_y0, scam_ear_scr_z]) rotate([-90, 0, 0]) clear_hole(3, scam_mnt_t);
    }
}

module cam_mount() {
    wcam_mount();
}

module pi_base() {
    pad = [pi_pts[0][0] - 5, pi_pts[0][1] - 5, pi_pts[3][0] + 5, pi_pts[3][1] + 5];
    corners = [[pad[0] + 5, pad[1] + 5], [pad[2] - 5, pad[1] + 5], [pad[0] + 5, pad[3] - 5], [pad[2] - 5, pad[3] - 5]];
    // 天板の穴 → 近い台の角
    arm = [[0, 0], [1, 1], [2, 2], [3, 3]];
    difference() {
        union() {
            rrect(pad[0], pad[1], pad[2], pad[3], 5, pi_base_t);
            for (a = arm) hull() {
                translate([pi_mount_holes[a[0]][0], pi_mount_holes[a[0]][1], 0]) cylinder(r = 6, h = pi_base_t);
                translate([corners[a[1]][0], corners[a[1]][1], 0]) cylinder(r = 6, h = pi_base_t);
            }
            for (p = pi_pts) translate([p[0], p[1], 0]) cylinder(d = pi_boss_d, h = pi_base_t + pi_boss_h);
            // 後ろのバンパーの爪を受ける平らな端（前のフランジの縁と同じ位置 Y = plate_l - flange_y1）
            for (a = bump_arm_x) rrect(a[0], plate_l - flange_y1, a[1], plate_l - bump_arm_y0, 1, pi_base_t);
        }
        for (p = pi_mount_holes) translate([p[0], p[1], -1]) cylinder(d = mount_hole_d, h = pi_base_t + 2);
        motor_recess();
        // 六角支柱を差し込む丸い穴。支柱は台の裏から M2.5 のネジで留める
        for (p = pi_pts) translate([p[0], p[1], 0]) {
            translate([0, 0, pi_base_t + pi_boss_h - pi_so_in]) cylinder(d = pi_so_hole_d, h = pi_so_in + 1);
            translate([0, 0, pi_base_t + pi_boss_h - 0.5]) cylinder(d1 = pi_so_hole_d, d2 = pi_so_hole_d + 1, h = 0.51);
            clear_hole(2.5, pi_base_t + pi_boss_h - pi_so_in, pi_screw_cb);
        }
        // 配線通し・通気（後ろ側は台の縁まで開け、天板の開口から上がるモーター線を Pi の後ろへ出す）
        translate([pad[0] + 10, pad[1] - 1, -1]) cube([pad[2] - pad[0] - 20, pad[3] - pad[1] - 9, pi_base_t + 2]);
    }
}

// 平置きリポ・CIO の形で使う IMU の台。基板はピンを下にして -X 側（ピンヘッダーの側）から横に差しこみ、
// +X 側の縁をつめの下に入れる。下向きピンとジャンパー線は -X 側の溝に下がる
module imu_mast() {
    ix = imu_board[0] + 0.6;
    iy = imu_board[1] + 0.6;
    x0 = sw_x0 - sw_clr - sw_wall;            // 受けの背中の外側（印刷のベッドの面）
    x1 = imu_c[0] + ix / 2 + imu_wall;
    y0 = imu_c[1] - iy / 2 - imu_wall;
    y1 = imu_c[1] + iy / 2 + imu_wall;
    bx0 = imu_c[0] - ix / 2;
    hx = imu_c[0] - imu_board[0] / 2 + imu_hdr + 0.6;   // ピンヘッダーの逃げの右端
    wt = imu_z + 1.6 + 0.3;
    base_z = sw_top;
    difference() {
        union() {
            translate([x0, y0, base_z - 0.01]) cube([x1 - x0, y1 - y0, imu_z - base_z + 0.01]);
            translate([bx0, y0, imu_z - 0.01]) cube([x1 - bx0, y1 - y0, wt - imu_z + 0.01]);
            translate([x1 - imu_wall - imu_lip, y0, wt - 0.01]) cube([imu_wall + imu_lip, y1 - y0, imu_lip_t]);
        }
        translate([bx0 - 1, imu_c[1] - iy / 2, imu_z]) cube([ix + 1, iy, wt - imu_z]);
        translate([x0 - 1, imu_c[1] - iy / 2, sw_top - 0.1]) cube([hx - x0 + 1, iy, imu_z - sw_top + 0.2]);
    }
}

// 縦置きリポ用の IMU の台。橋の上に立てた溝へ基板を上から入れ、前後の端と +X の面で位置を決める。
// ピン列は上の長辺、ピンとジャンパー線は -X 側の開口へ水平に出す。上へ抜けないよう薄い両面テープで 1 点留める
module imu_vertical_mast() {
    sx = imu_v_slot_t;
    sy = imu_board[1] + 2 * imu_v_clr;
    x0 = imu_c[0] - sx / 2;
    x1 = imu_c[0] + sx / 2;
    y0 = imu_c[1] - sy / 2;
    y1 = imu_c[1] + sy / 2;
    fx0 = imu_c[0] - imu_v_side;
    fx1 = imu_c[0] + imu_v_side;
    fy0 = y0 - imu_v_end;
    fy1 = y1 + imu_v_end;
    base_z = lipo_top + lipo_bridge_clr + lipo_bridge_t;
    difference() {
        translate([fx0, fy0, base_z - 0.01]) cube([fx1 - fx0, fy1 - fy0, imu_v_frame_z1 - base_z + 0.01]);
        // 基板の溝（上開き。下 1 mm は橋の上の受け）
        translate([x0, y0, imu_v_z0]) cube([sx, sy, imu_v_frame_z1 - imu_v_z0 + 1]);
        // ピンとジャンパー線が -X へ出る開口。前後の端は残して基板を握る
        translate([fx0 - 1, fy0 - 1, imu_z - 2]) cube([x0 - fx0 + 1.2, fy1 - fy0 + 2, imu_v_frame_z1 - imu_z + 3]);
    }
}

function tof_c() = [plate_w / 2, plate_l + tof_dy];

// 受けのローカル座標: センサーは -Z 方向を見る。rotate([tof_tilt, 0, 0]) で前下を向く
module tof_at(z0) {
    c = tof_c();
    translate([c[0], c[1], z0 - tof_drop]) rotate([tof_tilt, 0, 0]) children();
}

// 固定側（腕 + 板 + センサー受け）と前面の板を、板ばねでつなぐ。ぶつかると前面の板だけが後ろへ逃げ、ストッパーで止まる
module bumper() {
    z0 = flange_t;
    yb = plate_l + bump_base_d;
    yf = yb + bump_gap;
    zs = z0 + bump_t - spring_h;
    c = tof_c();
    m = 2.5;
    bw = tof_board[0] + 0.6;
    bh = tof_board[1] + 0.6;
    difference() {
        union() {
            for (a = bump_arm_x) translate([0, 0, z0]) rrect(a[0], bump_arm_y0, a[1], plate_l + 1, 3, bump_t);
            for (h = bump_hook_x) translate([h[0], flange_y1 + bump_hook_clr, 0])
                cube([h[1] - h[0], bump_hook_y1 - flange_y1 - bump_hook_clr, z0 + 0.01]);
            translate([0, 0, z0]) crrect(0, plate_l, plate_w, yb, 6, bump_t, bump_edge);
            translate([0, 0, zs]) rrect(0, yb - 3, plate_w, yb, 1, spring_h);
            for (x = stop_x) translate([x - 2, yb - 0.01, zs]) cube([4, bump_gap - bump_travel, spring_h]);
            yl = yb + bump_travel + spring_clr;
            for (i = [0 : len(spring_x) - 1]) {
                x0 = spring_x[i][0]; x1 = spring_x[i][1];
                fixed_left = i % 2 == 0;
                translate([x0, yl, zs]) cube([x1 - x0, spring_t, spring_h]);
                translate([fixed_left ? x0 : x1 - post_w, yb - 0.01, zs]) cube([post_w, yl - yb + 0.02, spring_h]);
                translate([fixed_left ? x1 - post_w : x0, yl + spring_t - 0.01, zs]) cube([post_w, yf - yl - spring_t + 0.02, spring_h]);
            }
            translate([0, 0, z0 - bump_drop]) crrect(0, yf, plate_w, yf + bump_face_t, bump_face_t / 2, bump_drop + bump_t, bump_edge);
            hull() {
                tof_at(z0) translate([-bw / 2 - m, -bh / 2 - m, -tof_face_t]) cube([bw + 2 * m, bh + 2 * m, tof_face_t + tof_board[2] + 1]);
                translate([c[0] - bw / 2 - m, c[1] - bh / 2 - m, z0]) cube([bw + 2 * m, bh + 2 * m, bump_t]);
            }
        }
        for (p = [[11, 189], [143, 189]]) translate([p[0], p[1], z0 - 1]) cylinder(d = mount_hole_d, h = bump_t + 2);
        // 上から斜めの穴に落とし込み、縁で受ける（ピンは上向き、配線は穴から上へ）
        tof_at(z0) {
            translate([-bw / 2, -bh / 2, 0]) cube([bw, bh, 60]);
            translate([-tof_win / 2, -bh / 2, -tof_face_t - 1]) cube([tof_win, bh, tof_face_t + 2]);
        }
    }
}

module tof_ghost() {
    for (r = [0, 180]) translate([plate_w / 2, plate_l / 2, 0]) rotate([0, 0, r]) translate([-plate_w / 2, -plate_l / 2, 0])
        tof_at(flange_t) {
            color("darkgreen") translate([-tof_board[0] / 2, -tof_board[1] / 2, 0.05]) cube([tof_board[0], tof_board[1], 1.6]);
            color("black") translate([-tof_cover[0] / 2, tof_board[1] / 2 - tof_cover[1], -1.55]) cube([tof_cover[0], tof_cover[1], 1.6]);
        }
}

module both_bumpers() {
    bumper();
    translate([plate_w, plate_l, 0]) rotate([0, 0, 180]) bumper();
}

module pi_ghost() {
    z = pi_z;
    color("green", 0.8) translate([pi_cx - pi_board[0] / 2, pi_cy - pi_board[1] / 2, z]) cube([pi_board[0], pi_board[1], 1.6]);
    color("darkslateblue", 0.5) translate([pi_cx - pi_board[0] / 2, pi_cy - pi_board[1] / 2, z + 1.6]) cube([65, pi_board[1], pi_stack_h - 1.6]);
}

module sensor_ghost() {
    z = box_h + lid_t;
    if (imu_vertical) {
        translate([imu_c[0] - 1.5, imu_c[1] - imu_board[1] / 2, imu_v_z0]) {
            color("purple") cube([3, imu_board[1], imu_board[0]]);  // 基板 + SiP の実効厚
            // 上の長辺から -X へ水平に出るピン + ジャンパー線の見込み外形（-X へ 14 mm、高さ 6 mm）
            color("black") translate([-14, 0, imu_board[0] - 6]) cube([3 + 14, imu_board[1], 6]);
        }
    } else {
        translate([imu_c[0] - imu_board[0] / 2, imu_c[1] - imu_board[1] / 2, imu_z]) {
            color("purple") cube([imu_board[0], imu_board[1], 1.6]);
            color("black") translate([0, 0, -14]) cube([imu_hdr, imu_board[1], 14]);
        }
    }
}

module camera_ghost() {
    wcam_ghost();
    color("white") cam_mount();
}

module wcam_ghost() {
    color("darkgreen") translate([wcam_cx - wcam_board[0] / 2, wcam_back_y, wcam_z0]) cube([wcam_board[0], wcam_board[2], wcam_board[1]]);
    color("dimgray") translate([wcam_cx - wcam_lens_box / 2, wcam_front, wcam_lens_zc - wcam_lens_box / 2]) cube([wcam_lens_box, wcam_lens_box_l, wcam_lens_box]);
    color("black") translate([wcam_cx, wcam_front + wcam_lens_box_l - 0.01, wcam_lens_zc]) rotate([-90, 0, 0])
        cylinder(d1 = 8.5, d2 = wcam_lens_d, h = wcam_lens_l - wcam_lens_box_l);
    color("silver") translate([wcam_cx - wcam_conn[0] / 2, wcam_back_y - wcam_conn[1], wcam_conn_z]) cube(wcam_conn);
}

module drok_ghost() {
    if (lipo) {
        // リポの形: 箱の中の台に寝かせる（USB-A の端は後ろの壁の穴へ）
        color("darkgreen") translate([drok_in_x[0], drok_in_y0, floor_t + drok_pad_t]) cube([drok_in_x[1] - drok_in_x[0], drok_board[0], drok_board[2]]);
        color("silver") translate([drok_in_x[0] + 2, drok_in_y0 + 2, floor_t + drok_pad_t + drok_board[2]]) cube([drok_in_x[1] - drok_in_x[0] - 4, drok_board[0] - 4, drok_h - drok_board[2]]);
    } else {
        x0 = drok_cx - drok_board[0] / 2;
        color("darkgreen") translate([x0, drok_by - drok_board[2], drok_z0]) cube([drok_board[0], drok_board[2], drok_board[1]]);
        color("silver") translate([x0 + 2, drok_by - drok_h, drok_z0 + 2]) cube([drok_board[0] - 4, drok_h - drok_board[2], drok_board[1] - 4]);
    }
}

// 電源スイッチ（ミニロッカー）の形。ボディ + 端子は箱の中へ、ボタンは左の壁の穴から外へ出る
module sw2_ghost() {
    if (lipo) for (y = sw2_ys)
        translate([in_x0, y, sw2_zc]) {
            color("black") translate([box_x0 - in_x0 - 1, -sw2_cut[1] / 2 + 1, -sw2_cut[0] / 2 + 1]) cube([1.5, sw2_cut[1] - 2, sw2_cut[0] - 2]);  // ボタン面
            color("dimgray") translate([0, -7.5, -8]) cube([13, 15, 16]);                                                                        // ボディ
            color("silver") translate([13, -6, -5]) cube([8, 12, 10]);                                                                           // 端子 + はんだ部の逃げ
        }
}

module plate() {
    color("skyblue") difference() {
        translate([0, 0, -plate_t]) cube([plate_w, plate_l, plate_t]);
        for (p = plate_holes) translate([p[0], p[1], -plate_t - 1]) cylinder(d = 4, h = plate_t + 2);
    }
}

module batteries() {
    for (i = [0 : bat_n - 1])
        color(i == 0 ? "dimgray" : "gray")
            translate([in_x0 + clr_x, box_y0 + wall_y + clr, floor_t + i * bat_z])
                cube([bat_x, bat_y, bat_z - 0.2]);
}

module a1m8_ghost() {
    z = box_h + lid_t + lidar_tower_h;
    s = lidar_motor_front ? -1 : 1;
    color("black", 0.6) translate([0, 0, z]) {
        translate([lidar_cx, lidar_cy, 0]) cylinder(d = 70, h = 24);
        translate([lidar_cx, lidar_cy - s * 42 + s * 0, 0]) cylinder(d = 20, h = 3);
        hull() {
            translate([lidar_cx, lidar_cy, 0]) cylinder(d = 72, h = 2);
            translate([lidar_cx, lidar_cy - s * 50, 0]) cylinder(d = 24, h = 2);
        }
        translate([lidar_cx, lidar_cy - s * lidar_motor_off, -lidar_below]) cylinder(d = lidar_motor_d, h = lidar_below);
        translate([lidar_cx - 30, lidar_cy - 30, -lidar_core_below]) cube([60, 60, lidar_core_below]);
    }
}

// C1: 底の四角（取付面から上）、ヘッド、ケーブルの出口
module c1_ghost() {
    z = box_h + lid_t + lidar_tower_h;
    s = c1_cable_front ? 1 : -1;
    color("black", 0.6) translate([lidar_cx, lidar_cy, z]) {
        // ベースの四隅は実測 CAD どおり半径 8 mm ほどに丸める（v2.11.17）。外形寸法はデータシート Figure 4-1 の値
        linear_extrude(c1_base_h) offset(r = 8) square([c1_base - 16, c1_base - 16], center = true);
        cylinder(d = c1_head_d, h = c1_h);
        translate([-4, s > 0 ? c1_base / 2 : -c1_base / 2 - 10, 0]) cube([8, 10, 6]);
    }
}

module lidar_ghost() { if (a1m8) a1m8_ghost(); else c1_ghost(); }

// 配線経路の目安（組立図のみ）
module path(pts, d) {
    for (i = [0 : len(pts) - 2]) hull() {
        translate(pts[i]) sphere(d = d, $fn = 12);
        translate(pts[i + 1]) sphere(d = d, $fn = 12);
    }
}

module fpc_path(pts) {
    for (i = [0 : len(pts) - 2]) hull() {
        translate(pts[i]) cube([fpc_w, 0.6, 0.6], center = true);
        translate(pts[i + 1]) cube([fpc_w, 0.6, 0.6], center = true);
    }
}

function plen(p, i = 0) = i >= len(p) - 1 ? 0 : norm(p[i + 1] - p[i]) + plen(p, i + 1);

// Camera Module 3 Wide の FPC の通り道（目安）: 端子（下）から出て折り返し、基板の裏を上へ → 板の上を越えて後ろへ → LiDAR の前の柱 2 本の間 →
// Y 170〜184 で 45° に 2 回折って右へ 16 mm → 結束バンドの受け 2 個の上（X 77 / Y 166、X 86 / Y 119.4）→ IMU の台と後ろ右の柱の間 →
// ふたの後ろ端から DROK の上へ下りる → Pi 3 段の前から、Pi と AI HAT+ の間へ入る
wfpc_rx = [84.95, 84.6];         // ふたの後ろ半分の中心（IMU の台の横 / 後ろ右の柱の横。すき間は幅 16 mm に対して 15.85 mm で、ほぼ当たる）
wfpc_jog_y = [170, 184];
wfpc_pi_x = pi_cx + pi_board[0] / 2 - 8.5;   // Pi の前から差し込む所の中心（GPIO のピンの右）
wfpc_cam_port = [pi_cx - pi_board[0] / 2 + 52, pi_cy - 13, pi_z + 1.6 + 2];  // CAM/DISP 端子（目安）
wfpc_loop = 10;                  // 端子が下のとき、折り返しが基板の下の端から下へ出る長さ（写真で 10 mm 以上）
wfpc_rise = 20;                  // 板の上を越えたあと、板のうしろで上へ立ち上がる高さ（写真で見える分。板の上の端から）
wfpc_pts = let(lt = box_h + lid_t, pz = pi_z + 1.6, cy = wcam_back_y - wcam_conn[1] / 2, by = scam_mnt_y0 + scam_mnt_t + 0.5) concat(
    // 端子が下: 下へ出て折り返し、板と基板の裏の間（支柱の間）を上へ。板を越えたら、うしろで上へ立ち上がってからふたの上へ
    wcam_fpc_down ? [[wcam_cx, cy, wcam_z0 + 1], [wcam_cx, cy, wcam_z0 - wfpc_loop], [wcam_cx, by, wcam_z0 - wfpc_loop], [wcam_cx, by, wcam_z1 + 2]]
                  : [[wcam_cx, cy, wcam_z1 - 1], [wcam_cx, cy, wcam_z1 + 2]], [
    [wcam_cx, scam_mnt_y0 + 1, wcam_plate_top + 1.5],
    each (wcam_fpc_down ? [[wcam_cx, scam_mnt_y0 - 3, wcam_plate_top + wfpc_rise]] : [[wcam_cx, scam_mnt_y0 - 3, lt + 0.8]]), [wcam_cx, wfpc_jog_y[1], lt + 0.8], [wfpc_rx[0], wfpc_jog_y[0], lt + tie_h + 1.8],
    [wfpc_rx[0], 118.5, lt + tie_h + 1.8], [wfpc_rx[1], 116.5, lt + tie_h + 1.8], [wfpc_rx[1], rear_tie[1] - 4.5, lt + tie_h + 1.8], [wfpc_rx[1], box_y0 - 2, lt + 0.8],
    [wfpc_rx[1], 94, lt - 4], [wfpc_pi_x, pi_cy + pi_board[1] / 2 + 2, pz + 16], [wfpc_pi_x, pi_cy - 12, pz + 14.5]]);
wfpc_len = plen(wfpc_pts) + 16 + norm([wfpc_pi_x - fpc_w / 2 - wfpc_cam_port[0], pi_cy - 12 - wfpc_cam_port[1], pi_z + 1.6 + 14.5 - wfpc_cam_port[2]]);

module cable_ghost() {
    lt = box_h + lid_t;
    pz = pi_z + 1.6;
    color("white") {
        fpc_path(wfpc_pts);
        // HAT の下で 90° 折って左へ → CAM 端子（目安）
        translate([wfpc_pi_x - fpc_w / 2, pi_cy - 12 - fpc_w / 2, pz + 14.5]) cube([fpc_w, fpc_w, 0.6]);
        path([[wfpc_pi_x - fpc_w / 2, pi_cy - 12, pz + 14.5], [wfpc_cam_port[0], wfpc_cam_port[1], wfpc_cam_port[2]]], 1.5);
    }
    // LiDAR（USB 変換基板）→ Pi の USB
    color("silver") path([[lidar_cx - 6, box_y0 + 22, lt + 3], [rear_tie[0] - 3, box_y0 + 22, lt + 3], [rear_tie[0] + 1, rear_tie[1], lt + 4], [lidar_cx + 30, box_y0 - 6, lt],
                          [pi_cx + pi_board[0] / 2 + 12, pi_cy + 20, pz + 12], [pi_cx + pi_board[0] / 2 + 2, pi_cy + 19, pz + 12]], 3.5);
    // バッテリー（PD 12V）→ DROK の入力（左端）
    color("red") path([[box_x0 + box_x + 3, box_cy - 10, floor_t + 8], [box_x0 + box_x + 3, box_y0 - 12, flange_t + 3],
                       [drok_cx - drok_board[0] / 2 - 4, box_y0 - 20, flange_t + 3],
                       [drok_cx - drok_board[0] / 2 - 4, drok_by - 6, drok_z0 + 5]], 3);
    // DROK の USB-A（右端）→ Pi の USB-C（後ろ）
    color("black") path([[drok_cx + drok_board[0] / 2 + 2, drok_by - 6, drok_z0 + 6], [drok_cx + drok_board[0] / 2 + 18, drok_by - 6, drok_z0 + 6],
                         [134, 108, flange_t + 5], [146, 95, 2],
                         [146, 10, 2], [pi_cx - pi_board[0] / 2 + 11.2, 8, 2],
                         [pi_cx - pi_board[0] / 2 + 11.2, pi_cy - pi_board[1] / 2 - 10, pz + 1.6]], 4);
    // IMU / 前後の VL53L1X → GPIO ヘッダー（前端）
    hy = pi_cy + pi_board[1] / 2 - 3.5;
    ht = pi_z + pi_stack_h + 4;
    // IMU → Pi の前の GPIO。縦置きリポでは上の長辺のピンから -X へ水平に出て、リポの左の壁（上端 61 mm）を越えてから Pi の高さへ下がる。
    // 平置きでは下向きピンから台の -X 側の溝へ下がる
    if (imu_vertical)
        color("purple") path([[imu_c[0] - 14, imu_c[1], imu_v_z1 - 3], [lipo_x0 - 5, imu_c[1] + 3, imu_v_z1 - 4],
                              [pi_cx + pi_board[0] / 2, hy - 6, ht + 2],
                              [pi_cx + 20, hy + 2, ht], [pi_cx - 34, hy + 2, ht]], 2.5);
    else
        color("purple") path([[imu_c[0] - imu_board[0] / 2 + 1.3, imu_c[1], imu_z - 14], [sw_x0 - 6, imu_c[1], sw_top + 2],
                              [pi_cx + pi_board[0] / 2, hy - 6, ht + 2],
                              [pi_cx + 20, hy + 2, ht], [pi_cx - 34, hy + 2, ht]], 2.5);
    color("yellow") {
        path([[plate_w / 2, plate_l + tof_dy - 20, flange_t + 12], [13, plate_l + 4, flange_t + 6], [13, 168, flange_t + 5],
              [13, 128, flange_t + 5], [20, 100, 10], [pi_cx - 25, hy + 2, ht]], 2.5);
        path([[plate_w / 2, 20 - tof_dy, flange_t + 12], [plate_w / 2, 10, pi_z + pi_stack_h + 8],
              [pi_cx - 20, hy, ht + 2]], 2.5);
    }
}


// ---- 上面カバー（天板全体を覆う。左右のフックで天板の端の裏に引っかける。工具不要）----
// LiDAR のヘッドはカバーの上面から上に出る。LiDAR の外形より大きく抜いてあるので、LiDAR を付けたまま真上へ抜ける
cov_t = 2.4;              // 壁と上面の厚さ
cov_clr = 0.3;            // 天板の端とのすき間
cov_top = 90;             // 上面の裏（Pi 3 段の上端 54 mm の上に 36 mm）。2026-12-22、ユーザー指示で全体の高さを 10 mm 上げた（lidar_tower_h も 15→25）。
                          // 同じ日、上面の切り欠きを丸くするため lidar_tower_h を 25→23 に下げた（カバーの高さは変えない）
cov_y0 = -1;              // 後ろの壁の内側（後ろのバンパーの上）
cov_y1 = 206.5;           // 前の壁の内側（LiDAR の前端 205 mm の前）
cov_skirt_z = 11;         // 前後の壁の下端。バンパー上面（7 mm）との間に VL53L1X の線を通す
cov_ch = 6;               // 上面の角の面取り
cov_edge = 1;             // 手で触る縁（外側の角、下端、充電口）の面取り
cov_rear = [38.4, 18];    // 後ろの斜面: 後ろの壁の上端の高さ、斜面が上面に届く Y（外側）
cov_hook_y = [[54, plate_l - 30], [44, plate_l - 30]];  // フックの位置（[左, 右]。左の後ろは Pi の電源ボタンの穴をよけて天板の後ろの端から 54 mm、右の後ろは前の CC スイッチの切り欠きをよけた名残の 44 mm、前は前の端から 30 mm）
cov_hook_w = 12;
cov_hook_root = 28;       // フックの付け根の高さ（ここから下がたわむ）
cov_hook_lip = 2;         // 天板の裏にかかる深さ
// 天板の上面に載せる受け（[左, 右]）。フックの両隣と中央
cov_stop_y = [[42, 66, 100, 158, 182], [30, 92, 100, 158, 182]];  // 右は前の CC スイッチの切り欠き（Y 59〜86。リポの形では切り欠きはないが位置はそのまま）をよける
cov_cam_cut = [20, 47, 3];           // 前の壁のカメラの切り欠き: レンズの中心から左右の幅、上の端の高さ、角の丸み。2026-12-22、基板の上の端 42.5 mm を隠さないよう 40.4（旧レンズ中心）から上げた
cov_rear_cut = [66, 90, 21, 3];       // 後ろの壁の下の切り欠き: X0, X1, 上の端の高さ, 角の丸み
cov_chg = [113, 185, 5, 38];         // 右側面の充電口（Y0, Y1, Z0, Z1）: バッテリーのポート側の端
cov_vent = [9, 79, 28, 72];          // Pi の上の六角の通気口の範囲

// ---- IMU の台の位置（もとの USB スイッチ（LOYELEY）の受けの寸法から決まる。リポの形では受け・CC スイッチの箱はなく、IMU の台は lipo_tray の橋の上）----
sw_body = [47.2, 17.4, 13.5];  // 箱の長さ（Y）・幅（Z）・厚さ（X）（実測）
sw_btn = [13, 3];              // ボタンの太さ・出っぱり（実測。箱の長さの真ん中と仮定）
sw_clr = 0.3;
sw_btn_gap = 1;                // ボタンの先とカバーの壁の内側のすき間（カバーを真上から被せるとき当たらない）
sw_x1 = plate_w + cov_clr - sw_btn_gap - sw_btn[1];  // 箱のボタンの面
sw_x0 = sw_x1 - sw_body[2];
sw_wall = 1.6;                 // 背中・棚の厚さ
sw_end = 2;                    // 前後の端の壁（線の出口の切り欠き付き）
sw_cable = 15;                 // 受けの後ろの端とカバーの後ろの壁の内側のすき間（スイッチの線を曲げる所）
sw_y0 = cov_y0 + sw_cable + sw_end + sw_clr;  // 箱の後ろの端（後ろへできるだけ寄せる）
sw_slot = 8;                   // 線を通す切り欠きの幅（カバーの側へ開ける）
sw_floor = [9, 13.5];          // 床の下面・上面。下に 6 mm（天板の右の端に沿う USB・12V の線）、床の中に M4 のネジ頭
sw_shelf_x1 = sw_x1 + 1.2;     // 棚の前の端
sw_pocket = sw_body[1] + 2 * sw_clr;
sw_zc = [for (i = [0, 1]) sw_floor[1] + i * (sw_pocket + sw_wall) + sw_pocket / 2];  // 箱の中心の高さ（下・上）
sw_top = sw_floor[1] + 2 * sw_pocket + 2 * sw_wall;
sw_holes = [[pi_mount_holes[3], pi_base_t], [pi_mount_holes[1], flange_t + bump_t]];  // 共締めする天板の穴（台の腕の上、後ろのバンパーの腕の上）
sw_cb = [8.5, 3.2];            // M4 のネジ頭の座ぐり（太さ・深さ）

// ---- CC スイッチの箱（USB スイッチの受けの代わり）----
// PENGLIN の USB-C 基板 4 枚を立てて Y にならべ、USB-C の口は -X（Pi の側）へ、6 ピンのロック付きスイッチ 2 個のボタンは +X（カバーの右の壁の切り欠き）へ出す。
// 基板とスイッチは瞬間接着剤で留める。プラグを差す力はみぞの前の土手、抜く力は後ろの壁で受ける。
// 箱のローカル座標: x = 幅（組み立てでは +Y）、y = 奥行き（0 が前の面 = 天板の右の端、+ が -X）、z = 高さ
cc_pb = [1.5, 12.6, 21.8];   // 基板の厚さ・長さ（USB-C の口から反対の端まで）・幅（立てた高さ）（実測）
cc_sh = [3.2, 7.4, 9.0];     // USB-C の金具の厚さ（実測）・長さ・幅（仮）
cc_sh_dx = cc_pb[0] / 2 + cc_sh[0] / 2;  // 金具は基板の片側（ローカル +x = 車の前）の面にのる（実測）。金具の中心の基板の中心からのずれ
cc_sh_out = 1.0;             // 金具が基板の端から出る長さ（仮）
cc_sw = [5.8, 5.2, 5.8];     // スイッチの白い箱の幅・奥行き（ボタンの向き）・高さ（実測）
cc_btn = [3.0, 2.0];         // ボタンの太さ・出っぱり（仮）
cc_legs = [4.0, 3.5, 5.0];   // スイッチの足の範囲の幅・長さ・高さ（仮）
cc_wall = 1.6;
cc_bwall = 2.0;              // 後ろの壁（USB-C の口の側）
cc_floor_t = 2.4;
cc_gdep = 1.2;               // 床のみぞの深さ
cc_clr = 0.3;
cc_pitch = 10.5;             // 基板の間隔（プラグ 6.5 mm のあいだに 4 mm）
cc_m = 6;                    // 箱の外側から端の基板まで
cc_n = 4;
cc_W = 2 * cc_m + cc_pitch * (cc_n - 1);
cc_fwd = cov_clr + cov_t;    // スイッチの受けを箱の前の面から出す長さ（白い箱の面がカバーの外の面とそろう）
cc_lip = 1.2;                // スイッチの受けのまわりと後ろの縁
cc_pk = cc_sw[1] + cc_clr + cc_lip;
cc_gap = 8;                  // スイッチの足と基板のあいだ（線をはんだ付けする所）
cc_yb0 = -cc_fwd + cc_pk + cc_legs[1] + cc_gap;  // 基板の前の端
cc_yb1 = cc_yb0 + cc_pb[1];
cc_D = cc_yb1 + cc_bwall - cc_sh_out;            // 基板の端は後ろの壁に 1 mm 入り、金具の面が壁の外の面とそろう
cc_zb0 = cc_floor_t - cc_gdep;
cc_H = cc_zb0 + cc_pb[2] + 1;
cc_zc = cc_zb0 + cc_pb[2] / 2;                   // USB-C とスイッチの中心の高さ（ローカル）
cc_bx = [for (i = [0 : cc_n - 1]) cc_m + cc_pitch * i];  // 基板（後ろから Pi の A・B、モーターの A・B）
cc_swx = [cc_m + cc_pitch / 2, 28.5];            // スイッチ（Pi、モーター）。モーターは前の M4 の座ぐりをよけて少し後ろ
cc_x1 = plate_w;             // 箱の前の面（カバーの壁の内側から 0.3 mm）
cc_y0 = 52.5;                // 箱の後ろの端（IMU の台の前）
cc_z0 = sw_floor[1];         // 箱の底（床の上面）
cc_sw_y = [for (x = cc_swx) cc_y0 + x];
cc_sw_z = cc_z0 + cc_zc;
cc_pk_top = cc_sw_z + cc_sw[2] / 2 + cc_clr + cc_lip;  // スイッチの受けの上の端
cc_slot = cc_sw[0] + 2 * (cc_clr + cc_lip) + 0.8;      // カバーの切り欠きの幅
cc_spacer = [9, 4.6];        // 天板の穴の上に入れる筒の外径・内径
cc_plug = [7.3, 13.2];       // 後ろの壁のプラグの穴（幅・高さ）。プラグの太い所が壁に当たらず、金具が奥まで入る
cc_imu_wire = 8;             // IMU の線のみぞを、もとの受けの上の端から下へ伸ばす長さ

cov_ox0 = -cov_clr - cov_t;
cov_ox1 = plate_w + cov_clr + cov_t;
cov_oy0 = cov_y0 - cov_t;
cov_oy1 = cov_y1 + cov_t;
cov_oz = cov_top + cov_t;

// LiDAR を真上へ抜くための外形。A1M8 はヘッド・柱 4 本・前のモーター側。
// C1 は 2026-12-22、ユーザー指示でヘッド Ø51 mm のまわりに約 2 mm の隙間のある丸（Ø55 mm）。
// ベースの上端は上面の裏より 1.5 mm 下なので、ベースの四隅は切り欠きに届かない。柱（43 mm 角）も入る
module cover_lidar_cut() {
    if (a1m8) hull() {
        translate([lidar_cx, lidar_cy]) circle(r = 38);
        for (p = a1m8_holes_rel) translate([lidar_cx + p[0], lidar_cy - p[1]]) circle(r = 8);
        translate([lidar_cx, lidar_cy + 47]) circle(r = 16);
    } else translate([lidar_cx, lidar_cy]) circle(d = c1_head_d + 4);  // 丸い切り欠き。ヘッド Ø51 の両側 2 mm の隙間（2026-12-22、ユーザー指示）
}

// o = 0: 外形、o = cov_t: 内側（面取りと後ろの斜面を厚さぶん内へずらす）
module cover_solid(o) {
    c = cov_ch; e = o * sqrt(2) - o;
    dy = cov_rear[1] - cov_oy0; dz = cov_oz - cov_rear[0]; L = sqrt(dy * dy + dz * dz);
    ny = dz / L; nz = -dy / L;
    rz = cov_rear[0] + o * nz + (o - o * ny) / dy * dz;          // 斜面と後ろの壁の交点の Z
    ry = cov_oy0 + o * ny + (cov_oz - o - cov_rear[0] - o * nz) / dz * dy;  // 斜面と上面の交点の Y
    intersection() {
        rotate([90, 0, 0]) translate([0, 0, -300]) linear_extrude(600)
            polygon([[cov_ox0 + o, -20], [cov_ox1 - o, -20], [cov_ox1 - o, cov_oz - c - e],
                     [cov_ox1 - c - e, cov_oz - o], [cov_ox0 + c + e, cov_oz - o], [cov_ox0 + o, cov_oz - c - e]]);
        rotate([90, 0, 90]) translate([0, 0, -300]) linear_extrude(600)
            polygon([[cov_oy0 + o, -20], [cov_oy1 - o, -20], [cov_oy1 - o, cov_oz - c - e],
                     [cov_oy1 - c - e, cov_oz - o], [ry, cov_oz - o], [cov_oy0 + o, rz]]);
    }
}

// 外形をこの形でふくらませて縁を面取りする（軸方向と 45° 方向に 1 ずつ）
module cover_edge_k() {
    a = 1 / sqrt(2);
    hull() for (p = [[1, 0, 0], [-1, 0, 0], [0, 1, 0], [0, -1, 0], [0, 0, 1], [0, 0, -1],
                     [a, 0, a], [-a, 0, a], [a, 0, -a], [-a, 0, -a], [0, a, a], [0, -a, a], [0, a, -a], [0, -a, -a]])
        translate(p * cov_edge) cube(0.001, center = true);
}

module cover_chg_profile(d) {
    translate([plate_w - 1, cov_chg[0], cov_chg[2]]) rotate([0, 90, 0]) translate([-(cov_chg[3] - cov_chg[2]), 0, 0])
        children();
}

// 充電口の下の細い帯にあるフックは、たわませる切れ目を入れず固定の爪にする
function cov_hook_fixed(x, y) = x == 1 && y > cov_chg[0] && y < cov_chg[1];

module cover_hook() {
    // 天板の裏にかかる爪（上面が掛かり面、下面は押し込むと外へ逃げる斜面）と、外へ引く指かけ
    rotate([90, 0, 0]) linear_extrude(cov_hook_w, center = true) {
        polygon([[-cov_clr, -plate_t - 0.2], [cov_hook_lip, -plate_t - 0.2], [-cov_clr, -plate_t - 3.5]]);
        polygon([[cov_ox0, -plate_t - 3.5], [cov_ox0 - 2.5, -plate_t - 3.5], [cov_ox0, -plate_t - 1]]);
        translate([cov_ox0, -plate_t - 3.5]) square([cov_t, 3.5]);
    }
}

module cover() {
    difference() {
        union() {
            difference() {
                minkowski() { cover_solid(cov_edge); cover_edge_k(); }
                cover_solid(cov_t);
                // 下端の外側の縁の面取り（左右は天板の裏の高さ、前後は壁の下端）
                for (x = [cov_ox0, cov_ox1]) translate([x, (cov_oy0 + cov_oy1) / 2, -plate_t])
                    rotate([0, 45, 0]) cube([cov_edge * sqrt(2), cov_oy1 - cov_oy0 + 2, cov_edge * sqrt(2)], center = true);
                for (y = [cov_oy0, cov_oy1]) translate([plate_w / 2, y, cov_skirt_z])
                    rotate([45, 0, 0]) cube([cov_ox1 - cov_ox0 + 2, cov_edge * sqrt(2), cov_edge * sqrt(2)], center = true);
                translate([cov_ox0 - 1, cov_oy0 - 1, -50]) cube([cov_ox1 - cov_ox0 + 2, cov_oy1 - cov_oy0 + 2, 50 - plate_t]);
                // 前後の壁は天板の上面より上だけ（下はバンパー）
                for (y = [[cov_oy0 - 1, cov_y0 + 0.01], [cov_y1 - 0.01, cov_oy1 + 1]])
                    translate([-cov_clr, y[0], -10]) cube([plate_w + 2 * cov_clr, y[1] - y[0], 10 + cov_skirt_z]);
            }
            // フック
            for (x = [0, 1], y = cov_hook_y[x])
                translate([x ? plate_w : 0, y, 0]) mirror([x, 0, 0]) cover_hook();
            // 天板の上面に載る受け（下は平ら、上は 45° で壁へ）
            for (x = [0, 1], y = cov_stop_y[x])
                translate([x ? plate_w : 0, y, 0]) mirror([x, 0, 0])
                    rotate([90, 0, 0]) linear_extrude(8, center = true)
                        polygon([[-cov_clr - 0.01, 0], [2.5, 0], [2.5, 0.8], [-cov_clr - 0.01, 3.6]]);
        }
        // フックのまわりの切れ目（1 mm）
        for (x = [0, 1], y = cov_hook_y[x]) if (!cov_hook_fixed(x, y))
            translate([x ? plate_w : 0, y, 0]) mirror([x, 0, 0])
                for (s = [-1, 1]) translate([cov_ox0 - 3, s > 0 ? cov_hook_w / 2 : -cov_hook_w / 2 - 1, -10])
                    cube([cov_t + 3 + cov_clr + 0.01, 1, 10 + cov_hook_root]);
        // LiDAR
        translate([0, 0, box_h + lid_t + 1]) linear_extrude(cov_oz) cover_lidar_cut();
        // 充電口（右側面）
        cover_chg_profile() linear_extrude(cov_t + cov_clr + 2) offset(r = 4) offset(delta = -4) square([cov_chg[3] - cov_chg[2], cov_chg[1] - cov_chg[0]]);
        hull() for (d = [[cov_ox1 - cov_edge - (plate_w - 1), 0], [cov_ox1 - (plate_w - 1) + 0.01, cov_edge + 0.01]])
            cover_chg_profile() translate([0, 0, d[0]]) linear_extrude(0.01)
                offset(delta = d[1]) offset(r = 4) offset(delta = -4) square([cov_chg[3] - cov_chg[2], cov_chg[1] - cov_chg[0]]);
        // バッテリーの残量表示の窓（上面。縁は面取り。リポの形では要らない）
        if (!lipo) let (d = disp_rect(), m = disp_cov_m) {
            translate([d[0] - m, d[1] - m, cov_top - 1]) cube([d[2] - d[0] + 2 * m, d[3] - d[1] + 2 * m, cov_t + 2]);
            hull() {
                translate([d[0] - m, d[1] - m, cov_oz - cov_edge]) cube([d[2] - d[0] + 2 * m, d[3] - d[1] + 2 * m, 0.01]);
                translate([d[0] - m - cov_edge, d[1] - m - cov_edge, cov_oz]) cube([d[2] - d[0] + 2 * (m + cov_edge), d[3] - d[1] + 2 * (m + cov_edge), 1]);
            }
        }
        // 前の壁のカメラの下の切り欠き（下の端からレンズの中心の高さまで）
        cover_wall_cut(cov_y1, cov_oy1, wcam_cx - cov_cam_cut[0], wcam_cx + cov_cam_cut[0], cov_cam_cut[1], cov_cam_cut[2]);
        // 後ろの壁の下の切り欠き（線の出口）
        cover_wall_cut(cov_oy0, cov_y0, cov_rear_cut[0], cov_rear_cut[1], cov_rear_cut[2], cov_rear_cut[3]);
        // 六角の通気口
        for (i = [0 : 12], j = [0 : 8]) {
            x = cov_vent[0] + i * 6 + (j % 2) * 3;
            y = cov_vent[2] + j * 5.2;
            if (x <= cov_vent[1] && y <= cov_vent[3]) translate([x, y, cov_top - 1]) cylinder(r = 2.4, h = cov_t + 2, $fn = 6);
        }
        // CC スイッチのボタンの切り欠き（右の壁。下の端から開いているので、カバーを真上から被せられる）と文字。リポの形では要らない
        if (!lipo) for (i = [0, 1]) {
            translate([plate_w - 1, cc_sw_y[i] - cc_slot / 2, -plate_t - 5]) cube([cov_t + cov_clr + 3, cc_slot, cc_pk_top + 0.6 + plate_t + 5]);
            translate([cov_ox1 - 0.6, cc_sw_y[i], cc_pk_top + 4.5]) rotate([90, 0, 90]) linear_extrude(1)
                text(i == 0 ? "Pi" : "M", size = 4, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
        }
        // 電源スイッチの切り欠き（左の壁。箱の左の端の壁のスイッチに指が届く）と文字
        if (lipo) {
            hull() for (y = [cov_sw2[0] + 3, cov_sw2[1] - 3], z = [cov_sw2[2] + 3, cov_sw2[3] - 3])
                translate([cov_ox0 - 2, y, z]) rotate([0, 90, 0]) cylinder(r = 3, h = cov_t + cov_clr + 2.5);
            for (i = [0, 1]) translate([cov_ox0 + 0.6, sw2_ys[i], cov_sw2[3] + 4.5]) rotate([90, 0, -90]) linear_extrude(1)
                text(i == 0 ? "Pi" : "M", size = 4, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
        }
        // Pi の電源ボタン（左の壁）
        let (y0 = pi_cy - pi_board[1] / 2 + pi_btn_y[0], y1 = pi_cy - pi_board[1] / 2 + pi_btn_y[1],
             z0 = pi_z + pi_btn_z[0], z1 = pi_z + pi_btn_z[1], r = 3)
            hull() for (y = [y0 + r, y1 - r], z = [z0 + r, z1 - r])
                translate([cov_ox0 - 2, y, z]) rotate([0, 90, 0]) cylinder(r = r, h = cov_t + cov_clr + 2.5);
        // 文字
        translate([140, 150, cov_oz - 0.8]) rotate([0, 0, 90]) linear_extrude(1)
            text("AI-CAR", size = 9, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    }
}

// 前後の壁の下の端から上へ切り欠く（Y0〜Y1 の壁、X0〜X1、上の端の高さ z1、上の角の丸み r）
module cover_wall_cut(y0, y1, x0, x1, z1, r) {
    translate([0, y1 + 2, 0]) rotate([90, 0, 0]) linear_extrude(y1 - y0 + 4) hull() {
        translate([x0, -1]) square([x1 - x0, 1]);
        for (x = [x0 + r, x1 - r]) translate([x, z1 - r]) circle(r = r);
    }
}

// CC スイッチの箱（ローカル座標）
module cc_box() {
    difference() {
        union() {
            cube([cc_W, cc_D, cc_floor_t]);
            for (x = [0, cc_W - cc_wall]) translate([x, 0, 0]) cube([cc_wall, cc_D, cc_H]);
            translate([0, cc_D - cc_bwall, 0]) cube([cc_W, cc_bwall, cc_H]);
            cube([cc_W, cc_wall, cc_H]);
            // スイッチの受け（前へ出して、下は床の下面まで伸ばす）
            for (x = cc_swx) translate([x - cc_sw[0] / 2 - cc_clr - cc_lip, -cc_fwd, -(cc_z0 - sw_floor[0])])
                cube([cc_sw[0] + 2 * (cc_clr + cc_lip), cc_pk, cc_pk_top - sw_floor[0]]);
            // 基板の下の辺のみぞの両側の土手（前の端はプラグを差す力を受ける壁）
            for (x = cc_bx) translate([x - cc_pb[0] / 2 - cc_clr - 1.2, cc_yb0 - 1.2, 0])
                cube([cc_pb[0] + 2 * cc_clr + 2.4, cc_D - cc_yb0 + 1.2, cc_floor_t + 1.5]);
        }
        for (x = cc_bx) {
            // 床と後ろの壁のみぞ
            translate([x - cc_pb[0] / 2 - cc_clr, cc_yb0, cc_zb0]) cube([cc_pb[0] + 2 * cc_clr, cc_pb[1] + cc_clr, cc_H]);
            // USB-C の金具の切れこみ（上が開いていて、基板を上から差しこむ）
            translate([x + cc_sh_dx - (cc_sh[0] + 0.8) / 2, cc_D - cc_bwall - 1, cc_zc - cc_sh[2] / 2 - cc_clr]) cube([cc_sh[0] + 0.8, cc_bwall + 2, cc_H]);
            // プラグの穴（壁の厚さ全部）
            translate([x + cc_sh_dx - cc_plug[0] / 2, cc_D - cc_bwall - 0.01, cc_zc - cc_plug[1] / 2]) cube([cc_plug[0], cc_bwall + 1, cc_plug[1]]);
        }
        for (x = cc_swx) {
            translate([x - cc_sw[0] / 2 - cc_clr, -cc_fwd - 1, cc_zc - cc_sw[2] / 2 - cc_clr]) cube([cc_sw[0] + 2 * cc_clr, cc_sw[1] + cc_clr + 1, cc_sw[2] + 2 * cc_clr]);
            translate([x - cc_legs[0] / 2 - 0.3, -cc_fwd + cc_sw[1], cc_zc - cc_legs[2] / 2 - 0.3]) cube([cc_legs[0] + 0.6, cc_lip + cc_clr + 1, cc_legs[2] + 0.6]);
        }
        for (i = [0 : cc_n - 1]) translate([cc_bx[i], cc_D - 0.6, 3.6]) rotate([90, 0, 180]) linear_extrude(1)
            text(i % 2 == 0 ? "IN" : "OUT", size = 2.2, halign = "center", valign = "center", font = "Liberation Sans:style=Bold");
    }
}

// CC スイッチの箱 + 床 + IMU の台（1 個で印刷）。床は天板から 9〜13.5 mm で、下を線が通る。天板の右の 2 穴で共締め
module cc_holder() {
    hx0 = sw_x0 - sw_clr - sw_wall;
    hx1 = imu_c[0] + (imu_board[0] + 0.6) / 2 + imu_wall;
    hy0 = imu_c[1] - (imu_board[1] + 0.6) / 2 - imu_wall;
    ry0 = sw_holes[1][0][1] - 5.5;
    difference() {
        union() {
            translate([cc_x1 - cc_D, cc_y0, sw_floor[0]]) cube([cc_D, cc_W, sw_floor[1] - sw_floor[0]]);
            translate([hx0, ry0, sw_floor[0]]) cube([hx1 - hx0, cc_y0 - ry0 + 0.01, sw_floor[1] - sw_floor[0]]);
            translate([cc_x1, cc_y0, cc_z0]) rotate([0, 0, 90]) cc_box();
            // IMU の台の柱（床から、もとの受けの上の端まで）
            translate([hx0, hy0, sw_floor[1] - 0.01]) cube([hx1 - hx0, cc_y0 - hy0 + 0.01, sw_top - sw_floor[1] + 0.02]);
        }
        // IMU の線のみぞを下へ伸ばす（-X の側へ開いている）
        translate([hx0 - 1, imu_c[1] - (imu_board[1] + 0.6) / 2, sw_top - cc_imu_wire])
            cube([imu_c[0] - imu_board[0] / 2 + imu_hdr + 0.6 - hx0 + 1, imu_board[1] + 0.6, cc_imu_wire + 0.2]);
        // M4 の通し穴と座ぐり（座ぐりの上は、ドライバーを通すため上まで抜く）
        for (h = sw_holes) translate([h[0][0], h[0][1], 0]) {
            translate([0, 0, sw_floor[0] - 1]) cylinder(d = mount_hole_d, h = sw_floor[1]);
            translate([0, 0, sw_floor[1] - sw_cb[1]]) cylinder(d = sw_cb[0], h = cc_H + 5);
        }
    }
    imu_mast();
}

// 床の下と天板の穴のあいだに入れる筒（前はラズパイ台の腕の上 6 mm、後ろはバンパーの腕の上 2 mm）
module cc_spacer_at(i) {
    difference() {
        cylinder(d = cc_spacer[0], h = sw_floor[0] - sw_holes[i][1]);
        translate([0, 0, -1]) cylinder(d = cc_spacer[1], h = 20);
    }
}

module cc_ghost(plugs = true) {
    translate([cc_x1, cc_y0, cc_z0]) rotate([0, 0, 90]) {
        for (i = [0 : cc_n - 1]) {
            color(i < 2 ? "red" : "orangered") translate([cc_bx[i] - cc_pb[0] / 2, cc_yb0, cc_zb0]) cube(cc_pb);
            color("silver") translate([cc_bx[i] + cc_sh_dx - cc_sh[0] / 2, cc_yb1 + cc_sh_out - cc_sh[1], cc_zc - cc_sh[2] / 2]) cube(cc_sh);
            if (plugs) color("dimgray") translate([cc_bx[i] + cc_sh_dx - 3.25, cc_D + 0.5, cc_zc - 6.25]) cube([6.5, 20, 12.5]);  // 差したプラグ（厚さ 6.5 mm、実測）
        }
        for (x = cc_swx) {
            color("white") translate([x - cc_sw[0] / 2, -cc_fwd, cc_zc - cc_sw[2] / 2]) cube(cc_sw);
            color("lightgray") translate([x - cc_btn[0] / 2, -cc_fwd - cc_btn[1], cc_zc - cc_btn[0] / 2]) cube([cc_btn[0], cc_btn[1], cc_btn[0]]);
        }
    }
}


// ---- 3S リポ 1 個（予定、power = "lipo"）: 天板の右はしに前後に長く置く台 ----
// リポは前の開いた側から後ろへ差しこみ、線（XT60・バランス）は前の端から出して、箱の右の開口（ヒューズ・WAGO）へ回す
// v2.11.6 から長手方向の軸で 90°回した縦置き。USB 側の空間を 約 8 mm から 約 24 mm に広げる。
// 平置きに戻すときは lipo_roll90 を false にする（IMU は従来の下向きピンが使える）。
lipo_roll90 = true;
// 縦置きリポでは IMU 基板を垂直に立て、ピンを横へ出す。CIO と平置きリポでは従来の横向き基板・下向きピンのままにする
imu_vertical = lipo && lipo_roll90;
lipo_bat_flat = [47, 170, 31];      // 平置き: 横・長さ・厚さ（商品ページの寸法。届いたら測りなおす）
lipo_bat = lipo_roll90 ? [lipo_bat_flat[2], lipo_bat_flat[1], lipo_bat_flat[0]] : lipo_bat_flat;
lipo_clr_x = 0.2;                  // 幅方向の片側のすき間（リポはつぶれるので、硬い壁では締めない）
lipo_clr_y = 0.4;                  // 長さ方向の片側のすき間
lipo_wall = 1.6;
lipo_floor = [4, 11];              // 床の下面・上面（ラズパイ台の腕 3 mm を越え、床の上面は後ろのバンパーの腕 7 mm + M4 の低頭ネジの頭の上）
lipo_in = [lipo_bat[0] + 2 * lipo_clr_x, lipo_bat[1] + 2 * lipo_clr_y];
lipo_x1 = plate_w - 1.5;           // 右の壁の外側（カバーの壁の内側との間に面ファスナーを通す）
lipo_x0 = lipo_x1 - lipo_in[0] - 2 * lipo_wall;
lipo_y0 = 1;                       // 床の後ろの端（縦置きでは低い床だけを後ろまで伸ばす）
// 縦置きのリポはカバーの後ろの斜め部分に当たるため、平置きより前へずらす。
// 10 mm でカバーに対して約 4 mm、線を曲げる前側の空間に約 2 mmの余裕を残す。
lipo_forward = lipo_roll90 ? 10 : 0;
lipo_wall_y0 = lipo_y0 + lipo_forward;  // 高い壁・後ろのストッパーの外側
lipo_y1 = lipo_wall_y0 + lipo_wall + lipo_in[1];  // 前は開ける（IMU の橋の下へ前から差し込む。カバー前壁まで線を曲げる空間は約 23.5 mm）
lipo_wall_h = lipo_roll90 ? lipo_floor[1] + lipo_bat[2] + 3 : lipo_floor[1] + 20;
lipo_top = lipo_floor[1] + lipo_bat[2];
lipo_bridge_clr = lipo_roll90 ? 0.8 : 1;     // リポを橋の下へ差し込む縦方向のすき間
lipo_bridge_t = 3;
lipo_motor_recess_z1 = 8;          // モーターのネジを逃がすくぼみの天井（床の上面 11 mm まで 3 mm 残す）
lipo_mid_bridge_y = [150, 155];   // 縦置きの高い左右の壁をつなぐ中間の橋
lipo_bump = [135.5, 151.5, 7.5, 17.5, 182.5];  // バンパーの腕（X 136〜151、Z 3〜7）の逃げ: X0, X1, Z, 後ろの Y, 前の Y
lipo_strap_y = [117, 133];         // 面ファスナー（幅 16 mm まで）: 左右の壁を切り、床の下（4 mm のすき間）を通してリポの上へ回す
// 縦置きでは壁が高いので、面ファスナーが通る上端だけを開け、下の壁は残して強度を保つ
lipo_strap_z0 = lipo_roll90 ? lipo_top - 0.2 : -1;
lipo_strap_h = lipo_roll90 ? lipo_wall_h - lipo_strap_z0 + 1 : lipo_wall_h + 2;
lipo_pads = [[145, 110], [145, 90]];    // 天板の穴に共締め（90 はラズパイ台の腕の上）
lipo_tongue = [135, 168, 151, 196];     // 前のバンパーの腕の下（もとの箱のフランジの代わり、Z 0〜3）
lipo_rear_foot = [lipo_x0 + 0.5, 2, lipo_bump[0] - 0.7, 18];  // 後ろ端の上下のぐらつきを止める足（ラズパイ台の腕の上 3 mm に載る）

// モーターの台を天板に留める M3 x 10 ネジの中心（hardware/3d/drivetrain: X 12 / 36・Y 37 / 67 mm を左右・前後に反転）。
// 右側はリポの台の下に来る。頭の見込み直径 6 mmに横 0.5 mmのすき間を足して逃がす
motor_scr_head_d = 6;
motor_hole_pts_r = [
    [plate_w - 36, 37], [plate_w - 12, 37],
    [plate_w - 36, 67], [plate_w - 12, 67],
    [plate_w - 36, plate_l - 67], [plate_w - 12, plate_l - 67],
    [plate_w - 36, plate_l - 37], [plate_w - 12, plate_l - 37]
];

// リポの台専用の深い逃げ。箱・ラズパイ台用の motor_recess() は床に載る部品の厚さ 5 mm 前提なので、
// 床の下面が 4 mm のこの台では浅すぎる。実機のネジ頭が 3 mm を超えても当たらないよう、床の中（Z 8 mm）まで掘る
module lipo_motor_recess() {
    // 従来の見込み範囲に加え、図面の穴の中心に来るネジ頭も逃がす
    for (p = motor_scr_pts) translate([p[0] - recess_clr, p[1] - recess_clr, -1])
        cube([motor_scr_sq + 2 * recess_clr, motor_scr_sq + 2 * recess_clr, lipo_motor_recess_z1 + 1]);
    for (p = motor_hole_pts_r) translate([p[0], p[1], -1])
        cylinder(d = motor_scr_head_d + 2 * recess_clr, h = lipo_motor_recess_z1 + 1, $fn = 48);
}

module lipo_tray() {
    bz = lipo_top + lipo_bridge_clr;    // IMU の柱の下の橋の下面
    bt = lipo_bridge_t;
    iy = imu_board[1] + 0.6;
    my0 = imu_vertical ? imu_c[1] - (imu_board[1] + 2 * imu_v_clr) / 2 - imu_v_end
                       : imu_c[1] - iy / 2 - imu_wall;
    my1 = imu_vertical ? imu_c[1] + (imu_board[1] + 2 * imu_v_clr) / 2 + imu_v_end
                       : imu_c[1] + iy / 2 + imu_wall;
    mx0 = sw_x0 - sw_clr - sw_wall;
    difference() {
        union() {
            // 床と壁
            translate([lipo_x0, lipo_y0, lipo_floor[0]]) cube([lipo_x1 - lipo_x0, lipo_y1 - lipo_y0, lipo_floor[1] - lipo_floor[0]]);
            for (x = [lipo_x0, lipo_x1 - lipo_wall])
                translate([x, lipo_wall_y0, lipo_floor[0]]) cube([lipo_wall, lipo_y1 - lipo_wall_y0, lipo_wall_h - lipo_floor[0]]);
            translate([lipo_x0, lipo_wall_y0, lipo_floor[0]]) cube([lipo_x1 - lipo_x0, lipo_wall, lipo_wall_h - lipo_floor[0]]);
            // IMU の柱をのせる橋（リポの上をまたぐ）
            for (x = [lipo_x0, lipo_x1 - lipo_wall])
                translate([x, my0, lipo_floor[0]]) cube([lipo_wall, my1 - my0, bz + bt - lipo_floor[0]]);
            translate([lipo_x0, my0, bz]) cube([lipo_x1 - lipo_x0, my1 - my0, bt]);
            // 高い壁が左右へ開かないよう、前方寄りにもリポの上を通る橋を付ける
            if (lipo_roll90)
                translate([lipo_x0, lipo_mid_bridge_y[0], bz]) cube([lipo_x1 - lipo_x0, lipo_mid_bridge_y[1] - lipo_mid_bridge_y[0], bt]);
            if (!lipo_roll90)
                translate([mx0, my0, bz + bt - 0.01]) cube([lipo_x1 - lipo_wall - mx0, my1 - my0, sw_top - bz - bt + 0.02]);
            if (imu_vertical) imu_vertical_mast(); else imu_mast();
            // 天板の穴の足
            translate([lipo_pads[0][0], lipo_pads[0][1], 0]) cylinder(d = 10, h = lipo_floor[0] + 0.01);
            translate([lipo_pads[1][0], lipo_pads[1][1], pi_base_t]) cylinder(d = 10, h = lipo_floor[0] - pi_base_t + 0.01);
            translate([lipo_rear_foot[0], lipo_rear_foot[1], pi_base_t])
                cube([lipo_rear_foot[2] - lipo_rear_foot[0], lipo_rear_foot[3] - lipo_rear_foot[1], lipo_floor[0] - pi_base_t + 0.01]);
            // 前のバンパーの腕の下の板と、床へのつなぎ
            rrect(lipo_tongue[0], lipo_tongue[1], lipo_tongue[2], lipo_tongue[3], 3, flange_t);
            translate([lipo_tongue[0], lipo_tongue[1], 0]) cube([lipo_tongue[2] - lipo_tongue[0], lipo_y1 - lipo_tongue[1], lipo_floor[1]]);
        }
        // バンパーの腕（前・後ろ）
        translate([lipo_bump[0], -1, flange_t]) cube([lipo_bump[1] - lipo_bump[0], lipo_bump[3] + 1, lipo_bump[2] - flange_t]);
        translate([lipo_bump[0], -1, -1]) cube([lipo_bump[1] - lipo_bump[0], lipo_bump[3] + 1, lipo_bump[2] + 1]);
        translate([lipo_bump[0], lipo_bump[4], flange_t]) cube([lipo_bump[1] - lipo_bump[0], plate_l, lipo_bump[2] - flange_t]);
        // モーターのネジの頭（床の中まで深く逃がす）
        lipo_motor_recess();
        // 面ファスナーの穴
        for (x = [lipo_x0 - 1, lipo_x1 - lipo_wall - lipo_clr_x]) translate([x, lipo_strap_y[0], lipo_strap_z0]) cube([lipo_wall + lipo_clr_x + 1, lipo_strap_y[1] - lipo_strap_y[0], lipo_strap_h]);
        // ネジ穴
        for (p = concat(lipo_pads, [[143, 189]])) translate([p[0], p[1], -1]) cylinder(d = mount_hole_d, h = 60);
        // リポの下のネジの頭: 台を留める 2 本は座ぐり。後ろのバンパーの腕のネジ（[143, 11]）は、ネジ頭とドライバーが上から通るよう高い壁まで丸く抜く
        for (p = lipo_pads) translate([p[0], p[1], lipo_floor[1] - sw_cb[1] - 0.3]) cylinder(d = sw_cb[0], h = 20);
        translate([plate_holes[1][0], plate_holes[1][1], -1]) cylinder(d = 10, h = lipo_wall_h + 2);
    }
}

module lipo_ghost() {
    color("royalblue", 0.6) translate([lipo_x0 + lipo_wall + lipo_clr_x, lipo_wall_y0 + lipo_wall + lipo_clr_y, lipo_floor[1]]) cube(lipo_bat);
}

if (part == "box") box();
else if (part == "lid") lid();
else if (part == "pi_base") pi_base();
else if (part == "cam_mount") translate([0, 0, -scam_mnt_y0]) rotate([90, 0, 0]) cam_mount();
else if (part == "bumper") translate([0, 0, flange_t + bump_t]) mirror([0, 0, 1]) bumper();
else if (part == "cover") translate([0, cov_oy0 + cov_oy1, cov_oz]) rotate([180, 0, 0]) cover();
else if (part == "cover_asm") cover();
else if (part == "none") {}   // ほかの .scad から include して部品どうしの重なりを調べるとき
else if (part == "lipo_tray") lipo_tray();
else if (part == "cc_holder") translate([0, 0, -sw_floor[0]]) cc_holder();
else if (part == "cc_spacer") for (i = [0, 1]) translate([i * 14, 0, 0]) cc_spacer_at(i);
// 組み立て座標の購入品ゴースト（ダッシュボードの組み立て図に重ねる STL）
else if (part == "g_pi") pi_ghost();
else if (part == "g_lidar") lidar_ghost();
else if (part == "g_camera") wcam_ghost();
else if (part == "g_imu") sensor_ghost();
else if (part == "g_drok") drok_ghost();
else if (part == "g_sw") sw2_ghost();
else if (part == "g_lipo") lipo_ghost();
else if (part == "g_tof") tof_ghost();
else {
    plate();
    color("royalblue") box();
    if (lipo) { color("#d9a441") lipo_tray(); lipo_ghost(); } else batteries();
    color("orange") translate([0, 0, box_h]) lid();
    lidar_ghost();
    color("seagreen") pi_base();
    pi_ghost();
    camera_ghost();
    drok_ghost();
    sw2_ghost();
    sensor_ghost();
    if (show_cables) cable_ghost();
    color("dimgray") both_bumpers();
    tof_ghost();
    if (!lipo) {
        color("darkorange") cc_holder();
        color("darkorange") for (i = [0, 1]) translate([sw_holes[i][0][0], sw_holes[i][0][1], sw_holes[i][1]]) cc_spacer_at(i);
        cc_ghost();
    }
    if (show_cover) color("#3c4452") cover();
}

echo(box_outer = [box_x, box_y, box_h], interior = [in_x - end_fill, in_y, in_z],
     lidar_holes = [for (p = lidar_holes_rel) lidar_hole(p)],
     lidar_top_z = box_h + lid_t + lidar_tower_h,
     scam_board_xz = [scam_ends[0], scam_ends[1], scam_z0, scam_z1], scam_holes = scam_holes,
     scam_mnt_x = scam_mnt_x, scam_mnt_y = [scam_mnt_y0, scam_mnt_y0 + scam_mnt_t], scam_ear_top_z = scam_ear_top,
     cov_front_outer_y = cov_oy1,
     wcam_board_xz = [wcam_cx - wcam_board[0] / 2, wcam_cx + wcam_board[0] / 2, wcam_z0, wcam_z1], wcam_holes = wcam_holes,
     wcam_relief_y = [scam_mnt_y0 - wcam_relief_l, scam_mnt_y0], box_front_wall_left = wall_y - (box_y0 + box_y - (scam_mnt_y0 - wcam_relief_l)),
     wcam_board_y = [wcam_back_y, wcam_front], wcam_lens_tip = [wcam_cx, wcam_tip_y, wcam_lens_zc], wcam_tip_to_cover_in = cov_y1 - wcam_tip_y,
     wcam_win_in = 2 * wcam_win(cov_y1), wcam_win_out = 2 * wcam_win(cov_oy1), wfpc_len = wfpc_len, pi_holes = pi_pts, pi_board_x = [pi_cx - pi_board[0] / 2, pi_cx + pi_board[0] / 2],
     pi_btn_hole_yz = [pi_cy - pi_board[1] / 2 + pi_btn_y[0], pi_cy - pi_board[1] / 2 + pi_btn_y[1], pi_z + pi_btn_z[0], pi_z + pi_btn_z[1]], cov_inner_x = [-cov_clr, plate_w + cov_clr],
     pi_stack_top_z = pi_z + pi_stack_h,
     pi_stack_front_y = pi_cy + pi_board[1] / 2,
     lidar_head_rear_y = lidar_cy - 35, box_flange_rear_y = flange_y0,
     imu_board_z = imu_z, imu_holder_top_z = imu_vertical ? imu_v_frame_z1 : imu_z + 1.6 + 0.3 + imu_lip_t,
     imu_pins_bottom_z = imu_vertical ? imu_v_z1 - 6 : imu_z - 14, sw_top_z = sw_top,
     imu_to_lidar_core_mm = norm([imu_c[0] - lidar_cx, imu_c[1] - lidar_cy, imu_z - (box_h + lid_t + lidar_tower_h)]),
     lidar_core_bottom_z = box_h + lid_t + lidar_tower_h - lidar_core_below,
     tof_front = tof_c(), tof_rear = [plate_w - tof_c()[0], plate_l - tof_c()[1]],
     tof_center_z = flange_t - tof_drop, tof_tilt = tof_tilt,
     screw_mode = screw_mode, tap_d = [tap_d(2), tap_d(2.5), tap_d(3)], insert_d = [insert_d(2), insert_d(2.5), insert_d(3)],
     bat_disp_rect = disp_rect(),
     lidar_tower_x_max = lidar_cx + max([for (p = lidar_holes_rel) p[0]]) + lidar_tower_d / 2, lidar_motor_x_max = lidar_cx + (a1m8 ? lidar_motor_d : c1_base) / 2,
     lidar_motor_bottom_z = box_h + lid_t + lidar_tower_h - lidar_below, lid_top_z = box_h + lid_t,
     motor_recess = [for (p = motor_scr_pts) [p[0] - recess_clr, p[1] - recess_clr, p[0] + motor_scr_sq + recess_clr, p[1] + motor_scr_sq + recess_clr]], recess_t = recess_t,
     lid_screw_head_x_min = boss_pts[1][0] - head_d(3) / 2,
     drok_x = [drok_cx - drok_board[0] / 2, drok_cx + drok_board[0] / 2], drok_front_y = drok_by - drok_h,
     drok_top_z = drok_z0 + drok_board[1],
     bump_out = bump_out, bump_gap = bump_gap, stop_len = bump_gap - bump_travel, spring_strain = spring_strain);
