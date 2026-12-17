// ============================================================================
// Dry Box Rack: openGrid wall bracket; filament boxes hang by their lids
// between two of these. The openGrid board is what is screwed to the wall:
// each bracket hangs on the board alone.
//
// DESIGN CONTRACT: see `dry-box-rack.md`.
// NOT PRINT-VALIDATED. Box sizes are ESTIMATES: measure before printing.
//
// Axes as installed: X = out from the wall, Y = across it, Z = up.
// X0 = face of the openGrid board, Z0 = underside of the lid's overhang,
// which lies on a cell boundary. Y0 = centre of a cell column.
//
// Board attachment (Full 6.8 mm board): two standard openGrid Multiconnect
// quick-connect slots in the plate's back drop onto Multiconnect connectors
// (pegs) in the board, 3 cells apart:
//   top:    0.5 cells above Z0, behind the rail's root; carries the weight
//           and the pull-out. Its connector goes in a Multiconnect Lock Snap.
//   bottom: 2.5 cells below Z0; snap-in slot, so the bracket cannot be lifted
//           off. The strut lands right in front of it, so the strut's push
//           goes through the plate into the connector's head. Its connector
//           goes in a plain Multiconnect Snap.
// The rail reaches past the box's centre of mass (not the whole lid) and
// rises Rail_tilt degrees toward its tip, so the box settles back against the
// board: there is no front stop.
//
// Credits: openGrid and Multiconnect for openGrid by David D. (CC BY 4.0).
// The slots are modelled here from dimensions measured on his modelling files.
//
// Print settings:
//   0.4 mm nozzle, 0.2 mm layers, PETG, 2 wall loops with gap fill on (the
//   rail's 2.6 mm walls print solid: two loops a side plus gap fill), 15% gyroid
//   infill (in the flat plate's core and the solid strut), 5 top/bottom layers.
//   Brackets stand on the wall plate, slots down (no supports; ~150 mm tall,
//   brim optional).
// ============================================================================

/* [Output] */
// Left and right are as seen facing the wall
Output = "Middle"; // [Middle, Left end, Right end, Preview]

/* [Box] */
// Width of the box body just below the lid (mm) - ESTIMATE
Body_width = 84;
// Widest width of the lid (mm) - ESTIMATE
Lid_width = 92;
// Lid size out from the wall (mm) - ESTIMATE
Lid_depth = 230;
// Overall box height, lid included (mm) - ESTIMATE; sets the row spacing
Box_height = 245;
// Lid height above its overhang, preview only (mm) - ESTIMATE
Lid_height = 22;
// Full box with its spool (kg): sets the load checks and the pull test
Box_mass = 1.5; // [0.5:0.1:4]

/* [Rail] */
// How far the rail's tip reaches past the full box's centre of mass (mm)
Rail_past_cg = 25; // [15:5:100]
// Rail rise toward its tip (degrees): the box slides back against the board
Rail_tilt = 4; // [2:1:6]

/* [Layout on the board] */
// Grid cells between neighbouring brackets, at least (0 = the fewest that fit the lid)
Cells_per_box = 0; // [0:1:10]
// Grid cells between rows, at least (0 = the fewest that let a box lift out)
Cells_per_row = 0; // [0:1:20]
// Boxes side by side in a row (layout and preview)
Boxes_per_row = 2; // [1:1:10]
// Rows of boxes (layout and preview)
Rows = 1; // [1:1:6]
// Free height between a box and the next row's box (mm)
Row_margin = 6; // [0:1:30]

/* [Fit] */
// Gap between body and rail, per side
Body_clearance = 1; // [0.5:0.25:3]
// Gap between lid and centre ridge, per side
Lid_clearance = 0.75; // [0.25:0.25:2]

/* [Hidden] */
$fn = 48;
$end = false;             // set by bracket(): an end bracket's outer (-Y) side is narrow
grid = 28;
board_t = 6.8;             // openGrid Full board

// Multiconnect slot, measured from David D.'s modelling files. Depth is
// measured into the plate from its back face; widths are half-widths.
mc_mouth = 7.65;           // at the back face, 0.44 mm deep
mc_mouth_d = 0.437868;
mc_inner = 10.15;          // behind the 45-degree flank
mc_inner_d = 2.937868;
mc_depth = 4.15;
mc_open_back = 11;         // entry hole radius at the back face
mc_open_floor = 10.15;     // and at the slot floor
mc_back_t = 6.4;           // standard Multiconnect back thickness
mc_back_w = grid;          // standard back width
mc_drop = grid/2;          // entry hole centre below the peg's rest position
// Snap-in detent (bottom slot), below the peg's rest position
det_c = 0.758557;          // rest pocket: round end shifted this far down
det_neck_z = 3.547910;     // narrowest point of the bump
det_neck = 9.759201;       // half-width there (peg head is 10)
det_end = 8.758557;        // bump ramps back to mc_inner here

// Wall plate
plate_t = mc_back_t;
plate_w = grid;           // a full cell: a narrower waist saved ~1 cm³ and looked odd (user)

// Rail, ridge, strut
rail_h = 16;
// Solid walls: three wall loops a side with a 0.4 mm nozzle (0.42-0.45 mm
// lines) fill 2.6 mm, so the flange, web and strut walls print as walls only,
// with no sparse infill.
wall_t = 2.6;
flange_t = wall_t;         // lid-bearing top flange
web_t = wall_t;
ridge_h = 8;               // keeps neighbouring lids apart and centred
ridge_wall = 1.6;
strut_t = 9.2;             // strut thickness seen from the side (9 + 0.2 for its R1 edges)
strut_w = 10;
strut_tip = 3;             // height of the strut's end face under the web
strut_end = 8;             // strut's end face, back from the rail tip

// Finish. Rounds and chamfers sit only where nothing bears; gussets add
// material at the joints. The flange top (the lid's seat) and the slots stay
// sharp, apart from the round on the rail's front end.
plate_r = 2;               // outer corners of the plate, seen from the front
step_r = 1;                // convex corners of the 45-degree width steps
back_ch = 0.4;             // plate back perimeter (elephant foot, sits flush)
front_ch = 1;              // plate front perimeter
web_fillet = 2;            // web to flange underside
flange_ch = 0.8;           // flange underside outer edges: a round of this radius
ridge_r = 1;               // ridge top outer edges
web_r = 1;                 // web bottom edges, along the rail
strut_r = 1;               // strut edges
knee = 12;                 // 45-degree knee under the web at the plate (each leg)
strut_gusset = 6;          // strut root, up/down the plate
strut_gusset_l = 8;        // strut root, along the strut
end_ch = strut_end;        // front end of the web bottom: round from the strut's end face
tip_r = 1;                 // round on every edge of the rail's front end face

// Pegs on cell centres: top 0.5 cells up, bottom 2.5 cells down
peg_z = 0.5*grid;
peg_lo = -2.5*grid;
// The rail is built from rail_back inside the plate, tilted, then cut flat
// rail_bury behind the plate's front face: in front of the top slot's floor.
rail_back = 3;
rail_bury = 0.5;

min_engagement = 2;
min_ridge = 8;             // narrowest ridge that still keeps two lids apart

// Bracket and row spacing are whole grid cells: brackets sit on cell columns,
// pegs on cell centres, so any contiguous Full board carries any layout.
cells_auto = ceil((Lid_width + 2*Lid_clearance + min_ridge)/grid - 1e-9);
cells = max(Cells_per_box, cells_auto);   // a smaller request is raised, never fails
pitch = cells*grid;
// The box slides out along the tilted rail, parallel to the next row's box:
// the rows need its tilted height plus the margin.
box_h_tilted = Box_height/cos(Rail_tilt);
row_auto = ceil((box_h_tilted + Row_margin)/grid - 1e-9);
row_cells = max(Cells_per_row, row_auto);
row_pitch = row_cells*grid;
overhang = (Lid_width - Body_width)/2;
rail_w = pitch - Body_width - 2*Body_clearance;
ridge_w = pitch - Lid_width - 2*Lid_clearance;
// lid resting on the rail when the box is pushed fully to the other side
engagement = overhang - Body_clearance - Lid_clearance;
// Rail length along its tilted axis, from X0. The box hangs tilted with its
// lid's top edge against the plate; its centre of mass is taken half a lid
// deep and half the box high (a spool sits low), which the tilt carries
// forward. The rail's tip reaches Rail_past_cg beyond it.
box_x0 = plate_t + .5 + Lid_height*tan(Rail_tilt);   // lid's back edge, rail frame
box_cg = tilt_pt([box_x0 + Lid_depth/2, Lid_height - Box_height/2])[0];
rail_l = plate_t + (box_cg + Rail_past_cg - plate_t)/cos(Rail_tilt);

open_z = peg_z - mc_drop;                    // entry hole centres
open_lo = peg_lo - mc_drop;
plate_top = peg_z + grid/2;                  // top of the standard top back
mc_block_bot = open_z - mc_open_back - 3;    // 28 mm wide blocks round the slots
lo_block_top = peg_lo + grid/2;
// Bottom: 3 mm below the lower entry hole, then down to the next cell line,
// so the plate spans whole cells and lines up with the board (user's choice).
plate_bot = grid*floor((open_lo - mc_open_back - 3)/grid + 1e-9);
// Lower edge of the strut at the plate: the strut is centred on the bottom
// peg, whose head sits right behind the slot's floor.
strut_root = peg_lo - (strut_t + 2)/2;

assert(engagement >= min_engagement, str("Lid overhang too small: only ",
    engagement, " mm would rest on the rail; needs ", min_engagement));
if (Cells_per_box > 0 && Cells_per_box < cells_auto)
    echo(str("WARNING: Cells_per_box ", Cells_per_box, " is too narrow for this lid; using ", cells_auto));
if (Cells_per_row > 0 && Cells_per_row < row_auto)
    echo(str("WARNING: Cells_per_row ", Cells_per_row, " is too tight for this box; using ", row_auto));
assert(ridge_w >= min_ridge);              // guaranteed by cells_auto
assert(row_pitch >= box_h_tilted);         // guaranteed by row_auto
assert(rail_w >= strut_w, "Rail narrower than its strut");

module xz(w) { rotate([90,0,0]) translate([0,0,-w/2]) linear_extrude(w) children(); }
module block(x0, x1, w, z0, z1) translate([x0,-w/2,z0]) cube([x1-x0, w, z1-z0]);

// An end bracket is drawn, not cut: its outer (-Y) side is narrower in every
// profile, with the same rounds, chamfers and gussets as a middle bracket.
// The flange stops at the strut's face, the ridge there too (or at its own
// width, if narrower), the plate at the cell edge.
end_rail = strut_w/2;
end_plate = grid/2;
end_wall_y = min(end_rail, ridge_w/2);
// Half-widths on the -Y side: the full ones on a middle bracket.
function f_lo() = $end ? end_rail : rail_w/2;
function g_lo() = $end ? end_wall_y : ridge_w/2;
assert(end_plate >= plate_w/2, "End plate narrower than the plate's waist");

// kind: "Middle" carries a box on each side; "Left end" only on its right (+Y)
module bracket(kind="Middle") {
    if (kind == "Middle") full_bracket();
    else mirror([0, kind == "Right end" ? 1 : 0, 0]) full_bracket($end=true);
}

// One layer of the slot profile turned about the X axis at height z. The
// profile is not convex in depth (the mouth is a step), so each layer is
// hulled on its own: one hull of the whole profile would widen the mouth.
module mc_layer(i, z) translate([0,0,z]) rotate([0,90,0]) {
    // local +Z = depth into the plate from the back face (world +X)
    if (i == 0) translate([0,0,-1]) cylinder(r=mc_mouth, h=1+mc_mouth_d);
    if (i == 1) translate([0,0,mc_mouth_d]) cylinder(r1=mc_mouth, r2=mc_inner, h=mc_inner_d-mc_mouth_d);
    if (i == 2) translate([0,0,mc_inner_d]) cylinder(r=mc_inner, h=mc_depth-mc_inner_d);
}
module mc_round(z) for (i = [0:2]) mc_layer(i, z);
// Polygon in (Y, Z) extruded along +X from x0 to x1.
module yz_prism(x0, x1) translate([x0,0,0]) rotate([90,0,90]) linear_extrude(x1-x0) children();
// The rail's frame: turned Rail_tilt degrees (tip up) about the plate's front
// face at Z0. tilt_pt maps an (X, Z) point of that frame to the world.
module tilted() translate([plate_t,0,0]) rotate([0,-Rail_tilt,0]) translate([-plate_t,0,0]) children();
function tilt_pt(p) = [plate_t + (p[0]-plate_t)*cos(Rail_tilt) - p[1]*sin(Rail_tilt),
                       (p[0]-plate_t)*sin(Rail_tilt) + p[1]*cos(Rail_tilt)];

// Quick-connect slot: rest position at pz, entry hole mc_drop below it.
// snap_in adds the standard detent that holds the peg in its rest pocket.
module mc_slot(pz, snap_in=false) difference() {
    union() {
        for (i = [0:2]) hull() { mc_layer(i, pz); mc_layer(i, pz - mc_drop); }
        translate([0,0,pz - mc_drop]) rotate([0,90,0]) {
            translate([0,0,-1]) cylinder(r=mc_open_back, h=1);
            cylinder(r1=mc_open_back, r2=mc_open_floor, h=mc_depth);
        }
    }
    if (snap_in) mc_detent(pz);
}
// The two detent bumps: slot material beyond a vertical ramp plane on each
// side, except where the rest pocket's round end (det_c down) reaches.
module mc_detent(pz) {
    k = (mc_inner - det_neck)/(det_end - det_neck_z);
    top_w = det_neck - k*(det_neck_z - det_c);
    difference() {
        for (m = [0,1]) mirror([0,m,0]) translate([0,0,pz]) yz_prism(-1, mc_depth+1)
            polygon([[top_w, -det_c], [mc_back_w/2 - 1, -det_c],
                     [mc_back_w/2 - 1, -det_end], [mc_inner, -det_end]]);
        mc_round(pz - det_c);
    }
}

function arc(c, r, a0, a1, n=12) = [for (i = [0:n]) let(a = a0 + (a1-a0)*i/n) c + r*[cos(a), sin(a)]];

// Plate outline seen from the front, in (Y, Z): blocks round the slots and
// plate_w (a full 28 mm cell) between them, so at the defaults one rectangle
// with R2 outer corners; a wider top block steps out at 45 degrees. The bottom
// block is the standard 28 mm back. The top block carries the rail: it is as wide as
// the flange plus the front chamfer (28 mm at the default box), so the flange
// starts on solid plate (no overhang as printed).
top_w = let(t = max(mc_back_w/2, rail_w/2 + front_ch)) t > mc_back_w/2 + 1 ? t : mc_back_w/2;   // a step under 1 mm is dropped
assert(lo_block_top + (mc_back_w - plate_w)/2 + 2 <= mc_block_bot - (top_w - plate_w/2),
    "Rail too wide for the plate's top block: lower Cells_per_box");
// The plate is built from convex pieces, each chamfered by a hull: a minkowski
// sum over the non-convex outline left slivers that made slicers "repair" the
// mesh and fill the cavities (seen in Bambu Studio on a wide-rail Middle).
// strip: the full-height 28 mm column (R2 corners); top block: only when the
// rail is wider than the strip, from the plate top down 45-degree steps that
// end inside the strip (its convex step corners rounded step_r).
module plate_strip() let(W = mc_back_w/2, Wl = $end ? min(W, end_plate) : W) polygon(concat(
    arc([-Wl+plate_r, plate_bot+plate_r], plate_r, 180, 270), arc([W-plate_r, plate_bot+plate_r], plate_r, 270, 360),
    arc([W-plate_r, plate_top-plate_r], plate_r, 0, 90), arc([-Wl+plate_r, plate_top-plate_r], plate_r, 90, 180)));
module plate_top_block() let(W = mc_back_w/2, T = top_w, Tl = $end ? min(T, end_plate) : T,
                             zb = mc_block_bot - (T - (W - 1)))
    offset(r=step_r) offset(delta=-step_r) polygon(concat(
        [[W - 1, zb], [T, mc_block_bot]],
        arc([T-plate_r, plate_top-plate_r], plate_r, 0, 90),
        arc([-Tl+plate_r, plate_top-plate_r], plate_r, 90, 180),
        Tl > W ? [[-Tl, mc_block_bot], [-(W - 1), mc_block_bot - (Tl - (W - 1))]] : [[-Wl_(), zb]]));
function Wl_() = $end ? min(mc_back_w/2, end_plate) : mc_back_w/2;
// A plate piece with both faces' perimeters chamfered at 45 degrees.
module chamfered_piece() hull() {
    yz_prism(0, .01) offset(delta=-back_ch) children();
    yz_prism(back_ch, plate_t - front_ch) children();
    yz_prism(plate_t - .01, plate_t) offset(delta=-front_ch) children();
}
module plate_body() {
    chamfered_piece() plate_strip();
    if (top_w > mc_back_w/2 + 1) chamfered_piece() plate_top_block();
}

// The web with its bottom edges rounded and its fillets into the flange's
// underside, in (Y, Z).
module web_profile() {
    b = web_t/2; r = web_fillet;
    hull() {
        translate([-b, -rail_h + web_r]) square([web_t, rail_h - flange_t - web_r + .01]);
        for (y = [-b+web_r, b-web_r]) translate([y, -rail_h+web_r]) circle(r=web_r);
    }
    for (m = [0,1]) mirror([m,0]) difference() {
        translate([b, -flange_t-r]) square([r, r+.01]);
        translate([b+r, -flange_t-r]) circle(r=r);
    }
}
// Rail cross-section in (Y, Z): flange (outer underside edges rounded), web
// (filleted into the flange, bottom edges rounded) and ridge (top edges
// rounded) in one profile.
module rail_profile() {
    f = rail_w/2; fl = f_lo(); c = flange_ch; b = web_t/2; r = web_fillet; g = ridge_w/2; gl = g_lo();
    polygon(concat([[-fl, 0], [f, 0]], arc([f-c, -flange_t+c], c, 0, -90), arc([-fl+c, -flange_t+c], c, -90, -180)));
    web_profile();
    hull() {
        translate([-gl, -.01]) square([gl+g, ridge_h - ridge_r + .01]);
        for (y = [-gl+ridge_r, g-ridge_r]) translate([y, ridge_h-ridge_r]) circle(r=ridge_r);
    }
}
// The rail with every edge of its front end face rounded (tip_r): layers of
// the profile, each shrunk by the round's inset at its length.
tip_n = 8;
module rail_body() for (i = [0:tip_n]) let(a = 90*i/tip_n)
    yz_prism(plate_t - rail_back, rail_l - tip_r + tip_r*sin(a))
        offset(delta=-tip_r*(1 - cos(a))) rail_profile();
// The web bottom's front end: a round from the strut's end face to the tip
// (rotated: 2D +Y is world -Z).
module end_chamfers() {
    e = end_ch; L = rail_l;
    translate([0, -web_t/2-1, 0]) rotate([-90,0,0]) linear_extrude(web_t+2)
        difference() {
            translate([L-e, rail_h-e]) square([e+1, e+1]);
            translate([L-e, rail_h-e]) circle(r=e, $fn=96);
        }
}

// Strut, in the world frame: root on the plate, tip under the tilted web.
strut_pts = [[plate_t-1, strut_root], [plate_t-1, strut_root+strut_t+2],
             tilt_pt([rail_l-30, -rail_h+1]), tilt_pt([rail_l-strut_end, -rail_h+strut_tip]),
             tilt_pt([rail_l-strut_end, -rail_h])];
function line_z(p, q, x) = p[1] + (q[1]-p[1])*(x-p[0])/(q[0]-p[0]);
// Strut with R1 edges: the profile shrunk and grown back by a sphere.
// Solid in the model (user's choice): the slicer prints it as its wall loops
// round sparse infill, which saves plastic and time against a modelled cavity
// (that gets loops on both sides).
module strut() minkowski() {
    xz(strut_w - 2*strut_r) offset(delta=-strut_r) polygon(strut_pts);
    sphere(r=strut_r, $fn=24);
}
// Knee under the web where it meets the plate: a 45-degree triangle as wide
// as the web, every edge and both ends fully rounded (a hull of three spheres:
// in the plate at the web, at the knee's tip on the web bottom, and in the
// plate at its foot), in the rail's tilted frame.
module rail_knee() {
    rr = web_t/2; z = -rail_h + rr; x0 = plate_t - rail_back + rr;
    hull() for (p = [[x0, z], [plate_t + knee, z], [x0, z - knee]])
        translate([p[0], 0, p[1]]) sphere(r=rr, $fn=24);
}
// 45-degree gussets above and below the strut root.
module strut_gussets() {
    x = plate_t;
    zb = line_z(strut_pts[0], strut_pts[4], x);   // strut underside at the plate
    zt = line_z(strut_pts[1], strut_pts[2], x);   // strut top at the plate
    xz(strut_w - 2*strut_r) {
        polygon([[x-.01, zb], [x-.01, zb-strut_gusset],
                 [x+strut_gusset_l, line_z(strut_pts[0], strut_pts[4], x+strut_gusset_l)]]);
        polygon([[x-.01, zt], [x-.01, zt+strut_gusset],
                 [x+strut_gusset_l, line_z(strut_pts[1], strut_pts[2], x+strut_gusset_l)]]);
    }
}

module full_bracket() {
    difference() {
        plate_body();
        mc_slot(peg_z);
        mc_slot(peg_lo, snap_in=true);
    }
    // The rail starts inside the plate and is cut flat rail_bury behind its
    // front face, so its tilted root is buried but clear of the top slot.
    intersection() {
    translate([plate_t - rail_bury, -500, -500]) cube(1000);
    tilted() {
        difference() {
            rail_body();
            // the ridge is a hollow U closed by the flange, the plate and its
            // front wall (the cavity starts on the flange top: the flange keeps
            // its full thickness)
            translate([plate_t, -g_lo() + ridge_wall, 0])
                cube([rail_l - ridge_wall - plate_t, g_lo() + ridge_w/2 - 2*ridge_wall, ridge_h - ridge_wall]);
            end_chamfers();
        }
        rail_knee();
    }
    }
    strut();
    strut_gussets();
}

// Multiconnect connector head as it stands off the board (preview only)
// From the board: Ø15 neck 0.5, 45-degree cone to Ø20, Ø20 disc 1 (4.0 proud).
peg_neck_r = 7.5;
peg_head_r = 10;
peg_proud = 4;
module peg(pz) translate([0,0,pz]) rotate([0,90,0]) {
    // local +Z = out of the board (world +X)
    cylinder(r=peg_neck_r, h=0.5);
    translate([0,0,0.5]) cylinder(r1=peg_neck_r, r2=peg_head_r, h=peg_head_r-peg_neck_r);
    translate([0,0,peg_proud-1]) cylinder(r=peg_head_r, h=1);
}

// Box on the tilted rail, slid back until its lid's top edge meets the plate.
module ghost_box() tilted() {
    d = Lid_depth; x0 = box_x0;
    block(x0, x0+d, Lid_width, 0, Lid_height);
    block(x0+3.5, x0+d-3.5, Body_width, Lid_height-Box_height, 0);
}

// Board needed for the layout, in whole cells. Columns: Boxes_per_row + 1
// brackets, each plate inside its own cell column. Rows: from the top row's
// plate top to the bottom row's plate bottom.
board_cols = Boxes_per_row*cells + 1;
board_top = (Rows-1)*row_pitch + plate_top;
board_rows = ceil((board_top - plate_bot)/grid - 1e-9);
board_z0 = floor(plate_bot/grid)*grid;        // lowest cell boundary used
// Load on a Middle bracket: one box (half of each neighbour), at its centre of
// mass. It pivots on the board where the strut lands (on the bottom peg), so
// the top peg's pull-out is the moment over the peg spacing (conservative).
load_n = Box_mass*9.81;
load_moment = load_n*box_cg;
peg_pull = load_moment/(peg_z - peg_lo);
pull_test_kg = ceil(3*peg_pull/9.81*2)/2;         // 3x the pull-out, rounded up to 0.5 kg
truss_h = -flange_t/2 - peg_lo;                    // rail's tension line to the strut's centre
rail_tension = load_moment/truss_h;
strut_dx = strut_pts[4][0] - plate_t;
strut_len = norm([strut_dx, strut_pts[4][1] - peg_lo]);
strut_c = rail_tension*strut_len/strut_dx;
petg_e = 1700;                                     // MPa, FDM PETG (conservative)
// The strut as printed: a tube of its wall loops (2 loops of 0.42-0.45 mm),
// the gyroid inside ignored.
strut_skin = 0.87;
strut_i = (strut_w*pow(9, 3) - (strut_w - 2*strut_skin)*pow(9 - 2*strut_skin, 3))/12;
strut_euler = PI*PI*petg_e*strut_i/pow(strut_len, 2);
echo(str("LOAD: ", Box_mass, " kg boxes: top peg pull-out ", round(peg_pull*10)/10, " N per Middle bracket; ",
    "pull-test one Lock Snap + connector with ", pull_test_kg, " kg"));
echo(str("LAYOUT: brackets ", cells, " cells (", pitch, " mm) apart, rows ",
    row_cells, " cells (", row_pitch, " mm) apart; board at least ", board_cols,
    " x ", board_rows, " cells (", board_cols*grid, " x ", board_rows*grid, " mm)"));

// Ghost openGrid board behind the layout: 25 mm openings on a 28 mm grid.
module ghost_board() {
    y0 = -(Boxes_per_row*pitch)/2 - grid/2;
    difference() {
        translate([-board_t, y0, board_z0]) cube([board_t, board_cols*grid, board_rows*grid]);
        for (i = [0:board_cols-1], j = [0:board_rows-1])
            translate([-board_t-1, y0 + i*grid + 1.5, board_z0 + j*grid + 1.5]) cube([board_t+2, 25, 25]);
    }
}
module preview() {
    for (r = [0:Rows-1]) translate([0,0,r*row_pitch]) {
        for (i = [0:Boxes_per_row]) translate([0,(i - Boxes_per_row/2)*pitch,0]) {
            color("orange") bracket(i == 0 ? "Left end" : i == Boxes_per_row ? "Right end" : "Middle");
            color("gray") { peg(peg_z); peg(peg_lo); }
        }
        for (i = [0:Boxes_per_row-1]) translate([0,(i + 0.5 - Boxes_per_row/2)*pitch,0])
            color("lightblue",.45) ghost_box();
    }
    color("dimgray", .35) ghost_board();
}
module main() {
    if (Output == "Preview") preview();
    else rotate([0,-90,0]) bracket(Output);   // plate on bed
}
main();
