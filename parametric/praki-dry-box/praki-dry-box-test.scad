// Tests for praki-dry-box.scad
// Run: openscad -o /tmp/x.stl praki-dry-box-test.scad
// Non-zero exit = a test failed (assert aborts on the first failure).

include <praki-dry-box.scad>

Output = "None"; // skip the model's geometry; a marker cube is emitted below

// --- Test A: walls are printable: >= 2 nozzle widths, a multiple of the nozzle ---
echo(str("A: Wall=", Wall, " nozzle=", nozzle));
assert(Wall >= 2*nozzle && abs(Wall/nozzle - round(Wall/nozzle)) < 1e-6,
       str("A FAIL: Wall ", Wall, " is not a >= 2x multiple of ", nozzle));

// --- Test B: the selected hygrometer fits the plug ---
_f = hyg_failures(H);
echo(str("B: ", Hygrometer, " failures=", _f, " flush=", flush));
assert(len(_f) == 0, str("B FAIL: ", Hygrometer, ": ", _f));

// --- Test C: every preset fits the default plug ---
for (p = HYGROMETERS) {
    _pf = hyg_failures(p[1]);
    echo(str("C: ", p[0], " failures=", _pf, " flush=", bezel_flush(p[1])));
    assert(len(_pf) == 0, str("C FAIL: preset ", p[0], ": ", _pf));
}

// --- Test D: the plug holds no desiccant: its sensor side is open ---
// The plug is a seat plate plus a skin; nothing closes the end below the body.
// Guard the shape: the skin is the only solid below the plate.
echo(str("D: plate_t=", plate_t, " Plug_height=", Plug_height));
assert(Plug_height > plate_t, "D FAIL: plug is only a plate, no press-fit skin");

// --- Test E: the round preset sits flush (its bezel recess leaves a full wall) ---
_round = hyg_lookup("Round mini 45 (LemonBest B0DZ6L65Y9)");
echo(str("E: round bezel flush=", bezel_flush(_round)));
assert(bezel_flush(_round), "E FAIL: round hygrometer no longer sits flush");

// --- Test F: pod slots hold the desiccant and are printable ---
echo(str("F: Slot_width=", Slot_width, " min printable=", 2*nozzle, " Min_bead=", Min_bead));
assert(Slot_width >= 2*nozzle && Slot_width < Min_bead,
       str("F FAIL: Slot_width ", Slot_width, " not in [", 2*nozzle, ", ", Min_bead, ")"));

// --- Test G: ribs between slots are printable ---
_rib = Slot_pitch - Slot_width;
echo(str("G: rib=", _rib, " min=", 2*nozzle));
assert(_rib >= 2*nozzle, str("G FAIL: rib ", _rib, " < ", 2*nozzle));

// --- Test H: the spring holds every spool in the range, and nothing collides ---
// The smallest spool flexes it Spring_preload; the largest, spring_travel. The
// gaps in front of the moving beam tips and the shoe exceed the full travel.
echo(str("H: flex ", spring_flex(r_min), "..", spring_flex(r_max), ", gaps ", spring_gap,
         ", push ", spring_rate*spring_flex(r_min), "..", spring_rate*spring_travel, " N"));
assert(abs(spring_flex(r_min) - Spring_preload) < 1e-6, "H FAIL: smallest spool rattles");
assert(spring_gap > spring_travel, "H FAIL: the shoe or a beam tip hits the chamber at full flex");
assert(spring_rate*Spring_preload >= 1, "H FAIL: under 1 N on the smallest spool");

// --- Test I: the pod fits the far half of the box ---
echo(str("I: pod ", pod_len, " of ", Box_inner_length/2, "; width ", pod_width, " of ", Box_inner_width));
assert(pod_len < Box_inner_length/2 && pod_width < Box_inner_width,
       "I FAIL: pod is bigger than half the box");

// --- Test J: the chamber holds what was asked for, and not much more ---
echo(str("J: chamber ", pod_inner_ml, " mL, target ", Desiccant_ml));
assert(pod_inner_ml >= Desiccant_ml - 0.01 && pod_inner_ml <= 1.5*Desiccant_ml,
       str("J FAIL: ", pod_inner_ml, " mL is not 1-1.5x the ", Desiccant_ml, " mL target"));

// --- Test K: the spring survives full flex in PETG ---
// The beams bend in plan, so the stress runs along the printed layers. Peak
// guided-beam stress at full travel stays at or under 20 MPa, about 40 % of
// PETG's ~50 MPa yield, leaving margin for the fillets and long-term creep.
// (A 2D beam model of this layout gave 16.6 MPa against 16.2 from the formula.)
echo(str("K: peak stress ", spring_stress, " MPa at ", spring_travel, " mm; beams ",
         Spring_thickness, " x ", beam_h, ", ", beam_len, " long"));
assert(spring_stress <= 20, str("K FAIL: spring stress ", spring_stress, " MPa"));
assert(Spring_thickness >= 2*nozzle, "K FAIL: spring beams thinner than 2 perimeters");

// --- Test L: the nose face takes every contact, and only the shoe reaches the spool ---
// The chamber and beams stay behind the nose line even at full flex; the shoe
// moves with the nose.
_fixed = max(chamber_d + pod_h, beam_x[1] + Spring_thickness + beam_h);
echo(str("L: contacts at y ", contact_y(r_min), "..", contact_y(r_max), ", nose ", nose_lo, "..", nose_h,
         "; fixed parts reach x+y ", _fixed, " < ", nose_c - spring_travel));
assert(contact_y(r_min) >= nose_lo + 1 && contact_y(r_max) <= nose_h - 0.5,
       "L FAIL: a spool touches off the nose face");
assert(_fixed <= nose_c - spring_travel - 2, "L FAIL: the chamber or beams reach the spool");
// The ribs lean back from above the chamber and beams to reach the nose;
// at full flex they stay clear of the chamber.
echo(str("L: rib lean ", rib_lean, " deg; nose rear at full flex ", nose_c - nose_h - nose_d - spring_travel,
         " vs chamber front ", chamber_d, "; rib knee ", rib_knee, " over beams ", beam_h));
assert(rib_lean <= 45, "L FAIL: shoe ribs overhang more than 45 degrees");
assert(nose_c - nose_h - nose_d - spring_travel >= chamber_d + 0.5, "L FAIL: shoe hits the chamber");
assert(rib_knee >= max(pod_h, beam_h) + 0.5, "L FAIL: ribs lean over the chamber or beams");
assert(pod_len >= nose_c - nose_lo, "L FAIL: the shoe's front stops short of the nose's foot");

// --- Test M: the Lattice funnel's outlet lands over the fill opening ---
// Measured: funnel tab 55 long, outlet 19 long centred 11.5 from its leading
// end, so with the tab against the stop the outlet spans Lid_length-21..-2.
_out0 = Lid_length - 21; _out1 = Lid_length - 2;
echo(str("M: funnel outlet z ", _out0, "..", _out1, " opening z ", Wall, "..", Lid_length));
assert(_out0 >= Wall, "M FAIL: funnel outlet overhangs the open-end wall");

// --- Test N: both end-wall corners sit snug in the box's corners ---
// Each is the box's corner radius grown by the side gap, and the port starts
// where the rounding ends, so the lid's channel opens through a flat face.
echo(str("N: corner_r=", corner_r, " (box ", Box_corner_radius, " - gap ", Pod_wall_gap,
         "), port starts at x=", port_x));
assert(abs(corner_r - (Box_corner_radius - Pod_wall_gap)) < 1e-6, "N FAIL: corners don't follow the box");
assert(port_x >= corner_r, "N FAIL: the rounded corner cuts into the lid's channel");

// --- Test O: the lid slides in the rails, captured by the beads ---
// Lattice: channel 17.0, lid 16.7 (0.15 per side). Bead tips sit 7.6 from the
// centre line, the lid's groove roots 7.55: 0.05 clearance, and each bead sits
// 0.75 deep in its 0.8 groove, which holds the lid down.
_side_gap   = (Rail_gap - Lid_width) / 2;
_root_gap   = (Rail_gap/2 - Bead_r) - (Lid_width/2 - 0.8);   // bead tip to groove root
_engagement = Bead_r - _side_gap;                           // bead depth inside the groove
echo(str("O: side gap=", _side_gap, " tip-to-root gap=", _root_gap, " engagement=", _engagement));
assert(_side_gap > 0 && _side_gap < 0.5, "O FAIL: lid too loose or too tight across the channel");
assert(_root_gap >= 0 && _root_gap < 0.3, "O FAIL: beads bind in the lid grooves or rattle");
assert(_engagement >= 0.4, "O FAIL: beads barely reach into the lid grooves");

// --- Test P: the chamber is tall enough for the port ---
// The rails reach port_ceiling below the top; leave at least that again of
// chamber under them.
echo(str("P: pod_h=", pod_h, " (min ", 2*port_ceiling + 2*Wall, ")"));
assert(pod_h >= 2*port_ceiling + 2*Wall, "P FAIL: chamber too short for the fill port");

// --- Test Q: the sliding lid has vents and a grip that leaves it printable ---
echo(str("Q: lid vents=", lid_vents, " vent length=", lid_vent_x1 - lid_vent_x0,
         " lid under grip=", Lid_thickness - grip_depth));
assert(lid_vents >= 1 && lid_vent_x1 - lid_vent_x0 > 4, "Q FAIL: no room for lid vents");
assert(Lid_thickness - grip_depth >= 2*nozzle, "Q FAIL: grip leaves the lid too thin");
assert(lid_inner_y > Slot_width, "Q FAIL: vents run into the edge grooves");

// --- Test R: the two beams are a true parallelogram ---
// Equal free lengths keep the shoe from yawing as it moves.
_len0 = pod_width - arm_t - 1 - (beam_root[0] + root_w);
echo(str("R: beam free lengths ", _len0, " and ", beam_len, "; root clearance ",
         beam_root[0] - (beam_root[1] + root_w)));
assert(abs(_len0 - beam_len) < 1e-6, "R FAIL: unequal beams");
assert(beam_root[0] - (beam_root[1] + root_w) >= 0.8, "R FAIL: root blocks overlap");

// --- Test S: the chamber's top is vented, clear of the port and the corners ---
// Slots beside the rail block stop before it; none cut into a rounded corner.
_tv = top_vents();
_bad = [for (v = _tv) if ((v[2] < top_vent_z0 && v[1] > port_x - 1 + 1e-6)
                          || ((v[2] < corner_r || v[2] + Slot_width > pod_width - corner_r) && v[0] < corner_r)) v];
echo(str("S: ", len(_tv), " top vents, ", top_vent_area(), " mm2; conflicts ", _bad));
assert(len(_tv) >= 10 && top_vent_area() >= 200, "S FAIL: too little vent area on top");
assert(len(_bad) == 0, str("S FAIL: top vents cut the port or a corner: ", _bad));

// --- Test T: the horizontal dovetail holds the spring part ---
// The tongue fits the chamber's front wall, the socket's walls and blind end
// (the stop) print, the flanks overhang no more than 45 degrees, the tongue
// outlasts the sideways play the box's side walls allow, and the front-wall
// slots stay clear of it.
_base_d   = beam_x[0] + Spring_thickness - chamber_d - base_gap;
_dv_lo    = dv_y - dv_depth - dv_flare;               // tongue's lowest point (its face)
_dv_hi    = dv_y + dv_neck;                           // tongue's highest point (its neck)
echo(str("T: tongue y ", _dv_lo, "..", _dv_hi, " of ", pod_h, ", length ", dv_len,
         " vs side play ", 2*Pod_wall_gap, "; socket walls ", _dv_lo - dv_clear, " / ", beam_h - _dv_hi - dv_clear,
         ", blind end ", base_w - dv_len - dv_clear, ", depth ", dv_depth + dv_clear - base_gap, " of base ", _base_d));
assert(dv_flare > 0, "T FAIL: not a dovetail");
// The upper flank drops dv_depth over dv_depth: 45 degrees, growing from the
// root in both prints (checked by construction in dovetail_profile()).
assert(dv_neck - dv_depth >= 2*nozzle, "T FAIL: tongue face too thin at its top");
assert(_dv_lo >= 1 && _dv_hi <= pod_h, "T FAIL: tongue doesn't fit the chamber's front wall");
assert(_dv_lo - dv_clear >= 2*nozzle && beam_h - _dv_hi - dv_clear >= 2*nozzle, "T FAIL: socket walls too thin");
assert(base_w - dv_len - dv_clear >= 2*nozzle - 1e-6, "T FAIL: socket's blind end (the stop) too thin");
assert(dv_depth + dv_clear - base_gap <= _base_d - 2, "T FAIL: socket breaks through the base");
assert(dv_len >= 2*Pod_wall_gap + 3, "T FAIL: the box's side play could slide the spring part off");
assert(base_w + 1 > dv_len, "T FAIL: front-wall slots cut the tongue");

cube(0.1); // non-empty output so the STL export succeeds
