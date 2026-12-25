"""Checks magnet-pen-v2.sc with solidcraft-cli. Exit 0 = every check passes.

    python3 build.py && solidcraft-cli run build.json --save magnet-pen-v2.sc && python3 check.py

magnet-pen-v2.sc holds the printed parts only. The checks run on a scratch build of assembly.json, which adds the magnets.
"""
import json, os, subprocess, sys, tempfile
os.chdir(os.path.dirname(os.path.abspath(__file__)))
O, I, G, B, N, C = "Outer rack", "Inner rack", "Gear", "Base plate", "Tip", "Collar plus"
MP, MB, MK = "Magnets plate", "Magnets button", "Magnet pick-up"
fails = 0
REF = tempfile.mkdtemp() + "/reference.sc"
r = subprocess.run(["solidcraft-cli", "run", "assembly.json", "--save", REF], capture_output=True, text=True)
if r.returncode: sys.exit("reference build failed: " + r.stderr[-800:])

def run(cmds, params=(), design=None):
    with tempfile.TemporaryDirectory() as d:
        src, out = d + "/c.json", d + "/o.json"
        json.dump({"commands": cmds}, open(src, "w"))
        a = ["solidcraft-cli", "run", src, "--in", design or REF, "--results", "--quiet", "--json-out", out]
        for p in params: a += ["--param", p]
        r = subprocess.run(a, capture_output=True, text=True)
        if r.returncode: sys.exit("solidcraft-cli failed: " + r.stderr[-800:])
        d = json.load(open(out))
    r = (d["results"] if isinstance(d, dict) else d)[-1]
    return r.get("result", r)
def move(bodies, t): return {"command":"solid.move","params":{"bodies":bodies,"translate":[f"{v} mm" for v in t]}}
def turn(body, axis, ang, o): return {"command":"solid.move","params":{"bodies":[body],"axis":axis,"angle":f"{ang} deg","origin":o}}
def clash(pre=(), params=(), bodies=None, tol=0.01):
    """Overlapping pairs above tol mm3 (thread flanks touch by 0.001 at one mating angle)."""
    p = {"bodies": bodies} if bodies else {}
    r = run([*pre, {"command":"inspect.interference","params":p}], params)
    if r.get("unchecked"): sys.exit(f"unchecked pairs: {r['unchecked']}")
    return [(i["a"], i["b"], round(i["volume_mm3"], 3)) for i in r["interferences"] if i["volume_mm3"] > tol]
def gaps(params=()):
    r = run([{"command":"inspect.clearance","params":{"clearance":12,"bodies":[O,I,G,B,N,C,MP,MB,MK]}}], params)
    return {frozenset((n["a"], n["b"])): n["distance_mm"] for n in r["near"] + r["overlaps"] if "distance_mm" in n}
def check(label, ok, got):
    global fails; fails += not ok
    print(("PASS " if ok else "FAIL ") + label + f"  [{got}]")

m = {b["name"]: b for b in run([{"command":"inspect.measure","params":{}}])["bodies"]}
s = run([{"command":"inspect.measure","params":{}}], design="magnet-pen-v2.sc")["bodies"]
check("A0: saved design holds the 7 printed parts and no magnet", len(s) == 7 and not any("agnet" in b["name"] for b in s), sorted(b["name"] for b in s))
check("A: 10 closed bodies", len(m) == 10 and all(b["closed"] for b in m.values()), len(m))
for body in (C, "Collar minus"):
    box = m[body]["bbox"]
    spans = [round(b-a,3) for a,b in zip(box["min"],box["max"])]
    check(f"A: {body} 15.5 wide, 14.2 across flats", spans[:2]==[15.5,14.2], spans)
for body,depth in ((I,1.3),(O,2.2)):
    y = m[body]["bbox"]["min"][1]
    check(f"A: {body} bed plane at {-depth}", abs(y+depth)<.001, y)
z = lambda b, k: m[b]["bbox"][k][2]
check("B: tip face at 0, collar top 118.1, button 7.5 proud", abs(z(N,"min")) < .01 and abs(z(C,"max")-118.1) < .01
      and abs(z(O,"max")-z(C,"max")-7.5) < .01, (z(N,"min"), z(C,"max"), z(O,"max")))
check("C: pick-up magnet 0.75 behind the ejector face at rest", abs(z(MK,"min")-z(O,"min")-.75) < .01, z(MK,"min")-z(O,"min"))
p = {b["name"]: b for b in run([{"command":"inspect.measure","params":{}}], ["press=5"])["bodies"]}
d = p[MK]["bbox"]["min"][2] - p[O]["bbox"]["min"][2]
check("D: pressed, ejector 5 out and magnet 10.75 behind its face", abs(p[O]["bbox"]["min"][2]+5) < .01 and abs(d-10.75) < .01, (p[O]["bbox"]["min"][2], d))

for q in (0, .25, .5, .75, 1, 1.3, 1.7, 2.1, 2.5, 3, 3.3, 3.8, 4.3, 5, 5.4):
    c = clash(params=[f"press={q}"]); check(f"E: no collision at press {q}", not c, c)
for offset,body,stop in ((-.1,C,"return"), (5.5,N,"ejection")):
    c = clash(params=[f"press={offset}"], bodies=[O,body])
    check(f"E: {stop} stop blocks 0.1 mm excess travel", bool(c), c)
c = clash([turn(G,[0,1,0],18,["0 mm","0 mm","gear_z"])]); check("F: test is live, a mis-phased gear is caught", len(c) == 2, c)

g, h = gaps(), gaps(["press=5"])
check("G: spring magnets 6 apart released, 1 apart pressed", abs(g[frozenset((MP,MB))]-6.1) < .02 and abs(h[frozenset((MP,MB))]-1.1) < .02,
      (g[frozenset((MP,MB))], h[frozenset((MP,MB))]))
v = min(g[frozenset((O,MK))], h[frozenset((O,MK))]); check("H: pick-up magnet clear of the ejector cup by >= 0.19 (0.2 at the side, 0.25 at the floor)", v >= .19, round(v,3))
for a, b, lo in ((O,B,.19),(I,B,.19),(O,I,.19),(I,C,.19),(O,N,.19),(I,N,.19),(B,N,.19),(B,C,.19),(O,G,.1),(I,G,.1),(G,B,.09)):
    v = min(g[frozenset((a,b))], h[frozenset((a,b))]); check(f"H: {a} / {b} gap >= {lo}", v >= lo, round(v,3))

# Printed fit: 0.25 mm of elephant foot on a part's bed edges plus a bore 0.1 mm undersize in radius uses 0.35 mm.
# The nominal gaps above pass without this allowance, so push each part sideways by it against the collar.
FIT = 0.35
for body in (O, I, B):
    for t in ((FIT,0,0), (-FIT,0,0), (0,FIT,0), (0,-FIT,0)):
        c = clash([move([body],t)], bodies=[body,C]); check(f"P: {body} has {FIT} mm print allowance in the collar, toward {t[:2]}", not c, c)

v = g[frozenset((I,C))]; check("Q: bore is 0.4 clear of the rack, so the thread stops at the coupling", abs(v-.4) < .01, round(v,3))

# Assembly, in order: each part slides in along its path without a collision
IN = [I, MK]
for k in (2, 5, 8, 11, 14.3): c = clash([move(IN,(0,0,k))], bodies=[O,*IN,MB]); check(f"I: inner rack slides into the sleeve, {k} up", not c, c)
PL = [B, G, MP]
for k in (.5, 1.5, 3, 4.5, 6, 8): c = clash([move(PL,(0,-k,0))], bodies=[O,I,*PL,MB,MK]); check(f"J: plate with gear lays in from the back, {k} out", not c, c)
for k in (1, 4, 7, 10, 14, 18): c = clash([move([N],(0,0,-k))], bodies=[O,I,*PL,MB,MK,N]); check(f"K: tip slides on, {k} below", not c, c)
for k in (9, 20, 45, 70, 100): c = clash([move([C],(0,0,k))], bodies=[O,I,*PL,MB,MK,C,N]); check(f"L: collar slides over, {k} up", not c, c)
c = [a for a in (0, 30, 60) if not clash([turn(C,[0,0,1],a+.001,["0 mm"]*3)])]; check("M: threads mesh", len(c) >= 2, c)
for ps in (["stroke=4 mm"], ["stroke=4 mm","press=4 mm"], ["mag_fit=0.2 mm"], ["fit=0.25 mm"], ["mesh_gap=0.15 mm"], ["gear_z=62 mm"], ["cup_z=100 mm"]):
    c = clash(params=ps); check(f"N: rebuilds clean with {ps}", not c, c)
print("FAILED" if fails else "ALL PASS", fails); sys.exit(bool(fails))
