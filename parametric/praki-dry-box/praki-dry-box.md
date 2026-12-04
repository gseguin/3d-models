# PRAKI Dry Box: Design Contract

> Read this before changing `praki-dry-box.scad`. The code says *what*; this says *why*.

## Purpose

Filament **storage** in a PRAKI 4L cereal container, with the stock lid and seal kept. Feeding filament out of the box is out of scope. The kit has two parts:

- A hygrometer plug that press-fits into the lid's round opening.
- A separate desiccant pod on the floor at the far end, which is also the spool shim.
- A spool saddle: a leaf spring hung from the lid by two taped clips, holding the spool down and centring it along its axis.

## Status and sources

Nothing has been printed yet. The fit numbers come from published PRAKI models. I downloaded their files and measured them; their geometry is not copied.

| Fact | Value | Source |
|---|---|---|
| Lid opening press fit | Ø56.5 PETG, "very snug" | David Pelkey, Printables 1840188 (CC BY-NC-SA), measured from its STL |
| Lid opening, other fits | Ø56 friction disc; Ø60 plug "with the gasket in place" | Drkmirror, Printables 405072 (public domain); Protius, Printables 1515397 (CC BY-NC) |
| Round hygrometer pocket | Ø41.9 body hole, Ø45.9 × 1.7 bezel recess | Pelkey 1840188, measured |
| Box inside | 217.8 × 86 mm | empunkt/Vincent upside-down dry box frame, Printables 1372955 (CC BY-NC-SA), measured |
| Opening position | centred across the width, about 43.5 mm from one end wall | same frame |
| 1 kg spool sizes | 197–205 mm outer diameter (nominal 200), 55–75 mm wide; no standard; Bambu Lab 200 × 68 | 3dprintingbasics.com 1 kg spool guide; atomicfilament.com spool sizes |
| Fill port (rails, lid, funnel) | channel 17.0; R0.9 beads 1.2 below the top; lid 16.7 × 2.4, edge grooves R0.95 centred 0.15 outside the edge; Large Lid 42.5 long; open-end wall 2.6 below the top; funnel tab 55 long with a 13 × 19 outlet centred 11.5 from its leading end | dedge, AMS 2 Pro Lattice Dry Pods (MakerWorld 2320073), measured from the user's downloaded files |

Still **estimates**: `Box_corner_radius`, `Box_floor_radius`, `Box_inner_height` (230 mm), the hygrometer depths, and both springs' stiffness (beam theory with PETG's modulus).

## Hard constraints

1. **The hygrometer and the desiccant never share air.** The plug holds no desiccant, and its bottom is open to box air. The pod sits at the far end of the box. An earlier one-piece cup with the hygrometer over the desiccant read biased-low RH, and that design was dropped.
2. **The stock lid stays intact.** The plug press-fits into the existing opening, and the original flip cap still seals over it. Don't add a flange or anything above the plug's top face that would stop the cap closing.
3. **The pod shims every standard 1 kg spool** (user request), plastic or cardboard, from `Spool_min_diameter` to `Spool_max_diameter`. The spool stands on the floor against the near end wall; the chamber stands against the far one. The shoe's 45° nose, free-state line x + y = `nose_c`, touches a spool of radius r at height r(1 − 1/√2), with the spring flexed `spring_flex(r)`: `Spring_preload` for the smallest spool, `spring_travel` for the largest. Every gap a moving part closes exceeds the full travel (Test H). Every contact lands on the nose face, and the chamber and beams stay behind the nose line at full flex (Test L).
4. **Support-free in print orientation** (user request: no supports, least filament). The plug prints face-down, with the seat plate on the bed and the skin rising from it. The lid prints flat. The pod is two prints joined by a dovetail (constraint 10):
   - The chamber prints upside down. Its rails, stop strip and top vents stand on the bed; its floor bridges about 29 mm at the end; the wall over the lid's entry bridges 17 mm between the rails; the floor chamfer prints as a 45° slope.
   - The spring part prints upright. Its beams, arm and shoe floor plate and ribs stand on the bed. The rib windows have pointed tops, the ribs lean back about 23°, and the nose's foot bridges 16 mm between ribs.
   - The saddle's leaf prints on its side (its width, 82 mm, up), so it bends along the layers. Its teeth's inner faces are 45°, their ramps 25° from vertical, and its two slots' tops are 13.8 mm bridges. It is a tall thin wall, so it gets a brim. The clips print pad-down; their bearing flanges and T-heads widen at 45°.
   - The rail beads and the lid's edge grooves have diamond (45°) sections instead of round ones. The diamond bead sits inside the Lattice lid's round groove, so the user's Lattice lid and funnel still fit.
5. **Pod slot width is ≥ 2n and below the smallest bead** (Test F).
6. **The fill port takes the Lattice Large Lid and Funnel the user already printed.** Keep `Rail_gap`, `Bead_r`, `Bead_depth`, `Lid_*` and `Open_end_drop` at the measured values (Test O checks the fit, Test M the funnel outlet). The port sits on the chamber's flat top, `port_w` deep, and needs `pod_h` of at least twice the rail depth plus walls (Test P).
7. **Both corners against the end wall sit snug in the box's corners** (user request). Each follows the box's corner radius, less the side gap (`corner_r`). The lid slides in through the Z = 0 face, so the port starts `port_x = corner_r` off the end wall, where that face is flat for the full height. The chamber reaches from the end wall to the port's front (Test N).
8. **The desiccant charge is sized to the box, not to the space** (user request). The chamber's height is solved for `Desiccant_ml` (30 mL by default, about 21 g, giving a 16 mm chamber), with a floor of twice the rail depth plus walls (Tests J, P). The spring beams (18 mm) and the shoe's nose have their own heights.
9. **The spring survives full flex in PETG** (user request). It bends only in plan, so its stress runs along the printed layers, never across them. Peak stress at full travel stays at or under 20 MPa, about 40 % of PETG's yield (Test K). The default layout peaks at 15 MPa, and about 8 MPa with a 200 mm spool. The two beams have equal free lengths, so the shoe translates without yawing (Test R).
10. **The spring part joins the chamber by a horizontal dovetail, held in place by the box's side walls** (user request: it must not come apart however the box is moved or turned, even with no spool in the box). A tongue on the chamber's front wall runs along Z from Z = 0 for `dv_len` (8.2 mm), at mid-height. It slides into a socket in the spring's base, which also clamps the rear beam. The socket is open at Z = 0 and blind at the other end (the stop, 1.6 mm). The dovetail holds in X and Y. Along Z, the parts can only separate by sliding `dv_len`, but both span `pod_width`, so the side walls allow at most `2*Pod_wall_gap` (2 mm) of relative play. The profile is lopsided so that every overhang grows out of material already printed. The upper flank drops at 45° toward the spring part: the upside-down chamber prints it growing out from its wall, and the upright spring part prints the socket ceiling growing out from the solid behind the socket. The lower flank drops `dv_flare` (3 mm) more, and it faces up in both prints. The tongue's face is `dv_flare` taller than its neck, so it locks in X and Y. A symmetric 45° dovetail was rejected: its faces pass a face-angle check, but in print the chamber's lower flank and the spring's lip over the socket each start in mid-air, so slicers support them. Clearance 0.2 mm per side (Test T; the model asserts the play margin too). Rejected first: a vertical dovetail with a bottom stop (the chamber could ride up off the tongue), then a vertical one with a top stop. The top stop relied on the spool pressing the spring down, so the parts could still slide apart in an empty box, and its roof was a 6 mm bridge.

11. **The saddle holds the spool down and keeps it centred, hung from the lid** (user request: no room for the spool to jiggle, and no loose part when the lid is open). A PETG leaf, 1.2 mm thick and as wide as the box, hangs from two clips taped under the lid. With the lid closed, its tips press up on the clips' bearing faces, so the spring force goes into the lid in compression and the tape only carries the leaf's weight when the lid is open. Two teeth midway between the tips press on the spool's rims: a simply supported beam under a point load, σ = 3Etδ/(2ab).
    - The leaf flexes from `Saddle_preload` (smallest, widest spool) to `sad_travel` (largest, narrowest). At most 20 MPa and at least 1 N (Test U); the defaults give 17 MPa and 1.4–11.4 N (about 6 N with a 200 × 65 mm spool).
    - The teeth land about 44 mm ahead (-X) of the spool's top. Their undersides are ridges along Y, sloping both ways at the rims' slope there, so the rims bear on a matching face whichever way round the leaf is. The rims' slope pushes the spool into the near end wall, and the +X clip's stem, bearing on its slot's tip end, holds the leaf against the reaction. The leaf keeps its length, so as it flattens its -X tip slides out up to about 7 mm (`sad_slide`) along its clip's pad.
    - Each tooth's underside rises at `Saddle_ramp_angle` toward its side wall. Whichever rim is nearer the middle takes the load and is pushed back out, so moving the spool along its axis means lifting the leaf: it stays where it is. The ramps' sideways push (about 0.47 × the press, ~3 N on a typical spool) is about the floor's friction on a 1 kg spool, so it holds a roughly centred spool rather than dragging an off-centre one to the middle. Nothing joins the teeth but the leaf (user request), and they are trimmed to the leaf's top surface.
    - The leaf's free shape lies level at full flex and tilts down toward the middle below it, so the tips, not the bearing faces' inner edges, carry the load (the span would shorten otherwise). The teeth hang 8 mm below the leaf beyond what the ramps need: between the teeth and the spool's top the rims rise faster than the near-straight leaf.
    - The clips' T-heads lock: one turned 90° passes its slot, then turned back it can't.
    - **Foolproof install** (user request). The leaf is symmetric end to end and the two clips are the same part, pad centred on the stem, so nothing can go on backwards or swapped. The only placement rule: slide each clip to the tip end of its slot. Then tape (or glue) the pads, set the leaf on the spool and close the lid. The lid is the jig: the pads reach the lid, and bond, before the leaf bends, so every installation starts from the same state, stems at their slots' tip ends with the leaf unflexed. Each slot and pad covers the full slide from there (Test U). With glue, the leaf keeps pressing the pads into the lid while it cures.

## Decisions and alternatives ruled out

- **Press-fit plug in the stock opening** (user choice) rather than replacing the flip cap or the whole lid. GunplaMark's full replacement lid (Printables 1606655) was considered. It takes only rectangular hygrometers and replaces the stock lid entirely.
- **The rectangular bezel rests on top.** A flush recess needs the bezel's corners to clear the skin, and 48 × 28.6 mm corners reach r = 27.95 mm against a 27.05 mm skin. `bezel_flush()` decides this per hygrometer.
- **The pod sits in the far bottom corner.** That corner is dead space next to a round spool. The far end keeps the desiccant about 150 mm from the sensor.
- **Spring-loaded shim, not a fixed one** (user request: one pod for plastic and cardboard spools). With no spool standard, outer diameters span about 197–205 mm, which moves the contact about 6.4 mm. A fixed shim would rattle with small spools or jam with large ones.
- **Parallelogram spring in front of the chamber.** Two beams 1.6 mm thick, 18 mm tall and about 73 mm long run across the box width, clamped to the chamber at the open-end side and to the shoe's arm at the far side. They bend in plan, so their stress runs along the printed layers. A 2D beam model of this layout matched the guided-beam formula within 3 %. The defaults give 15 MPa peak and 1.2–6.3 N of push (about 3.5 N on a 200 mm spool). The shoe's ribs lean back about 23° over the beams to reach the nose, and its floor plate reaches 14 mm forward under the spool, behind the nose line, to keep the nose straight across the width. Alternatives ruled out:
  - A leaf behind the pod, leaning back to the end wall, bends across the layers. That is FDM's weakest direction (PETG's layer bond is roughly 25–35 MPa), and its peak was 28 MPa.
  - Plan-view leaves behind the pod must stay clear of the box's floor-to-wall radius, and their roots move toward the wall with the pod. Short cantilevers there reached 27 MPa. A hairpin halved that, but its U-turn swung into the wall.
  - Under the nose there is free floor and the whole width, so the beams can be long.
- **45° nose, contact on the flange rims.** At the contact height, about 29 mm, the spool's surface is itself close to 45°, so the face meets the rims squarely instead of digging in with an edge, which matters for cardboard. The contact moves only about 1.3 mm in height across the spool range.
- **Not located along the spool's axis.** A V-shaped nose that centres the spool was modelled and dropped. It added about 3 mm of spring travel for a centring force smaller than floor friction. The spring's pressure and friction hold the spool sideways.
- **Desiccant only in the chamber under the port; the shim is open ribs.** The earlier wedge filled the corner and held about 87 mL (60 g), far more than a 4 L box needs. The box's air holds under 0.1 g of water, so the charge mostly absorbs leakage and openings. The ribs carry the nose load to the chamber and hold no desiccant.
- **Two-piece pod, joined by a dovetail** (user request, after a slicer filled the one-piece pod's port with tree supports). Printed upright in one piece, the rails and stop under the lid were narrow bridges that slicers support. Split, each half prints in the orientation that suits it: the chamber upside down, the spring upright. Earlier versions were one piece (upright) and, before that, a side-printed pod with a press-fit cover.
- **Saddle on top, not a taller pod** (user choice). To hold the spool down from the floor, the pod's nose would have to touch the spool above its middle, about 170 mm up, and carry about 17 N to hold a 1.25 kg spool upside down. No printable spring in that space does it. A leaf under the lid can be long and wide. It still can't hold a spool upside down (that would take tens of grams of spring), but its 1–10 N on top of the spool's weight keeps the spool seated in normal handling.
  - First version: a loose saddle resting on the spool with its ends on the lid and a tail to the far end wall, so it wouldn't wander. Replaced by the taped clips (user request: no loose part).
  - Asymmetric leaf, teeth just ahead of the spool's top: the leaf's lowest point was not at the teeth, and it dipped into the spool.
  - Leaf hung straight from the lid (no posts): it had to bow 25–40 mm, so its tips spread about 13 mm as it flattened and its ends tilted steeply. The posts let it be nearly straight.
  - A plain bar between the teeth (user request to drop it): the leaf is enough.
  - Lighter leaf: a tapered (constant-stress) leaf would halve it, but on its side its lower edge would overhang about 67°. 45° diamond windows saved under 1 g. `Saddle_thickness = 0.8` is lighter and softer.
  - Hanging the leaf from the hygrometer plug: the spring would push the plug out whenever the flip cap is open.
- **Vented, gripped lid** (user request). Four 1.2 mm vents behind the grip let box air reach the desiccant. The grip is a recessed sawtooth (0.8 deep, 2 mm pitch) whose steep faces point at the open end, so a fingertip dragged toward the open end catches. It stays below the top face, so the lid stays flush.
- **Refill through a Lattice-compatible sliding port** (user choice), so the funnel and lids already printed for the AMS pods work here. The rails are thin walls rather than a solid block; printed upside down they stand on the bed, and the closed lid ties them together.
- **Top vents run along X** (user request: maximum airflow). The top wall bridges the chamber along X, so slots along X leave each strand a clean bridge. Beyond the stop strip they run the full chamber depth; beside the port they fill the 8 mm strip between the end wall and the rear rail.
- **Corner rounding applies to the outside and, inset by `Wall`, to the inside** (`plan_clip(inset)`), so each rounded corner is a closed curved wall rather than a hole.

## Material (Minimum material rule)

| Region | Function |
|---|---|
| Plug skin (1.2 mm) | Press fit in the lid opening. |
| Plug seat plate | Holds the hygrometer bezel. |
| Pod chamber walls (1.2 mm) | Hold about 21 g of desiccant. |
| Nose plate (1.2 mm) | Presses the spool's flange rims. |
| Spring beams (1.6 mm) | Push the shoe at the spool; thin enough to flex within PETG's limits. |
| Shoe floor plate, ribs, arm | Hold the nose straight across the width and carry the beams' push to it. |
| Lid (2.4 mm, 1.6 under the grip) | Closes the port; its vents breathe. |
| Rails, stop strip, beads | Carry and guide the sliding lid and funnel tab. |
| Dovetail tongue and spring base | Hold the spring part to the chamber; the base clamps the rear beam. |
| Shoe rib frames (3 mm) | Windows cut out; the frame carries the nose load. |
| Saddle leaf (1.2 mm, full width) | The spring: its width sets the force (1–10 N). |
| Saddle teeth | Press the rims and hold them in place along the axis; their depth keeps the leaf off the spool. |
| Clip pads, posts, flanges, T-heads | Tape area; carry the leaf's push to the lid; hold the leaf when the lid is open. |
| Slots | Airflow; they remove material wherever walls carry no load. The chamber's top carries 21 slots (about 400 mm² open, user request), its front wall more, and the lid four. |

## Coordinates

Each output is exported in print orientation (see the `.scad` header). The pod is modelled with X from the end wall (the chamber's back face), Y as height above the box floor and Z across the box width (Z = 0 is the port's open end). The shoe is modelled in its free state; `pod(flex)` moves it back for the preview. The `Desiccant pod` output is `chamber()` turned upside down; `Pod spring` is `spring()` and `shoe()`, upright, moved to X = 0. `pod_upright()` maps that frame to upright: (x, y, z) → (x, z, y). The saddle is modelled in the box frame (X along the box, the spool against +X, Y from 0 to `sad_w`, Z = 0 at the lid's underside, depth below it); `Spool saddle` lays it on its side and `Saddle clips` flips them pad-down.

## Change-impact map

| Change | Also check |
|---|---|
| `Plug_diameter` / `Wall` | `skin_r`, `bezel_flush()`, Tests B, C, E. |
| Add a hygrometer preset | `HYGROMETERS`, the README table, the `.json`, and Test C. |
| `Spool_min_diameter` / `Spool_max_diameter` / `Box_inner_length` | `nose_c`, `pod_h`, `spring_travel`, the spring gaps and stress; Tests H, I, K, L. |
| `Spring_*` | `spring_rate`, `spring_stress`; Tests H, K. |
| `Desiccant_ml` | `pod_h`, Test J. |
| `Box_inner_width` / `Pod_wall_gap` | `pod_width`, `beam_len`, the plan clip; Tests I, K, R. |
| `Slot_width` / `Slot_pitch` | Tests F and G, and the README bead-size note. |
| Port dimensions (`Rail_*`, `Bead_*`, `Lid_*`) | Tests L, M, O, P; the user's Lattice lids and funnel must still fit. |
| `Box_inner_height` / `Spool_*` / `Saddle_*` / `Plug_diameter` | `sad_free`, `sad_travel`, the leaf's shape, `sad_slide`, slots, posts; Test U. |
| `Box_corner_radius` / `Pod_wall_gap` | `corner_r`, `port_x`, `chamber_d`, then everything in front of the chamber; Tests J, K, L, N. |

## Tests (`praki-dry-box-test.scad`)

A: the wall is a printable nozzle multiple. B: the selected hygrometer fits. C: every preset fits. D: the plug has a skin. E: the round preset sits flush. F: the slot holds beads and is printable. G: the ribs are printable. H: the spring holds every spool in the range without collisions. I: the pod fits the far half of the box. J: the chamber holds 1–1.5× `Desiccant_ml`. K: the spring survives full flex in PETG. L: the nose face takes every contact, and nothing else touches the spool. M: the funnel outlet lands over the opening. N: both end-wall corners follow the box's corners, clear of the lid's channel. O: the lid slides in the rails, captured by the beads. P: the pod is tall enough for the port. Q: the lid has vents and a grip that leaves it printable. R: the spring beams form a true parallelogram. S: the chamber's top is vented, clear of the port and the corners. T: the horizontal dovetail fits the chamber's front wall, its socket walls and blind end print, its flanks overhang no more than 45°, and it outlasts the side walls' play. U: the saddle presses every spool (≥ 1 N, ≤ 20 MPa), the rims land on its ramps, the leaf clears the spool and tilts only down at its ends, the clips fit beside the end wall and the plug, and the T-heads lock.
