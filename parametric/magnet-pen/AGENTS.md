# magnet-pen

A SolidCraft part, not OpenSCAD: `solidcraft/build.py` is the source of truth. `build.json`, `export.json`,
`magnet-pen-v2.sc` and the STLs are generated from it.

```bash
cd solidcraft
python3 build.py && solidcraft-cli run build.json --save magnet-pen-v2.sc > /dev/null   # rebuild
python3 check.py                                                                      # tests: exit 0 = pass
python3 layout.py                                                                     # STLs, assembly .sc, print-layout .sc and .3mf
solidcraft-cli run export.json --in magnet-pen-v2.sc --quiet                             # print-oriented STLs
```

- `press` moves the mechanism (0 released, `stroke` pressed). Leave it at 0 in the saved file.
- Frame: tip face at Z 0, outer rack +X, inner rack -X, base plate -Y. The racks mesh opposite sides of the gear,
  so they move by equal and opposite amounts.
- `check.py` covers the stroke, gaps, magnet spacing and each assembly move (I to L)
  and a 0.35 mm sideways print allowance in the collar (P). Two constraints come from assembly:
  the shroud stays open at the back for the plate's cup, and `relief_top` lets the inner rack lift out of the sleeve.
- Thread size (M12x1.5), tooth count (10) and the radii derived from the 5 mm magnet are tied together. Another magnet
  diameter needs a new layout, not a parameter change.
- Thin by design: rack roots are 0.5 mm at the two edges (1.2 mm mid-width), sleeve and cup walls 0.8 mm.

- The original magnet-pen.sc is a legacy copy. Build and check the v2 file. See magnet-pen.md for the stop,
  rack bed faces and collar flats. Verify both rack footprints after exporting.
