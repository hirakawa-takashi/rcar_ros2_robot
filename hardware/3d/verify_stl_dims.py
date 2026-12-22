#!/usr/bin/env python3
"""書き出した STL そのものの寸法を確かめる（v2.11.17）。

check_interference.py は SCAD の模型を見るので、STL の出し忘れや古い STL が
残っていることは検出できない。このスクリプトは書き出した STL（ASCII）を測って、
次の寸法を機械の確かさにする。

- cover.stl / cover_asm.stl: LiDAR の上面の切り欠きの壁面の頂点が、
  半径 (c1_head_d + 4) / 2 = 27.5 mm 円周上にある（±TOL mm）。
  古い 57 mm 角の形は縁の途中が 28.5 mm なので通らない
- lid_lipo.stl: LiDAR 取付柱の上面が、ふたの板の上面から lidar_tower_h = 23 mm 上

期待値は SCAD と同じ変数を OpenSCAD に echo させて得るので、SCAD を変えれば
このスクリプトも追いつく。STL を再生成するたびに実行する（README の手順）。

使い方:
    python3 hardware/3d/verify_stl_dims.py
    python3 hardware/3d/verify_stl_dims.py --dir hardware/3d/battery_lidar_mount

ひとつでも確かめられないと終了コード 1。OpenSCAD が PATH に必要。
"""

import argparse
import math
import re
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent

# 丸穴の壁面の頂点の半径の許差（STL の書き出しの丸めぶん。円周上の頂点そのものなので 0.1 mm 以上はいらない）
TOL = 0.1
# 柱の上面の高さの許差（STL の書き出しの丸めぶん）
TOL_Z = 0.02

ECHO_SCAD = r"""
include <battery_lidar_mount.scad>
part = "none";
echo("LIDAR_CX", lidar_cx);
echo("LIDAR_CY", lidar_cy);
echo("COV_OY0", cov_oy0);
echo("COV_OY1", cov_oy1);
echo("COV_OZ", cov_oz);
echo("COV_TOP", cov_top);
echo("LID_T", lid_t);
echo("TOWER_H", lidar_tower_h);
echo("TOWER_D", lidar_tower_d);
echo("HEAD_D", c1_head_d);
for (p = lidar_holes_rel) echo("HOLE", lidar_hole(p)[0], lidar_hole(p)[1]);
"""

VERTEX_RE = re.compile(r"vertex\s+([-\d.eE+]+)\s+([-\d.eE+]+)\s+([-\d.eE+]+)")


def scad_constants(scad_dir: Path) -> dict:
    """battery_lidar_mount.scad から寸法を echo させて読む。"""
    with tempfile.NamedTemporaryFile("w", suffix=".scad", delete=False, dir=scad_dir) as f:
        f.write(ECHO_SCAD)
        tmp = Path(f.name)
    csg = tmp.with_suffix(".csg")
    try:
        r = subprocess.run(["openscad", "-o", str(csg), str(tmp)],
                           capture_output=True, text=True)
    finally:
        tmp.unlink(missing_ok=True)
        csg.unlink(missing_ok=True)
    if r.returncode != 0:
        sys.exit(f"openscad の echo に失敗: {r.stderr.strip()}")
    vals = {}
    holes = []
    for line in r.stderr.splitlines() + r.stdout.splitlines():
        m = re.match(r'ECHO:\s*"([A-Z0-9_]+)"\s*,?\s*(.*)', line)
        if not m:
            continue
        name, rest = m.group(1), m.group(2).strip()
        if name == "HOLE":
            nums = [float(x) for x in re.findall(r"[-\d.eE+]+", rest)]
            holes.append((nums[0], nums[1]))
        else:
            vals[name] = float(rest.strip(","))
    need = ("LIDAR_CX", "LIDAR_CY", "COV_OY0", "COV_OY1", "COV_OZ",
            "COV_TOP", "LID_T", "TOWER_H", "TOWER_D", "HEAD_D")
    if not all(k in vals for k in need) or len(holes) != 4:
        sys.exit(f"echo の読み取りに失敗: {vals} holes={holes}")
    vals["HOLES"] = holes
    return vals


def read_vertices(stl: Path) -> list:
    if not stl.exists():
        sys.exit(f"STL がありません: {stl}")
    text = stl.read_text(encoding="utf-8", errors="replace")
    if "facet normal" not in text:
        sys.exit(f"ASCII 以外の STL には対応していません: {stl}")
    return [(float(a), float(b), float(c)) for a, b, c in VERTEX_RE.findall(text)]


def check_circle(verts, cx, cy, z0, z1, expect_r, label, problems):
    """切り欠きの壁面の頂点が円周上かを確かめる。"""
    radii = []
    for x, y, z in verts:
        if not (z0 - 0.05 <= z <= z1 + 0.05):
            continue
        r = math.hypot(x - cx, y - cy)
        if 20.0 <= r <= 35.0:  # 壁面（27.5）以外の小さい半径の頂点はほかの切り欠きに入らない
            radii.append(r)
    if len(radii) < 40:
        problems.append(f"{label}: 壁面の頂点が足りない（{len(radii)} 個。切り欠きの形が変わった？）")
        return
    bad = [r for r in radii if abs(r - expect_r) > TOL]
    if bad:
        problems.append(f"{label}: 半径 {expect_r} mm の円周から外れた頂点 {len(bad)} 個"
                        f"（最小 {min(bad):.2f}・最大 {max(bad):.2f} mm。古い四角の切り欠きの可能性）")
    else:
        print(f"  ○ {label}: 壁面の頂点 {len(radii)} 個がすべて半径 {expect_r} mm 円周上（±{TOL} mm）")


def check_tower(verts, holes, tower_d, lid_t, tower_h, label, problems):
    """柱の上面が板の上面から tower_h mm かを確かめる。"""
    top_z = -1e9
    for x, y, z in verts:
        for hx, hy in holes:
            if math.hypot(x - hx, y - hy) <= tower_d / 2 + 0.5 and z > top_z:
                top_z = z
                break
    expect_z = lid_t + tower_h
    if abs(top_z - expect_z) > TOL_Z:
        problems.append(f"{label}: 柱の上面 Z {top_z:.3f} mm（板の上面 {lid_t} + 柱 {tower_h} = "
                        f"{expect_z} mm にはなっていない）")
    else:
        print(f"  ○ {label}: 柱の上面 Z {top_z:.3f} mm = 板の上面 {lid_t} + 柱 {tower_h} mm（±{TOL_Z} mm）")


def main():
    ap = argparse.ArgumentParser(description="STL の寸法を検証する")
    ap.add_argument("--dir", default=str(HERE / "battery_lidar_mount"), help="STL の入ったディレクトリ")
    args = ap.parse_args()
    stl_dir = Path(args.dir).resolve()
    scad_dir = HERE / "battery_lidar_mount"

    c = scad_constants(scad_dir)
    holes = c["HOLES"]
    expect_r = (c["HEAD_D"] + 4) / 2

    problems = []
    print("STL の寸法の確かめ:")

    # cover.stl: 印刷の向きで裏返してある（rotate 180 + cov_oz 移動）ので組み立て座標へ戻す
    verts = read_vertices(stl_dir / "cover.stl")
    ysum = c["COV_OY0"] + c["COV_OY1"]
    back = [(x, ysum - y, c["COV_OZ"] - z) for x, y, z in verts]
    check_circle(back, c["LIDAR_CX"], c["LIDAR_CY"], c["COV_TOP"], c["COV_OZ"],
                 expect_r, "cover.stl", problems)

    # cover_asm.stl: すでに組み立て座標
    verts = read_vertices(stl_dir / "cover_asm.stl")
    check_circle(verts, c["LIDAR_CX"], c["LIDAR_CY"], c["COV_TOP"], c["COV_OZ"],
                 expect_r, "cover_asm.stl", problems)

    # lid_lipo.stl: 柱の高さ
    verts = read_vertices(stl_dir / "lid_lipo.stl")
    check_tower(verts, holes, c["TOWER_D"], c["LID_T"], c["TOWER_H"], "lid_lipo.stl", problems)

    if problems:
        print("  x 問題:")
        for p in problems:
            print(f"    - {p}")
        sys.exit(1)
    print("  ○ すべて確認")


if __name__ == "__main__":
    main()