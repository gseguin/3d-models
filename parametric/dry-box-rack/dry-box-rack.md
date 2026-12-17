# Dry Box Rack: Design Contract

**Status: modelled, not printed.** Box sizes are estimates. The Multiconnect
slot dimensions were measured from David D.'s CC BY modelling files; the fit
on a real board is untested.

## Decisions

- **Hang by the lid** (user's choice). Ledges under the base were proposed and dropped. The lid's latch strength is unverified.
- **Short rail, tilted back, no front stop** (user: the full-depth bracket was too long). The rail only reaches `Rail_past_cg` (25 mm) past the full box's centre of mass, about two-thirds of the lid (155 mm from the board at the estimated box, down from 242), and rises `Rail_tilt` (4°) toward its tip, so the box slides back until its lid's top edge meets the plate. The centre of mass is taken half a lid deep and half the box high, carried forward by the tilt (a spool sits low). Taking a box out: slide it forward and off; it moves parallel to the next row's box, so rows need only the box's tilted height (`Box_height / cos(Rail_tilt)`) plus `Row_margin`. The tilt is capped at 6° so the rail's root still reaches back to the plate (test AA): the rail is built level from 3 mm inside the plate, tilted, then cut flat 0.5 mm behind the plate's front face, in front of the top slot's floor (test P). Trade-off: nothing but the slope and friction stops a box being pulled forward; a hard shove can move it.
- **Middle and end brackets** (user's choice). Middle brackets are shared by neighbouring boxes. Ends drop the outer half of the rail and ridge, which stop at the strut's face; the plate stops at the cell edge. Ends are drawn with a narrower outer side in every profile, not cut from a middle bracket (user: the cut left the outer side without the middle's rounds, chamfers and flange gusset ends). The ridge's hollow keeps a 1.6 mm outer wall (keeping the whole ridge instead cost 6–12 cm³ per end). On a narrow ridge the ridge keeps its own width.
- **The openGrid board is the wall anchor** (user's choice). Brackets attach only to the board; no screw passes through a bracket into the wall. Full (6.8 mm) board only.
- **Layout follows the openGrid grid** (user's choice: one contiguous board). Bracket columns are cell columns and both pegs sit on cell centres, so any contiguous Full board carries any layout:
  - Bracket spacing: the fewest whole cells that fit the lid, its clearances and an 8 mm ridge. `Cells_per_box` and `Cells_per_row` are minimums: a larger value spreads the layout, a smaller one is raised (with a warning) instead of failing, because the OpenSCAD GUI keeps an old value when the box changes. The rail and ridge widths take up the rest, so the box fit depends only on its own measurements.
  - Row spacing: the fewest whole cells that hold the box's tilted height with `Row_margin` to spare under the next row's box (`Cells_per_row` = 0). Rows can never put two pegs in one cell or overlap plates (test Y).
  - Each bracket stays inside its own cell column (28 mm standard back). A row of N boxes needs N × cells + 1 columns; the layout echo prints the board size.
  - The gusset under the flange is capped at the flange's chamfer, so a narrow rail (a box that nearly fills its cells) never puts it into a box body.
- **Two standard Multiconnect quick-connect slots, 3 cells apart** (user's choice; 6 cells made the plate 210 mm tall), each on a standard 28 × 6.4 mm back. The plate is one 28 mm cell wide and 5 cells (140 mm) tall, its edges on cell lines (user: it lines up with the board; the bottom would otherwise stop 3 mm below the lower entry hole at 126 mm, so the alignment costs ~2.5 cm³). An earlier 24 mm waist between the slot blocks saved ~1 cm³ and looked odd (user), so the plate is a plain rectangle. The plate is built from convex pieces (the full-height strip, plus a top block on a wide-rail box), each chamfered by a hull: a minkowski sum over the non-convex outline left slivers and non-manifold edges, and Bambu Studio's automatic repair then filled the ridge and strut cavities of a wide-rail Middle with infill. The exported meshes are now manifold (every edge shared by exactly two faces, no degenerate triangles); keep it that way when changing the plate. Both drop onto Multiconnect connectors (pegs) together: push the round entry holes over the pegs, then drop the bracket 14 mm.
  - **Top peg, 0.5 cells above Z0, in a Multiconnect Lock Snap**, right behind the rail's root (user: the plate stood 34 mm above the lid). The moment pulls the top off the board, so this connection carries the pull-out (~24 N with a 1.5 kg box) and most of the weight. The rail's ~30 N pull enters the plate over the slot's 2.25 mm front skin and reaches the connector's head round the slot, as on any Multiconnect accessory; the top block is as wide as the flange plus its chamfer (28 mm at the estimated box, wider on a wide rail) to spread it. The Lock Snap expands as the connector is tightened, the strongest board grip openGrid offers.
  - **Bottom peg, 2.5 cells below Z0, in a plain Multiconnect Snap**, with the standard snap-in detent on its slot. The bottom of the bracket presses into the board, so this connection only locates the bracket and stops it being lifted off; the detent (0.24 mm per side on the Ø20 head) gives the click.
  - **The strut is centred on the bottom peg** (user: it landed over the empty entry hole, a 22 mm hollow behind 2.25 mm of plate). The connector's head sits in the rest pocket 0.15 mm behind the slot's floor, so the strut's push goes through the plate into the head and the board. Closer pegs trade plate height for pull-out: 6 cells apart would cut it by about a third.
- **Lean section** (Minimum material): Middle 57.6 cm³ (ends 53.5) as modelled, less once the solid strut is sliced with infill; down from 94 cm³ with the full-depth rail and 6-cell plate, and 235 cm³ with the earlier solid rail and wide plate.
  - Plate 28 × 6.4, the standard Multiconnect back.
  - Walls for the print settings: `wall_t` = 2.6 mm for the rail. Designed first for 3 wall loops (three 0.42–0.45 mm loops a side fill it, no sparse infill); the user now prints with 2 loops plus gap fill, which still fills it.
  - Rail: T-section, 2.6 mm flange (lid bearing, fills the gap between boxes for sideways stiffness) over a 2.6 mm web.
  - Strut: 10 × 9 mm, solid in the model, printed as 2 wall loops round 15% gyroid (user's choice, to save plastic and time). It was a modelled tube with 2.6 mm walls, which the slicer printed with loops on both sides; a cavity with 1.75 mm walls (~3 g less, ~10× buckling) was offered and declined.
  - Ridge: hollow U, 1.6 mm walls, closed by flange, plate and a 1.6 mm front wall.
  - Strut 10 × 9.2 with R1 edges (as stiff as a square-edged 10 × 9: test S): ~33 N compression with a 1.5 kg box; Euler buckling (156–164 mm long), as a 0.87 mm 2-loop skin with the gyroid ignored, ~7× that (test AC: ≥ 6×). Its end under the web is 3 mm tall, not 1, so its edges can be rounded and the node is fuller.
- **Finish without losing strength** (user's request: "prettier"). Material is added at the joints and removed only where nothing bears:
  - Added: a 45° knee (12 mm legs) under the web at the plate, as wide as the web, every edge fully rounded: it carries the web's bottom (in compression at the root) into the plate. It replaced a block-shaped full-width flange gusset plus separate web gussets (user: the chamfers at the root were a mess), then a 45° cone flare round the web (user: it left a lump beside the knee). 45° gussets (6 × 8 mm) above and below the strut root; R2 fillets from web to flange underside.
  - Rounded or chamfered: plate outer corners R2 (≥ 3.97 mm left round the slots, test T), plate perimeter 0.4 mm on the back (elephant foot, sits flush on the board) and 1 mm on the front; flange underside outer edges R0.8; web bottom edges R1; ridge top edges R1 (also guides the lid in); front end: R1 on every edge of the rail's end face, and the web bottom an R8 round from the strut's end face to the tip.
  - Kept sharp: the flange top (the lid's seat; engagement is only 2.25 mm) apart from a 0.8 mm lead-in at the tip, the flange-top-to-plate corner (the lid's back edge is 0.5 mm away), and everything in the slots.
  - The ridge cavity starts on the flange top, so the flange keeps its full 2.6 mm under it.
- **Prints standing up, no supports** (an earlier front stop grew a 240 mm support tree; the stop is gone now). Every downward face is at most 45° from vertical except flat bridges: the slot floors (≤ 20.3 mm, as in any Multiconnect back) and the ridge cavity's roof at the tip (15.3 mm). The rail's 4° tilt leans its faces 4° as printed, and the strut runs ~21° from vertical (test J). About 156 mm tall.
  - The top block, where the rail joins, is as wide as the flange plus the front chamfer, so the flange starts on solid plate (28 mm, the standard back width, at the estimated box). Earlier 45° shoulders were dropped: with the rail in front of the top block they would fall inside it, and at the default box their edges shrink to nothing (SolidCraft loses its chamfer picks). Layers cross the rail: the lid load bends it between plate and strut (1.4 MPa with chord tension at a 1.5 kg box, test AD), over 10× under PETG's short-term layer strength with good settings (hot nozzle, low fan). The slots and plate, which carry the pull-out, get their layers along the load, as every Multiconnect back does. Printing on the side would favour the rail but needs supports under the web and strut along their length and leaves the slots as sagging sideways holes.

Ruled out: a full-depth rail with a front stop (242 mm long; user: too long); pegs 6 cells apart (210 mm plate; user: too tall); a board on brackets; a left/right pair per box (thin, flexible rails); screws through the bracket into the wall (the board is the anchor); a hook printed on the plate (would print under it); a separate Key hooked behind a cell ledge (replaced by the standard slot); a printed Bolt into a Lock Snap at the bottom (it carried almost no load; replaced by the second slot, so every board-side part is a standard openGrid part); a mid-height peg (see above).

## Multiconnect slot (measured)

From the back face: mouth 15.3 wide for 0.44 mm, 45° flanks to 20.3 at 2.94 mm, 20.3 wide to the 4.15 mm floor; round top end centred on the peg; entry hole Ø22 at the back face to Ø20.3 at the floor, centred 14 mm below the peg. The connector head is a Ø15 neck, 45° cone and Ø20 disc standing 4.0 mm proud, leaving 0.15 mm clearance all round.

Snap-in detent (bottom slot): the rest pocket's round end is repeated 0.76 mm lower; below it each wall closes to a 9.76 mm half-width 3.55 mm below the rest position, then ramps (a vertical plane, 4.3°) back to 10.15 at 8.76 mm, clipping the outer flank too.

The slots are modelled from these numbers, not copied. Each profile layer is hulled on its own, because one hull of the stepped profile would widen the mouth. A 28 mm cell cut with these slots comes within 3 mm³ (0.08%) of the official plain and snap-in backs.

## Load

Design load: `Box_mass` = 1.5 kg per box, full with its spool (user's spec). A box hangs on two brackets, so a Middle bracket carries one box (half of each neighbour; an earlier "4 kg per bracket" figure counted each box twice) and an end bracket half a box. The centre of mass is taken half a lid deep and half the box high, carried forward by the tilt: 130 mm from the board at the estimated box, 139 mm at the user's. The model echoes the pull-out and the pull test (`LOAD:`), and tests AC and AD hold the margins below.

Middle bracket, 1.5 kg box (estimated box / user's box):

| Load path | Load | Capacity | Margin |
|---|---|---|---|
| Top peg pull-out (moment over the 84 mm peg spacing; pivoting on the bottom edge instead gives 17–18 N) | 23 / 24 N | Lock Snap + connector: **no published rating** | pull test 3× (below) |
| Strut compression (rail tension 28–30 N, strut 156–164 mm) | 31 / 33 N | Euler buckling 238 / 216 N as a 2-loop skin, gyroid ignored (E 1700 MPa, pinned ends) | 7.8 / 6.7× short-term, ~4× held for years (creep), ~3.5× with a box set down hard (test AC: ≥ 6×; the ends are braced, not pinned, so this errs safe) |
| Rail bending, the whole box as one point load mid-span, plus chord tension; tension across layers at the web bottom | 1.6 MPa (estimated box) | PETG between layers ~20 MPa short-term, ~7 MPa held for years (creep) | 12× short-term, 4× sustained (test AD: < 3 MPa) |
| Rail root, same load with the root fixed (ridge top) | 0.8 / 0.6 MPa | as above | > 9× sustained |
| Plate beside the top entry hole (in the layer plane) | 2.8 / 1.0 MPa | PETG in-plane ~40 MPa, ~13 held | > 4× sustained |
| Flange edge under a lid, a box side's load on two 10 mm patches (in plane), 2.6 mm flange (scaled from the 3.2 mm figures by 1/t²) | 3.8 / 7.0 MPa | as above | ~2× sustained, ~6× short-term (the thinnest margin) |
| End bracket torsion (half a box on one side) in the closed ridge cell | 0.4 MPa shear | | > 15× |

With 2 wall loops instead of 3 (user's choice: ~10 g per bracket less), each 2.6 mm rail wall gets two loops a side (~1.75 mm) plus gap fill; even with that 0.85 mm core left empty, bending strength stays ~96% (the skins carry it), and modelling the walls as solid 1.75 mm (pessimistic) still gives rail 2.2 / 2.0 MPa. The plate prints flat, so its strength sits in its solid top and bottom layers, not its loops. Gussets and fillets are left out of the sections, which errs on the safe side. Doubling every load for a box set down hard still leaves the plastic at least 4× under its short-term strength. Two parts are not covered:
- **The Lock Snap and connector.** No openGrid snap has a published pull-out rating. Before loading a rack, pull one Lock Snap + connector straight out of the board with 3× the echoed pull-out: 7.5 kg for the user's box (7 kg for the estimated one).
- **The box's own lid.** The whole box hangs from its lid's rim, latches and seal (≥ 7.75 mm of rim on the rail for the user's box, 2.25 mm at worst for the estimated one). Hang a full box by its lid over something soft first.

A box whose spool sits on its floor moves its centre of mass ~11 mm further out than assumed; the rail still reaches ~14 mm past it.

## Mounting

1. Seat a Multiconnect Lock Snap 0.5 cells above the lid line and a Multiconnect Snap 2.5 cells below it; screw a Multiconnect connector into each (tightening locks the Lock Snap).
2. Hold the bracket 14 mm high, push both entry holes over the connectors, and drop it until the bottom slot clicks.
3. Slide each box onto its rails from the front, lid on the flanges, until it settles back against the plates.

## Change impact

| Change | Check |
|---|---|
| Box or clearance sizes | tests A, B, C, G, R, V, W; the asserts in the model; the spacing may jump a whole cell |
| `Cells_per_box`, `Cells_per_row`, `Boxes_per_row`, `Rows`, `Row_margin` | tests V, W, Y, Z; the layout echo; a wide rail widens the top block, whose step must stay 2 mm clear of the lower block's (model assert) |
| `Rail_past_cg`, `Rail_tilt`, `Box_height` | tests G, I, J, W, AA, AC, AD; re-run the overhang check |
| `Box_mass` | tests AC, AD; the `LOAD:` echo (pull test); the Load table |
| `peg_z`, `peg_lo`, `strut_*`, `rail_back`, `rail_bury` | tests D, E, J, L, P, AA |
| `mc_*`, `det_*` slot sizes | tests F, H, L, M, N: keep them equal to the Multiconnect standard |
| `top_w`, gussets | test AB; re-run the overhang check (any face steeper than 45° as printed, other than the slot and cavity bridges, needs support) |
| `plate_w`, `strut_w` | test K |
| Finish sizes (`plate_r`, `*_ch`, `*_r`, `gusset*`, `strut_t`) | tests Q, R, S, T, U; `tip_r` < `ridge_wall` keeps the round clear of the ridge cavity |
| Board | test O; the pegs assume a Full board |
