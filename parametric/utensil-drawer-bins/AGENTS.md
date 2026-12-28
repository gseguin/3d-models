# utensil-drawer-bins

A SolidCraft part, not OpenSCAD: `solidcraft/build.py` is the source of truth. `build.json` and
`utensil-drawer-bins.sc` are generated from it, so carry changes made in the app back into the script.

```bash
cd solidcraft
python3 build.py && solidcraft-cli run build.json --save utensil-drawer-bins.sc --quiet   # rebuild
python3 check.py                                                                        # tests: exit 0 = pass
```

- Frame: drawer centre at X 0, Y 0, front toward -Y, drawer floor at Z 0. Front and back prints meet at Y 0 and stay open there.
- `column()` builds one full-depth column, then splits it. The two hand valleys are shared cutter bodies, removed at the end.
- The fractional cells are on the outer side of the turner and ladle columns only (`side=-1` and `side=1`).
- `cell`, `narrow` and `gap` match the user's own baseplate. Don't change them for another reason.
- Tight spots: the ladle clears an assumed 78 mm drawer opening by about 6 mm, and the ladle dish leaves the thinnest wall,
  about 1 mm, above the gaps between feet. Raising `wall_h` or `bowl_floor` uses up the first; lowering `bowl_floor` uses up the second.
- Edge picks for fillets use default values, so change parameters in the saved `.sc`. After editing a default in
  `build.py`, rebuild and run `check.py`.
- `check.py` compares volumes with the approved design. Update `REF` when a shape changes on purpose.
- STLs are not committed (`*.stl` is ignored).
