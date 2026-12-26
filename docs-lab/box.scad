// =====================================================================
//  敞口盒子 (Open Box, 无盖)
//  默认 10 x 8 x 12 cm (宽 x 深 x 高),开口朝上
//
//  用法: 粘进 OpenSCAD -> 改参数 -> F6 渲染 -> F7 导出 STL
//   打印: 底朝下、开口朝上,正常打印,不用支撑。
// =====================================================================

// ===================== 参数区 (只改这里) =====================
out_w  = 100;   // 宽 X (10cm)
out_d  = 80;    // 深 Y (8cm)
out_h  = 120;   // 高 Z (12cm)
wall   = 2.0;   // 壁厚 mm (装水/颜料建议 >=2.0,配合 >=3 圈外壁)
floor  = 2.0;   // 底厚 mm
fillet = 0;     // 外侧竖边圆角半径 mm (0=直角;想圆润设 3~6,渲染会慢些)
$fn    = 64;
// ============================================================

module box() {
    difference() {
        outer();
        // 掏空内腔(开口朝上,顶部多挖 1mm 确保穿透)
        translate([wall, wall, floor])
            cube([out_w - 2*wall, out_d - 2*wall, out_h - floor + 1]);
    }
}

module outer() {
    if (fillet > 0) {
        // 圆角外壳: 用四根圆柱做竖边
        hull() {
            for (x = [fillet, out_w - fillet])
                for (y = [fillet, out_d - fillet])
                    translate([x, y, 0]) cylinder(h = out_h, r = fillet);
        }
    } else {
        cube([out_w, out_d, out_h]);
    }
}

box();
