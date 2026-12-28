# Utensil drawer bins

Twelve Gridfinity bins that hold 27 kitchen tools in one drawer. They fill a 12x12 baseplate of 42 mm cells, including
the 20.75 mm fractional cells on its left and right (545.5 x 508 mm overall).

![The twelve bins, front at lower left](preview.png)

**Not test printed yet.** Tool sizes were estimated from photos. Print the two ladle bins first and try them in the drawer.

## Layout

The drawer doesn't open fully, so the handles point to the front and the wide heads sit at the back. Each column is two prints, front and back.

| Column, left to right | Middle, bottom to top | Side slots, stored on edge |
|---|---|---|
| Turner | Two metal turners, two small wooden spoons | Left: blue brush, pie server. Right: black brush |
| Metal spoon | Slotted wooden turner, metal spoon, slotted metal spoon | Left: green spatula. Right: orange spatula |
| Everyday | Metal spatula, upside down | Left: light blue spatula. Right: purple spatula |
| Tongs | Plastic-tipped tongs on the left, large tongs on the right | |
| Wooden spoon | Wooden turner, three wooden spoons | Left: red spatula. Right: pale gray spatula |
| Ladle | Front left: black silicone spoon, gray one on top. Front right: muddler. Back: ladle | |

A bump near the front of each side slot holds that tool's handle level. To take out a long tool, tip its handle up about 10 degrees, then draw it forward.

## Measure before printing

- Drawer floor to the frame above it: 78 mm or more. The ladle stands about 72 mm tall in its bin.
- Metal spatula: blade up to 78 mm wide, up to 285 mm long, handle up to 37 mm wide.
- Blue brush and pie server side by side: up to about 32 mm.

## Print

- Bambu H2D, 0.4 mm nozzle, PETG or PLA, about 1.44 kg for all twelve.
- Feet down, no supports, 0.2 mm layers, 3 walls, 15 % infill. At most three pieces per plate.

## Files

- `solidcraft/utensil-drawer-bins.sc`: the editable design. Each bin is its own body, named "Ladle front" and so on.
- `solidcraft/build.py`: the script that generates it.

Change sizes in SolidCraft's parameters, for example `everyday_left_rest` for a handle bump or `wall_h` for the wall height.
