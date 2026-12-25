# Magnet pen

A pen that places 5 x 2 mm magnets into a paused print without glue on your fingers. Released, a 3 mm magnet
behind the tip holds the magnet you picked up. Press the button and a flat-faced ejector pushes that magnet out while
a rack and pinion pulls the 3 mm magnet 10 mm away from it, so it lets go. Two opposing magnet stacks
return the button.

The diagrams show the original mechanism. The revised collars have two anti-roll flats near the tip.

![Press and release, in section](press.gif)

![Exploded view](exploded.png)

![Section: released, then pressed](section.png)

Modelled in SolidCraft from scratch, after the public photos and video of
[Magnet Pen V2 by crtv freedom](https://www.crtvfreedom.com/tools/p/magnet-pen-3d-files-digital-download-52me3).
The original is a paid design, so keep this version for personal use.
Dimensions are estimates scaled from the magnets, so parts do not interchange with the original.

**Printed and working** with the 0.4 mm collar gap. Print the gear, racks and tip first and try the fits before the collar.

## Parts

| File | Print as exported | Supports |
|---|---|---|
| `tip.stl` | narrow end down | none |
| `collar-plus.stl` or `collar-minus.stl` | button end down | none |
| `base-plate.stl` | on its back | none |
| `gear.stl` | flat | none |
| `outer-rack.stl` | flat side down | none |
| `inner-rack.stl` | flat side down | none |

`magnet-pen-print.3mf` holds all of these laid out on the bed, print face down: open it in the slicer and delete the
collar you don't want. The editable model is `solidcraft/magnet-pen-v2.sc`. In SolidCraft, `solidcraft/magnet-pen-print.sc` is that same layout and
`solidcraft/magnet-pen-assembly.sc` is the pen put together with its magnets. The magnets are reference bodies:
never export the assembly for printing. It also carries a motion study, "Press and release": play it to watch
the mechanism move, or change the `press` parameter by hand (0 to 5 mm).

Fits are set for a 0.4 mm nozzle: 0.4 mm between the mechanism and the collar bore (`body_gap`), 0.4 mm around the
button (`button_gap`), 0.2 mm sliding gaps elsewhere (`fit`, `slide`), 0.15 mm around the magnets (`mag_fit`),
0.10 mm radial rack offset (`mesh_gap`). Change them in `solidcraft/build.py`.

One collar per pen: mark the polarity it dispenses. Hardware: 6 magnets 5 x 2 mm, 1 magnet 3 x 2 mm, superglue.

Both racks print on continuous flats. Check the first layer in the slicer. The post should start on a
1.50 mm strip and the sleeve on a 2.37 mm strip. Keep brim and support material out of the sleeve.
Clean any sagging strands from the bore before sliding the pickup in.

For a first print, use a 0.2 mm nozzle for the racks and pinion, 0.08 mm layers and 100% infill.
With a 0.4 mm nozzle, slice the racks with the Arachne wall generator, elephant foot compensation 0 and supports off.
Check the preview for the ejector's closed end face, missing tooth roots and gaps along the sleeve flat.
The collar can use 0.2 mm layers with a 0.4 mm nozzle.

Dry-fit the mechanism before gluing. At rest the ejector should be flush with the tip. At 5 mm of travel
it should move freely and still have 0.4 mm before the mechanical stop. If the collar binds, check for
debris on the thread shoulder and around the button opening. Do not force it.

## Assembly

1. Center the 3 mm magnet on the post using its curved edge as a guide. Keep glue off the sides. Its polarity is the pen's polarity, for good.
2. Glue 4 magnets in the base plate's cup, then 2 in the outer rack's pocket so that the two stacks **repel**.
3. Slide the inner rack's post down into the outer rack's sleeve until the magnet sits just above the closed end.
4. Put the gear on the base plate's post and lay the plate in from the back, between the racks. The teeth mesh
   one tooth at a time: the right one leaves the magnet 0.25 mm above the ejector's 0.5 mm floor.
5. Push the tip on over the sleeve and the plate's tongue.
6. Slide the collar over the button end and screw on the tip.
