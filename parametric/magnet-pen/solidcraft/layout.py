"""Writes the two views of the pen next to magnet-pen-v2.sc (parts only, as assembled):

    magnet-pen-assembly.sc   parts put together, with the magnets as reference bodies. Never print from this one.
    magnet-pen-print.sc      printed parts only, laid out on the bed, print face down
    ../magnet-pen-print.3mf  the same layout for the slicer, one object per part

    python3 build.py && solidcraft-cli run build.json --save magnet-pen-v2.sc && python3 layout.py
"""
import json, os, struct, subprocess, sys
os.chdir(os.path.dirname(os.path.abspath(__file__)))
def cli(*a):
    r = subprocess.run(["solidcraft-cli", "run", *a], capture_output=True, text=True)
    if r.returncode: sys.exit(r.stderr[-800:])
cli("assembly.json", "--save", "magnet-pen-assembly.sc")
cli("export.json", "--in", "magnet-pen-v2.sc", "--quiet")           # the STLs give each part's print-oriented extents

def bbox(f):
    d = open(f, "rb").read(); n = struct.unpack("<I", d[80:84])[0]
    v = [struct.unpack_from("<9f", d, 84 + 50*i + 12) for i in range(n)]
    c = [[t[k+j] for t in v for k in (0, 3, 6)] for j in range(3)]
    lo, hi = [min(a) for a in c], [max(a) for a in c]
    # After the X rotation the pickup and ejector ends are at maximum Y.
    # Check the end chord, since the rack alone can give a misleading Z minimum.
    chord = {"inner-rack.stl": 1.497, "outer-rack.stl": 2.375}.get(os.path.basename(f))
    if chord:
        end = [x for x,y,z in zip(*c) if y > hi[1] - .001 and z < lo[2] + .001]
        width = max(end) - min(end) if end else 0
        print(f"{f} bed chord {width:.3f} mm, expected {chord:.3f} mm")
        if abs(width - chord) > .01:
            sys.exit(f"{f} unsupported or changed footprint")
    return lo, hi
PARTS = (("Tip","tip",None),("Gear","gear","90 deg"),("Inner rack","inner-rack","90 deg"),("Outer rack","outer-rack","90 deg"),
         ("Base plate","base-plate","90 deg"),("Collar plus","collar-plus","180 deg"),("Collar minus","collar-minus","180 deg"))
C, x = [], 0.0
for body, f, turn in PARTS:                                      # a row along X, 8 mm apart, everything on z = 0
    lo, hi = bbox(f"../{f}.stl")
    if turn: C.append({"command":"solid.move","params":{"bodies":[body],"axis":[1,0,0],"angle":turn,"origin":["0 mm"]*3}})
    C.append({"command":"solid.move","params":{"bodies":[body],"translate":[f"{x - lo[0]:.4f} mm", f"{-lo[1]:.4f} mm", f"{-lo[2]:.4f} mm"]}})
    x += hi[0] - lo[0] + 8
C.append({"command":"file.export_3mf","params":{"path":os.path.abspath("../magnet-pen-print.3mf"),"quality":"fine"}})
json.dump({"commands":C}, open("print.json", "w"), indent=0)
cli("print.json", "--in", "magnet-pen-v2.sc", "--save", "magnet-pen-print.sc", "--quiet")
print("wrote magnet-pen-assembly.sc, magnet-pen-print.sc, ../magnet-pen-print.3mf")
