# praki-dry-box/AGENTS.md

Read `praki-dry-box.md` (the design contract) before any change. Nothing here is print-validated. Say so until a Fit ring print confirms `Plug_diameter`, then record the measured value in the `.json` sets and the contract.

- **Scope**: filament *storage* in a stock PRAKI 4L box. The original lid and flip cap stay. Feeding filament out of the box is out of scope.
- **Sensor isolation is the point of the split**: never put desiccant in the plug, and keep the pod at the far end of the box. A one-piece cup with the hygrometer over the desiccant was rejected because it reads biased-low RH.
- **The pod is also the spool shim** (user request): one print must hold every 1 kg spool from `Spool_min_diameter` to `Spool_max_diameter`, plastic or cardboard. The parallelogram spring absorbs the size range; keep Tests H, K, L, R passing. The spring must only bend in plan (stress along the layers): never design a printed flexure that bends across the layers.
- **Desiccant charge is right-sized, not maximised** (user request): the chamber holds `Desiccant_ml` to 1.5× (Test J). Don't grow the chamber to fill spare space.
- **Sets**: one per hygrometer preset in `praki-dry-box.json`. A new preset gets a new set, a `HYGROMETERS` row, and a README table row.
- **Outputs**: `Output` picks `Hygrometer plug`, `Desiccant pod`, `Pod spring`, `Sliding lid`, `Fit ring`, or `Preview`. Re-render all six for every set after a change.
- **Fill port compatibility is a user constraint**: the port must keep taking the AMS 2 Pro Lattice Dry Pods' Large Lid and Funnel (MakerWorld 2320073) the user already printed. The port parameters are measured values, not tunables (Tests M, O, P).
- **Tests** set `Output = "None"` and emit a marker cube.
- **`-D 'Output=...'` loses to a `.json` set** in this OpenSCAD (2021.01): a set's value wins over `-D`. So the sets carry no `Output`; keep it that way, or every render comes out as that set's output.
- **Check overhangs layer by layer, not just by face angle**: a 45° face whose lowest edge floats (a symmetric dovetail's flank or lip) still needs support. Slice the mesh and make sure every layer's area rests on the layer below or is a bridge anchored at both ends; slice between vertex heights, not exactly on them. This is why the dovetail is lopsided (constraint 10).
- **Check meshes, not just exit codes**: faces meant to be coplanar but computed by different sums (`-1 + (pod_h + 1)` vs `pod_h`) leave slivers that turn into non-manifold edges once the part is flipped for printing. `chamber()` trims to a polygon built from `pod_h` itself for this reason.
- **Fit checks live in the model** (`hyg_failures()`, `bezel_flush()`): the model asserts them for the selected hygrometer, and the tests reuse them.
- **Print orientations**: the plug prints face-down, the chamber upside down, the spring part upright, the lid flat. The pod is split at a horizontal dovetail (Test T), which the box's side walls keep from sliding apart, because the one-piece upright pod drew slicer supports under the port's rails; keep the split. Keep every feature support-free (no overhang past 45°, no bridge past 40 mm) and lean: the pod is ~19 cm³ in two parts, and a change that adds plastic says why in the contract. Print the pod and plug in PETG (spring creep, press fit).
- **Snug corners** (user request): both pod corners against the end wall follow the box's corner radius; the port sits `port_x` in from the end wall so the lid channel opens through a flat face (Test N).
- **Pod modelling frame**: `pod()` is built with its side profile in XY and its width along Z, then `pod_upright()` turns it upright for export and preview. Edit in the modelling frame.
- **Licences**: the fit numbers come from published PRAKI models (see the contract's Sources), several of them CC BY-NC(-SA). Use measured dimensions only; copy no geometry or files. This repo is MIT.
