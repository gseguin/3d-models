"""Checks utensil-drawer-bins.sc with solidcraft-cli. Exit 0 = every check passes.

    python3 build.py && solidcraft-cli run build.json --save utensil-drawer-bins.sc && python3 check.py
"""
import json, math, os, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
os.chdir(os.path.dirname(os.path.abspath(__file__)))
SC = "utensil-drawer-bins.sc"
fails = 0

def run(cmds, *params):
    with tempfile.TemporaryDirectory() as d:
        json.dump({"commands": cmds}, open(d + "/c.json", "w"))
        a = ["solidcraft-cli", "run", d + "/c.json", "--in", SC, "--results", "--quiet", "--json-out", d + "/o.json"]
        for p in params: a += ["--param", p]
        r = subprocess.run(a, capture_output=True, text=True)
        if r.returncode: sys.exit(f"solidcraft-cli failed {params}: " + r.stderr[-800:])
        o = json.load(open(d + "/o.json"))
    r = (o["results"] if isinstance(o, dict) else o)[-1]
    return r.get("result", r)
def bodies(*params): return {b["name"]: b for b in run([{"command": "inspect.measure", "params": {}}], *params)["bodies"]}
def check(label, ok, got):
    global fails; fails += not ok
    print(("PASS " if ok else "FAIL ") + label + f"  [{got}]")

# Volumes (mm3) of the approved design, without the handle rests.
REF = {"Turner front": 171796, "Turner back": 187713, "Metal spoon front": 145348, "Metal spoon back": 160161,
       "Everyday front": 143227, "Everyday back": 142113, "Tongs front": 137095, "Tongs back": 151437,
       "Wooden spoon front": 145348, "Wooden spoon back": 160161, "Ladle front": 165357, "Ladle back": 181778}
HALF = {"Turner": 50.525, "Metal spoon": 40.15, "Everyday": 40.15, "Wooden spoon": 40.15}   # half the inside width
RESTS = {"Turner": (30, 14.5, 14), "Metal spoon": (32, 14, 17), "Everyday": (38, 9.5, 10), "Wooden spoon": (32, 7.5, 15.5)}
def rest_area(h):                                # side view above the tray floor, two 5 mm crown radii taken off
    t = math.atan((h + 1) / 9)
    return 14*h + 9*h*h/(h + 1) - 2*25*(math.tan(t/2) - t/2)
want = dict(REF)
for k, (handles, l, r) in RESTS.items():
    want[k + " front"] += (HALF[k] - handles/2 - 2) * (rest_area(l) + rest_area(r))

with ThreadPoolExecutor(3) as ex:                 # separate headless runs
    base = ex.submit(bodies)
    clash = ex.submit(run, [{"command": "inspect.interference", "params": {}}])
    other = ex.submit(bodies, "turner_left_rest=10 mm", "everyday_handles=40 mm", "dip_h=18 mm")
    m, c, o = base.result(), clash.result(), other.result()

check("A: 12 closed bodies", set(m) == set(want) and all(b["closed"] for b in m.values()), len(m))
worst = max(want, key=lambda n: abs(m[n]["volume_mm3"]/want[n] - 1))
check("B: volumes match the approved design within 0.01 %", abs(m[worst]["volume_mm3"]/want[worst] - 1) < 1e-4,
      f"worst {worst} {m[worst]['volume_mm3']:.1f}, want {want[worst]:.1f}")
size = lambda b: [b["bbox"]["max"][i] - b["bbox"]["min"][i] for i in range(3)]
check("C: every print fits 325 x 320 mm", all(size(b)[0] < 325 and size(b)[1] < 320 for b in m.values()),
      [round(max(size(b)[i] for b in m.values()), 2) for i in range(3)])
lo, hi = min(b["bbox"]["min"][0] for b in m.values()), max(b["bbox"]["max"][0] for b in m.values())
check("D: bins span the 545.5 mm baseplate less 0.25 mm a side", abs(lo + 272.5) < .01 and abs(hi - 272.5) < .01, (round(lo, 3), round(hi, 3)))
check("E: no bins overlap", not c.get("unchecked") and not [i for i in c["interferences"] if i["volume_mm3"] > .01], len(c["interferences"]))
check("F: rebuilds with other rest, channel and valley sizes", set(o) == set(m) and all(b["closed"] for b in o.values())
      and o["Turner front"]["volume_mm3"] != m["Turner front"]["volume_mm3"], round(o["Turner front"]["volume_mm3"], 1))
sys.exit(1 if fails else 0)
