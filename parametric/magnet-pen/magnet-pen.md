# Magnet pen design contract

The model uses a 3 × 2 mm pickup and six 5 × 2 mm return magnets. Preserve the 10-tooth pinion,
opposed racks, M12×1.5 coupling and rear assembly path. The head remains open on the plate side.

## Stops and travel

The repelling stacks drive the head against the collar. Set collar_in to head_z so the ejector rests
flush. The former 0.10 mm of free travel consumed 0.20 mm of the 0.25 mm pickup floor gap as the racks
moved in opposite directions. The extra 0.10 mm of collar cap forms the stop and preserves button height.
Nominal travel is 5 mm with a further 0.4 mm before the arm hits the tip slot. Magnet separation from
the ejector face grows from 0.75 to 10.75 mm over nominal travel.

## Bed faces and grip

Trim the whole inner rack at Y = −1.30 mm. The 3 mm post loses a 0.20 mm segment and retains a
1.497 mm bed chord. The remaining tooth face overlaps the gear by 3.50 mm. A deeper cut would
sacrifice more glue area and tooth engagement. Keep the outer flat at −2.20 mm for a 2.375 mm chord.
The sleeve flat leaves 0.50 mm under the bore. The ejector floor is 0.50 mm: at 0.40 mm
it is thinner than a 0.42 mm outer wall line and the Classic wall generator drops it. Thicker weakens the hold.
`ORSleeveWeb` ties the sleeve to the arm at bed level, so the sleeve does not start as a separate strip.
These thin sections and the rack root edges favor a 0.2 mm nozzle.

Cut the two flare flats at ±7.10 mm on Y. They clear the raised markings (7.00 mm radius), leave
the thread untouched and give a 6.21 mm land on the 15.50 mm flare. Preserve both polarity variants.

## Collar fit

The racks and base plate each have a sharp corner at full radius on their bed face, so elephant foot adds straight to
their radius. 0.25 mm of foot plus a bore 0.1 mm undersize uses 0.35 mm, so `body_gap` is 0.4 mm. The former 0.2 mm
bound in the collar. The bore grew (5.0 to 5.2 mm radius) and the 13 mm grip did not, leaving a 1.3 mm wall. The racks
stay at 4.8 mm radius because their roots are already 0.5 mm. The button hole opens on the collar's bed face, so
`button_gap` is 0.4 mm too. The cost is rack play: pushed fully outward, a rack keeps 0.4 mm of its 0.8 mm tooth overlap.

## Change impact

- Changes to rack_r, body_gap or bore_r require the print allowance check (P), tooth overlap and grip wall checks.

- Changes to head_z, collar_in or stroke require stop, spring gap, pickup and insertion checks.
- Changes to post_flat or bed_flat require STL footprint, tooth engagement and sleeve wall checks.
- Changes to flat_r or grip_r require checking the marking envelope, thread wall and both collar widths.
- Rebuild the assembly and print layout from the same parameter set. Reference magnets stay out of exports.
