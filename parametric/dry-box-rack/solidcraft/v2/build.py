"""Build the independent V2 using SolidCraft CLI. Run with python3 build.py [shared|praki|compact]."""
import json, math, sys, subprocess
from pathlib import Path

root = Path(__file__).resolve().parent
profile = sys.argv[1] if len(sys.argv)>1 else "shared"
# Shared envelope combines the maximum accepted neck, outer lid, depth and height.
# 97 is a design limit, not a measured YOOPAI neck.
body, lid, depth, height, flap = {"shared":(97,119,243,342,26),"praki":(92,111,240,342,26),"compact":(84,92,230,245,22)}[profile]
folder = root / profile
folder.mkdir(exist_ok=True)
mm = lambda value: f"{value} mm"
pitch = math.ceil((lid+9.5)/28)*28
width = pitch-body-2
guide = pitch-lid-1.5
assert (lid-body)/2-1.75 >= 2 and guide>=8
P = [("Body_width",mm(body)),("Lid_width",mm(lid)),("Lid_depth",mm(depth)),("Box_height",mm(height)),("Lid_height",mm(flap)),
 ("Rail_past_cg","25 mm"),("Rail_tilt","4 deg"),
 ("Body_clearance","1 mm"),("Lid_clearance","0.75 mm"),("grid","28 mm"),
 ("mc_mouth","7.65 mm"),("mc_mouth_d","0.437868 mm"),("mc_inner","10.15 mm"),("mc_inner_d","2.937868 mm"),
 ("mc_depth","4.15 mm"),("mc_open_back","11 mm"),("mc_open_floor","10.15 mm"),("mc_back_t","6.4 mm"),
 ("mc_back_w","grid"),("mc_drop","grid / 2"),
 ("det_c","0.758557 mm"),("det_neck_z","3.547910 mm"),("det_neck","9.759201 mm"),("det_end","8.758557 mm"),
 ("det_top_w","det_neck - (mc_inner - det_neck) / (det_end - det_neck_z) * (det_neck_z - det_c)"),
 ("plate_t","mc_back_t"),
 ("rail_h","17 mm"),("flange_t","2.6 mm"),("web_t","2.2 mm"),("ridge_h","10 mm"),("ridge_wall","1.3 mm"),
 ("strut_t","11.2 mm"),("strut_w","10.4 mm"),("strut_tip","3 mm"),
 ("plate_r","2 mm"),("step_r","1 mm"),("back_ch","0.4 mm"),("front_ch","1 mm"),("web_fillet","2 mm"),
 ("ridge_r","1.2 mm"),("strut_r","1 mm"),("strut_gusset","6 mm"),
 ("strut_gusset_l","8 mm"),("relief","1 mm"),
 ("min_ridge","8 mm"),("Cells_per_box","ceil((Lid_width + 2*Lid_clearance + min_ridge) / grid)",""),("pitch","Cells_per_box * grid"),("rail_w","pitch - Body_width - 2*Body_clearance"),
 ("ridge_w","pitch - Lid_width - 2*Lid_clearance"),
 ("top_w","max(mc_back_w/2 + 2 mm, rail_w/2 + front_ch)"),("rail_back","3 mm"),("rail_bury","0.5 mm"),
 ("box_x0","plate_t + 0.5 mm + Lid_height*tan(Rail_tilt)"),
 ("box_cg","plate_t + (box_x0 + Lid_depth/2 - plate_t)*cos(Rail_tilt) - (Lid_height - Box_height/2)*sin(Rail_tilt)"),
 ("rail_l","plate_t + (box_cg + Rail_past_cg - plate_t)/cos(Rail_tilt)"),
 ("peg_z","0.5 * grid"),("peg_lo","-2.5 * grid"),("open_z","peg_z - mc_drop"),("open_lo","peg_lo - mc_drop"),
 ("plate_top","peg_z + grid/2"),("mc_block_bot","open_z - mc_open_back - 3 mm"),
 ("plate_bot","-4 * grid"),
 ("strut_root","peg_lo - (strut_t + 2 mm)/2"),
 ("end_rail","strut_w / 2"),("end_wall_y","min(end_rail, ridge_w/2)"),("end_plate","grid / 2")]

C = [{"command":"file.new","params":{"name":"Flap rack V2 "+profile}}]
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
t = math.radians(4)
L = 6.4 + .5 + depth/2 + height/2*math.tan(t) + 25/math.cos(t)
T = max(16,width/2+1)
V = dict(plate_t=6.4, rail_h=17, strut_w=10.4, strut_t=11.2, strut_root=-76.6)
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

# A full-height spine with swept shoulders. The relieved centre keeps 7 mm side rails.
outline=[["-grid/2","plate_bot"],["grid/2","plate_bot"],["grid/2","mc_block_bot-top_w+grid/2"],
         ["top_w","mc_block_bot"],["top_w","plate_top"],["-top_w","plate_top"],
         ["-top_w","mc_block_bot"],["-grid/2","mc_block_bot-top_w+grid/2"]]
sketch("Shoulders", "YZ", "0", [outline])
extrude("Spine","plate_t","new",body_name="Middle")
fillet("Soft corners",[[3,s*w,z] for w,z in [(14,-112),(T,28)] for s in (-1,1)],"plate_r")
fillet("Shoulder blends",[[3,s*T,-14] for s in (-1,1)],"step_r")
chamfer("Bed relief",[[0,0,-112]],"back_ch")
chamfer("Face bevel",[[6.4,0,-112]],"front_ch")
# Rounded slot with generous ligaments above and below.
box("Window","cut",["-1 mm","-7 mm","-45 mm"],"plate_t + 2 mm","14 mm","17 mm",targets=M)
for z in [-45,-28]:
    axial("solid.cylinder","Window arc "+str(abs(z)), "cut",["-1 mm","0",mm(z)],"plate_t+2 mm",M,radius="7 mm")
# Continuous flap shelves. Keep material high and low in the beam.
R=["Rail"]
prof=[["-ridge_w/2","ridge_h"],["ridge_w/2","ridge_h"],["ridge_w/2","0"],["rail_w/2","0"],
      ["rail_w/2","-flange_t"],["web_t/2","-flange_t"],["web_t/2","-rail_h"],
      ["-web_t/2","-rail_h"],["-web_t/2","-flange_t"],["-rail_w/2","-flange_t"],
      ["-rail_w/2","0"],["-ridge_w/2","0"]]
sketch("Flap section","YZ","plate_t-rail_back",[prof])
extrude("Flap rail","rail_l-plate_t+rail_back","new",body_name="Rail")
fillet("Sweep",[[L,0,-17]],"8 mm","Rail")
for name,w,z,r in [("Guide crown",guide/2,10,"ridge_r"),("Seat underside",width/2,-2.6,"0.8 mm"),
                   ("Web blend",1.1,-2.6,"web_fillet"),("Keel",1.1,-17,"0.8 mm")]:
    fillet(name,[[70,s*w,z] for s in (-1,1)],r,"Rail")
fillet("Entry",[[L,0,10]]+[[L,s*(width+guide)/4,0] for s in (-1,1)],"0.6 mm","Rail")
box("RidgeCavity","cut",["plate_t","-(ridge_w/2 - ridge_wall)","-relief"],"rail_l - ridge_wall - plate_t",
    "ridge_w - 2*ridge_wall","ridge_h - ridge_wall + relief",targets=R)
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
box("EndWall","new",["plate_t - rail_bury","-pitch - end_wall_y","-relief - 0.01 mm"],"rail_l - ridge_wall - plate_t + rail_bury + 0.5 mm",
    "ridge_wall","ridge_h - ridge_wall + relief + 0.02 mm",body_name="EndWall")
C.append({"command":"solid.move","params":{"name":"EndWallTilt","bodies":["EndWall"],"axis":[0,1,0],
          "angle":"-Rail_tilt","origin":["plate_t","0 mm","0 mm"]}})
C.append({"command":"solid.combine","params":{"target":"Left end","tools":["EndWall"],"operation":"join","name":"EndWallJoin"}})
fillet("Outside crown",[[72,-pitch-5.2,14.6],[72,-pitch-5.2,2]],"0.8 mm","Left end")
fillet("Outside shoulder",[[3,-pitch-14,28]],"plate_r","Left end")
C += [{"command":"solid.mirror","params":{"name":"RightMirror","bodies":["Left end"],"plane":"XZ"}},
      {"command":"body.rename","params":{"body":"Left end (2)","name":"Right end"}}]

C.append({"command":"inspect.measure","params":{}})
C.append({"command":"inspect.interference","params":{}})
path=folder/"build.json"
path.write_text(json.dumps({"commands":C},indent=1)+"\n")
subprocess.run(["solidcraft-cli","run",path,"--save",folder/"rack-v2.sc","--out",folder/"rack-v2.step","--results","--json-out",folder/"checks.json"],check=True)
# Rotate copies for the slicer without changing the saved assembly.
parts={"Left end":"left","Middle":"middle","Right end":"right"}
cmds=[{"command":"solid.move","params":{"name":"Print orientation","bodies":list(parts),"axis":[0,1,0],"angle":"-90 deg","origin":[0,0,0]}}]
for part,file in parts.items():
    cmds.append({"command":"file.export","params":{"path":str(folder/(file+".stl")),"bodies":[part],"overwrite":True,"chord":0.03}})
subprocess.run(["solidcraft-cli","run","-","--in",folder/"rack-v2.sc","--quiet"],input=json.dumps({"commands":cmds}),text=True,check=True)
