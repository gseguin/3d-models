"""Writes build.json: the SolidCraft command script for the utensil drawer bins.

    python3 build.py && solidcraft-cli run build.json --save utensil-drawer-bins.sc

This script is the source of truth. Frame: drawer centre at X 0, Y 0; drawer front toward -Y; drawer floor at Z 0.
Six columns, two prints each: "<column> front" and "<column> back" meet at Y 0.
"""
import json, os

P = [  # name, expression, comment
 ("cell", "42 mm", "Gridfinity pitch"),
 ("narrow", "20.75 mm", "Fractional cell on each side of the baseplate"),
 ("gap", "0.25 mm", "Bin edge to its cell edge"),
 ("wall_h", "45 mm", "Wall height above the drawer floor"),
 ("dip_h", "16 mm", "Wall height in the hand valley"),
 ("front_h", "36 mm", "Front rim height"),
 ("wall", "1.6 mm", "Outer wall thickness"),
 ("divider", "2 mm", "Divider thickness"),
 ("foot_h", "4.75 mm", "Foot height"),
 ("deck", "6.15 mm", "Tray floor height"),
 ("turner_handles", "30 mm", "Turner: middle channel"),
 ("turner_left_rest", "14.5 mm", "Handle rest: blue brush, pie server"),
 ("turner_right_rest", "14 mm", "Handle rest: black brush"),
 ("metal_spoon_handles", "32 mm", "Metal spoon: middle channel"),
 ("metal_spoon_left_rest", "14 mm", "Handle rest: green spatula"),
 ("metal_spoon_right_rest", "17 mm", "Handle rest: orange spatula"),
 ("everyday_handles", "38 mm", "Everyday: middle channel, metal spatula"),
 ("everyday_left_rest", "9.5 mm", "Handle rest: light blue spatula"),
 ("everyday_right_rest", "10 mm", "Handle rest: purple spatula"),
 ("tongs_small_w", "33.5 mm", "Tongs: channel for the small tongs"),
 ("wood_spoon_handles", "32 mm", "Wooden spoon: middle channel"),
 ("wood_spoon_left_rest", "7.5 mm", "Handle rest: red spatula"),
 ("wood_spoon_right_rest", "15.5 mm", "Handle rest: pale gray spatula"),
 ("ladle_spoon_w", "53 mm", "Ladle: silicone spoon channel"),
 ("bowl_r", "42 mm", "Ladle: dish radius"),
 ("bowl_x", "8 mm", "Ladle: dish centre, from the column's centre"),
 ("bowl_y", "189 mm", "Ladle: dish centre"),
 ("bowl_floor", "1.8 mm", "Ladle: lowest point of the dish"),
 ("iny", "6*cell - gap - wall", "Half the inside length"),
]
V = {}                                            # default values, for edge picks
for n, e, _ in P: V[n] = eval(e.replace(" mm", ""), {}, V)

C = [{"command": "file.new", "params": {"name": "utensil-drawer-bins"}}]
def cmd(c, **p): C.append({"command": c, "params": p})
for n, e, c in P: cmd("parameters.add", name=n, expression=e, comment=c)

def sketch(name, plane, offset): cmd("sketch.create", name=name + " sketch", plane=plane, offset=offset)
def extrude(name, op, dist, **kw):
    cmd("sketch.finish")
    cmd("solid.extrude", name=name, operation=op, distance=dist, direction="positive", **kw)
def rrect(cx, cy, w, l, r):
    cmd("sketch.rectangle.rounded", p0=[f"({cx}) - ({w})/2", f"({cy}) - ({l})/2"],
        p1=[f"({cx}) + ({w})/2", f"({cy}) + ({l})/2"], radius=r)
def poly(pts, closed=True): cmd("sketch.line", points=[[str(a), str(b)] for a, b in pts], closed=closed)

# ---------------------------------------------------------------- the hand valley, one cutter for five columns
def valley(name, pts, radii, vals):
    """Prism across the whole drawer. radii: corner index -> fillet radius."""
    sketch(name, "YZ", "-300 mm"); poly(pts)
    extrude(name, "new", "600 mm", body_name=name)
    for i, r in radii.items():
        cmd("solid.fillet", name=f"{name} blend {i}", body=name, edges=[[0, *vals[i]]], radius=f"{r} mm")
def numbers(pts): return [[eval(str(c).replace(" mm", ""), {}, V) for c in p] for p in pts]
RIM = [("-270 mm", "wall_h + 20 mm"), ("-270 mm", "front_h"), ("-238 mm", "front_h"), ("-200 mm", "dip_h")]
VAL = RIM + [("-62 mm", "dip_h"), ("-10 mm", "wall_h + 0.01 mm"), ("0 mm", "wall_h + 20 mm")]
EVE = RIM + [("-66 mm", "dip_h"), ("-44 mm", "30 mm"), ("-6 mm", "30 mm"), ("6 mm", "dip_h"), ("62 mm", "dip_h"),
             ("92 mm", "wall_h + 0.01 mm"), ("100 mm", "wall_h + 20 mm")]
valley("Valley", VAL, {2: 22, 3: 22, 4: 30}, numbers(VAL))
valley("Everyday valley", EVE, {2: 22, 3: 22, 4: 14, 5: 10, 6: 4, 7: 4, 8: 20}, numbers(EVE))

# ---------------------------------------------------------------- one column
def column(title, key, cx, side=0, rails=(), ramp=True, rests=False, dish=False, cutter="Valley"):
    """cx: column centre. side: -1 or 1 when the fractional cells are on that side. rails: divider centrelines."""
    F, B = f"{title} front", f"{title} back"; T = dict(targets=[F])
    wide = "(2*cell + narrow)" if side else "(2*cell)"
    inx = f"({wide}/2 - gap - wall)"
    at = lambda x: f"({cx}) + ({x})"
    sketch(f"{title} block", "XY", "foot_h"); rrect(cx, "0 mm", f"{wide} - 2*gap", "12*cell - 2*gap", "3.75 mm")
    extrude(f"{title} block", "new", "wall_h - foot_h", body_name=F)
    sketch(f"{title} well", "XY", "deck"); rrect(cx, "0 mm", f"2*{inx}", "2*iny", "2.2 mm")
    extrude(f"{title} well", "cut", "wall_h - deck + 1 mm", **T)
    for i, pts in enumerate(rails(inx)):                 # sunk 0.5 mm into the tray floor
        n = f"{title} divider {i + 1}"
        sketch(n, "XY", "deck - 0.5 mm"); poly([(at(x), y) for x, y in pts], closed=False)
        extrude(n, "join", "wall_h - deck + 0.5 mm", thin=True, thickness="divider", side="center", **T)
    cmd("solid.combine", name=f"{title} valley", target=F, tools=[cutter], operation="cut", keep_tools=True)
    if ramp:                                             # heads slide forward over the dividers
        sketch(f"{title} ramp", "YZ", at(f"-{inx}"))
        poly([("24 mm", "wall_h + 0.01 mm"), ("98 mm", "dip_h + 6 mm"), ("112 mm", "dip_h + 6 mm"),
              ("112 mm", "wall_h + 20 mm"), ("24 mm", "wall_h + 20 mm")])
        extrude(f"{title} ramp", "cut", f"2*{inx}", **T)
    if rests:                                            # holds the handle of a tool stored on edge level
        inner = f"({key}_handles/2 + divider - 0.5 mm)"
        for s, start in (("left", f"-{inx} - 0.5 mm"), ("right", inner)):
            n, h = f"{title} {s} handle rest", f"{key}_{s}_rest"
            sketch(n, "YZ", at(start))
            poly([("-238 mm", "deck - 1 mm"), ("-229 mm", f"deck + {h}"), ("-215 mm", f"deck + {h}"), ("-206 mm", "deck - 1 mm")])
            extrude(n, "new", f"{inx} + 0.5 mm - {inner}", body_name=n)
            x = eval(f"{at(start)} + 5".replace(" mm", ""), {}, V)
            top = V["deck"] + V[h]
            cmd("solid.fillet", name=f"{n} crown", body=n, edges=[[x, -229, top], [x, -215, top]], radius="5 mm")
            cmd("solid.combine", name=f"{n} join", target=F, tools=[n], operation="join")
    feet(title, "", at(f"-cell/2 - ({side})*narrow/2"), "cell", 2, T)
    if side: feet(title, " narrow", at(f"({side})*cell"), "narrow", 1, T)
    if dish:                                             # the ladle's bowl sinks in, under the drawer opening
        cmd("solid.sphere", name=f"{title} dish", operation="cut", center=[at("bowl_x"), "bowl_y", "bowl_floor + bowl_r"], radius="bowl_r", **T)
    cmd("solid.split_body", name=f"{title} split", body=F, plane="XZ", keep_name_at=[eval(cx.replace(" mm", ""), {}, V), -120, V["deck"] - .3], body_name=B)
    cmd("solid.box", name=f"{title} middle gap", operation="cut", corner=[at("-100 mm"), "-gap", "-1 mm"],
        length="200 mm", width="2*gap", height="wall_h + 2 mm", targets=[F, B])
    cmd("appearance.assign", bodies=[F, B], color="#dfe5e1")

def feet(title, tag, x, w, nx, T):
    """Three-stage Gridfinity foot in the front-left cell, patterned over the column."""
    names = []
    for part, z, inset, r, h, taper in (("flare", "foot_h", 0.5, 3.75, "2.15 mm", "-45 deg"),
                                        ("post", "foot_h - 2.15 mm", 4.8, 1.6, "1.8 mm", None),
                                        ("tip", "foot_h - 3.95 mm", 4.8, 1.6, "0.8 mm", "-45 deg")):
        n = f"{title}{tag} foot {part}"; names.append(n)
        sketch(n, "XY", z); rrect(x, "-5.5*cell", f"{w} - {inset} mm", f"cell - {inset} mm", f"{r} mm")
        cmd("sketch.finish")
        cmd("solid.extrude", name=n, operation="join", distance=h, direction="negative", **({"taper": taper} if taper else {}), **T)
    two = dict(dir2=[1, 0, 0], count2=nx, spacing2="cell") if nx > 1 else {}
    cmd("solid.pattern.rectangular", name=f"{title}{tag} feet", features=names, dir1=[0, 1, 0], count1=12, spacing1="cell", **two)

FRONT = "-iny - wall/2"                           # dividers end inside the front wall
def slots(key, end):
    """A middle channel with a slot each side; both slots close toward the outer walls behind y = end."""
    x = f"({key}_handles + divider)/2"
    return lambda inx: [[(f"({s})*({x})", FRONT), (f"({s})*({x})", f"{end} mm"), (f"({s})*({inx} + 1 mm)", f"{end + 18} mm")] for s in (1, -1)]
def tongs(inx):
    x = f"tongs_small_w - {inx} + divider/2"
    return [[(x, FRONT), (x, "14 mm")], [(f"-{inx} - 1 mm", "120 mm"), ("-8 mm", "120 mm")]]
def ladle(inx):
    a, b = f"(ladle_spoon_w - {inx} + divider/2)", f"(ladle_spoon_w - {inx} + 9 mm)"
    start = f"{a} + ({b} - {a})*(260 mm - iny - wall/2)/(222 mm)"          # on the line from y -260 to y -38
    return [[(start, FRONT), (b, "-38 mm"), (b, "34 mm"), (f"-{inx} - 1 mm", "52 mm")],
            [(b, "-37 mm"), (f"{inx} + 1 mm", "-37 mm")], [(b, "34 mm"), (f"{inx} + 1 mm", "34 mm")]]

SIDE = "(5*cell + narrow/2)"
column("Turner", "turner", f"-{SIDE}", -1, slots("turner", 74), rests=True)
column("Metal spoon", "metal_spoon", "-3*cell", 0, slots("metal_spoon", 74), rests=True)
column("Everyday", "everyday", "-cell", 0, slots("everyday", 4), rests=True, ramp=False, cutter="Everyday valley")
column("Tongs", "tongs", "cell", 0, tongs, ramp=False)
column("Wooden spoon", "wood_spoon", "3*cell", 0, slots("wood_spoon", 74), rests=True)
column("Ladle", "ladle", SIDE, 1, ladle, dish=True)
cmd("solid.remove", name="Remove cutters", bodies=["Valley", "Everyday valley"])

if __name__ == "__main__":
    os.chdir(os.path.dirname(os.path.abspath(__file__)))
    json.dump({"commands": C}, open("build.json", "w"), indent=1)
    print(len(C), "commands")
