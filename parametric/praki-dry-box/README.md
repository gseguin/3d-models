# PRAKI Dry Box

Printed parts that turn a PRAKI 4L cereal container (about 220 × 85 × 240 mm) into a filament **storage** dry box. You keep the original lid and its seal.

- **Hygrometer plug:** a short ring that press-fits into the round opening in the lid, under the flip-up cap. The hygrometer sits face-up in its top. Its bottom is open, so the sensor hangs in box air. Open the cap to read it.
- **Desiccant pod and spool shim:** stands on the box floor at the **far end** from the lid opening. It's two prints joined by a dovetail: the desiccant chamber, and in front of it a shoe on a spring, with a 45° nose that presses on the spool's flange rims. That holds any standard 1 kg spool, plastic or cardboard (196–205 mm across), against the other end wall, so it can't roll around. Its slotted chamber (vents on the top and front, plus the vented lid) holds about 30 mL (21 g) of silica gel, enough for a 4 L box. Both corners against the end wall are rounded to sit snug in the box's corners. The fill port takes the **sliding lid and funnel from the [AMS 2 Pro Lattice Dry Pods](https://makerworld.com/en/models/2320073-ams-2-pro-lattice-dry-pods)**, so the Large Lid and Funnel you already printed slide straight in.
- **Sliding lid:** the same profile as the Lattice lids, with four vent slots and a recessed sawtooth grip near its outer end. The teeth catch a fingertip dragged toward the open end, so the lid slides out easily while staying flush.

The two parts are separate on purpose. Silica gel dries the air right around it, so a hygrometer that shares air with the beads reads lower than the rest of the box. With the pod about 150 mm away at the other end, the hygrometer reads the box.

> **Not print-validated.** The plug diameter (56.5 mm) is the size a published PRAKI holder reports as a snug PETG friction fit. Print the **Fit ring** first and adjust `Plug_diameter`. The box's inside size and corner radii are estimates, and the spring's stiffness is calculated, not measured. Check the pod against your box and spool before filling it.

## Hygrometers

Pick one with `Hygrometer`, or choose `Custom` and enter your own measurements.

| Preset | Shape | Bezel | Body | In the plug |
|---|---|---|---|---|
| Round mini 45 (LemonBest B0DZ6L65Y9) | round | Ø45.5 × 1.7 | Ø41.8 × 14 (depth estimated) | flush in a recess |
| Rectangular mini LCD 48x28.6 | rect | 48 × 28.6 × 1.7 | 46 × 27 × 13.5 | bezel rests on top, 1.7 mm proud |
| Bambu Lab rectangular embedded | rect | 47.5 × 28.5 × 2 | 45.5 × 26.5 × 16.5 (estimated) | bezel rests on top, 2 mm proud |

The round preset's sizes match the round-hygrometer pocket of a published PRAKI holder. The rectangular ones come from retailer listings. A rectangular unit's corners leave no room for a flush recess in a 56.5 mm plug, so its bezel sits on the top face. If a choice doesn't fit, the model stops with an error.

## Outputs (`Output`)

| Output | What it is |
|---|---|
| `Hygrometer plug` (default) | The plug. Printed face-down; flip it over to install. |
| `Desiccant pod` | The desiccant chamber, printed upside down (port and vents on the bed). |
| `Pod spring` | The spring and shoe (the spool shim), printed upright. Slides onto the chamber's dovetail. |
| `Sliding lid` | A 42.5 × 16.7 × 2.4 mm vented lid with a finger grip, the same profile as the Lattice "Large Lid" (so either lid fits). Printed flat, grip up. |
| `Fit ring` | The plug cut to 4 mm, a couple of minutes to print. Use it to check the press fit. |
| `Preview` | Everything installed in a ghost box with a ghost spool (`Spool_diameter`). The spring is drawn unflexed, so it pokes through the end wall. |

## Files

- `praki-dry-box.scad`: the model.
- `praki-dry-box.json`: one Customizer set per hygrometer preset.
- `praki-dry-box-test.scad`: geometric tests.
- `praki-dry-box.md`: the design contract, including sources.

## Render

```bash
openscad -p praki-dry-box.json -P "PRAKI 4L, LemonBest round 45" -o plug.stl praki-dry-box.scad
openscad -p praki-dry-box.json -P "PRAKI 4L, LemonBest round 45" -D 'Output="Desiccant pod"' -o pod.stl praki-dry-box.scad
openscad -p praki-dry-box.json -P "PRAKI 4L, LemonBest round 45" -D 'Output="Pod spring"' -o spring.stl praki-dry-box.scad
openscad -p praki-dry-box.json -P "PRAKI 4L, LemonBest round 45" -D 'Output="Sliding lid"' -o lid.stl praki-dry-box.scad
openscad -p praki-dry-box.json -P "PRAKI 4L, LemonBest round 45" -D 'Output="Fit ring"' -o fit.stl praki-dry-box.scad
openscad -o /tmp/x.stl praki-dry-box-test.scad   # tests: exit 0 = pass
```

## Print

The model is designed for a 0.4 mm nozzle. Everything prints **without supports or a brim**, and the whole kit takes about 30 g of filament.

| Part | Material | Filament | Why |
|---|---|---|---|
| Desiccant pod (chamber) | PETG or PLA | ~10 g | Carries no constant load. PETG if the box sits somewhere warm. |
| Pod spring | **PETG** | ~13 g | Its spring stays flexed for months. PLA is strong enough on day one, but it creeps under constant load and softens near 55 °C, so it would slowly lose its grip on the spool. PETG holds up, and it's tougher. |
| Hygrometer plug | **PETG** | ~5 g | The press fit grips without cracking; PLA can split. |
| Sliding lid | PLA or PETG | ~2 g | No load. |

- Orientations as exported: the chamber **upside down**, its port and vents on the bed; the spring upright. 0.2 mm layers, 3 perimeters (1.2 mm walls), 15 % infill. The parts are almost all walls, so infill barely matters.
- The chamber's rails, stop and top vents print straight off the bed. Its floor is the last thing printed, a bridge of about 29 mm; keep bridge cooling on, since PETG bridges less cleanly than PLA (most slicers' PETG profiles do).
- The spring part stands on the bed: beams, arm, shoe floor and ribs. The rib windows have pointed tops, the nose's foot bridges 16 mm between ribs, and the dovetail socket's ceiling slopes at 45° from the solid behind it, so it needs no support. The dovetail is deliberately lopsided (a 45° upper face, a steeper lower one) so that both parts print it without support.
- The rail beads and the lid's edge grooves have 45° (diamond) sections, so nothing overhangs past 45°. Your Lattice lids and funnel still fit: the diamond bead sits inside their round grooves.
- The pod's two spring beams are 1.6 mm thick: 4 lines with a 0.4 mm nozzle. Check in the slicer preview that they print solid, with no gap in the middle.

## Use

1. **Fit:** print the Fit ring and press it into the lid's round opening, from the top with the flip cap open. It should go in firmly and stay put. Then check that the cap still closes. If it's loose or won't go in, change `Plug_diameter` in 0.2 mm steps.
2. **Hygrometer:** press the hygrometer face-down into the plug. Then press the plug into the opening, face up, until its top is flush. Pry the hygrometer out at the two notches.
3. **Desiccant:** to fill, slide the lid out of the port and slide the Lattice funnel's tab in its place, outlet end first, until it hits the stop. Pour in beads of **2 mm or larger** (the slots are 1.2 mm), about 30 mL or 21 g, then swap the funnel back for the lid. The open cells in front of the chamber are the shim and spring, not desiccant space.
4. **Assemble:** stand both parts on the table, the spring part against the chamber's front wall but shifted away from the port end. Slide it sideways, toward the port end, onto the horizontal dovetail tongue until the socket's closed end stops it and the two port-end faces line up. The dovetail holds the parts together up, down, front and back. The only way apart is sliding the spring part back the way it came, away from the port end, about 8 mm. In the box, both parts span the box's width with about 1 mm to spare at each side, so the side walls stop that slide. The pod stays together with or without a spool, however the box is moved or turned. To take it apart, lift the pod out and slide the spring part off.
5. **Install:** stand the pod at the far end, its chamber against the end wall and its nose toward the middle. Put the spool in, push the nose back toward the chamber with a finger, and lower the spool onto the floor against the other end wall. Let go: the nose rests on the spool's rims and the spring keeps the spool pressed against the end wall under the lid opening.

The shim fits spools from `Spool_min_diameter` to `Spool_max_diameter` (196–205 mm), standing on the floor. It stops the spool rolling along the box. Sideways, along the spool's axis, it holds the spool only by the spring's pressure and friction.

21 g of silica gel is plenty for a 4 L box. The air inside holds under 0.1 g of water, so the charge mostly absorbs what gets in past the seal and each time you open the lid. Recharge it when the hygrometer reading climbs. Raise `Desiccant_ml` for longer between recharges.
