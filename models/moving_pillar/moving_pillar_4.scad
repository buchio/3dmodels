include <BOSL2/std.scad>
include <BOSL2/gears.scad>

$fn = 50;

// --- ギア・機構パラメータ ---
z               = 12;              // 歯数（4の倍数で45度対角が噛み合う）
r_pitch         = 33;              // ピッチ基準半径
gear_circ_pitch = r_pitch / 2;     // ギア円ピッチ
d               = r_pitch * 2;     // ギア中心間距離
grid_dist       = sqrt(2) * d;     // 格子基本間隔
spacing_scale   = 1.07;             // グリッド間隔スケール
spacing         = grid_dist * spacing_scale;

nx = 1;
ny = 1;

// --- 羽根・シャフト・台座パラメータ ---
blade_height    = 200;             // 羽根の高さ
pin_height      = 70;              // 支持ピンの高さ
pin_r_bottom    = 15;              // ピン根本半径
pin_r_top       = 9;               // ピン先端半径
clearance       = 1.0;             // 軸受け穴のクリアランス
base_height     = 10;              // 台座プレートの厚み


// ==========================================
// 1. ローター群（メイン機構）の配置
// ==========================================
rotor_grid(spacing, nx, ny) {
    // 四隅グループ（正回転）
    geared_rotor(angle = $t * 360 + 180 / z, twist_dir = 1);

    // 中央グループ（逆回転）
    geared_rotor(angle = -$t * 360,          twist_dir = -1);
}


// ==========================================
// 2. スタンド（台座・支持ピン）の配置（横にオフセット）
// ==========================================
translate([(nx + 1) * spacing + 100, 0, 0]) {
    // ベースプレート
    translate([-spacing / 2, -spacing / 2, 0])
        cube([(nx + 1) * spacing, (ny + 1) * spacing, base_height]);

    // 支持ピン（ローターと同じグリッド位置に配置）
    rotor_grid(spacing, nx, ny) {
        translate([0, 0, base_height]) support_pin();
        translate([0, 0, base_height]) support_pin();
    }
}


// ==========================================
// モジュール定義
// ==========================================

// ギア付き風車ローター（一体部品）
module geared_rotor(angle = 0, twist_dir = 1) {
    rotate(angle) {
        difference() {
            union() {
                // 駆動ギア
                translate([0, 0, 2])
                    linear_extrude(20)
                        //circle(50);
                        spur_gear2d(circ_pitch = gear_circ_pitch, teeth = z, pressure_angle = 0);

                // ギアと羽根をつなぐハブ胴体
                cylinder(h = 25.5, r = 26);

                // ねじり風車羽根
                translate([0, 0, 25])
                    linear_extrude(height = blade_height, twist = 180 * twist_dir)
                        scale([1.45, 1.2, 1]) blade_profile();
            }

            // センター軸穴（支持ピン形状 + クリアランス）
            translate([0, 0, -0.1])
                cylinder(
                    h  = pin_height + 10,
                    r1 = pin_r_bottom + clearance,
                    r2 = pin_r_top + clearance
                );
        }
    }
}

// 風車羽根の2D断面プロファイル
module blade_profile() {
    color("forestgreen")
    intersection() {
        translate([0, -25]) circle(40);
        translate([0,  25]) circle(40);
    }
}

// 台座側の支持ピン
module support_pin() {
    cylinder(h = pin_height, r1 = pin_r_bottom, r2 = pin_r_top);
}

// 格子配置モジュール（children(0)=四隅, children(1)=中央）
module rotor_grid(step, nx, ny) {
    // 四隅グループ
    for (x = [0:nx], y = [0:ny])
        translate([x, y] * step)
            children(0);

    // 中央グループ
    for (x = [0:nx-1], y = [0:ny-1])
        translate([x + 0.5, y + 0.5] * step)
            children(1);
}
