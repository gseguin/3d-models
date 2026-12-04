// ============================================================================
// PRAKI Dry Box: hygrometer plug + separate desiccant pod for a PRAKI 4L
// cereal container (about 220 x 85 x 240 mm) used to STORE filament.
// ============================================================================
//
// DESIGN CONTRACT: see `praki-dry-box.md` before non-trivial changes.
//
// Two separate printables, kept apart on purpose so the hygrometer reads the
// box and not the air around the desiccant:
//   - HYGROMETER PLUG: a short ring that press-fits into the round opening in
//     the PRAKI lid (under the flip-up cap). The hygrometer sits face up in its
//     top; the bottom is open, so the sensor hangs in box air. No desiccant.
//   - DESICCANT POD: stands on the box floor at the FAR end from the
//     opening. Its chamber sits under a sliding-lid port that takes the AMS 2
//     Pro Lattice Dry Pods' Large Lid and Funnel; it is sized to the box
//     (~30 mL, ~21 g), not to the space available. Both corners against the
//     end wall are rounded to sit snug in the box's corners.
//   - POD SPRING: the spool shim, a separate print that slides sideways onto
//     a horizontal dovetail on the chamber's front wall until the socket's
//     blind end stops it; in the box, the side walls keep it there. A shoe on a
//     parallelogram spring presses a 45-degree nose on the spool's flange
//     rims, holding any 196-205 mm spool against the near end wall.
//   - SPOOL SADDLE: a leaf spring hung under the box lid by two taped clips
//     (SADDLE CLIPS, the same part twice). Closing the lid presses its teeth
//     on the spool's rims: the spool can't lift, and the teeth's ramps
//     hold it where it is along its axis.
//   - SLIDING LID: the port's lid, with vents and a finger grip.
//
// NOT PRINT-VALIDATED. The plug diameter (56.5 mm) comes from a published PRAKI
// insert that its author reports as a snug PETG friction fit; print the
// "Fit ring" first. Box inner size and corner radii are ESTIMATES.
//
// Axes: each output is exported in its PRINT orientation, on the bed at Z = 0.
//   - Plug: printed FACE DOWN. Z = 0 is the hygrometer face (the top when
//     installed); flip it over to install.
//   - Pod (chamber): printed UPSIDE DOWN, its top (port, rails, vents) on
//     the bed. X from the end wall toward the box centre.
//   - Pod spring: printed UPRIGHT, as installed, moved to start at X = 0.
//     Both are modelled with their side profile in XY and width along Z
//     (see pod_upright()); the preview assembles them.
//   - Spool saddle: printed ON ITS SIDE (its width up), so the leaf bends
//     along the layers. Saddle clips: printed pad-down.
//   - Sliding lid: printed flat, grip up.
//
// Print settings (0.4 mm nozzle; ~57 g in all, ~27 g of it the saddle).
// Material: PETG for the pod and the saddle (their springs stay flexed; PLA
// creeps and softens near 55 C) and the plug (press fit; PLA can crack). PLA
// or PETG for the lid and the saddle clips.
//   - Orientations as exported. Layer height 0.2 mm. Walls: 3 perimeters
//     (= 1.2 mm Wall); the pod's 1.6 mm spring beams print as 4 lines, so
//     check that the slicer fills them solid. Infill 15 %.
//   - Supports: NONE. Brim: only the saddle (5 mm): it stands 82 mm tall on
//     a 1.2 mm edge; slow its outer walls in the upper half. Its two slots'
//     tops are 14 mm bridges; its teeth's inner faces are 45 degrees. The
//     clips' flanges and T-heads widen at 45 degrees.
//     Plug: the seat plate is on the bed.
//     Chamber: rails, stop and top vents on the bed; its floor bridges ~29 mm
//     at the end; the wall over the lid's entry bridges 17 mm between the
//     rails; the floor chamfer prints as a 45-degree slope. Spring: beams,
//     arm and shoe stand on the bed; the ribs lean back ~23 degrees and their
//     windows have pointed tops; the nose's foot bridges 16 mm between ribs;
//     the dovetail's overhangs are 45 degrees and grow from its root.
//     Slot tops are 1.2 mm bridges. The rail beads and the lid's edge grooves
//     have 45-degree (diamond) sections, so they print in any orientation.
//
// Original geometry, written from scratch. Fit numbers (plug diameter, round
// hygrometer pocket) were measured from published PRAKI models; no geometry
// is copied (see praki-dry-box.md, Sources).
// ============================================================================

/* [Output] */
// Hygrometer plug, desiccant pod, sliding lid for its fill port, a 4 mm press-fit test ring, or an installed preview.
Output = "Hygrometer plug"; // [Hygrometer plug,Desiccant pod,Pod spring,Spool saddle,Saddle clips,Sliding lid,Fit ring,Preview]

/* [Lid opening] */
// Outer diameter of the plug: a press fit in the lid's round opening. 56.5 is reported snug in PETG.
Plug_diameter = 56.5; // [50:0.1:64]
// Plug height (how deep it reaches into the opening).
Plug_height = 12; // [4:0.5:30]
// Two notches beside the bezel to lift the hygrometer out.
Removal_notches = true;

/* [Hygrometer] */
Hygrometer = "Round mini 45 (LemonBest B0DZ6L65Y9)"; // ["Round mini 45 (LemonBest B0DZ6L65Y9)","Rectangular mini LCD 48x28.6","Bambu Lab rectangular embedded","Custom"]
// Gap per side around the hygrometer body and bezel. Small, so friction holds it.
Hygrometer_clearance = 0.1; // [0:0.05:0.6]

/* [Custom hygrometer - used when Hygrometer = Custom] */
Custom_shape = "Round"; // [Round,Rectangle]
// Front bezel (the visible face): diameter (Round) or length (Rectangle).
Custom_bezel_length = 45.5; // [10:0.1:100]
// Front bezel width (Rectangle only).
Custom_bezel_width = 28.6; // [10:0.1:100]
// Body behind the bezel: diameter (Round) or length (Rectangle). Smaller than the bezel.
Custom_body_length = 41.8; // [10:0.1:100]
// Body width (Rectangle only).
Custom_body_width = 27; // [10:0.1:100]
// Body depth behind the bezel.
Custom_body_depth = 14; // [3:0.1:40]
// Bezel thickness.
Custom_bezel_thickness = 1.7; // [0.5:0.1:6]

/* [Box and spool - ESTIMATES, measure yours] */
// Inside length of the box (end wall to end wall).
Box_inner_length = 218; // [180:0.5:260]
// Inside width of the box.
Box_inner_width = 86; // [60:0.5:120]
// Radius of the box's vertical inside corners.
Box_corner_radius = 12; // [0:0.5:30]
// Radius of the inside edge between floor and end wall.
Box_floor_radius = 6; // [0:0.5:20]
// Inside height, floor to the underside of the closed lid (sets the saddle).
Box_inner_height = 230; // [180:0.5:280]
/* [Spool shim] */
// Smallest spool the pod must hold still. Most 1 kg spools, plastic or cardboard, measure 197-205 mm.
Spool_min_diameter = 196; // [150:1:260]
// Largest spool the pod must fit.
Spool_max_diameter = 205; // [150:1:260]
// Spool drawn in the Preview (between the two above).
Spool_diameter = 200; // [150:1:260]
// Narrowest spool, outside the flanges (its rims must land on the saddle's ramps).
Spool_min_width = 60; // [40:0.5:80]
// Widest spool, outside the flanges.
Spool_max_width = 70; // [40:0.5:80]
// Spool width drawn in the Preview.
Spool_width = 65; // [40:0.5:80]
// Spring flex left with the smallest spool, so it still presses.
Spring_preload = 1.5; // [0.5:0.5:5]
// Spring beam thickness (4 perimeters). Thicker is stiffer but more stressed.
Spring_thickness = 1.6; // [0.8:0.4:2.4]

/* [Spool saddle - hold-down under the lid] */
// Leaf thickness (3 perimeters). Thicker is stiffer but more stressed.
Saddle_thickness = 1.2; // [0.8:0.4:2]
// Leaf flex left with the smallest, widest spool, so it still presses.
Saddle_preload = 2; // [0.5:0.5:5]
// Slope of the teeth's ramps that hold the spool's rims in place along its axis.
Saddle_ramp_angle = 25; // [15:1:35]

/* [Desiccant pod] */
// Target desiccant volume (silica gel is ~0.7 g/mL). The shim may set a taller pod.
Desiccant_ml = 30; // [15:1:100]
// Gap between the pod and the box side walls.
Pod_wall_gap = 1; // [0:0.5:10]

/* [Fill port - matches the AMS 2 Pro Lattice Dry Pods lid and funnel] */
// Gap between the two rail walls (measured from the Lattice pods: 17.0).
Rail_gap = 17; // [15:0.05:20]
// Rail wall thickness beside the channel.
Rail_wall = 1.5; // [1.2:0.1:3]
// Radius of the bead on each rail wall; the lid's edge grooves ride on it.
Bead_r = 0.9; // [0.5:0.05:1.5]
// Depth of the bead centre below the pod top.
Bead_depth = 1.2; // [0.6:0.05:2]
// Sliding lid thickness (flush with the pod top when closed).
Lid_thickness = 2.4; // [1.6:0.1:4]
// Sliding lid width.
Lid_width = 16.7; // [14:0.05:19]
// Channel length, open end to stop: 42.5 takes the Lattice "Large Lid" flush.
Lid_length = 42.5; // [20:0.5:80]
// The open end's wall stops this far below the pod top, so the lid slides over it.
Open_end_drop = 2.6; // [2:0.1:4]

/* [Walls and vents] */
// Wall thickness: a multiple of the nozzle (3 x 0.4).
Wall = 1.2; // [0.8:0.4:3.2]
// Seat under the hygrometer bezel.
Seat_thickness = 1.2; // [0.6:0.2:3]
// Vent slot width. Keep it under your smallest desiccant bead.
Slot_width = 1.2; // [0.8:0.1:3]
// Centre-to-centre slot spacing.
Slot_pitch = 3.2; // [1.6:0.1:10]
// Smallest desiccant bead you use (for the slot-width test).
Min_bead = 2; // [1:0.5:6]

/* [Hidden] */
$fa = 3;
$fs = 0.4;
eps = 0.01;
nozzle = 0.4;
Spring_E = 2100;   // PETG flexural modulus, MPa (spring stress check)

// ----------------------------------------------------------------------------
// Hygrometer presets
// ----------------------------------------------------------------------------
// [shape, bezel_l, bezel_w, body_l, body_w, body_depth, bezel_t]
// Round: bezel_l/body_l are diameters; *_w repeat them.
// Sources (listings and published models, not calipers):
//  - LemonBest 10-pack, Amazon B0DZ6L65Y9: listed 1.77 in (45 mm). Body and
//    bezel match the round-hygrometer pocket of a published PRAKI holder
//    (41.9 body hole, 45.9 x 1.7 bezel recess). Depth is an ESTIMATE.
//  - Generic rectangular mini LCD: listed 48 x 28.6 x 15.2 mm; embed cutout
//    listed 46 x 27 x 13.5 mm, so bezel = 15.2 - 13.5 = 1.7 mm.
//  - Bambu Lab "Rectangular Embedded Electronic Digital Thermometer
//    Hygrometer": listed 47.5 x 28.5 x 18.5 mm. Body is an ESTIMATE.
HYGROMETERS = [
    ["Round mini 45 (LemonBest B0DZ6L65Y9)", ["Round",     45.5, 45.5, 41.8, 41.8, 14,   1.7]],
    ["Rectangular mini LCD 48x28.6",         ["Rectangle", 48,   28.6, 46,   27,   13.5, 1.7]],
    ["Bambu Lab rectangular embedded",       ["Rectangle", 47.5, 28.5, 45.5, 26.5, 16.5, 2  ]],
];

function hyg_custom() = [Custom_shape,
    Custom_bezel_length, Custom_shape == "Round" ? Custom_bezel_length : Custom_bezel_width,
    Custom_body_length,  Custom_shape == "Round" ? Custom_body_length  : Custom_body_width,
    Custom_body_depth, Custom_bezel_thickness];

function hyg_lookup(name) =
    name == "Custom" ? hyg_custom()
  : let(hit = [for (h = HYGROMETERS) if (h[0] == name) h[1]])
    len(hit) > 0 ? hit[0] : undef;

H = hyg_lookup(Hygrometer);

// ----------------------------------------------------------------------------
// Plug: fit checks and derived sizes
// ----------------------------------------------------------------------------
plug_r = Plug_diameter / 2;
skin_r = plug_r - Wall;                       // inner radius of the press-fit skin

// Radius of the farthest point of a hygrometer outline (corner for a rectangle).
function far(shape, l, w) = shape == "Round" ? l/2 : norm([l/2, w/2]);

// The bezel sits flush in a recess when the recess leaves a full Wall to the
// plug's edge; otherwise it rests on the top face (rectangles in 56.5 mm).
function bezel_flush(h) =
    far(h[0], h[1] + 2*Hygrometer_clearance, h[2] + 2*Hygrometer_clearance) <= skin_r;

// Fit checks for one hygrometer spec. Returns failure strings; empty = fits.
function hyg_failures(h) =
    let(c = Hygrometer_clearance,
        bezel_r = far(h[0], h[1], h[2]),
        body_r  = far(h[0], h[3] + 2*c, h[4] + 2*c),
        ledge   = min(h[1] - h[3], h[2] - h[4]) / 2)
    [ if (bezel_r > plug_r)  "bezel is wider than the plug",
      if (body_r > skin_r)   "body does not pass inside the plug's skin",
      if (ledge < 2*nozzle)  str("seat ledge ", ledge, " < ", 2*nozzle) ];

flush   = bezel_flush(H);
plate_t = (flush ? H[6] : 0) + Seat_thickness;   // seat plate, incl. bezel recess

// ----------------------------------------------------------------------------
// Pod: derived sizes (pod coordinates: X from the pod's end face, Y up)
// ----------------------------------------------------------------------------
// The pod doubles as a spool shim. Its chamber stands against the far end
// wall. In front of it, a shoe carries a 45-degree nose that presses the
// spool's flange rims and holds the spool against the near end wall. The shoe
// rides on a parallelogram spring: two long beams across the box width that
// flex sideways in plan, so their bending stress runs along the printed layers
// (a leaf that bends across the layers would load FDM's weakest bond).
// A 45-degree face touches a spool of radius r (standing on the floor,
// against the near wall) on the line x + y = Box_inner_length - sqrt(2) r,
// at height r (1 - 1/sqrt(2)).
r_min = Spool_min_diameter / 2;
r_max = Spool_max_diameter / 2;
spool_r = Spool_diameter / 2;                        // preview only
function contact_y(r) = r * (1 - 1/sqrt(2));
// Free-state nose face, in pod coordinates: x + y = nose_c. The smallest spool
// flexes the spring by Spring_preload.
nose_c = Box_inner_length - sqrt(2)*r_min + Spring_preload;
// Spring flex (shoe travel toward the chamber) while holding a spool of radius r.
function spring_flex(r) = Spring_preload + sqrt(2)*(r - r_min);
spring_travel = spring_flex(r_max);

// The pod stands Pod_wall_gap off each side wall, and both corners against
// the end wall follow the box's corner radius, grown by that gap.
pod_width = Box_inner_width - 2*Pod_wall_gap;
corner_r  = max(Box_corner_radius - Pod_wall_gap, eps);

// Fill port: a channel between two rails on the chamber's flat top.
// The lid slides in through the Z = 0 face, so the port starts where the
// rounded corner ends: the channel opens through a full-height flat face.
port_w = Rail_gap + 2*Rail_wall;
port_x = corner_r;

// Desiccant chamber: behind and under the port, full width. Its height gives
// Desiccant_ml; the port needs 20 mm. The shoe's nose has its own height.
chamber_d  = port_x + port_w;                             // depth from the end wall
chamber_in = [chamber_d - 2*Wall, pod_width - 2*Wall];    // inside X by Z
port_ceiling = Open_end_drop + 0.4;                       // rail depth below the top
corner_loss  = 2 * (1 - PI/4) * pow(corner_r, 2);         // plan area the two rounded corners remove
// Inside height for Desiccant_ml, less the floor chamfer and rounded corners.
// 16 mm keeps the rails and some depth under the lid.
// Rounded up to whole 0.2 mm layers.
pod_h = ceil(5 * max(16, (Desiccant_ml*1000 + pow(Box_floor_radius, 2)/2 * chamber_in[1])
                         / (chamber_in[0]*chamber_in[1] - corner_loss) + 2*Wall)) / 5;
// The nose face runs from just below the smallest spool's contact to just
// above the largest one's.
nose_h  = contact_y(r_max) + 1.5;
nose_lo = contact_y(r_min) - 2;

// Approximate chamber volume, under the top, over the floor chamfer, less
// the rounded corners.
pod_inner_ml = ((chamber_in[0]*(pod_h - 2*Wall) - pow(Box_floor_radius, 2)/2)
                * chamber_in[1] - corner_loss*(pod_h - 2*Wall)) / 1000;

// Spring layout, plan view (X by Z), free state:
//   chamber front (x = chamber_d) | gap | rear beam | beam_gap | front beam | gap | shoe
// Both beams are clamped to the chamber at the open-end side (Z = 0) and to
// the shoe's arm at the far side. The gaps in front of each moving part are
// the full travel plus 0.5.
spring_gap = spring_travel + 0.5;
beam_gap   = 2.4;                                         // the beams move together
beam_x     = [chamber_d + spring_gap,                     // rear face of each beam
              chamber_d + spring_gap + Spring_thickness + beam_gap];
shoe_x     = beam_x[1] + Spring_thickness + spring_gap;   // rear face of the shoe
// The shoe's floor plate and ribs reach forward under the spool, behind the
// nose line, so the shoe stays stiff across the width.
shoe_depth = 14;
pod_len    = shoe_x + shoe_depth;                         // farthest point, the shoe's front
arm_t      = 2;                                           // shoe arm along the far side
// The spring and shoe are a separate print. Their base slides sideways (along
// Z) onto a horizontal dovetail tongue on the chamber's front wall, near
// Z = 0, and clamps the rear beam; the front beam's root block reaches past
// the rear beam's start. The dovetail holds in X and Y; along Z the socket's
// blind end stops it one way, and in the box the side walls stop it the
// other: both parts span pod_width, so they can shift 2*Pod_wall_gap at most,
// far less than dv_len.
base_w     = 10;                                          // base width along Z
base_gap   = 0.2;                                         // base to chamber front wall
dv_neck    = 6;                                           // tongue height at the wall (the socket's mouth)
dv_flare   = 3;                                           // how much taller the tongue's face is than its neck
dv_depth   = 3;                                           // tongue depth
dv_clear   = 0.2;                                         // socket clearance per side
dv_y       = pod_h/2 + (dv_depth + dv_flare - dv_neck)/2; // bottom of the neck: centres the tongue
dv_end     = 1.6;                                         // socket's blind end (the stop)
dv_len     = base_w - dv_end - dv_clear;                  // tongue length along Z, from Z = 0
root_w     = 3;                                           // front beam's root block along Z
beam_root  = [base_w - root_w, Wall];                     // where each beam's clamp starts
beam_len   = pod_width - arm_t - 1 - base_w;              // free length, both beams
beam_h     = 18;                                          // push scales with it; stress doesn't
rib_knee   = max(pod_h, beam_h) + 0.5;                    // ribs lean back over the beams from here
// Lean of the ribs' rear edge from the knee up to the nose (printed overhang).
rib_lean   = atan(max(0, shoe_x - (nose_c - nose_h - Wall*sqrt(2))) / (nose_h - rib_knee));
// Guided beams (both ends held square): k = 12 E I / L^3 each, peak stress
// 3 E t d / L^2 at both ends of each beam. E for PETG.
spring_rate   = 2 * 12 * Spring_E * beam_h * pow(Spring_thickness, 3) / 12 / pow(beam_len, 3);
spring_stress = 3 * Spring_E * Spring_thickness * spring_travel / pow(beam_len, 2);

echo(str("Hygrometer: ", Hygrometer, " -> ", H, flush ? " (bezel flush)" : " (bezel on top face)"));
echo(str("Pod: ", pod_len, " long x ", nose_h, " tall (chamber ", pod_h, ") x ", pod_width,
         " wide; ~", round(pod_inner_ml), " mL (~", round(pod_inner_ml*0.7), " g silica gel)"));
echo(str("Vents: ", len(top_vents()), " top slots, ", round(top_vent_area()), " mm2 open on top"));
echo(str("Shim: spools ", Spool_min_diameter, "-", Spool_max_diameter, " mm; spring flex ",
         Spring_preload, "-", spring_travel, " mm; push ", spring_rate*Spring_preload, "-",
         spring_rate*spring_travel, " N; peak stress ", spring_stress, " MPa"));

// ----------------------------------------------------------------------------
// 2D helpers
// ----------------------------------------------------------------------------
module hyg_shape(l, w) {
    if (H[0] == "Round") circle(d = l);
    else square([l, w], center = true);
}

// Parallel slots across a 2D region, along X.
module slot_field(region_w, region_l) {
    n = floor((region_w - Slot_width) / Slot_pitch) + 1;
    for (i = [0:n-1])
        translate([-region_l/2, (i - (n-1)/2)*Slot_pitch - Slot_width/2])
            square([region_l, Slot_width]);
}

// ----------------------------------------------------------------------------
// Hygrometer plug (printed face down: Z = 0 is the hygrometer face)
// ----------------------------------------------------------------------------
module plug(height = Plug_height) {
    c = Hygrometer_clearance;
    difference() {
        union() {
            cylinder(r = plug_r, h = plate_t);                          // seat plate
            difference() {                                              // press-fit skin
                cylinder(r = plug_r, h = height);
                translate([0, 0, -eps]) cylinder(r = skin_r, h = height + 2*eps);
            }
        }
        // Body cutout: the body hangs below, open to box air.
        translate([0, 0, -eps]) linear_extrude(plate_t + 2*eps) hyg_shape(H[3] + 2*c, H[4] + 2*c);
        // Bezel recess (flush face) when there is room.
        if (flush) translate([0, 0, -eps]) linear_extrude(H[6] + eps) hyg_shape(H[1] + 2*c, H[2] + 2*c);
        // Lead-in chamfer on the inserted end (printed top).
        translate([0, 0, height - 0.6]) difference() {
            cylinder(r = plug_r + 1, h = 1);
            cylinder(r1 = plug_r, r2 = plug_r - 0.6, h = 0.6 + eps);
        }
        // Lift notches: fingernail slots from the bezel outward, not through the skin.
        if (Removal_notches) for (a = [0, 180]) rotate(a)
            translate([0, -3, -eps])
                cube([skin_r - 0.4, 6, (flush ? H[6] : 0) + 0.8]);
    }
}

// ----------------------------------------------------------------------------
// Desiccant pod. Modelled with its side profile in XY (X from the end face,
// Y up) and its width along Z (Z = 0 is the fill port's open end); printed
// and installed upright via pod_upright().
// ----------------------------------------------------------------------------
// Rounds both vertical edges against the end wall to sit snug in the box's
// corners. inset > 0 gives the same shape shrunk by inset, for the inside of
// the shell.
module plan_clip(inset = 0) {
    r = min(corner_r, pod_width/2 - eps);
    h = max(pod_h, nose_h);
    // Plan view is X (length) by Z (width); extrude it along Y (height).
    rotate([90, 0, 0]) translate([0, 0, -h - 1])
        linear_extrude(h + 2) hull() {
            for (z = [r, pod_width - r]) translate([r, z]) circle(r = max(r - inset, eps));
            translate([pod_len, inset]) square([1, pod_width - 2*inset]);
        }
}

// Chamber side profile, with a 45-degree chamfer on the floor-to-end-face edge:
// it clears the box's inside radius and prints without support.
module chamber_profile() {
    rf = Box_floor_radius;
    polygon([[rf, 0], [chamber_d, 0], [chamber_d, pod_h], [0, pod_h], [0, rf]]);
}

// Fill port, matching the AMS 2 Pro Lattice Dry Pods (measured from its files):
// a channel along Z, open at Z = 0 and stopped at Z = Lid_length.
module port_cuts() translate([port_x, 0, 0]) {
    // Channel the lid slides in, flush with the pod top.
    translate([Rail_wall, pod_h - Lid_thickness, -1])
        cube([Rail_gap, Lid_thickness + 1, Lid_length + 1]);
    // Open end: the wall drops below the lid's underside.
    translate([Rail_wall, pod_h - Open_end_drop, -1])
        cube([Rail_gap, Open_end_drop + 1, Wall + 1 + eps]);
    // Fill opening under the lid, into the pod.
    translate([Rail_wall, pod_h - 5, Wall])
        cube([Rail_gap, 5 - Lid_thickness + eps, Lid_length - Wall]);
}

// Beads on the rail walls; the lid's edge grooves ride on them.
// Diamond section (45-degree faces): fits inside the Lattice lid's round
// grooves and prints without overhang in any orientation.
module port_beads() translate([port_x, 0, 0]) {
    for (x = [Rail_wall, Rail_wall + Rail_gap])
        translate([x, pod_h - Bead_depth, 0]) cylinder(r = Bead_r, h = Lid_length, $fn = 4);
}

// Top vents: slots through the chamber's top wall, along X (so the strands
// between them bridge the chamber the same way the ceiling does), spread
// along Z. Past the port's stop they run the chamber's full depth; alongside
// the port they fill the strip between the end wall and the rear rail. Each
// stops short of the rounded corners and the walls.
top_vent_z0    = Lid_length + Rail_wall + 2;              // past the port's stop strip
function top_vents() = [
    // [x0, x1, z] for each slot
    for (z = [Wall + 2 : Slot_pitch : pod_width - Wall - 2 - Slot_width])
        let(x0 = (z < corner_r || z + Slot_width > pod_width - corner_r) ? corner_r : Wall + 1,
            x1 = z >= top_vent_z0 ? chamber_d - Wall - 1 : port_x - 1)
        // beside the port, stop clear of the stop strip
        if (x1 - x0 >= 4 && (z >= top_vent_z0 || z + Slot_width <= Lid_length - 1)) [x0, x1, z]
];
function top_vent_area() = sum([for (v = top_vents()) (v[1] - v[0]) * Slot_width]);
function sum(v, i = 0) = i >= len(v) ? 0 : v[i] + sum(v, i + 1);
module top_slots() {
    for (v = top_vents())
        translate([v[0], pod_h - Wall - 1, v[2]]) cube([v[1] - v[0], Wall + 2, Slot_width]);
}

// Vertical slots through the chamber's front wall, spread along Z, clear of
// the spring's root blocks. The back wall stands against the box's end wall.
module wall_slots() {
    y0 = Wall + 1;
    y1 = pod_h - port_ceiling - 1;
    z0 = base_w + 1;
    n = floor((pod_width - Wall - 2 - z0 - Slot_width) / Slot_pitch) + 1;
    for (i = [0:n-1])
        translate([chamber_d - Wall - 1, y0, z0 + i*Slot_pitch]) cube([Wall + 2, y1 - y0, Slot_width]);
}

// Port rails, printed upright with no overhang past 45 degrees and no bridge over 40 mm:
//   - front rail: thickens the chamber's front wall;
//   - stop: a strip across the chamber under the top;
//   - rear rail: from the chamber's Z = 0 wall to the stop.
// The chamber prints upside down, so all three stand on the bed.
module port_rails() {
    y0 = pod_h - port_ceiling;
    z1 = Lid_length + Rail_wall;
    // Each reaches 1 mm above the top; chamber() trims them flush.
    translate([chamber_d - Rail_wall, y0, Wall/2]) cube([Rail_wall - Wall/2, port_ceiling + 1, z1 - Wall/2]);
    translate([Wall/2, y0, Lid_length]) cube([chamber_d - Wall, port_ceiling + 1, Rail_wall]);
    translate([port_x, y0, Wall/2]) cube([Rail_wall, port_ceiling + 1, z1 - Wall/2]);
}

// Hollow, slotted chamber with the fill port on top.
module chamber() {
    intersection() {
    // Trim everything flush with the top, so coplanar faces don't leave slivers.
    // (a polygon with pod_h itself: -1 + (pod_h + 1) can miss it by a bit)
    translate([0, 0, -1]) linear_extrude(pod_width + 2)
        polygon([[-1, -1], [chamber_d + dv_depth + 1, -1], [chamber_d + dv_depth + 1, pod_h], [-1, pod_h]]);
    difference() {
        union() {
            difference() {
                intersection() { linear_extrude(pod_width) chamber_profile(); plan_clip(); }
                intersection() {
                    translate([0, 0, Wall]) linear_extrude(pod_width - 2*Wall)
                        offset(delta = -Wall) chamber_profile();
                    plan_clip(Wall);
                }
                wall_slots();
                top_slots();
            }
            port_rails();
            // Horizontal dovetail tongue for the spring's base.
            linear_extrude(dv_len) dovetail_profile();
        }
        port_cuts();
    }
    }
    port_beads();
}

// Shoe: a floor plate with ribs carrying the 45-degree nose plate that
// presses the spool's flange rims, and an arm along the far side that the
// spring beams hold. It holds no desiccant. Drawn in its free state.
rib_pitch = 16;                                   // the nose's bottom edge bridges this
nose_d    = Wall * sqrt(2);                       // horizontal depth of a Wall-thick 45-degree plate
module rib_profile() {
    xt = nose_c - nose_h - nose_d;                // nose plate's rear top corner
    // Front edge: up from the floor, then along the nose line to the top.
    polygon([[shoe_x, 0], [pod_len, 0], [pod_len, nose_c - pod_len], [nose_c - nose_h, nose_h],
             [xt, nose_h], [shoe_x, rib_knee]]);
}
module nose_profile() {
    polygon([[nose_c - nose_h - nose_d, nose_h], [nose_c - nose_h, nose_h],
             [nose_c - nose_lo, nose_lo], [nose_c - nose_lo - nose_d, nose_lo]]);
}
// A rib with its middle cut out, leaving a 3 mm frame. The window's top is
// pointed (the rib's leaning rear edge meets its 45-degree front edge), so it
// needs no bridge.
module rib_frame() {
    difference() {
        rib_profile();
        offset(delta = -3) rib_profile();
    }
}
module shoe() {
    n = ceil((pod_width - Wall) / rib_pitch) + 1;
    for (i = [0:n-1])
        translate([0, 0, i * (pod_width - Wall) / (n - 1)]) linear_extrude(Wall) rib_frame();
    linear_extrude(pod_width) nose_profile();
    // Floor plate: stiffens the shoe across the width.
    translate([shoe_x, 0, 0]) cube([pod_len - shoe_x, Wall, pod_width]);
}

// Spring, plan view (X by Z): root blocks on the chamber's front wall, the two
// beams, tip blocks, and the shoe's arm. Concave corners get 0.8 mm fillets,
// where the bending stress peaks.
// Dovetail tongue, side profile (X by Y), on the chamber's front wall. It is
// lopsided so that each overhang grows out of material already printed:
//   - upper flank: down and out at 45 degrees. The chamber prints upside
//     down, so the flank grows out from its wall; in the upright spring part
//     the socket's ceiling grows out from the solid behind the socket.
//   - lower flank: down and out, steeper (dv_flare more). It faces up in
//     both prints.
// The face is dv_flare taller than the neck, so it locks in X and Y.
// (A symmetric dovetail would start the chamber's lower flank and the
// spring's lip over the socket in mid-air.)
module dovetail_profile() {
    polygon([[chamber_d - eps, dv_y], [chamber_d - eps, dv_y + dv_neck],
             [chamber_d + dv_depth, dv_y + dv_neck - dv_depth],
             [chamber_d + dv_depth, dv_y - dv_depth - dv_flare]]);
}

module spring_plan() {
    t = Spring_thickness;
    offset(r = -0.8) offset(delta = 0.8) {
        // Base: against the chamber's front wall, clamps the rear beam.
        translate([chamber_d + base_gap, 0]) square([beam_x[0] + t - chamber_d - base_gap, base_w]);
        // Front beam's root block, from the base past the rear beam's start.
        translate([beam_x[0] + t - eps, beam_root[1]]) square([beam_x[1] - beam_x[0] + eps, root_w]);
        for (i = [0, 1])
            translate([beam_x[i], beam_root[i]])
                square([t, pod_width - arm_t - beam_root[i] + eps]);
        // Front beam's tip block, from the end of its free length to the arm.
        translate([beam_x[1], beam_root[1] + root_w + beam_len])
            square([t + 2, pod_width - arm_t - (beam_root[1] + root_w + beam_len) + eps]);
        // Arm, from behind the rear beam to the shoe.
        translate([beam_x[0], pod_width - arm_t]) square([shoe_x - beam_x[0] + eps, arm_t]);
    }
}
// The dovetail socket runs along Z: open at Z = 0, blind at dv_len + dv_clear.
// The spring part starts beside the tongue, offset toward +Z, and slides
// toward Z = 0 until the blind end stops it on the tongue's end. To come off
// it must slide back toward +Z by dv_len, but in the box it can shift only
// 2*Pod_wall_gap before the far side wall stops it.
module spring() {
    difference() {
        rotate([90, 0, 0]) translate([0, 0, -beam_h]) linear_extrude(beam_h) spring_plan();
        translate([0, 0, -1]) linear_extrude(dv_len + dv_clear + 1)
            offset(delta = dv_clear) dovetail_profile();
    }
}

// flex: shoe displacement toward the chamber, for the preview (the beams are
// drawn unflexed).
module pod(flex = 0) {
    chamber();
    spring();
    translate([-flex, 0, 0]) shoe();
}

// Model coordinates -> upright (print and installed): (x, y, z) -> (x, z, y).
module pod_upright() rotate([90, 0, 0]) mirror([0, 0, 1]) children();

// Sliding lid, printed flat. Same profile as the Lattice lids, so either fits
// the port. X = 0 is the end at the port's open end.
//   - Edge grooves ride the rail beads.
//   - Sawtooth grip near X = 0: each tooth's steep face points at the open
//     end, so a fingertip dragged toward the open end catches and pulls the
//     lid out. Recessed, so the lid stays flush.
//   - Vent slots behind the grip, narrower than the smallest bead.
lid_groove_r = 0.95;                                     // measured: 0.8 deep, +-0.94 tall
lid_inner_y  = Lid_width/2 - 0.8 - 1.2;                  // keep 1.2 inside the groove roots
grip_len     = 12;                                       // grip from X = 2 to 2 + grip_len
grip_pitch   = 2;
grip_depth   = 0.8;
lid_vent_x0  = 2 + grip_len + 2;
lid_vent_x1  = Lid_length - 2;
lid_vents    = floor((2*lid_inner_y - Slot_width) / Slot_pitch) + 1;

module sliding_lid() {
    t = Lid_thickness;
    difference() {
        translate([0, -Lid_width/2, 0]) cube([Lid_length, Lid_width, t]);
        // Edge grooves.
        for (s = [-1, 1])
            translate([-1, s*(Lid_width/2 + 0.15), t/2])
                rotate([0, 90, 0]) cylinder(r = lid_groove_r, h = Lid_length + 2, $fn = 4);
        // Sawtooth grip: vertical face at each tooth's open-end side, ramp behind it.
        for (i = [0 : grip_len/grip_pitch - 1])
            translate([2 + i*grip_pitch, lid_inner_y, 0]) rotate([90, 0, 0])
                linear_extrude(2*lid_inner_y)
                    // Ramp exits the top just before the next tooth: a 0.1 mm crest
                    // keeps the mesh manifold.
                    polygon([[0, t + 1], [0, t - grip_depth], [grip_pitch, t + 0.05], [grip_pitch, t + 1]]);
        // Vent slots.
        if (lid_vent_x1 - lid_vent_x0 > 4)
            translate([(lid_vent_x0 + lid_vent_x1)/2, 0, -1]) linear_extrude(t + 2)
                slot_field(2*lid_inner_y, lid_vent_x1 - lid_vent_x0);
    }
}

// ----------------------------------------------------------------------------
// Preview: box (ghost), lid opening, plug, spool, pod
// ----------------------------------------------------------------------------
// ----------------------------------------------------------------------------
// Spool saddle: the hold-down under the box lid
// ----------------------------------------------------------------------------
// Box frame: X along the length (the spool against the +X end wall, the pod
// at -X), Y across (0 to sad_w here), depth measured down from the lid's
// underside. The saddle is a leaf along X, as wide as the box, hung from the
// lid by two taped clips. Each clip is a pad (taped to the lid), a short post
// down to a bearing face, and a stem with a T-head through a slot near the
// leaf's end. With the lid closed, the leaf's tips press up on the bearing
// faces (so the spring force goes into the lid in compression, not into the
// tape) and two teeth under the leaf's middle press down on the spool's rims:
// a simply supported beam under a point load. With the lid open, the leaf
// hangs on the T-heads. The posts let the leaf be nearly straight at full
// flex: a deeply bowed leaf would spread its tips ~13 mm as it flattens.
//   - The teeth sit midway between the tips, where the leaf is lowest. That
//     is ahead (-X) of every spool's top, so the rims' slope also pushes the
//     spool into the near end wall; the +X clip's stem, at its slot's end,
//     holds the leaf against the reaction. As the leaf flattens, it keeps
//     its length, so its -X tip slides out along its pad (sad_slide).
//   - Foolproof install: the leaf is symmetric end to end (the teeth's
//     undersides are ridges, not one-way tilts) and the two clips are the
//     same part, pad centred on the stem. Slide each clip to the tip end of
//     its slot, tape it, set the leaf on the spool and close the lid: the
//     pads touch the lid, and bond, before the leaf bends, so each stem is
//     at its slot's tip end with the leaf unflexed. Each slot is long enough
//     for the full slide from there.
//   - Each tooth's underside rises toward the side wall (the ramps):
//     whichever rim is nearer the middle takes the load and is pushed back
//     out, so the spool stays where it is along its axis: moving it means
//     lifting the leaf. (Its sideways push, ~0.47 x the press, is about the
//     floor's friction, so it won't drag an off-centre spool to the middle;
//     set the spool roughly centred.) Nothing joins the teeth
//     but the leaf.
// The leaf bends in its own plane, along the layers: it prints on its side.
opening_x  = Box_inner_length/2 - 43.5;            // lid opening centre, from published models
sad_w      = Box_inner_width - 4;                  // 2 mm from each side wall
sad_c      = sad_w / 2;
sad_t      = Saddle_thickness;
sad_k      = tan(Saddle_ramp_angle);
sad_fl     = 8;                                    // tooth length along X
sad_tape   = 0.2;                                  // tape under a clip pad (3M 300LSE is ~0.17 mm)
clip_p     = 2;                                    // clip pad thickness
clip_w     = 16;                                   // clip pad width (Y)
stem       = [2.4, 4];                             // clip stem section (X, Y)
head_l     = 12;                                   // T-head length across the slot (Y)
slot_w     = 5;                                    // leaf slot width: passes the stem, not the head
function spool_top_x(r) = Box_inner_length/2 - r;
sad_xa     = -Box_inner_length/2 + 12;             // -X tip
sad_xb     = opening_x - Plug_diameter/2 - 15;     // +X tip; its clip's pad stops short of the plug
sad_x0     = (sad_xa + sad_xb) / 2;                // the teeth
sad_a      = sad_x0 - sad_xa;
sad_b      = sad_xb - sad_x0;
sad_L      = sad_xb - sad_xa;
function rim_dx(r) = spool_top_x(r) - sad_x0;      // teeth ahead of the spool's top
// Depth of a spool's rim top under the lid at the teeth, and its slope there.
function rim_depth(r) = Box_inner_height - (r + sqrt(r*r - pow(rim_dx(r), 2)));
function rim_slope(r) = rim_dx(r) / sqrt(r*r - pow(rim_dx(r), 2));
sad_slope  = (rim_slope(r_min) + rim_slope(r_max)) / 2;   // the teeth's undersides match it
sad_yin    = Spool_min_width/2 - 1;                // the ramps start here (from the centre)
// Depth of the teeth's lowest line when a spool (r, w) is in: its rims, at
// w/2, touch the ramps.
function foot_depth(r, w) = rim_depth(r) + sad_k*(w/2 - sad_yin);
// Leaf centre to the teeth's lowest line. The teeth hang 8 mm below the
// leaf past what the widest spool's ramps need: between the teeth and the
// spool's top the rims rise faster than the near-straight leaf does.
sad_foot_h = sad_k*(Spool_max_width/2 - sad_yin) + sad_t/2 + 8;
sad_free   = foot_depth(r_min, Spool_max_width) + Saddle_preload;     // free depth of that line
function saddle_flex(r, w) = sad_free - foot_depth(r, w);
sad_travel = saddle_flex(r_max, Spool_min_width);
sad_lo     = 3;                                    // leaf sag left at full flex
sad_amp0   = sad_travel + sad_lo;                  // free sag
sad_e      = sad_free - sad_foot_h - sad_amp0;     // leaf centre depth at its tips (on the posts)
clip_post  = sad_e - sad_t/2;                      // depth of the posts' bearing faces
// Leaf centreline. Loading by flex subtracts flex times the point-load curve
// sad_f, so the stress is beam theory's: sigma = 3 E t flex / (2 a b). The
// rest of the free shape (sad_s) is chosen so the leaf's ends lie level at
// full flex and tilt down toward the middle below it: the tips, not the
// pads' inner edges, always carry the load.
function sad_f(x) = x <= sad_x0
    ? let(s = x - sad_xa) s*(sad_L*sad_L - sad_b*sad_b - s*s) / (sad_a*(sad_L*sad_L - sad_b*sad_b - sad_a*sad_a))
    : let(s = sad_xb - x) s*(sad_L*sad_L - sad_a*sad_a - s*s) / (sad_b*(sad_L*sad_L - sad_a*sad_a - sad_b*sad_b));
function sad_s(x) = pow(sin(180 * (x - sad_xa) / sad_L), 2);
function sad_depth(x, flex) = sad_e + (sad_amp0 - sad_travel)*sad_s(x) + (sad_travel - flex)*sad_f(x);
// The teeth sit midway, so the leaf is symmetric and either end can face the pod.
function saddle_stress(flex) = 3 * Spring_E * sad_t * flex / (2 * sad_a * sad_b);
function saddle_force(flex) = 3 * Spring_E * (sad_w * pow(sad_t, 3) / 12) * sad_L * flex / pow(sad_a * sad_b, 2);
// Arc length of the drawn centreline. The real leaf keeps its length, so as
// it flattens its tips spread: the -X tip slides out by the difference.
function sum(v, i = 0) = i >= len(v) ? 0 : v[i] + sum(v, i + 1);
function sad_arc(flex) = let(n = 64, p = [for (i = [0:n]) let(x = sad_xa + sad_L*i/n) [x, sad_depth(x, flex)]])
    sum([for (i = [0:n-1]) norm(p[i+1] - p[i])]);
// The clips bond with the leaf unflexed; from there the -X tip slides out
// by up to sad_slide.
function sad_slide_at(flex) = sad_arc(0) - sad_arc(flex);
sad_slide  = sad_slide_at(sad_travel);
// Slots (the same at both ends): from 2.5 mm in from the tip, long enough to
// pass a T-head turned 90 degrees and for the full slide. Stems start at the
// tip end of their slots.
slot_l     = max(head_l + 1.8, sad_slide + stem[0] + 1.2);
stem_in    = 2.5 + 0.3 + stem[0]/2;                    // tip to stem centre, as installed
sad_slots  = [[sad_xa + 2.5, slot_l], [sad_xb - 2.5 - slot_l, slot_l]];
// The T-head hangs this deep, just under the leaf at every installed flex.
sad_junction = max([for (f = [0, saddle_flex(r_min, Spool_max_width), sad_travel]) for (sl = sad_slots)
                    for (i = [0:10]) let(x = sl[0] + sl[1]*i/10) sad_depth(x, f) + sad_t/2]) + 0.6;
// Clip pad: centred on the stem, reaching past the tip by its slide + 3 mm
// either way, so the clip has no front or back.
clip_d     = stem_in + sad_slide + 3;
// Where the clips sit, in the box frame: the +X stem at its slot's tip end;
// the -X stem where it bonded, which the leaf as drawn (tips at sad_xa,
// sad_xb) has moved past by the slide.
function clip_xs(flex) = [sad_xa + stem_in + sad_slide_at(flex), sad_xb - stem_in];

// A chain of hulled circles through pts, d thick.
module polyline(pts, d) {
    for (i = [0 : len(pts) - 2])
        hull() { translate(pts[i]) circle(d = d, $fn = 16); translate(pts[i+1]) circle(d = d, $fn = 16); }
}
// Leaf side profile (X by Z, Z = -depth).
module leaf_profile(flex) {
    n = 24;
    xs = concat([for (i = [0:n]) sad_xa + sad_a*i/n], [for (i = [1:n]) sad_x0 + sad_b*i/n]);
    polyline([for (x = xs) [x, -sad_depth(x, flex)]], sad_t / cos(180/16));
}
// The two teeth, end view (Y by Z): each from its ramp up to well above the
// leaf, its inner face at 45 degrees so it prints out from the leaf.
module teeth_profile(flex, hi) {
    bot  = sad_free - flex;                        // lowest line, at |Y - c| = sad_yin
    edge = bot - sad_k*(sad_c - sad_yin);          // at the leaf's edges
    for (m = [0, 1]) mirror([m, 0]) translate([-sad_c, 0])   // mirror about Y = sad_c
        polygon([[sad_c + sad_yin - (bot - hi), -hi], [sad_w, -hi], [sad_w, -edge], [sad_c + sad_yin, -bot]]);
}
module teeth(flex) {
    hi = sad_depth(sad_x0, flex) - 10;
    x0 = sad_x0 - sad_fl/2;
    intersection() {
        // Under the leaf's top surface, so nothing pokes through it.
        translate([0, sad_w + 1, 0]) rotate([90, 0, 0]) linear_extrude(sad_w + 2)
            polygon(concat([for (i = [0:16]) let(x = x0 - 1 + (sad_fl + 2)*i/16) [x, -(sad_depth(x, flex) - sad_t/2)]],
                           [[x0 + sad_fl + 1, -200], [x0 - 1, -200]]));
        // Undersides are ridges along Y, sloping up both ways at the rims'
        // slope: the rims take the half facing the spool's top, whichever
        // way round the leaf is.
        for (sl = [sad_slope, -sad_slope])
            multmatrix([[1, 0, 0, 0], [0, 1, 0, 0], [sl, 0, 1, -sl*sad_x0], [0, 0, 0, 1]])
                translate([x0, sad_c, 0]) rotate([90, 0, 90]) linear_extrude(sad_fl) teeth_profile(flex, hi);
    }
}
// The leaf in the box frame: Y from 0 to sad_w, Z = 0 at the lid.
module saddle(flex = 0) {
    difference() {
        translate([0, sad_w, 0]) rotate([90, 0, 0]) linear_extrude(sad_w) leaf_profile(flex);
        for (sl = sad_slots) translate([sl[0], sad_c - slot_w/2, -60]) cube([sl[1], slot_w, 70]);
    }
    teeth(flex);
}
// A clip in the box frame (pad up against the lid): pad, a 2 mm web down to a
// bearing flange whose 45-degree gussets widen it to 10 mm, then the stem
// and the T-head, which flares across Y at 45 degrees. All of it prints
// pad-down without support.
module clip(stem_x) {
    pad = [stem_x - clip_d, stem_x + clip_d];
    y0 = sad_c - stem[1]/2;
    j = sad_junction;
    l = pad[1] - pad[0];
    translate([pad[0], sad_c - clip_w/2, -sad_tape - clip_p]) cube([l, clip_w, clip_p]);
    translate([pad[0], sad_c - 1, -clip_post]) cube([l, 2, clip_post - sad_tape - clip_p + eps]);
    hull() {
        translate([pad[0], sad_c - 5, -clip_post]) cube([l, 10, 1.6]);
        translate([pad[0], sad_c - 1, -clip_post + 1.6 + 4]) cube([l, 2, eps]);
    }
    translate([stem_x - stem[0]/2, y0, -j]) cube([stem[0], stem[1], j - clip_post + eps]);
    hull() {
        translate([stem_x - stem[0]/2, y0, -j]) cube([stem[0], stem[1], eps]);
        translate([stem_x - stem[0]/2, sad_c - head_l/2, -j - (head_l - stem[1])/2]) cube([stem[0], head_l, eps]);
    }
    translate([stem_x - stem[0]/2, sad_c - head_l/2, -j - (head_l - stem[1])/2 - 0.8])
        cube([stem[0], head_l, 0.8 + eps]);
}
module clips(flex) {
    for (x = clip_xs(flex)) clip(x);
}

module preview() {
    box_h = Box_inner_height;
    // Box interior (ghost), centred, floor at Z = 0, X along the length.
    %difference() {
        translate([-Box_inner_length/2 - 2, -Box_inner_width/2 - 2, -2])
            cube([Box_inner_length + 4, Box_inner_width + 4, box_h + 2]);
        translate([-Box_inner_length/2, -Box_inner_width/2, 0])
            cube([Box_inner_length, Box_inner_width, box_h + 1]);
    }
    // Spool (ghost), held against the near (+X) end wall by the pod.
    %translate([Box_inner_length/2 - spool_r, 0, spool_r]) rotate([90, 0, 0])
        cylinder(r = spool_r, h = Spool_width, center = true);
    // Saddle on the spool's rims, flexed by the closed lid.
    color("teal") translate([0, -sad_w/2, box_h]) {
        saddle(saddle_flex(spool_r, Spool_width));
        clips(saddle_flex(spool_r, Spool_width));
    }
    // Plug, flipped face up, top flush with the lid.
    translate([opening_x, 0, box_h]) mirror([0, 0, 1]) plug();
    // Pod at the far end, upright, its port's open end toward the -Y wall,
    // its shoe pushed back by the spool (the spring beams are drawn unflexed).
    translate([-Box_inner_length/2, -Box_inner_width/2 + Pod_wall_gap, 0])
        pod_upright() {
            pod(spring_flex(spool_r));
            // Lid in the port: lid X -> pod Z, lid Y -> pod X, lid Z -> pod Y.
            color("orange") multmatrix([[0, 1, 0, port_x + Rail_wall + Rail_gap/2],
                                        [0, 0, 1, pod_h - Lid_thickness],
                                        [1, 0, 0, 0],
                                        [0, 0, 0, 1]]) sliding_lid();
        }
}

// ----------------------------------------------------------------------------
// Dispatch
// ----------------------------------------------------------------------------
assert(H != undef, str("Unknown Hygrometer preset: ", Hygrometer));
_fit = hyg_failures(H);
assert(len(_fit) == 0, str(Hygrometer, " does not fit the plug: ", _fit));
assert(Spool_min_diameter <= Spool_diameter && Spool_diameter <= Spool_max_diameter,
       "Spool_diameter must lie between Spool_min_diameter and Spool_max_diameter");
assert(pod_len >= nose_c - nose_lo && rib_lean <= 45 && nose_c - nose_h - nose_d - spring_travel >= chamber_d + 0.5,
       "No room for the spring and shoe in front of the chamber: check the spool sizes and Box_inner_length");
assert(Spool_min_width <= Spool_width && Spool_width <= Spool_max_width,
       "Spool_width must lie between Spool_min_width and Spool_max_width");
assert(sad_a > 20 && clip_post >= sad_tape + clip_p + 5 && Spool_max_width/2 <= sad_w/2 - 2,
       "No room for the spool saddle: check Box_inner_height, Box_inner_length, the spool sizes and Plug_diameter");
assert(dv_len >= 2*Pod_wall_gap + 3,
       "Pod_wall_gap too large: the box's side play could slide the spring part off its dovetail");

if (Output == "Hygrometer plug")   plug();
// The chamber prints upside down (top on the bed); the spring and shoe upright.
else if (Output == "Desiccant pod") translate([0, pod_width, pod_h]) rotate([180, 0, 0]) pod_upright() chamber();
else if (Output == "Pod spring")    translate([-chamber_d, 0, 0]) pod_upright() { spring(); shoe(); }
// The saddle prints on its side (its width up), so the leaf bends along the layers.
else if (Output == "Spool saddle")  translate([-sad_xa + 1, 0, 0]) rotate([90, 0, 0]) saddle(0);
// The two clips (the same part) print pad-down, side by side.
else if (Output == "Saddle clips")  mirror([0, 0, 1]) translate([0, 0, sad_tape])
    for (i = [0, 1]) translate([clip_d, -sad_c + clip_w/2 + i*(clip_w + 5), 0]) clip(0);
else if (Output == "Sliding lid")   sliding_lid();
else if (Output == "Fit ring")      plug(height = min(4, Plug_height)) ;
else if (Output == "Preview")       preview();
