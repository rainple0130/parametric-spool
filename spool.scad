// ============================================================
//  參數化可拆式線軸  Parametric Detachable Spool
//  https://github.com/rainple0130/parametric-spool
//  License: MIT
//
//  兩個零件 / two parts:
//    base（下座）= 下側板 + 中空軸心，軸心頂端內側有內螺紋
//    cap （上蓋）= 上側板 + 帶外螺紋的插栓
//  轉開上蓋即可把線材繞上或套上，再鎖回去。
//  Unscrew the cap to load wire, screw it back on to close.
//
//  兩件都是側板朝下列印，不需要支撐（螺紋為 45° 牙型）。
//  Print both parts flange-down, no supports (45° thread flanks).
// ============================================================

/* [主要尺寸 Main dimensions] */
// 總高度 mm（含上下兩片側板）/ Total height incl. both flanges
height = 40; // [6:0.5:300]
// 內徑 mm：繞線處（軸心）的直徑 / Hub diameter the wire is wound on
inner_diameter = 30; // [8:0.5:250]
// 外徑 mm：側板直徑，要大於繞滿後的線圈 / Flange diameter
outer_diameter = 80; // [12:0.5:400]
// 線徑 mm：固定孔依此開孔 / Wire diameter, sets the anchor-hole size
wire_diameter = 1.0; // [0.1:0.05:10]

/* [結構 Structure] */
// 側板厚度 mm / Flange thickness
flange_thickness = 2.4; // [1:0.1:10]
// 中心軸孔直徑 mm，0 = 不開孔 / Axle bore, 0 = none
bore_diameter = 8; // [0:0.5:200]
// 軸心壁厚 mm（內螺紋外側最薄處）/ Hub wall outside the internal thread
hub_wall = 2; // [1:0.1:20]
// 上蓋插栓壁厚 mm / Wall of the cap's threaded plug
plug_wall = 2; // [1:0.1:20]
// 側板外緣倒角 mm / Chamfer on the flange rims
edge_chamfer = 0.6; // [0:0.1:3]

/* [固定孔 Wire anchor holes] */
// 固定孔比線徑大多少 mm / Hole clearance over the wire diameter
hole_clearance = 0.4; // [0:0.05:2]
// 軸心側面孔：線頭穿進中空軸心內固定 / Radial hole into the hollow hub
hub_hole = true;
// 下側板貼著軸心的孔：線頭從側板穿出 / Hole through the base flange next to the hub
flange_hole = true;
// 每片側板外緣的固定孔數：固定線尾 / Holes near each flange rim for the tail end
rim_holes = 2; // [0:1:12]

/* [螺紋 Thread] */
// 螺距 mm / Thread pitch
thread_pitch = 3; // [1.5:0.25:6]
// 螺紋長度 mm，會自動限制在軸心高度內 / Thread length (clamped to the hub height)
thread_length = 10; // [3:0.5:60]
// 螺紋徑向間隙 mm：鎖不進去就加大，太鬆就減小 / Radial clearance
thread_clearance = 0.35; // [0.05:0.05:1]

/* [輸出 Output] */
// 要輸出的零件 / Which part to render
part = "both"; // [both:兩件並排 列印用, base:下座 base, cap:上蓋 cap, assembled:組合預覽, cutaway:剖面預覽]
// 圓周細分數，越大越平滑但算越久 / Segments per circle
resolution = 96; // [32:8:256]

/* [Hidden] */
$fn = resolution;
eps = 0.01;

ft        = flange_thickness;
hub_r     = inner_diameter / 2;
rim_r     = outer_diameter / 2;
hub_h     = height - 2 * ft;          // 繞線寬度 winding width
top_z     = height - ft;              // 軸心頂面 = 上蓋座面 / cap seat
bore_r    = bore_diameter / 2;
hole_d    = wire_diameter + hole_clearance;

p         = thread_pitch;
td        = 0.32 * p;                 // 牙深 thread depth
tc        = thread_clearance;
thr_len   = min(thread_length, hub_h - 1);

plug_r    = hub_r - hub_wall - td - tc;   // 外螺紋牙底半徑 / male root radius
plug_in_r = plug_r - plug_wall;           // 插栓內孔半徑 / plug bore radius
socket_r  = plug_r + tc;                  // 軸心內孔半徑 / hub inner radius
max_bore  = 2 * plug_in_r;

flange_hole_r = hub_r + hole_d / 2 + 0.3;
flange_hole_ok = flange_hole && flange_hole_r + hole_d / 2 < rim_r - edge_chamfer - 1;
rim_hole_r = rim_r - edge_chamfer - hole_d / 2 - 1.5;
rim_holes_ok = rim_holes > 0 && rim_hole_r - hole_d / 2 > hub_r + hole_d + 1.5;

function r2(x) = round(x * 100) / 100;

// ---------- 參數檢查 parameter checks ----------
assert(outer_diameter >= inner_diameter + 4,
    str("外徑 outer_diameter 至少要比內徑大 4 mm（目前內徑 ", inner_diameter, "）"));
assert(hub_h >= 4,
    str("高度 height 太小：扣掉兩片側板後只剩 ", r2(hub_h), " mm，至少要 4 mm"));
assert(plug_r >= 1.5,
    "內徑 inner_diameter 太小放不下螺紋：請加大內徑，或減小 thread_pitch / hub_wall / thread_clearance");
assert(bore_r == 0 || bore_r <= plug_in_r,
    str("中心軸孔 bore_diameter 太大：目前尺寸最大可開 ", r2(max(0, max_bore)),
        " mm（或設 0 不開孔，或加大內徑 / 減小 plug_wall）"));

// ---------- 資訊 info ----------
capacity_m = PI * (pow(rim_r - 1, 2) - pow(hub_r, 2)) * hub_h / pow(wire_diameter, 2) / 1000;
echo(str("繞線寬度 winding width = ", r2(hub_h), " mm"));
echo(str("螺紋 thread: 外徑 ", r2(2 * (plug_r + td)), " mm, 螺距 ", p, " mm, 長 ", r2(thr_len), " mm"));
echo(str("最大中心軸孔 max bore = ", r2(max(0, max_bore)), " mm"));
echo(str("估計可繞線長 approx. capacity ≈ ", round(capacity_m * 10) / 10,
         " m（線徑 ", wire_diameter, " mm，方形堆疊估算）"));
if (flange_hole && !flange_hole_ok) echo("注意：側板太窄，略過 flange_hole");
if (rim_holes > 0 && !rim_holes_ok) echo("注意：側板太窄，略過 rim_holes");

// ---------- 螺紋 thread ----------
// 牙型：一個螺距內的徑向高度，45° 牙側（免支撐），平牙頂、平牙底。
// Tooth profile: radial height at axial position x, 45° flanks.
function tooth(x) =
    let(w = (p - 2 * td) / 2, u = x - p * floor(x / p))
    u < td         ? u :
    u < td + w     ? td :
    u < 2 * td + w ? 2 * td + w - u :
    0;

// 垂直於軸的螺紋截面；把它扭轉擠出就得到精確的單頭螺旋。
// Cross-section of the threaded rod; a twisted extrusion of it is a helix.
function thread_section(r) =
    [for (i = [0 : resolution - 1])
        let(a = 360 * i / resolution)
        (r + tooth(-p * i / resolution)) * [cos(a), sin(a)]];

// 牙底半徑 r 的螺紋實體（含芯），至少涵蓋 z0..z1。
// 起點取在 zref 往下整數個螺距，兩個零件各自產生也能精確咬合。
// Threaded solid of root radius r covering at least z0..z1, phased to zref
// so that the cap and base threads line up when assembled.
module thread_raw(r, z0, z1, zref) {
    zs = zref + p * floor((z0 - zref) / p);
    turns = ceil((z1 - zs) / p);
    translate([0, 0, zs])
        linear_extrude(height = turns * p, twist = -360 * turns,
                       slices = turns * ceil(resolution / 2), convexity = 10)
            polygon(thread_section(r));
}

// ---------- 共用 common ----------
// 側板，z = 0..ft / flange disc
module flange_disc() {
    c = min(edge_chamfer, ft / 3);
    rotate_extrude()
        polygon(c > 0
            ? [[0, 0], [rim_r - c, 0], [rim_r, c], [rim_r, ft - c], [rim_r - c, ft], [0, ft]]
            : [[0, 0], [rim_r, 0], [rim_r, ft], [0, ft]]);
}

module bore_cut() {
    if (bore_r > 0)
        translate([0, 0, -50]) cylinder(h = height + 100, r = bore_r);
}

module rim_hole_cuts() {
    if (rim_holes_ok)
        for (i = [0 : rim_holes - 1])
            rotate([0, 0, 90 + 360 * i / rim_holes])
                translate([rim_hole_r, 0, -1])
                    cylinder(h = ft + 2, d = hole_d, $fn = 24);
}

// ---------- 下座 base ----------
module socket_cutter() {
    zb = top_z - thr_len - 0.5;
    intersection() {
        thread_raw(socket_r, zb, top_z + 1, top_z);
        translate([0, 0, zb]) cylinder(h = top_z + 1 - zb, r = socket_r + td + 1);
    }
    // 入口導角，方便對牙；從牙底內側起算，避免和螺紋面相切
    // lead-in countersink, starting inside the root so no faces coincide
    translate([0, 0, top_z - td - 0.5])
        cylinder(h = td + 0.5 + eps, r1 = socket_r - 0.2, r2 = socket_r + td + 0.3 + eps);
}

module base() {
    difference() {
        union() {
            flange_disc();
            translate([0, 0, ft - eps]) cylinder(h = hub_h + eps, r = hub_r);
        }
        // 中空軸心：比螺紋牙底小 0.05，只做到螺紋段下方，避免重合面產生破面
        // hollow hub, a hair under the thread root so no faces coincide
        translate([0, 0, ft]) cylinder(h = hub_h - thr_len, r = socket_r - 0.05);
        socket_cutter();
        bore_cut();
        rim_hole_cuts();
        // 軸心側面孔：線頭穿進軸心內部 / radial anchor hole into the hub
        if (hub_hole)
            translate([0, 0, ft + hole_d / 2 + 0.6])
                rotate([0, 90, 0])
                    cylinder(h = hub_r + 1, d = hole_d, $fn = 24);
        // 下側板貼著軸心的孔 / flange hole right beside the hub
        if (flange_hole_ok)
            rotate([0, 0, 180])
                translate([flange_hole_r, 0, -1])
                    cylinder(h = ft + 2, d = hole_d, $fn = 24);
    }
}

// ---------- 上蓋 cap ----------
// 組合座標：側板在 z = 0..ft，插栓往下 z = -thr_len..0
// Assembly frame: flange at z = 0..ft, plug hanging down to z = -thr_len.
module plug_solid() {
    intersection() {
        thread_raw(plug_r, -thr_len, ft / 2, 0);
        // 前端 45° 導角 / 45° lead-in at the tip
        translate([0, 0, -thr_len])
            cylinder(h = thr_len + ft / 2, r1 = plug_r + 0.2, r2 = plug_r + 0.2 + thr_len + ft / 2);
    }
}

module cap_local() {
    difference() {
        union() {
            flange_disc();
            plug_solid();
        }
        if (plug_in_r > 0)
            translate([0, 0, -thr_len - 1]) cylinder(h = thr_len + 1, r = plug_in_r);
        bore_cut();
        rim_hole_cuts();
    }
}

// 列印方向：外側面貼床、插栓朝上（用旋轉而非鏡像，才不會反轉螺紋方向）
// Print orientation: outer face on the bed, plug up (rotate, never mirror).
module cap_print() {
    translate([0, 0, ft]) rotate([180, 0, 0]) cap_local();
}

// ---------- 輸出 output ----------
module half_box() {
    translate([-rim_r - 1, -rim_r - 1, -thr_len - 1])
        cube([2 * rim_r + 2, rim_r + 1, height + thr_len + 2]);
}

if (part == "both") {
    base();
    translate([2 * rim_r + 8, 0, 0]) cap_print();
} else if (part == "base") {
    base();
} else if (part == "cap") {
    cap_print();
} else if (part == "assembled") {
    color("SteelBlue") base();
    color("Orange") translate([0, 0, top_z]) cap_local();
} else if (part == "cutaway") {
    color("SteelBlue") difference() { base(); half_box(); }
    color("Orange") difference() { translate([0, 0, top_z]) cap_local(); half_box(); }
} else if (part == "collision") {
    // 測試用：組合後兩件的交集應為空 / test only: must render empty
    intersection() {
        base();
        translate([0, 0, top_z + 0.02]) cap_local();
    }
} else {
    assert(false, str("未知的 part：", part));
}
