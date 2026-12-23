# Flap rack V2

An independent SolidCraft design for hanging a closed filament box by two opposing side flaps. The three bodies show two bays in installed orientation. Use one left and one right end for one box. Add one middle per additional bay. Left/right as viewed facing the board.

## Shared PRAKI and YOOPAI Ultra rack

Use **shared** for a mixed row. Print only shared/fit-gauge.stl first. With the empty box resting on a table, slide it from the short end along the closed lid with the bridge above and the feet below the side flaps. Check multiple points along the flaps. Do not lift by the gauge. Require at least 2 mm of flat contact per side even when shifted fully left and right. Check that neither latch is being pushed open. The bridge has 40 mm clearance above the feet. Remove the PTFE tube for this check. The installed rack has no bridge.

Use 5 cells (140 mm) between bracket centres and at least 13 cells (364 mm) between rows. Allow extra headroom for fittings and tubing. The shared model has a 99 mm opening below the flaps, 120.5 mm between guides and a seat reaching about 165 mm from the board. Aim for no more than 97 mm body width including projections. Check the flap bearing span separately. The shared CAD parameter Body_width is the maximum design envelope. It does not establish the actual width of either box.

[YOOPAI Ultra B0HJD4N4WL](https://www.3dprinterdeals.co.uk/item/yoopai-ultra-airtight-filament-storage-box-direct-feed-hygrometer-6/B0HJD4N4WL) has a [size diagram](https://i.ebayimg.com/images/g/BjgAAeSw75trIBZr/s-l1600.webp) showing 119 × 243 × 228 mm overall. Body width under the flap, flange shape and usable bearing span remain unknown. Shared simulations assume 97 / 119 mm for that body and flap span, and 92 / 111 mm for PRAKI. They yield 9.25 / 2.5 mm minimum overlap respectively with rectangular 100 mm centred flaps. Wider or narrower actual necks, taper and rounded corners can invalidate these values. Mixed tests check both orders at centre and near both limits of lateral travel. The 2 kg screen uses a combined 243 × 342 mm envelope, 140 mm assumed balance point, 32.7 N top pull, 2.10 MPa middle nominal bending plus tension and 7.04 ideal brace buckling ratio. Recheck if accessories shift the balance. This is storage only. Do not pull filament from a suspended box.

## Legacy profiles

**Prototype.** Check the real box before printing. Both legacy profiles use estimates. Measure body width at the widest point below the flaps, outside width across the closed load-bearing flaps, depth front to back and total height. Use the width of the flat underside that can actually rest on the seats. Rounded edges, sloping tabs or a projecting hinge can reduce it.

| Profile | Body / flaps | Depth × height | Column pitch | Side overlap at worst shift | Minimum row pitch with 6 mm clearance |
|---|---|---|---|---|---|
| praki | 92 / 111 mm | 240 × 342 mm | 5 cells (140 mm) | 7.75 mm | 13 cells |
| compact | 84 / 92 mm | 230 × 245 mm | 4 cells (112 mm) | 2.25 mm | 9 cells |

The compact preset is too narrow for this YOOPAI Ultra. The fit simulation uses a 100 mm long centred flap on each long side. The rail supports the rear part of each flap through approximately 25 mm past the estimated loaded balance point. Check that actual contact extends both behind and ahead of that point. Reject any arrangement where a shelf pries a latch open or the box can tip, slip, or release as the flap flexes. The 4° slope has no front stop.

## Print and mount

Use the individual STL files. They stand on the wall plate with both sockets facing the bed. Start with dry PETG, 0.4 mm nozzle, 0.2 mm layers, two wall loops (at least 0.84 mm total skin), gap fill, 15% gyroid and five top and bottom layers. Inspect the sliced web and shelves for continuous fill. Leave the guide hollow. The angled brace takes infill. Check bridging over the slot floors and the end of the guide. No supports intended.

Use a securely wall-mounted Full openGrid board. Each 140 mm back takes two Multiconnect pegs 84 mm apart, upper peg on a Lock Snap, lower slot with detent. Push on and lower 14 mm. The interface follows the openGrid and Multiconnect design by David D. (CC BY 4.0), adapted from the repository's original rack.

Weigh a full box including spool, desiccant and accessories. The calculations assume 2 kg total per bay. Test an assembled pair near the floor over a padded catch with inert ballast, gradually increasing to the actual load. Check the flaps, sockets, rail deflection and wall mounting for movement over time. Keep the area below clear. The physical assembly has no verified load rating.

## Design and checks

The rounded window leaves 7 mm side strips between sockets. The 17 mm web is 2.2 mm thick. The closed guide has 1.3 mm walls. An internal recess leaves 1.6 mm under the guide and preserves the 2.6 mm flap seats. The brace has a 10.4 mm width and 11.2 mm nominal depth. A slimmer prototype missed the 6× ideal buckling target. The middle carries half of each adjacent box.

| Two bays | V1 OpenSCAD volume | V2 volume | Middle beam stress | Ideal strut buckling ratio | Top peg pull |
|---|---|---|---|---|---|
| praki | 202.5 cm³ | 188.4 cm³ | 1.86 MPa | 7.23 | 32.4 N |
| compact | 164.5 cm³ | 156.3 cm³ | 2.09 MPa | 8.44 | 30.4 N |

These are CAD volumes before slicing. The elastic screen assumes a 1700 MPa modulus, pinned strut, 0.84 mm skin and zero infill contribution. It approximates the rail as a section under midspan loading and chord tension. It excludes local contact stress, eccentric loading, print defects, creep, impacts and latch, board or fastener capacity. The strut ratio applies only to that failure mode.

## Rebuild

Open either rack-v2.sc in SolidCraft. Each folder contains the STEP assembly, printable parts, command history and measured results. To regenerate from this folder with Python 3 and solidcraft-cli installed, run the following commands.

```sh
python3 build.py shared
python3 shared_fit.py
python3 build.py compact
python3 build.py praki
python3 check.py
python3 validate.py
```

The script uses the existing V1 SolidCraft slot construction. Edit the size tuples in build.py to regenerate for measured dimensions. Check the edge picks again after large changes. The validation runs temporary fit gauges and a +10 mm lid depth rebuild without changing the saved designs.
