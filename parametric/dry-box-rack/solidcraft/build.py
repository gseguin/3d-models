"""Writes build.json: the SolidCraft command script for dry-box-rack.

    python3 build.py            # build.json next to this file
Run it in SolidCraft with batch {"path": ".../build.json"}. Names and values
follow dry-box-rack.scad, which stays the source of truth.
"""
import json, os

P = [("Body_width","84 mm"),("Lid_width","92 mm"),("Lid_depth","230 mm"),("Box_height","245 mm"),("Lid_height","22 mm"),
 ("Rail_past_cg","25 mm"),("Rail_tilt","4 deg"),
 ("Body_clearance","1 mm"),("Lid_clearance","0.75 mm"),("grid","28 mm"),
 ("mc_mouth","7.65 mm"),("mc_mouth_d","0.437868 mm"),("mc_inner","10.15 mm"),("mc_inner_d","2.937868 mm"),
 ("mc_depth","4.15 mm"),("mc_open_back","11 mm"),("mc_open_floor","10.15 mm"),("mc_back_t","6.4 mm"),
 ("mc_back_w","grid"),("mc_drop","grid / 2"),
 ("det_c","0.758557 mm"),("det_neck_z","3.547910 mm"),("det_neck","9.759201 mm"),("det_end","8.758557 mm"),
 ("det_top_w","det_neck - (mc_inner - det_neck) / (det_end - det_neck_z) * (det_neck_z - det_c)"),
 ("plate_t","mc_back_t"),("plate_w","24 mm"),
 ("rail_h","16 mm"),("flange_t","3.2 mm"),("web_t","3.2 mm"),("ridge_h","8 mm"),("ridge_wall","1.6 mm"),
 ("strut_t","9.2 mm"),("strut_w","10 mm"),("strut_tip","3 mm"),
 ("plate_r","2 mm"),("step_r","1 mm"),("back_ch","0.4 mm"),("front_ch","1 mm"),("web_fillet","2 mm"),
 ("flange_ch","0.8 mm"),("ridge_r","1 mm"),("strut_r","1 mm"),("gusset","4 mm"),("strut_gusset","6 mm"),
 ("strut_gusset_l","8 mm"),("end_ch","1.5 mm"),("ridge_end_ch","1 mm"),("tip_ch","0.8 mm"),
 ("min_ridge","8 mm"),("Cells_per_box","ceil((Lid_width + 2*Lid_clearance + min_ridge) / grid)",""),("pitch","Cells_per_box * grid"),("rail_w","pitch - Body_width - 2*Body_clearance"),
 ("ridge_w","pitch - Lid_width - 2*Lid_clearance"),
 ("top_w","max(mc_back_w/2, rail_w/2 + front_ch)"),("rail_back","3 mm"),("rail_bury","0.5 mm"),
 ("box_x0","plate_t + 0.5 mm + Lid_height*tan(Rail_tilt)"),
 ("box_cg","plate_t + (box_x0 + Lid_depth/2 - plate_t)*cos(Rail_tilt) - (Lid_height - Box_height/2)*sin(Rail_tilt)"),
 ("rail_l","plate_t + (box_cg + Rail_past_cg - plate_t)/cos(Rail_tilt)"),
 ("peg_z","0.5 * grid"),("peg_lo","-2.5 * grid"),("open_z","peg_z - mc_drop"),("open_lo","peg_lo - mc_drop"),
 ("plate_top","peg_z + grid/2"),("mc_block_bot","open_z - mc_open_back - 3 mm"),
 ("lo_block_top","peg_lo + grid/2"),("plate_bot","open_lo - mc_open_back - 3 mm"),
 ("strut_root","peg_lo - (strut_t + 2 mm)/2"),
 ("end_rail","strut_w / 2"),("end_wall_y","min(end_rail, ridge_w/2)"),("flange_gusset_hw","rail_w/2 - flange_ch"),("end_plate","grid / 2")]

C = [{"command":"file.new","params":{"name":"dry-box-rack"}}]
for p in P:
    d = {"name":p[0],"expression":p[1]}
    if len(p) > 2: d["unit"] = p[2]
    C.append({"command":"parameters.add","params":d})
def box(name, op, corner, l, w, h, **kw):
    d = {"name":name,"operation":op,"corner":corner,"length":l,"width":w,"height":h}; d.update(kw)
    C.append({"command":"solid.box","params":d})
def axial(cmd, name, op, base, h, targets, **kw):
    d = {"name":name,"operation":op,"base":base,"height":h,"axis":"X","targets":targets}; d.update(kw)
    C.append({"command":cmd,"params":d})
def sketch(name, plane, offset, pts_list):
    C.append({"command":"sketch.create","params":{"plane":plane,"offset":offset,"name":name}})
    for pts in pts_list:
        C.append({"command":"sketch.line","params":{"closed":True,"points":pts}})
    C.append({"command":"sketch.finish","params":{}})
def extrude(name, dist, op, **kw):
    d = {"name":name,"distance":dist,"direction":"positive","operation":op}; d.update(kw)
    C.append({"command":"solid.extrude","params":d})
def rest_round(tag, z, targets):
    axial("solid.cylinder", tag+"Mouth", "cut", ["-1 mm","0",z], "1 mm + mc_mouth_d", targets, radius="mc_mouth")
    axial("solid.cone", tag+"Flank", "cut", ["mc_mouth_d","0",z], "mc_inner_d - mc_mouth_d", targets,
          radius="mc_mouth", top_radius="mc_inner")
    axial("solid.cylinder", tag+"Inner", "cut", ["mc_inner_d","0",z], "mc_depth - mc_inner_d", targets, radius="mc_inner")
def slot(tag, pz, oz):
    rest_round(tag+"End", pz, M)
    prof = [["-1 mm","-mc_mouth"],["mc_mouth_d","-mc_mouth"],["mc_inner_d","-mc_inner"],["mc_depth","-mc_inner"],
            ["mc_depth","mc_inner"],["mc_inner_d","mc_inner"],["mc_mouth_d","mc_mouth"],["-1 mm","mc_mouth"]]
    sketch(tag+"Profile", "XY", oz, [prof])
    extrude(tag+"Run", "mc_drop", "cut", targets=M)
    axial("solid.cone", tag+"Entry", "cut", ["0","0",oz], "mc_depth", M, radius="mc_open_back", top_radius="mc_open_floor")

M = ["Middle"]
# Default values, for edge picks (picks are plain numbers; they snap to the nearest edge)
import math
t = math.radians(4); _x0 = 6.4 + .5 + 22*math.tan(t)
_cg = 6.4 + (_x0 + 115 - 6.4)*math.cos(t) - (22 - 245/2)*math.sin(t)
V = dict(plate_t=6.4, plate_w=24, W=14, T=14, plate_top=28, plate_bot=-98, lo_top=-56, mc_bot=-14,
         rail_l=6.4 + (_cg + 25 - 6.4)/math.cos(t), rail_w=26, ridge_w=18.5, ridge_h=8, flange_t=3.2, web_t=3.2, rail_h=16,
         strut_w=10, strut_t=9.2, strut_root=-75.6, strut_tip=3)
def tilt(x, z):   # rail frame (X, Z) to world, as tilt_pt in the .scad
    return (6.4 + (x-6.4)*math.cos(t) - z*math.sin(t), (x-6.4)*math.sin(t) + z*math.cos(t))
TX = lambda x, z: f"(plate_t + (({x}) - plate_t)*cos(Rail_tilt) - ({z})*sin(Rail_tilt))"
TZ = lambda x, z: f"((({x}) - plate_t)*sin(Rail_tilt) + ({z})*cos(Rail_tilt))"
def fillet(name, edges, r, body=None):
    d = {"name":name,"edges":edges,"radius":r}
    if body: d["body"] = body
    C.append({"command":"solid.fillet","params":d})
def chamfer(name, edges, dist, body=None):
    d = {"name":name,"edges":edges,"distance":dist}
    if body: d["body"] = body
    C.append({"command":"solid.chamfer","params":d})

# Plate: blocks round the slots (the top one as wide as the flange plus the front chamfer),
# 45-degree steps, R2 outer corners, R1 step corners, chamfered perimeters
outline = [["-mc_back_w/2","plate_bot"],["mc_back_w/2","plate_bot"],["mc_back_w/2","lo_block_top"],
           ["plate_w/2","lo_block_top + (mc_back_w - plate_w)/2"],["plate_w/2","mc_block_bot - (top_w - plate_w/2)"],
           ["top_w","mc_block_bot"],["top_w","plate_top"],["-top_w","plate_top"],
           ["-top_w","mc_block_bot"],["-plate_w/2","mc_block_bot - (top_w - plate_w/2)"],
           ["-plate_w/2","lo_block_top + (mc_back_w - plate_w)/2"],["-mc_back_w/2","lo_block_top"]]
sketch("PlateSketch", "YZ", "0", [outline])
extrude("Plate", "plate_t", "new", body_name="Middle")
xm = V["plate_t"]/2
fillet("PlateCorners", [[xm, s*V["W"], V["plate_bot"]] for s in (-1,1)] + [[xm, s*V["T"], V["plate_top"]] for s in (-1,1)], "plate_r")
fillet("StepCorners", [[xm, s*V["W"], V["lo_top"]] for s in (-1,1)] + [[xm, s*V["T"], V["mc_bot"]] for s in (-1,1)], "step_r")
per = lambda x: [[x, 0, V["plate_bot"]], [x, 0, V["plate_top"]]] + [[x, s*V["plate_w"]/2, -35] for s in (-1,1)]
chamfer("PlateBackChamfer", per(0), "back_ch")
chamfer("PlateFrontChamfer", per(V["plate_t"]), "front_ch")

# Rail, built level from 2 mm inside the plate: one profile (flange with chamfered underside edges,
# web, ridge), fillets, cavity, end chamfers, the gussets at the plate; then turned Rail_tilt tip-up
# about the plate's front face at Z0, and joined.
R = ["Rail"]
prof = [["-ridge_w/2","ridge_h"],["ridge_w/2","ridge_h"],["ridge_w/2","0"],["rail_w/2","0"],
        ["rail_w/2","-flange_t + flange_ch"],["rail_w/2 - flange_ch","-flange_t"],["web_t/2","-flange_t"],
        ["web_t/2","-rail_h"],["-web_t/2","-rail_h"],["-web_t/2","-flange_t"],["-(rail_w/2 - flange_ch)","-flange_t"],
        ["-rail_w/2","-flange_t + flange_ch"],["-rail_w/2","0"],["-ridge_w/2","0"]]
sketch("RailSketch", "YZ", "plate_t - rail_back", [prof])
extrude("RailBody", "rail_l - plate_t + rail_back", "new", body_name="Rail")
L = V["rail_l"]; xr = (V["plate_t"] + L)/2
fillet("RidgeTop", [[xr, s*V["ridge_w"]/2, V["ridge_h"]] for s in (-1,1)], "ridge_r", body="Rail")
fillet("WebFillets", [[xr, s*V["web_t"]/2, -V["flange_t"]] for s in (-1,1)], "web_fillet", body="Rail")
box("RidgeCavity","cut",["plate_t","-(ridge_w/2 - ridge_wall)","0"],"rail_l - ridge_wall - plate_t",
    "ridge_w - 2*ridge_wall","ridge_h - ridge_wall",targets=R)
chamfer("TipCorners", [[L, s*V["rail_w"]/2, -1] for s in (-1,1)], "tip_ch", body="Rail")
chamfer("FlangeLeadIn", [[L, s*(V["ridge_w"]/2 + V["rail_w"]/2)/2, 0] for s in (-1,1)], "tip_ch", body="Rail")
chamfer("RidgeEndChamfer", [[L, 0, V["ridge_h"]]], "ridge_end_ch", body="Rail")
C[-1]["params"]["tangent_chain"] = False   # the top only, as the .scad's wedge
chamfer("WebEndChamfer", [[L, 0, -V["rail_h"]]], "end_ch", body="Rail")
# 45-degree gussets under the flange (full width, ends sloped 45 degrees: a prism
# of the end-tapered outline along X, intersected with the wedge along Y) and beside the web
sketch("FlangeGussetEnds","YZ","plate_t - rail_back",
       [[["-flange_gusset_hw","-flange_t"],["flange_gusset_hw","-flange_t"],
         ["flange_gusset_hw - gusset","-flange_t - gusset"],["-(flange_gusset_hw - gusset)","-flange_t - gusset"]]])
extrude("FlangeGussetBody","gusset + rail_back","new",body_name="FlangeGusset")
sketch("FlangeGussetSketch","XZ","-(flange_gusset_hw + 1 mm)",
       [[["plate_t - rail_back","flange_t"],["plate_t + gusset","flange_t"],["plate_t","flange_t + gusset"],
         ["plate_t - rail_back","flange_t + gusset"]]])
extrude("FlangeGussetWedge","2*flange_gusset_hw + 2 mm","intersect",targets=["FlangeGusset"])
C.append({"command":"solid.combine","params":{"target":"Rail","tools":["FlangeGusset"],"operation":"join","name":"FlangeGussetJoin"}})
sketch("WebGussetSketch","XY","-rail_h",
       [[["plate_t - rail_back", f"{s}web_t/2"],["plate_t + gusset", f"{s}web_t/2"],["plate_t", f"{s}(web_t/2 + gusset)"],
         ["plate_t - rail_back", f"{s}(web_t/2 + gusset)"]] for s in ("","-")])
extrude("WebGussets","rail_h - flange_t","join",targets=R)
C.append({"command":"solid.move","params":{"name":"RailTilt","bodies":["Rail"],"axis":[0,1,0],
          "angle":"-Rail_tilt","origin":["plate_t","0 mm","0 mm"]}})
# cut the tilted root flat, rail_bury behind the plate's front face (in front of the top slot's floor)
box("RailRootCut","cut",["plate_t - rail_bury - 50 mm","-300 mm","-300 mm"],"50 mm","600 mm","600 mm",targets=R)
C.append({"command":"solid.combine","params":{"target":"Middle","tools":["Rail"],"operation":"join","name":"RailJoin"}})

# Strut with R1 edges along its length
# tip points in the rail's frame, turned to the world (XZ sketch: second coordinate is -Z)
CX, CZ = "rail_l - 30 mm", "-rail_h + 1 mm"
DX, DZ = "rail_l - 8 mm", "-rail_h + strut_tip"
EX, EZ = "rail_l - 8 mm", "-rail_h"
sketch("StrutSketch","XZ","-strut_w/2",[[["plate_t - 1 mm","-strut_root"],["plate_t - 1 mm","-strut_root - strut_t - 2 mm"],
       [TX(CX,CZ), "-"+TZ(CX,CZ)],[TX(DX,DZ), "-"+TZ(DX,DZ)],[TX(EX,EZ), "-"+TZ(EX,EZ)]]])
extrude("StrutBody","strut_w","new",body_name="Strut")
A = (V["plate_t"]-1, V["strut_root"]); B = (V["plate_t"]-1, V["strut_root"]+V["strut_t"]+2)
Cc = tilt(L-30, -V["rail_h"]+1); E = tilt(L-8, -V["rail_h"])
mid = lambda p, q: ((p[0]+q[0])/2, (p[1]+q[1])/2)
picks = [[m[0], s*V["strut_w"]/2, m[1]] for m in (mid(B,Cc), mid(A,E)) for s in (-1,1)]
fillet("StrutEdges", picks, "strut_r", body="Strut")
C.append({"command":"solid.combine","params":{"target":"Middle","tools":["Strut"],"operation":"join","name":"StrutJoin"}})

# 45-degree gussets above and below the strut root
zb = lambda x: (f"-(strut_root + ({TZ(EX,EZ)} - strut_root)*(({x}) - (plate_t - 1 mm))"
                f"/({TX(EX,EZ)} - (plate_t - 1 mm)))")
zt = lambda x: (f"-((strut_root + strut_t + 2 mm) + ({TZ(CX,CZ)} - (strut_root + strut_t + 2 mm))"
                f"*(({x}) - (plate_t - 1 mm))/({TX(CX,CZ)} - (plate_t - 1 mm)))")
sketch("StrutGussetSketch","XZ","-(strut_w/2 - strut_r)",
       [[["plate_t", zb("plate_t")],["plate_t", zb("plate_t") + " + strut_gusset"],
         ["plate_t + strut_gusset_l", zb("plate_t + strut_gusset_l")]],
        [["plate_t", zt("plate_t")],["plate_t", zt("plate_t") + " - strut_gusset"],
         ["plate_t + strut_gusset_l", zt("plate_t + strut_gusset_l")]]])
extrude("StrutGussets","strut_w - 2*strut_r","join",targets=M)
slot("Slot", "peg_z", "open_z")
slot("LowSlot", "peg_lo", "open_lo")
# Snap-in detent on the low slot: bumps beyond the ramp plane, minus the rest pocket's round end.
side = lambda s: [[f"{s}det_top_w", "peg_lo - det_c"], [f"{s}(mc_back_w/2 - 1 mm)", "peg_lo - det_c"],
                  [f"{s}(mc_back_w/2 - 1 mm)", "peg_lo - det_end"], [f"{s}mc_inner", "peg_lo - det_end"]]
sketch("DetentSketch", "YZ", "0", [side(""), side("-")])
extrude("Detent", "mc_depth", "new", body_name="Detent")
rest_round("DetentPocket", "peg_lo - det_c", ["Detent", "Detent (2)"])
C.append({"command":"solid.combine","params":{"target":"Middle","tools":["Detent","Detent (2)"],"operation":"join","name":"DetentJoin"}})
C += [{"command":"solid.pattern.rectangular","params":{"name":"LeftCopy","bodies":["Middle"],"dir1":[0,-1,0],"count1":2,"spacing1":"pitch"}},
      {"command":"body.rename","params":{"body":"Middle (2)","name":"Left end"}}]
box("LeftTrimRail","cut",["plate_t","-pitch - 300 mm","-300 mm"],"400 mm","300 mm - end_rail","600 mm",targets=["Left end"])
box("LeftTrimPlate","cut",["-10 mm","-pitch - 300 mm","-300 mm"],"10 mm + plate_t","300 mm - end_plate","600 mm",targets=["Left end"])
# the trim opens the ridge's hollow: a ridge_wall wall closes it, built level and tilted like the rail
box("EndWall","new",["plate_t - rail_bury","-pitch - end_wall_y","-0.01 mm"],"rail_l - ridge_wall - plate_t + rail_bury + 0.5 mm",
    "ridge_wall","ridge_h - ridge_wall + 0.02 mm",body_name="EndWall")
C.append({"command":"solid.move","params":{"name":"EndWallTilt","bodies":["EndWall"],"axis":[0,1,0],
          "angle":"-Rail_tilt","origin":["plate_t","0 mm","0 mm"]}})
C.append({"command":"solid.combine","params":{"target":"Left end","tools":["EndWall"],"operation":"join","name":"EndWallJoin"}})
C += [{"command":"solid.mirror","params":{"name":"RightMirror","bodies":["Left end"],"plane":"XZ"}},
      {"command":"body.rename","params":{"body":"Left end (2)","name":"Right end"}}]

json.dump({"commands":C}, open(os.path.join(os.path.dirname(os.path.abspath(__file__)),"build.json"),"w"), indent=0)
print(len(C), "steps")
