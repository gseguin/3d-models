# Dry Box Rack

Wall brackets that hang single-spool filament boxes by their lids from an openGrid board (Full, 6.8 mm). The board is what is screwed to the wall. Each bracket has two standard Multiconnect quick-connect slots in its back and drops onto two Multiconnect connectors in the board. Its rail reaches about two-thirds of the way under the lid and rises 4° toward its tip, so a box slides back against the board and stays there.

> **Not print-validated; box sizes are estimates.** Measure `Body_width` (just below the lid), `Lid_width` and `Lid_depth`, and set them before printing. The lid must overhang the body by at least 3.75 mm per side with the default clearances. Before mounting, hang a full box by its lid over something soft: the lid's latch and seal carry the whole weight. Set `Box_mass` (1.5 kg, a full box with its spool): rendering prints the top peg's pull-out and the pull test, e.g. `LOAD: 1.5 kg boxes: top peg pull-out 22.8 N per Middle bracket; pull-test one Lock Snap + connector with 7 kg`. No openGrid snap has a published pull-out rating, so do that pull test before loading a rack. The bracket itself carries 1.5 kg boxes with wide margins (see the contract's Load section). There is no front stop: a box is held back by the slope, so a hard pull forward can slide it off.

A row of N boxes needs one `Left end`, one `Right end` and N − 1 `Middle` brackets. Per bracket, from the openGrid pack (David D.): two Multiconnect connectors, one Multiconnect Lock Snap (top) and one Multiconnect Snap (bottom).

**Print:** PETG, 0.4 mm nozzle, **2 wall loops with gap fill on** (recommended), 15% gyroid infill, 5 top/bottom layers. The rail's walls are 2.6 mm, which two loops a side plus gap fill print solid. The strut is solid in the model and prints as its two loops round gyroid; it still holds about 7× its load. The flat plate's core also gets infill. 3 loops works too, at about 10 g more per bracket. Brackets stand on the wall plate, slots down (about 156 mm tall), 58 cm³ for a Middle and 53 cm³ for an end as modelled; the strut's infill makes the print use less. **No supports**: turn them off. The only flat overhangs are bridges: the slot floors and the roof of the hollow ridge.

**Layout:** everything sits on the openGrid 28 mm grid, so a contiguous Full board of any size carries it. Bracket spacing and row spacing are whole cells, worked out from the box. `Cells_per_box` and `Cells_per_row` are minimums: 0 (the default) means the fewest that fit, a larger number spreads things out, and a number too small for the box is raised with a warning rather than failing. Rendering prints the layout and the board it needs, for example with the estimated box:

```
LAYOUT: brackets 4 cells (112 mm) apart, rows 9 cells (252 mm) apart; board at least 9 x 5 cells (252 x 140 mm)
```

`Rail_past_cg` sets how far the rail reaches past the full box's centre of mass (25 mm), `Rail_tilt` its slope (4°, at most 6°). Set `Boxes_per_row` and `Rows` for your wall; `Output = "Preview"` shows the brackets, pegs and boxes on a ghost board.

**Mount:** pick a cell boundary for the lids' undersides. Bracket columns are cell columns, `Cells_per_box` apart.
1. In each bracket column, seat the Lock Snap in the cell just above that line and the plain Snap in the third cell below it (3 cells apart); screw a connector into each.
2. Hold the bracket 14 mm high, push both round entry holes over the connectors, and drop it until the bottom slot clicks.
3. Slide each box onto its two rails from the front until it settles back against the plates. To take it out, slide it forward.

```bash
openscad -D 'Output="Left end"' -o left.stl dry-box-rack.scad
openscad -o /tmp/discard.stl dry-box-rack-test.scad
```

An **older** SolidCraft version is in `solidcraft/`; it predates the current walls, strut, plate and rounds, so print from the `.scad`: `dry-box-rack.sc` (parametric), `dry-box-rack.step`, `build.py` / `build.json` (the command script that builds it), and one STL per part, laid out as installed (rotate each bracket onto its wall plate in the slicer).

Credits: openGrid and Multiconnect for openGrid by David D. (CC BY 4.0).
