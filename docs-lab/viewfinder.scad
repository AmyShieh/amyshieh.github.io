// =====================================================================
//  滑动取景器 (Sliding Viewfinder) — 正面封闭·背面镂空(相框式)  v7
//  · 正面是封闭四面薄板(带窗+字);背面镂空,滑板藏在正面板后面
//  · 背面+底部开口 -> 滑板从背/底插入,靠侧边背唇+正面板夹住
//  · 侧边背唇是"刀鞘",滑板边倒角成"刀刃"
//  · 上下各一条居中凸条:上=限位, 下=抓手
//  · 外框圆角;分两片打印
//
//  打印: 框【有字面朝下】平躺,背面朝上(镂空朝上,免支撑);滑板平躺
//  组装: 滑板从框底/背面滑进两侧背唇槽
//   ★滑不动 -> clr 0.5;太松 -> 0.3
// =====================================================================

// ===================== 参数区 =====================
square   = 56;     // 取景方形边长
win_extra= 3;      // 窗高比方形多出(底部凸条占这段)
border   = 12;     // 边框宽
T        = 5.0;    // 框总厚
ft       = 1.2;    // 正面封闭薄板厚
pt       = 2.6;    // 滑板厚
lip_t    = 0.8;    // 背面压边唇厚
lip_over = 3.0;    // 侧槽深(滑板边塞进多少)
chamf    = 1.4;    // 刀刃倒角
clr      = 0.35;   // ★间隙
fillet   = 6;      // 外框圆角
ridge_len   = 15;  // 凸条横向长度
ridge_yh    = 3;   // 凸条纵向高度
ridge_proud = 1.5; // 凸条凸起高度
hole_d   = 4; tick_d = 0.6;
engrave_labels = true;
$fn = 48;
// ==================================================

// ---- 派生 ----
win_w=square; win_h=square+win_extra;
OW=win_w+2*border; OH=win_h+2*border;
wxL=border; wxR=border+win_w;
wyB=border; wyT=border+win_h;

module yextrude(y0,y1){ translate([0,y0,0]) rotate([90,0,0]) translate([0,0,-(y1-y0)]) linear_extrude(y1-y0) children(); }
module rrect(w,h,r){ hull() for(x=[r,w-r]) for(y=[r,h-r]) translate([x,y]) circle(r); }

// ===================== 外框(零件 1)=====================
module frame_body() {
    difference() {
        linear_extrude(T) rrect(OW, OH, fillet);                  // 圆角外壳
        translate([wxL, wyB, -1]) cube([win_w, win_h, T+2]);      // 取景窗(正面也开)
        translate([wxL, -1, ft]) cube([win_w, wyT+1, T]);         // 背面镂空(窗+底,开背+开底)
        translate([wxL-lip_over, -1, ft]) cube([lip_over, wyT+1, T-ft-lip_t]); // 左侧背唇槽
        translate([wxR, -1, ft])          cube([lip_over, wyT+1, T-ft-lip_t]); // 右侧背唇槽
        translate([8, OH-8, -1]) cylinder(h=T+2, d=hole_d);       // 挂孔
        translate([OW,0,0]) mirror([1,0,0]) engrave();            // 正面刻度(镜像)
    }
}

// ===================== 刻度 =====================
module engrave() {
    for (i=[0:10]) {
        len=(i%5==0)?7:4;
        translate([wxR+1, wyB+i*(win_h/10)-0.4, -1]) cube([len,0.8,tick_d+1]);
        translate([wxL+i*(win_w/10)-0.4, wyT+1, -1]) cube([0.8,len,tick_d+1]);
    }
    if (engrave_labels) {
        lab(2.0, wyB+win_h*0.50, "1/2");
        lab(2.0, wyB+win_h*0.66, "2/3");
        lab(2.0, wyB+win_h*0.75, "3/4");
    }
}
module lab(x,y,s){ translate([x,y-4,-1]) linear_extrude(tick_d+1) text(s,size=3.5); }

// ===================== 滑板(零件 2)=====================
// 截面: 平板,左右背缘倒角成刀刃
pw  = win_w + 2*(lip_over - clr);
px0 = wxL - (lip_over - clr);
ph  = win_h;
panel_cs = [[px0,0],[px0+pw,0],[px0+pw,pt-chamf],[px0+pw-chamf,pt],[px0+chamf,pt],[px0,pt-chamf]];

module panel() {
    cx = wxL + win_w/2;
    union() {
        yextrude(0, ph) polygon(panel_cs);
        // 居中凸条(背面)
        translate([cx-ridge_len/2, 2, pt]) cube([ridge_len, ridge_yh, ridge_proud]);             // 下=抓手
        translate([cx-ridge_len/2, ph-2-ridge_yh, pt]) cube([ridge_len, ridge_yh, ridge_proud]); // 上=限位
    }
}

// ===================== 打印摆放 =====================
frame_body();
translate([0, -(ph + 14), 0]) panel();
