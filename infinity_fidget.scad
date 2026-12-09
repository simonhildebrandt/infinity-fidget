// Infinity (figure-8) chain fidget
//
// Two sprockets on 608 bearings, with ANSI 25H chain running in a crossed
// loop. The sprockets tilt in opposite directions about the line joining
// their centres, so the two runs of chain pass one in front of the other
// where they cross in the middle.
//
// Units: mm. Angles: degrees.
// Coordinates: x = line between sprocket centres, y = up, z = towards viewer.
// Sprocket centres sit at z = 0; the base plate is behind them (negative z).
//
// Everything is driven by the parameters below: the centre distance comes
// from the link count, and the tilt comes from the chain width you need to
// clear at the crossing. Check the console (ECHO) for the derived numbers.

/* [What to show] */
part          = "assembly"; // [assembly, assembled_stl, sprocket, base, fit_test]
show_chain    = true;
show_bearings = true;
show_link_boxes = true; // assembled_stl: a box where each chain link should sit

/* [Chain: ANSI 25H - measure yours with calipers] */
chain_pitch     = 6.35;  // 1/4"
roller_d        = 3.30;  // bushing/roller diameter
chain_inner_w   = 3.18;  // gap between inner plates
chain_overall_w = 8.4;   // full width across pin heads (the "thickness" at the crossing)
chain_plate_h   = 6.0;   // link plate height
chain_links     = 40;    // must be even (no offset/half link)

/* [Sprockets] */
teeth          = 18;
tooth_w        = 2.8;    // ANSI: ~0.93 x inner width, less a little
tooth_chamfer  = 0.7;    // 45 deg chamfer on tooth tips, helps the chain lead in
crossing_clear = 1.5;    // gap between the two runs where they cross
centre_adjust  = 0;      // + tightens the chain, - loosens it

/* [608 bearing and fits - tune with the fit_test part] */
brg_od   = 22;
brg_id   = 8;
brg_w    = 7;
brg_bore = 22.15;        // hole in the sprocket for the bearing (press fit)
post_d   = 7.95;         // post the bearing's inner race presses onto
lip_t    = 1.0;          // lip behind the bearing (bearing seats against it)
lip_id   = 17;           // clears the inner race; bears on the outer race

/* [Base] */
base_t       = 4;
base_margin  = 5;
plate_clear  = 1.5;      // min gap between the chain and the base
shoulder_d   = 11;       // touches only the bearing's inner race (~12mm OD)
shoulder_gap = 1.2;      // gap between sprocket back face and pedestal
pedestal_d   = 18;

$fa = 2;
$fs = 0.3;

// ---------------------------------------------------------------- derived

R          = chain_pitch / (2 * sin(180 / teeth));           // pitch radius
rs         = (1.005 * roller_d + 0.076) / 2;                  // ANSI seat radius
tip_r      = chain_pitch * (0.6 + 1 / tan(180 / teeth)) / 2;  // ANSI outside radius
hub_r      = R - chain_plate_h / 2 - 0.7;                     // stays inside the link plates
sep_needed = chain_overall_w + crossing_clear;
brg_z0     = -tooth_w / 2 + lip_t;                            // bearing back face (local z)
hub_top    = brg_z0 + brg_w;
shoulder_z = -tooth_w / 2 - shoulder_gap;                     // top of pedestal (local z)

// Crossed-tangent geometry with tilted sprockets.
// Sprocket A at (-C/2,0,0) tilted +th about x; B at (+C/2,0,0) tilted -th.
// The layout is symmetric under a 180 deg turn about z, so each run of chain
// is horizontal (constant z) and passes over the centre point. Tangency of a
// run to A's circle gives a quadratic in c = cos(phi), where phi is the
// tangent point's angle measured from A's local +x (towards B).
function tan_c(C, th) =
    2 * R * pow(cos(th), 2) / (C / 2 + sqrt(C * C / 4 - pow(R * sin(2 * th), 2)));
function sep_at(C, th) = 2 * R * sqrt(1 - pow(tan_c(C, th), 2)) * sin(th);

function solve_tilt(C, lo = 0, hi = 60, i = 0) =
    i >= 40 ? hi :
    let(m = (lo + hi) / 2)
    sep_at(C, m) >= sep_needed ? solve_tilt(C, lo, m, i + 1) : solve_tilt(C, m, hi, i + 1);

function span_len(C, th) =
    let(c = tan_c(C, th), xa = -C / 2 + R * c, ya = R * sqrt(1 - c * c) * cos(th))
    2 * sqrt(xa * xa + ya * ya);

// Chain length in pitches: two straight runs plus the wrap on each sprocket
// (one pitch per tooth engaged).
function pitches(C) =
    let(th = solve_tilt(C), c = tan_c(C, th))
    2 * span_len(C, th) / chain_pitch + teeth * (360 - 2 * acos(c)) / 180;

function solve_C(lo, hi, i = 0) =
    i >= 50 ? (lo + hi) / 2 :
    let(m = (lo + hi) / 2)
    pitches(m) < chain_links ? solve_C(m, hi, i + 1) : solve_C(lo, m, i + 1);

C_min = 2 * (R + chain_plate_h / 2) + 4;
C     = solve_C(C_min, 400) + centre_adjust;
th    = solve_tilt(C);
c     = tan_c(C, th);
s     = sqrt(1 - c * c);
phi1  = acos(c);

// Sprocket centres sit this far in front of the base plate.
h        = plate_clear + (R + chain_plate_h / 2) * sin(th) + (chain_overall_w / 2) * cos(th);
base_top = -h;

// Run 1: from A's upper tangent point to B's lower one (the run in front).
PA = [-C / 2 + R * c,  R * s * cos(th), R * s * sin(th)];
PB = [ C / 2 - R * c, -R * s * cos(th), R * s * sin(th)];
nA = [0, -sin(th), cos(th)];   // sprocket A axis
nB = [0,  sin(th), cos(th)];   // sprocket B axis

function unit(v) = v / norm(v);
function clamp1(x) = max(-1, min(1, x));
d_run  = unit(PB - PA);
pin0   = unit(nA - (nA * d_run) * d_run);   // pin direction where the run leaves A
pin1   = unit(nB - (nB * d_run) * d_run);   // ...and where it reaches B
twist  = acos(clamp1(pin0 * pin1));
function pin_at(t) =
    twist < 0.01 ? pin0 : (sin((1 - t) * twist) * pin0 + sin(t * twist) * pin1) / sin(twist);

lateral   = asin(abs(nA * d_run));  // sideways bend where the chain meets each sprocket
run_links = norm(PB - PA) / chain_pitch;

// ---------------------------------------------------------------- checks

assert(chain_links % 2 == 0, "chain_links must be even (or you need an offset link)");
assert(pitches(C_min) < chain_links, "chain_links too few: sprockets would collide");
assert(hub_r >= brg_bore / 2 + 1.5, "Hub wall too thin for a 608: use more teeth");
assert(lip_id / 2 >= shoulder_d / 2 + 1, "lip_id must clear the post shoulder");

function r2(x) = round(x * 100) / 100;
echo(str(
    "\n=== Infinity fidget ===",
    "\n pitch diameter        ", r2(2 * R), " mm (", teeth, " teeth)",
    "\n centre distance       ", r2(C), " mm",
    "\n overall size          ", r2(C + 2 * (R + chain_plate_h / 2 + base_margin)), " x ",
                                 r2(2 * (R + chain_plate_h / 2 + base_margin)), " x ",
                                 r2(h + base_t + hub_top), " mm (base outline)",
    "\n tilt per sprocket     ", r2(th), " deg",
    "\n separation at cross   ", r2(2 * PA[2]), " mm (need ", sep_needed, ")",
    "\n chain wrap            ", r2(360 - 2 * phi1), " deg per sprocket",
    "\n links per free run    ", r2(run_links),
    "\n twist along each run  ", r2(twist), " deg (", r2(twist / run_links), " deg per link)",
    "\n sideways entry angle  ", r2(lateral), " deg at each sprocket"
));

// ---------------------------------------------------------------- parts

module sprocket2d() {
    seats = [for (i = [0 : teeth - 1]) R * [cos(i * 360 / teeth), sin(i * 360 / teeth)]];
    difference() {
        union() {
            circle(r = R - rs + 0.01);
            // Tooth flanks: arcs centred on the neighbouring seat, so a roller
            // swings cleanly in and out as the chain wraps on.
            for (i = [0 : teeth - 1]) intersection() {
                circle(r = tip_r);
                translate(seats[i]) circle(r = chain_pitch - rs);
                translate(seats[(i + 1) % teeth]) circle(r = chain_pitch - rs);
            }
        }
        for (p = seats) translate(p) circle(r = rs);
    }
}

// Local frame: axis = z, tooth mid-plane at z = 0, back face at -tooth_w/2.
// The back (lip) side faces the base. Print it back face down.
module sprocket() {
    cb = tooth_chamfer;
    difference() {
        union() {
            intersection() {
                linear_extrude(tooth_w, center = true) sprocket2d();
                rotate_extrude() polygon([
                    [0, -tooth_w / 2], [tip_r - cb, -tooth_w / 2], [tip_r + 0.01, -tooth_w / 2 + cb],
                    [tip_r + 0.01, tooth_w / 2 - cb], [tip_r - cb, tooth_w / 2], [0, tooth_w / 2]]);
            }
            translate([0, 0, -tooth_w / 2]) cylinder(r = hub_r, h = hub_top + tooth_w / 2);
        }
        translate([0, 0, brg_z0]) cylinder(d = brg_bore, h = brg_w + 1);
        translate([0, 0, hub_top - 0.6]) cylinder(d1 = brg_bore, d2 = brg_bore + 1.2, h = 0.61);
        translate([0, 0, -tooth_w / 2 - 1]) cylinder(d = lip_id, h = lip_t + 2);
    }
}

module bearing() {
    color("Silver") translate([0, 0, brg_z0]) difference() {
        cylinder(d = brg_od, h = brg_w);
        translate([0, 0, -1]) cylinder(d = brg_id, h = brg_w + 2);
    }
}

// Shoulder + post, in the sprocket's local frame.
module post_local() {
    translate([0, 0, shoulder_z]) cylinder(d = shoulder_d, h = brg_z0 - shoulder_z);
    post_h = brg_w - 0.5;
    translate([0, 0, brg_z0 - 0.01]) cylinder(d = post_d, h = post_h - 0.6 + 0.01);
    translate([0, 0, brg_z0 + post_h - 0.6]) cylinder(d1 = post_d, d2 = post_d - 1.2, h = 0.6);
}

module mount(sx) {
    a = sx < 0 ? th : -th;
    hull() {
        translate([sx * C / 2, 0, 0]) rotate([a, 0, 0])
            translate([0, 0, shoulder_z - 0.01]) cylinder(d = shoulder_d, h = 0.01);
        translate([sx * C / 2, -shoulder_z * sin(a), base_top - 0.01])
            cylinder(d = pedestal_d, h = 0.02);
    }
    translate([sx * C / 2, 0, 0]) rotate([a, 0, 0]) post_local();
}

module base() {
    translate([0, 0, base_top - base_t]) linear_extrude(base_t)
        offset(r = base_margin) hull()
            for (sx = [-1, 1]) translate([sx * C / 2, 0]) circle(r = R + chain_plate_h / 2);
    mount(-1);
    mount(1);
}

module at_A() translate([-C / 2, 0, 0]) rotate([ th, 0, 0]) children();
module at_B() translate([ C / 2, 0, 0]) rotate([-th, 0, 0]) children();

// ---------------------------------------------------------------- chain ghost
// An envelope of the chain (plate height x overall width), for checking clearances.

module link_slab(P, along, pin) {
    across = cross(pin, along);
    multmatrix([[across[0], along[0], pin[0], P[0]],
                [across[1], along[1], pin[1], P[1]],
                [across[2], along[2], pin[2], P[2]],
                [0, 0, 0, 1]])
        cube([chain_plate_h, 0.01, chain_overall_w], center = true);
}

module chain_run(n = 16) {
    for (i = [0 : n - 1]) hull() {
        link_slab(PA + (PB - PA) * i / n,       d_run, pin_at(i / n));
        link_slab(PA + (PB - PA) * (i + 1) / n, d_run, pin_at((i + 1) / n));
    }
}

module chain_wrap() {
    rotate_extrude(angle = 360 - 2 * phi1)
        translate([R - chain_plate_h / 2, -chain_overall_w / 2])
            square([chain_plate_h, chain_overall_w]);
}

module chain_ghost() {
    color("DimGray", 0.8) {
        at_A() rotate([0, 0, phi1]) chain_wrap();
        at_B() rotate([0, 0, phi1 - 180]) chain_wrap();
        chain_run();
        rotate([180, 0, 0]) chain_run();   // the rear run
    }
}

// One box per link, placed along the chain path. Each box spans from one
// roller to the next (shortened by link_box_gap so the links read as separate
// boxes), is chain_plate_h tall and chain_overall_w wide, and is turned so
// its width follows the pin direction, including the twist along the free
// runs. Rough markers only: they overlap the teeth, and real inner and outer
// links overlap each other.
//
// Path order, in pitches: wrap round the far side of A (anticlockwise), the
// rear run from A's bottom to B's top, wrap round the far side of B
// (clockwise), then the front run from B's bottom back to A's top.
link_box_gap = 0.6;

wrap_p  = teeth * (360 - 2 * phi1) / 360;      // pitches wrapped on each sprocket
run_p   = norm(PB - PA) / chain_pitch;         // pitches in each free run
path_p  = 2 * (wrap_p + run_p);                // ~chain_links
PA2     = [PA[0], -PA[1], -PA[2]];             // rear run, A end
PB2     = [PB[0], -PB[1], -PB[2]];             // rear run, B end

function pt_A(a) = [-C / 2 + R * cos(a), R * sin(a) * cos(th),  R * sin(a) * sin(th)];
function pt_B(a) = [ C / 2 + R * cos(a), R * sin(a) * cos(th), -R * sin(a) * sin(th)];

// Roller position at u pitches along the path (u in [0, chain_links]).
function roller_pos(u) =
    let(v = u * path_p / chain_links, step = 360 / teeth)
    v < wrap_p              ? pt_A(phi1 + v * step) :
    v < wrap_p + run_p      ? PA2 + (PB2 - PA2) * ((v - wrap_p) / run_p) :
    v < 2 * wrap_p + run_p  ? pt_B(180 - phi1 - (v - wrap_p - run_p) * step) :
                              PB + (PA - PB) * ((v - 2 * wrap_p - run_p) / run_p);

// Pin direction at u: the sprocket's axis on a wrap, blending between the two
// axes along a free run (the twist).
function pin_dir(u) =
    let(v = u * path_p / chain_links)
    v < wrap_p              ? nA :
    v < wrap_p + run_p      ? unit(nA + (nB - nA) * ((v - wrap_p) / run_p)) :
    v < 2 * wrap_p + run_p  ? nB :
                              unit(nB + (nA - nB) * ((v - 2 * wrap_p - run_p) / run_p));

module link_boxes() {
    for (i = [0 : chain_links - 1]) {
        p0 = roller_pos(i);
        p1 = roller_pos(i + 1);
        along = unit(p1 - p0);
        pm = pin_dir(i + 0.5);
        pin = unit(pm - (pm * along) * along);
        across = cross(pin, along);
        mid = (p0 + p1) / 2;
        multmatrix([[across[0], along[0], pin[0], mid[0]],
                    [across[1], along[1], pin[1], mid[1]],
                    [across[2], along[2], pin[2], mid[2]],
                    [0, 0, 0, 1]])
            cube([chain_plate_h, norm(p1 - p0) - link_box_gap, chain_overall_w], center = true);
    }
}

// ---------------------------------------------------------------- fit test
// A bearing ring and a post. Print this first and adjust brg_bore and post_d.

module fit_test() {
    translate([-16, 0, 0]) difference() {
        cylinder(d = brg_od + 6, h = lip_t + 4);
        translate([0, 0, lip_t]) cylinder(d = brg_bore, h = 10);
        translate([0, 0, -1]) cylinder(d = lip_id, h = lip_t + 2);
    }
    translate([16, 0, 0]) {
        cylinder(d = pedestal_d, h = 2);
        cylinder(d = shoulder_d, h = 3);
        translate([0, 0, 3 - 0.01]) cylinder(d = post_d, h = brg_w - 0.5 - 0.6);
        translate([0, 0, 3 + brg_w - 1.1]) cylinder(d1 = post_d, d2 = post_d - 1.2, h = 0.6);
    }
}

// ---------------------------------------------------------------- output

if (part == "sprocket") {
    translate([0, 0, tooth_w / 2]) sprocket();
} else if (part == "base") {
    translate([0, 0, -(base_top - base_t)]) base();
} else if (part == "fit_test") {
    fit_test();
} else if (part == "assembled_stl") {
    // Base and both sprockets in their assembled positions, without bearings
    // or chain, with the base sitting on z = 0. For viewing or sharing, not
    // printing: the sprockets would print floating in mid-air.
    translate([0, 0, -(base_top - base_t)]) {
        base();
        at_A() sprocket();
        at_B() sprocket();
        if (show_link_boxes) link_boxes();
    }
} else {
    color("SlateGray") base();
    color("Goldenrod") { at_A() sprocket(); at_B() sprocket(); }
    if (show_bearings) { at_A() bearing(); at_B() bearing(); }
    if (show_chain) chain_ghost();
}
