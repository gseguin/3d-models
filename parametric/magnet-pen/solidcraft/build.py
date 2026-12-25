"""Writes build.json: the SolidCraft command script for magnet-pen.

    python3 build.py && solidcraft-cli run build.json --save magnet-pen-v2.sc

This script is the source of truth. Assembly frame: pen axis on Z, tip face at z = 0,
outer rack on +X, inner rack on -X, base plate at the back (-Y).
`press` moves the mechanism: 0 = released (holds a magnet), `stroke` = button down.
"""
import json, math, os

P = [  # name, expression, unit (None = mm)
 # hardware
 ("mag_d","5 mm"),("mag_h","2 mm"),("pick_d","3 mm"),("pick_h","2 mm"),("mag_fit","0.15 mm"),
 # motion
 ("stroke","5 mm"),("press","0 mm"),("over","0.4 mm"),("spring_gap","stroke + 1 mm"),("tip_floor","0.5 mm"),("pick_recess","tip_floor + 0.25 mm"),
 # envelope (radii)
 ("rack_r","4.8 mm"),("plate_r","rack_r"),("body_gap","0.4 mm"),("bore_r","rack_r + body_gap"),   # body_gap: elephant foot + bore shrinkage
 ("slide","0.2 mm"),("fit","0.2 mm"),("button_gap","0.4 mm"),
 ("wall","1.3 mm"),("grip_r","bore_r + wall"),("flare_r","7.75 mm"),
 ("rack_hw","mag_d/2"),("rack_in","1.2 mm"),("arm_in","1.8 mm"),
 # gear and racks
 ("gm","0.6 mm"),("rp","5 * gm"),("pitch","gm * pi"),("mesh_gap","0.1 mm"),("rack_tip","rp + mesh_gap - 0.75*gm"),
 ("gear_z","58 mm"),("gear_hw","2.2 mm"),("post_r","1.1 mm"),("gear_bore_r","post_r + fit"),
 ("near","3.9 mm"),("far","3.8 mm + stroke + over"),
 # tip
 ("tip_h","10 mm"),("spigot_h","8 mm"),("tip_r","4 mm"),("tip_top_r","7.1 mm"),
 ("sleeve_r","mag_d/2"),("sleeve_bore_r","1.7 mm"),("pick_r","pick_d/2"),
 ("slot_floor","8 mm"),("arm_z","slot_floor + stroke + over"),("sleeve_top","arm_z + 3.2 mm"),
 ("in_z","sleeve_top + 0.4 mm"),("in_arm_top","in_z + 4 mm"),
 ("relief_top","in_arm_top + sleeve_top - pick_recess - pick_h + 0.5 mm"),   # inner rack lifts out of the sleeve
 # base plate
 ("plate_f","2.7 mm"),("plate_b","3.9 mm"),("plate_hw","3.6 mm"),("fin_hw","0.95 mm"),
 ("tongue_hw","1.6 mm"),("tongue_z","tip_h + 1 mm"),
 # spring stack
 ("cup_z","95 mm"),("cup_r","mag_d/2 + mag_fit + 0.8 mm"),("cup_top","cup_z + 1.5 mm + 4*mag_h"),
 ("step_z","cup_top + spring_gap"),("pocket_z","step_z + 2*mag_h + 0.1 mm"),("head_z","pocket_z + 1.2 mm"),
 ("shroud_z","cup_z - 2 mm"),("shroud_in","cup_r + slide"),
 ("collar_in","head_z"),("collar_top","collar_in + 2.3 mm"),
 ("button_r","3 mm"),("button_z","collar_top + stroke + 2.5 mm"),
 ("post_flat","pick_r - 0.2 mm"),("flat_r","grip_r + 0.6 mm"),
 ("bed_flat","2.2 mm"),("mark_h","0.5 mm"),("mark_l","4 mm"),("mark_w","1.2 mm"),
]
V = {}                                            # default values, for edge and face picks
for n, e in P: V[n] = eval(e.replace(" mm", ""), {"pi": math.pi}, V)

C = [{"command":"file.new","params":{"name":"magnet-pen"}}]
def cmd(c, **p): C.append({"command":c,"params":p})
for n, e in P: cmd("parameters.add", name=n, expression=e)

def box(name, op, x, y, z, **kw):                 # (lo, hi) expression per axis
    cmd("solid.box", name=name, operation=op, corner=[f"{a[0]}" for a in (x,y,z)],
        length=f"({x[1]}) - ({x[0]})", width=f"({y[1]}) - ({y[0]})", height=f"({z[1]}) - ({z[0]})", **kw)
def cyl(name, op, r, z, x="0 mm", **kw):
    cmd("solid.cylinder", name=name, operation=op, base=[x,"0 mm",f"{z[0]}"], radius=r,
        height=f"({z[1]}) - ({z[0]})", **kw)
def cone(name, op, r0, r1, z, x="0 mm", **kw):
    cmd("solid.cone", name=name, operation=op, base=[x,"0 mm",f"{z[0]}"], radius=r0, top_radius=r1,
        height=f"({z[1]}) - ({z[0]})", **kw)
def prism(name, op, plane, offset, pts, dist, **kw):
    cmd("sketch.create", plane=plane, offset=offset, name=name+"Sketch")
    cmd("sketch.line", closed=True, points=pts)
    cmd("sketch.finish")
    cmd("solid.extrude", name=name, distance=dist, direction="positive", operation=op, **kw)
def color(body, c): cmd("appearance.assign", bodies=[body], color=c)
HW = ("-rack_hw", "rack_hw")

# ---------------------------------------------------------------- rack teeth
PA = math.tan(math.radians(25))
def rack_teeth(tag, body, side, first):
    """Six tooth spaces on one rack; a space is centred on the gear axis at rest, 0.05 mm wide of nominal."""
    s = "" if side > 0 else "-"
    def pt(dx, sg):                               # dx from the pitch line, + is into the rack
        return [f"{s}(rp + mesh_gap + {dx}*gm)", f"-(gear_z + ({first})*pitch + ({sg})*(pitch/4 + 0.05 mm - {dx}*gm*{PA:.6f}))"]
    prism(tag+"Space", "cut", "XZ", "-rack_hw - 1 mm", [pt(-0.9,-1), pt(1,-1), pt(1,1), pt(-0.9,1)],
          "2*rack_hw + 2 mm", targets=[body])
    cmd("solid.pattern.rectangular", name=tag+"Teeth", features=[tag+"Space"], dir1=[0,0,1], count1=6, spacing1="pitch")

# ---------------------------------------------------------------- outer rack (button, shroud, ejector sleeve)
O = "Outer rack"; T = dict(targets=[O])
box("ORArm","new",("arm_in","bore_r"),HW,("arm_z","relief_top"),body_name=O)
box("ORGuideLow","join",("rack_in","bore_r"),HW,("relief_top","gear_z - near"),**T)
box("ORStrip","join",("rack_tip","bore_r"),HW,("gear_z - near","shroud_z + 1 mm"),**T)
box("ORGuideHigh","join",("rack_in","bore_r"),HW,("gear_z + far","gear_z + far + 5 mm"),**T)
cyl("ORHead","join","rack_r + 0.5 mm",("shroud_z","head_z"),**T)
cyl("ORRound","intersect","rack_r",("0 mm","head_z"),**T)
cyl("ORShroudBore","cut","shroud_in",("gear_z + far + 5 mm","step_z"),**T)
box("ORShroudMouth","cut",("-shroud_in","shroud_in"),("-bore_r - 1 mm","0 mm"),("shroud_z","step_z"),**T)  # the cup enters from the back
cyl("ORPocket","cut","mag_d/2 + mag_fit",("step_z - 0.5 mm","pocket_z"),**T)
box("ORPocketMouth","cut",("-mag_d/2 - mag_fit","mag_d/2 + mag_fit"),("-bore_r - 1 mm","0 mm"),("step_z - 0.5 mm","pocket_z"),**T)
cyl("ORButton","join","button_r",("head_z - 0.5 mm","button_z"),**T)
cyl("ORSleeve","join","sleeve_r",("0 mm","sleeve_top"),**T)
cyl("ORSleeveBore","cut","sleeve_bore_r",("tip_floor","sleeve_top + 1 mm"),**T)   # closed, flat ejector face
cmd("solid.chamfer", name="ORButtonChamfer", edges=[[V["button_r"],0,V["button_z"]]], distance="0.6 mm", body=O)
box("ORPrintFlat","cut",("-10 mm","10 mm"),("-10 mm","-rack_hw"),("shroud_z - 1 mm","button_z + 1 mm"),**T)
rack_teeth("OR", O, +1, -1)
# one bed face for the whole part: the ejector tube gets a flat to print on instead of a tangent line
box("ORBedFlat","cut",("-10 mm","10 mm"),("-10 mm","-bed_flat"),("-1 mm","button_z + 1 mm"),targets=[O])
# ties the sleeve to the arm from the first layer, so the sleeve does not start as a loose strip
box("ORSleeveWeb","join",("1 mm","2 mm"),("-bed_flat","-sleeve_bore_r"),("arm_z","sleeve_top"),targets=[O])

# ---------------------------------------------------------------- inner rack (pick-up post)
I = "Inner rack"; T = dict(targets=[I])
box("IRLow","new",("-bore_r","-rack_in"),HW,("in_z","gear_z - far"),body_name=I)
box("IRStrip","join",("-bore_r","-rack_tip"),HW,("gear_z - far","gear_z + near"),**T)
box("IRGuideHigh","join",("-bore_r","-rack_in"),HW,("gear_z + near","gear_z + near + 4.1 mm"),**T)
box("IRArm","join",("-rack_in - 1 mm","0 mm"),("-pick_r","pick_r"),("in_z","in_arm_top"),**T)
cyl("IRRound","intersect","rack_r",("0 mm","collar_top"),**T)
cyl("IRPost","join","pick_r",("pick_recess + pick_h","in_arm_top"),**T)
rack_teeth("IR", I, -1, -4)
# A chord under the post shares the rack bed plane. The magnet is glued on after printing.
box("IRBedFlat","cut",("-bore_r - 1 mm","bore_r"),("-bore_r","-post_flat"),
    ("0 mm","gear_z + near + 5 mm"),**T)

# ---------------------------------------------------------------- gear: 10 teeth, m 0.6, 25 deg involute
def gear_pts():
    m, z, a = V["gm"], 10, math.radians(25)
    rp = m*z/2; rb = rp*math.cos(a); ra = rp + .75*m; rf = rp - m
    inv = lambda x: math.tan(x) - x
    half = lambda r: (math.pi*m/4 - .05)/rp + inv(a) - inv(math.acos(min(1, rb/r)))
    flank = [(rf, half(rb))] + [(r, half(r)) for r in (rb + (ra-rb)*i/6 for i in range(7))]
    pts = []
    for k in range(z):
        c = 2*math.pi*k/z
        pts += [(r, c - h) for r, h in flank] + [(r, c + h) for r, h in reversed(flank)]
    return [[round(r*math.cos(t), 5), f"-gear_z - ({r*math.sin(t):.5f} mm)"] for r, t in pts]
prism("Gear","new","XZ","-gear_hw",gear_pts(),"2*gear_hw",body_name="Gear")
cmd("solid.cylinder", name="GearBore", operation="cut", base=["0 mm","-gear_hw - 1 mm","gear_z"], axis="Y",
    radius="gear_bore_r", height="2*gear_hw + 2 mm", targets=["Gear"])

# ---------------------------------------------------------------- base plate (gear post, guide fins, magnet cup)
B = "Base plate"; T = dict(targets=[B])
box("Plate","new",("-plate_hw","plate_hw"),("-plate_b","-plate_f"),("tip_h + spigot_h + 0.2 mm","collar_in - 0.3 mm"),body_name=B)
cyl("PlateRound","intersect","plate_r",("0 mm","collar_top"),**T)
box("Tongue","join",("-tongue_hw","tongue_hw"),("-plate_b","-plate_f"),("tongue_z + 0.2 mm","tip_h + spigot_h + 0.7 mm"),**T)
def fin(tag, z0, z1):
    y0, y1, c = "-plate_f - 0.5 mm", "rack_hw", "2 mm"
    prism(tag,"join","YZ","-fin_hw",[[y0,z0],[f"{y1} - {c}",z0],[y1,f"{z0} + {c}"],[y1,f"{z1} - {c}"],[f"{y1} - {c}",z1],[y0,z1]],
          "2*fin_hw",**T)
fin("FinLow","in_arm_top + stroke + over + 0.4 mm","gear_z - 3.8 mm")
fin("FinHigh","gear_z + 3.8 mm","gear_z + far + 5 mm")
for n, r, y1 in (("PostBoss","post_r + 0.9 mm","-gear_hw - 0.1 mm"),("Post","post_r","4.4 mm")):
    cmd("solid.cylinder", name=n, operation="join", base=["0 mm","-plate_f - 0.5 mm","gear_z"], axis="Y",
        radius=r, height=f"({y1}) + plate_f + 0.5 mm", **T)
cyl("Cup","join","cup_r",("cup_z","cup_top"),**T)
cyl("CupBore","cut","mag_d/2 + mag_fit",("cup_z + 1.5 mm","cup_top + 1 mm"),**T)

# ---------------------------------------------------------------- tip
N = "Tip"; T = dict(targets=[N])
cone("TipCone","new","tip_r","tip_top_r",("0 mm","tip_h"),body_name=N)
cyl("Spigot","join","6 mm",("tip_h - 0.5 mm","tip_h + spigot_h"),**T)
# thread relief at the shoulder: an annulus cut
cyl("ReliefTool","new","6.9 mm",("tip_h","tip_h + 1.5 mm"),body_name="ReliefTool")
cyl("ReliefCore","cut","5.05 mm",("tip_h - 1 mm","tip_h + 3 mm"),targets=["ReliefTool"])
cmd("solid.combine", target=N, tools=["ReliefTool"], operation="cut", name="Relief")
cmd("solid.thread", name="TipThread", faces=[{"body":N,"point":[0,6,V["tip_h"]+5]}], designation="M12x1.5",
    modeled=True, clearance="0.15 mm", tip="start", **{"from":[0,6,V["tip_h"]+V["spigot_h"]]})
cyl("TipBore","cut","sleeve_r + fit",("-1 mm","tip_h + spigot_h + 1 mm"),**T)
SL = ("-rack_hw - 0.2 mm","rack_hw + 0.2 mm")
box("TipSlotDeep","cut",("0 mm","bore_r"),SL,("slot_floor","tip_h + 1 mm"),**T)
box("TipSlotOuter","cut",("0 mm","8 mm"),SL,("tip_h","tip_h + spigot_h + 1 mm"),**T)
box("TipSlotInner","cut",("-8 mm","0 mm"),SL,("in_z - 0.6 mm","tip_h + spigot_h + 1 mm"),**T)
box("TongueSlot","cut",("-tongue_hw - fit","tongue_hw + fit"),("-plate_b - fit","-2 mm"),
    ("tongue_z","tip_h + spigot_h + 1 mm"),**T)

# ---------------------------------------------------------------- collars (plus: in place; minus: beside it)
def collar(body, dx, plus):
    t = body.replace(" ",""); T = dict(targets=[body]); X = f"{dx} mm"
    cone(t+"Flare","new","7.2 mm","flare_r",("tip_h","tip_h + 4 mm"),X,body_name=body)
    cyl(t+"FlareMid","join","flare_r",("tip_h + 4 mm","tip_h + 12 mm"),X,**T)
    cone(t+"FlareTop","join","flare_r","grip_r",("tip_h + 12 mm","tip_h + 19 mm"),X,**T)
    cyl(t+"Grip","join","grip_r",("tip_h + 19 mm","collar_top"),X,**T)
    cmd("solid.chamfer", name=t+"TopChamfer", edges=[[dx+V["grip_r"],0,V["collar_top"]]], distance="1 mm", body=body)
    # Two parallel lands clear the raised marks and leave the threaded wall intact.
    for suffix, span in (("Front",("flat_r","flare_r + 1 mm")),("Back",("-flare_r - 1 mm","-flat_r"))):
        box(t+suffix+"Flat","cut",(X+" - flare_r",X+" + flare_r"),span,("tip_h - 1 mm","tip_h + 20 mm"),**T)
    def mark(n, w, h):                            # boxes on +Y, trimmed to a cylinder, then patterned
        cmd("solid.box", name=t+n, operation="new" if n == "BarH" else "join",
            corner=[f"{dx} mm - ({w})/2","grip_r - 1 mm",f"36 mm - ({h})/2"], length=w, width="2 mm", height=h,
            **({"body_name":t+"Mark"} if n == "BarH" else {"targets":[t+"Mark"]}))
    mark("BarH","mark_l","mark_w")
    if plus: mark("BarV","mark_w","mark_l")
    cyl(t+"MarkRound","intersect","grip_r + mark_h",("20 mm","60 mm"),X,targets=[t+"Mark"])
    cmd("solid.pattern.circular", name=t+"MarkRing", bodies=[t+"Mark"], axis={"origin":[dx,0,0],"dir":[0,0,1]}, count=4)
    ring = [t+"Mark"] + [f"{t}Mark ({i})" for i in (2,3,4)]
    cmd("solid.pattern.rectangular", name=t+"MarkRows", bodies=ring, dir1=[0,0,1], count1=6, spacing1="14 mm")
    cmd("solid.combine", target=body, tools=ring + [f"{t}Mark ({i})" for i in range(5,10)]
        + [f"{r} ({i})" for r in ring[1:] for i in range(2,7)], operation="join", name=t+"Marks")
    cyl(t+"Bore","cut","bore_r",("tip_h - 1 mm","collar_in"),X,**T)
    # wider than bore_r: on an equal radius the two faces merge and the thread runs up the whole bore
    cyl(t+"ThreadHole","cut","5.3 mm",("tip_h - 1 mm","tip_h + spigot_h + 0.6 mm"),X,**T)
    cyl(t+"ButtonHole","cut","button_r + button_gap",("collar_in - 1 mm","collar_top + 1 mm"),X,**T)
    cmd("solid.thread", name=t+"Thread", faces=[{"body":body,"point":[dx,5.3,V["tip_h"]+4]}], designation="M12x1.5",
        modeled=True, clearance="0.15 mm", tip="start", **{"from":[dx,5.3,V["tip_h"]]})
collar("Collar plus", 0, True)
collar("Collar minus", 30, False)

# ---------------------------------------------------------------- magnets (reference bodies, never in the saved design)
# build.json and magnet-pen-v2.sc hold the printed parts only, so exporting the whole design never prints a magnet.
# assembly.json adds the magnets for check.py.
MAGS = (("Magnet pick-up","pick_r","pick_recess","pick_h"),("Magnets plate","mag_d/2","cup_z + 1.5 mm","4*mag_h"),
        ("Magnets button","mag_d/2","step_z + 0.1 mm","2*mag_h"))
PRINTED = len(C)
for name, r, z, h in MAGS: cyl(name.replace(" ",""),"new",r,(z,f"({z}) + {h}"),body_name=name)
MAG_STEPS = set(range(PRINTED, len(C)))

# ---------------------------------------------------------------- motion
cmd("solid.move", name="PressOuter", bodies=[O,"Magnets button"], translate=["0 mm","0 mm","-press"])
cmd("solid.move", name="PressInner", bodies=[I,"Magnet pick-up"], translate=["0 mm","0 mm","press"])
cmd("solid.move", name="PressGear", bodies=["Gear"], axis=[0,1,0], origin=["0 mm","0 mm","gear_z"], angle="press / rp * (180 deg / pi)")

for b, c in ((O,"#2f7fc1"),(I,"#e08a2e"),("Gear","#d8c23a"),(B,"#8a9099"),(N,"#3aa06b"),("Collar plus","#2b4a6f"),
             ("Collar minus","#7a3434"),("Magnet pick-up","#d0d4d8"),("Magnets plate","#d0d4d8"),("Magnets button","#d0d4d8")):
    color(b, c)

here = os.path.dirname(os.path.abspath(__file__)); out = os.path.join(here, "build.json")
# Motion study for the assembly: Play presses and releases the button. Parameter keys hold their value until the
# next key, so `press` is keyed at every step.
cmd("motion.study", name="Press and release", steps=40,
    params=[{"name":"press","step":i,"value":f"stroke * {min(i, 40 - i)/20}"} for i in range(41)])
json.dump({"commands":C}, open(os.path.join(here, "assembly.json"),"w"), indent=0)
def printed(i, c):                                # drop the magnet bodies and every mention of them
    if i in MAG_STEPS or c["command"] == "motion.study" or (c["command"] == "appearance.assign" and c["params"]["bodies"][0].startswith("Magnet")): return None
    p = dict(c["params"])
    if "bodies" in p: p["bodies"] = [b for b in p["bodies"] if not b.startswith("Magnet")]
    return {"command":c["command"],"params":p}
C = [d for d in (printed(i, c) for i, c in enumerate(C)) if d]
json.dump({"commands":C}, open(out,"w"), indent=0)
print(len(C), "steps;", {k: round(V[k],3) for k in ("collar_top","button_z","step_z","head_z","in_arm_top","sleeve_top")})

# export.json: print-oriented STLs (racks, plate and gear on their backs, collars button end down)
E = []
def put(body, f, turn=None):
    if turn: E.append({"command":"solid.move","params":{"bodies":[body],"axis":[1,0,0],"angle":turn,"origin":["0 mm"]*3}})
    E.append({"command":"file.export","params":{"path":os.path.join(os.path.dirname(out),"..",f+".stl"),"bodies":[body],"quality":"fine"}})
for b, f, t in ((O,"outer-rack","90 deg"),(I,"inner-rack","90 deg"),("Gear","gear","90 deg"),(B,"base-plate","90 deg"),
                (N,"tip",None),("Collar plus","collar-plus","180 deg"),("Collar minus","collar-minus","180 deg")): put(b, f, t)
json.dump({"commands":E}, open(os.path.join(os.path.dirname(out),"export.json"),"w"), indent=0)
