#!/usr/bin/env python3
"""運転モード管理ノード（手動 / 自動 / 停止）。

/cmd_vel を publish するのはこのノードだけにし、モードに応じて
  MANUAL: /cmd_vel_manual（dashboard_node = Web 操作 + ゲームパッド）
  AUTO  : /cmd_vel_auto（autonomy_node）
  STOP  : ゼロ速度
の一方だけを通すマルチプレクサ。モードの切替要求は /drive_mode_request
（std_msgs/String: "manual" / "auto" / "stop"）で受け、現在の状態を
/drive_mode（JSON）で配信する。

安全ルール:
  - 手動優先: AUTO 中に手動指令（スティック / Web）が来たら MANUAL へ自動復帰
  - AUTO 進入条件（LiDAR 生存・手動ニュートラル・自動指令生存・ゲームパッド接続・
    配線済みなら段差なし）を満たさないと拒否し、理由を /drive_mode に載せる。
    前方に物があって障害物判定が stop でも入れる（空いている側へ回るのは autonomy_node）
  - /cmd_vel_auto が途絶えたら STOP、ゲームパッド切断時も STOP（パラメータで選択）
  - 手動指令が途絶えたら STOP
  - モード遷移時は必ず一度ゼロ速度を送る
  - 障害物の最終段ガードでは、LiDAR 360° で動く向き・回る向きごとに止める。
    LiDAR データなし（"unknown"）・判定の途絶中は、どのモードでも前後左右の動きを止める
  - 落下防止センサーが段差を検出した向き（前 / 後）への移動を止める。
    AUTO 走行中はモードを STOP にせず、autonomy_node が下がって回って走行を続ける
"""

import json
import math
import threading
import time

import rclpy
from geometry_msgs.msg import Twist
from rclpy.node import Node
from rclpy.qos import DurabilityPolicy, QoSProfile
from std_msgs.msg import Float32, String

MODES = ('manual', 'auto', 'stop')
LABELS = {'manual': '手動', 'auto': '自動', 'stop': '停止'}


DIRECTIONS = ('前', '左前', '左', '左後ろ', '後ろ', '右後ろ', '右', '右前')


def _direction_name(deg: float) -> str:
    return DIRECTIONS[int(round(deg / 45.0)) % 8]


def _gap_toward(move: dict, vx: float, vy: float):
    """move の gaps（前 0° から左回り step_deg ごと）で、(vx, vy) の向きにいちばん近い向きのすき間。止まっていれば None。"""
    gaps = move.get('gaps') or []
    step = float(move.get('step_deg') or 0.0)
    if (vx == 0.0 and vy == 0.0) or not gaps or step <= 0.0:
        return None
    return gaps[int(round(math.degrees(math.atan2(vy, vx)) / step)) % len(gaps)]


def _living_slow(obstacle: dict) -> bool:
    """カメラの AI が前に人・動物を見つけて「減速」と言っている（living_guard が true のときだけ）。"""
    living = obstacle.get('living') or {}
    return bool(living.get('enabled')) and living.get('level') == 'slow'


def _moving(msg: Twist, eps: float = 1e-3) -> bool:
    return (abs(msg.linear.x) > eps or abs(msg.linear.y) > eps
            or abs(msg.angular.z) > eps)


class DriveModeNode(Node):
    """モードに応じて手動 / 自動の速度指令を /cmd_vel へ中継する。"""

    def __init__(self):
        super().__init__('drive_mode_node')
        self.declare_parameter('cmd_vel_topic', '/cmd_vel')
        self.declare_parameter('manual_topic', '/cmd_vel_manual')
        self.declare_parameter('auto_topic', '/cmd_vel_auto')
        self.declare_parameter('request_topic', '/drive_mode_request')
        self.declare_parameter('mode_topic', '/drive_mode')
        self.declare_parameter('obstacle_topic', '/obstacle_status')
        self.declare_parameter('joy_cmd_topic', '/joy_cmd')
        self.declare_parameter('initial_mode', 'manual')
        self.declare_parameter('publish_rate', 5.0)
        # 自動指令がこの秒数途絶えたら STOP
        self.declare_parameter('auto_timeout', 0.5)
        # 手動指令がこの秒数途絶えたら STOP
        self.declare_parameter('manual_timeout', 1.0)
        # 障害物判定がこの秒数より古ければ LiDAR 停止とみなす
        self.declare_parameter('obstacle_timeout', 2.0)
        # ゲームパッド指令（20Hz）がこの秒数途絶えたら未接続
        self.declare_parameter('joy_timeout', 1.0)
        # AUTO 進入・継続にゲームパッド接続を必須にする（切断で STOP）
        self.declare_parameter('auto_requires_joy', True)
        # AUTO 中に手動指令が来たら MANUAL へ戻す（手動優先）
        self.declare_parameter('manual_override', True)
        # 最終段の障害物ガード。LiDAR の 360° で動く向き・その場の回転に物が近ければその動きを止め、
        # 手動のときは近づくと半分の速さにする（/obstacle_status の move）
        self.declare_parameter('obstacle_guard', True)
        # 落下防止センサー（cliff_node）。空で無効
        self.declare_parameter('cliff_topic', '/cliff_status')
        # 段差を検出した向きへの前進 / 後退を止める
        self.declare_parameter('cliff_guard', True)
        # 段差判定がこの秒数より古ければ使わない（配線済みなら AUTO を拒否 / STOP）
        self.declare_parameter('cliff_timeout', 1.0)
        # ダッシュボードの「出力」（0.1〜1.0）。どのモードでも |速さ| ≤ max_* × 出力
        self.declare_parameter('drive_output_topic', '/drive_output')
        self.declare_parameter('default_output', 0.15)
        self.declare_parameter('max_linear_speed', 0.3)
        self.declare_parameter('max_angular_speed', 1.0)

        self.auto_timeout = float(self.get_parameter('auto_timeout').value)
        self.manual_timeout = float(self.get_parameter('manual_timeout').value)
        self.obstacle_timeout = float(self.get_parameter('obstacle_timeout').value)
        self.joy_timeout = float(self.get_parameter('joy_timeout').value)
        self.auto_requires_joy = bool(self.get_parameter('auto_requires_joy').value)
        self.manual_override = bool(self.get_parameter('manual_override').value)
        self.obstacle_guard = bool(self.get_parameter('obstacle_guard').value)
        self.cliff_guard = bool(self.get_parameter('cliff_guard').value)
        self.cliff_timeout = float(self.get_parameter('cliff_timeout').value)
        self.max_linear = float(self.get_parameter('max_linear_speed').value)
        self.max_angular = float(self.get_parameter('max_angular_speed').value)
        self._output = float(self.get_parameter('default_output').value)

        self._lock = threading.Lock()
        mode = str(self.get_parameter('initial_mode').value).lower()
        self._mode = mode if mode in MODES else 'manual'
        self._since = time.monotonic()
        self._source = 'init'
        self._reason = '起動時の既定モード'
        self._last_reject = None
        self._manual_stamp = 0.0
        self._manual_moving = False
        self._auto_stamp = 0.0
        self._auto_cmd = Twist()
        self._joy_stamp = 0.0
        self._joy_moving = False
        self._obstacle = None
        self._obstacle_stamp = 0.0
        self._cliff = None
        self._cliff_stamp = 0.0
        self._last_out = Twist()
        self._last_out_time = 0.0
        self._guard = None

        self.cmd_pub = self.create_publisher(
            Twist, self.get_parameter('cmd_vel_topic').value, 10)
        self.mode_pub = self.create_publisher(
            String, self.get_parameter('mode_topic').value,
            QoSProfile(depth=1, durability=DurabilityPolicy.TRANSIENT_LOCAL))
        self.create_subscription(
            Twist, self.get_parameter('manual_topic').value, self._manual_cb, 10)
        self.create_subscription(
            Twist, self.get_parameter('auto_topic').value, self._auto_cb, 10)
        self.create_subscription(
            String, self.get_parameter('request_topic').value, self._request_cb, 10)
        self.create_subscription(
            String, self.get_parameter('obstacle_topic').value, self._obstacle_cb, 10)
        output_topic = self.get_parameter('drive_output_topic').value
        if output_topic:
            self.create_subscription(
                Float32, output_topic, self._output_cb,
                QoSProfile(depth=1, durability=DurabilityPolicy.TRANSIENT_LOCAL))
        joy_topic = self.get_parameter('joy_cmd_topic').value
        if joy_topic:
            self.create_subscription(Twist, joy_topic, self._joy_cb, 10)
        cliff_topic = self.get_parameter('cliff_topic').value
        if cliff_topic:
            self.create_subscription(String, cliff_topic, self._cliff_cb, 10)

        rate = float(self.get_parameter('publish_rate').value)
        self.create_timer(1.0 / max(rate, 1.0), self._timer_cb)
        self.create_timer(0.05, self._auto_relay_cb)
        self.create_timer(0.1, self._manual_watchdog_cb)
        self._publish_cmd(Twist())
        self._publish_mode()
        self.get_logger().info(f'運転モード: {LABELS[self._mode]}')

    # --- 入力 ---
    def _manual_cb(self, msg: Twist):
        moving = _moving(msg)
        with self._lock:
            self._manual_stamp = time.monotonic()
            self._manual_moving = moving
            mode = self._mode
        if mode == 'manual':
            self._publish_cmd(msg)
        elif mode == 'auto' and moving and self.manual_override:
            self._set_mode('manual', 'override', '手動指令を検出したため手動へ復帰')
            self._publish_cmd(msg)
        # STOP 中の手動指令は無視（明示的に MANUAL へ戻す必要がある）

    def _manual_watchdog_cb(self):
        with self._lock:
            if self._mode != 'manual' or not self._manual_moving or not self._manual_stamp:
                return
            age = time.monotonic() - self._manual_stamp
        if age > self.manual_timeout:
            with self._lock:
                self._manual_moving = False
            self._publish_cmd(Twist())
            self._set_mode('stop', 'watchdog', '手動指令が途絶えたため停止')

    def _auto_cb(self, msg: Twist):
        with self._lock:
            self._auto_stamp = time.monotonic()
            self._auto_cmd = msg

    def _auto_relay_cb(self):
        """AUTO 中は自動指令を 20Hz で中継し、途絶えたら STOP へ落とす。"""
        with self._lock:
            if self._mode != 'auto':
                return
            age = time.monotonic() - self._auto_stamp
            cmd = self._auto_cmd
        if age > self.auto_timeout:
            self._set_mode('stop', 'watchdog', '自動指令が途絶えたため停止')
            return
        block = self._auto_block_reasons(continuing=True)
        if block:
            self._set_mode('stop', 'guard', ' / '.join(block))
            return
        self._publish_cmd(cmd)

    def _output_cb(self, msg: Float32):
        with self._lock:
            self._output = max(0.1, min(1.0, float(msg.data)))

    def _joy_cb(self, msg: Twist):
        with self._lock:
            self._joy_stamp = time.monotonic()
            self._joy_moving = _moving(msg)

    def _obstacle_cb(self, msg: String):
        try:
            payload = json.loads(msg.data)
        except (TypeError, json.JSONDecodeError):
            return
        if isinstance(payload, dict):
            with self._lock:
                self._obstacle = payload
                self._obstacle_stamp = time.monotonic()

    def _cliff_cb(self, msg: String):
        try:
            payload = json.loads(msg.data)
        except (TypeError, json.JSONDecodeError):
            return
        if isinstance(payload, dict):
            with self._lock:
                self._cliff = payload
                self._cliff_stamp = time.monotonic()

    def _request_cb(self, msg: String):
        text = msg.data.strip()
        source = 'request'
        try:
            payload = json.loads(text)
            if isinstance(payload, dict):
                source = str(payload.get('source') or source)
                text = str(payload.get('mode') or '')
        except (TypeError, json.JSONDecodeError):
            pass
        self.request(text.lower(), source)

    # --- モード管理 ---
    def request(self, mode: str, source: str):
        """モード切替要求。AUTO は進入条件を満たさないと拒否する。"""
        if mode == 'toggle':
            mode = 'manual' if self._mode == 'auto' else 'auto'
        if mode not in MODES:
            self.get_logger().warn(f'不明なモード要求: {mode!r} ({source})')
            return False
        if mode == 'auto':
            block = self._auto_block_reasons(entering=True)
            if block:
                reason = ' / '.join(block)
                with self._lock:
                    self._last_reject = {
                        'mode': mode, 'source': source, 'reason': reason,
                        'stamp': time.time()}
                self.get_logger().warn(f'自動運転への切替を拒否 ({source}): {reason}')
                self._publish_mode()
                return False
        self._set_mode(mode, source, f'{source} からの切替要求')
        return True

    def _auto_block_reasons(self, entering: bool = False, continuing: bool = False):
        """AUTO を許可できない理由の一覧を返す（空なら許可）。

        障害物 "stop" は入るときも続けるときも理由に含めない（最終段ガードでその向きの
        動きだけ止め、空いている側へ回るのは autonomy_node に任せる）。
        continuing=True は AUTO 継続判定で、段差も理由に含めない。
        """
        now = time.monotonic()
        reasons = []
        with self._lock:
            obstacle = self._obstacle
            obs_age = now - self._obstacle_stamp if self._obstacle_stamp else None
            joy_age = now - self._joy_stamp if self._joy_stamp else None
            joy_moving = self._joy_moving
            manual_moving = self._manual_moving and now - self._manual_stamp < 0.5
            auto_age = now - self._auto_stamp if self._auto_stamp else None
            cliff = self._cliff
            cliff_age = now - self._cliff_stamp if self._cliff_stamp else None
        if self.cliff_guard and cliff and cliff.get('wired'):
            if cliff_age is None or cliff_age > self.cliff_timeout:
                reasons.append('落下防止センサーの判定が受信できていません')
            elif cliff.get('level') == 'unknown':
                reasons.append(f"落下防止センサーが使えません（{cliff.get('reason') or '不明'}）")
            elif cliff.get('level') == 'cliff' and not continuing:
                reasons.append(f"段差を検出（{cliff.get('reason') or 'cliff'}）")
        if obstacle is None or obs_age is None or obs_age > self.obstacle_timeout:
            reasons.append('障害物判定（LiDAR）が受信できていません')
        else:
            if obstacle.get('level') == 'unknown':
                reasons.append('LiDAR データなし')
        if self.auto_requires_joy and (joy_age is None or joy_age > self.joy_timeout):
            reasons.append('ゲームパッドが未接続です')
        if entering:
            if joy_moving or manual_moving:
                reasons.append('スティック / 手動操作をニュートラルに戻してください')
            if auto_age is None or auto_age > max(self.auto_timeout, 1.0):
                reasons.append('自律走行ノード（/cmd_vel_auto）が動いていません')
        return reasons

    def _set_mode(self, mode: str, source: str, reason: str):
        with self._lock:
            if mode == self._mode:
                return
            prev = self._mode
            self._mode = mode
            self._since = time.monotonic()
            self._source = source
            self._reason = reason
            self._last_reject = None
        # 遷移時は必ず一度ゼロ速度を送る（急変防止）
        self._publish_cmd(Twist())
        self.get_logger().info(
            f'運転モード {LABELS[prev]} → {LABELS[mode]} ({source}: {reason})')
        self._publish_mode()

    # --- 出力 ---
    def _publish_cmd(self, msg: Twist):
        out = Twist()
        with self._lock:
            lin = self.max_linear * self._output
            ang = self.max_angular * self._output
            manual = self._mode == 'manual'
        # 前後・左右・回る速さを同じ割合で落とす（曲がりぐあいを変えない）。前後だけを落とすと、
        # 「出力」10 % の地図作りで Nav2 の道より 5 倍きつく曲がり、せまい通路で尻を振った
        k = min([1.0] + [lim / abs(v) for v, lim in ((msg.linear.x, lin), (msg.linear.y, lin), (msg.angular.z, ang))
                         if abs(v) > lim])
        out.linear.x = msg.linear.x * k
        out.linear.y = msg.linear.y * k
        out.angular.z = msg.angular.z * k
        guard = self._move_guard(out, manual) if self.obstacle_guard else None
        if self.cliff_guard and out.linear.x != 0.0:
            block_forward, block_backward = self._cliff_block()
            if (out.linear.x > 0.0 and block_forward) or (out.linear.x < 0.0 and block_backward):
                out.linear.x = 0.0
        with self._lock:
            self._last_out = out
            self._last_out_time = time.monotonic()
            self._guard = guard
        self.cmd_pub.publish(out)

    def _move_guard(self, out: Twist, manual: bool):
        """動く向きに物が近ければ、その動きを 0 にする（手動は近づくと半分）。止めた理由を返す。"""
        with self._lock:
            obstacle = self._obstacle
            age = time.monotonic() - self._obstacle_stamp if self._obstacle_stamp else None
        moving = out.linear.x != 0.0 or out.linear.y != 0.0
        move = (obstacle or {}).get('move')
        if (not obstacle or age is None or age > self.obstacle_timeout
                or obstacle.get('level') == 'unknown' or not move):
            if moving:
                out.linear.x = out.linear.y = 0.0
                return 'LiDAR のデータがない'
            return None
        guard = None
        if out.linear.x > 0.0 and obstacle.get('level') == 'stop':
            out.linear.x = 0.0
            guard = obstacle.get('reason') or '前に物がある'
        stop_gap = move.get('stop_gap', 0.25)
        vx, vy = out.linear.x, out.linear.y
        gap = _gap_toward(move, vx, vy)
        if gap is not None and gap <= stop_gap:
            guard = f'{_direction_name(math.degrees(math.atan2(vy, vx)))} {gap:.2f} m に物がある'
            gx, gy = _gap_toward(move, vx, 0.0), _gap_toward(move, 0.0, vy)
            keep_x = vx != 0.0 and vy != 0.0 and (gx is None or gx > stop_gap)
            keep_y = vx != 0.0 and vy != 0.0 and (gy is None or gy > stop_gap)
            out.linear.x = vx if keep_x else 0.0
            out.linear.y = vy if keep_y else 0.0
            if keep_x and gy is not None:
                guard = f'{_direction_name(90.0 if vy > 0.0 else -90.0)} {gy:.2f} m に物がある'
            elif keep_y and gx is not None:
                guard = f'{_direction_name(0.0 if vx > 0.0 else 180.0)} {gx:.2f} m に物がある'
            gap = _gap_toward(move, out.linear.x, out.linear.y)
        if manual and gap is not None and gap <= move.get('slow_gap', 0.7):
            out.linear.x *= 0.5
            out.linear.y *= 0.5
        elif manual and out.linear.x > 0.0:
            out.linear.x *= float(obstacle.get('speed_scale', 1.0))
        elif out.linear.x > 0.0 and _living_slow(obstacle):
            out.linear.x *= 0.5
        free = (move.get('turn_free_deg') or {}).get(
            'left' if out.angular.z > 0.0 else 'right') if out.angular.z != 0.0 else None
        if free is not None and free < move.get('turn_stop_deg', 5.0):
            guard = f'{"左" if out.angular.z > 0.0 else "右"}に回ると {free:.0f}° で物に当たる'
            out.angular.z = 0.0
        return guard

    def _cliff_block(self):
        """段差で止める向き (前進, 後退) を返す。判定が古い・未配線なら止めない。"""
        with self._lock:
            cliff = self._cliff
            age = time.monotonic() - self._cliff_stamp if self._cliff_stamp else None
        if not cliff or age is None or age > self.cliff_timeout:
            return False, False
        return bool(cliff.get('block_forward')), bool(cliff.get('block_backward'))

    def state(self):
        now = time.monotonic()
        with self._lock:
            mode = self._mode
            joy_connected = bool(self._joy_stamp) and now - self._joy_stamp < self.joy_timeout
            auto_alive = bool(self._auto_stamp) and now - self._auto_stamp < max(
                self.auto_timeout, 1.0)
            manual_alive = bool(self._manual_stamp) and now - self._manual_stamp < 2.0
            payload = {
                'stamp': round(time.time(), 3),
                'mode': mode,
                'label': LABELS[mode],
                'since_s': round(now - self._since, 1),
                'source': self._source,
                'reason': self._reason,
                'last_reject': self._last_reject,
                'guard': self._guard,
                'inputs': {
                    'joy_connected': joy_connected,
                    'auto_alive': auto_alive,
                    'manual_alive': manual_alive,
                },
                'cmd_vel': {
                    'linear_x': round(self._last_out.linear.x, 3),
                    'linear_y': round(self._last_out.linear.y, 3),
                    'angular_z': round(self._last_out.angular.z, 3),
                },
            }
        block = self._auto_block_reasons(entering=(mode != 'auto'))
        payload['auto_ok'] = not block
        payload['auto_block_reasons'] = block
        return payload

    def _publish_mode(self):
        msg = String()
        msg.data = json.dumps(self.state(), ensure_ascii=False)
        self.mode_pub.publish(msg)

    def _timer_cb(self):
        with self._lock:
            mode = self._mode
        if mode == 'stop':
            # STOP 中はゼロ速度を定期的に送り続ける（下流のタイムアウトに依存しない）
            self._publish_cmd(Twist())
        self._publish_mode()


def main(args=None):
    rclpy.init(args=args)
    node = DriveModeNode()
    try:
        rclpy.spin(node)
    except KeyboardInterrupt:
        pass
    finally:
        node.destroy_node()
        if rclpy.ok():
            rclpy.shutdown()


if __name__ == '__main__':
    main()
