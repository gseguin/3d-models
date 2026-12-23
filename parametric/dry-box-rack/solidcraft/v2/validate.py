"""Fit gauges in a disposable SolidCraft session and simplified elastic checks."""
import json, math, subprocess
from pathlib import Path

def evaluate(folder):
    d=json.loads((folder/'checks.json').read_text())
    p={r['name']:r['value'] for r in d if 'value' in r and 'name' in r}
    assert sum(r["sketch"]["dof"]==0 for r in d if isinstance(r.get("sketch"),dict) and "dof" in r["sketch"])==9
    cmds=[]
    def add(command,**params):
        cmds.append(dict(command=command,params=params))
    for pos,tag in [('-pitch/2','A'),('pitch/2','B')]:
        add('solid.box',name='Container '+tag,body_name=tag,operation='new',
            corner=['box_x0',pos+'-Body_width/2','Lid_height-Box_height'],length='Lid_depth',
            width='Body_width',height='Box_height')
        add('solid.box',name='Flap gauge '+tag,operation='join',targets=[tag],
            corner=['box_x0 + Lid_depth/2 - 50 mm',pos+'-Lid_width/2','0'],
            length='100 mm',width='Lid_width',height='Lid_height')
        add('solid.move',name='Seat '+tag,bodies=[tag],axis=[0,1,0],angle='-Rail_tilt',origin=['plate_t',0,0])
    add('inspect.interference')
    add('parameters.change',name='Lid_depth',expression=str(p['Lid_depth']+10)+' mm')
    add('inspect.measure')
    add('inspect.interference')
    run=subprocess.run(['solidcraft-cli','run','-','--in',folder/'rack-v2.sc','--results'],input=json.dumps(dict(commands=cmds)),text=True,capture_output=True)
    if run.returncode: raise ValueError(run.stderr[-700:])
    q=json.loads(run.stdout)
    for test in [q[-4],q[-1]]:
        assert test['checked']==5 and not test['count'] and not test['unchecked'],test
    assert abs(q[-2]['bodies'][0]['bbox']['max'][0]-d[-2]['bodies'][0]['bbox']['max'][0]-5)<.05
    a=math.radians(p['Rail_tilt'])
    cg=p['box_cg']
    end=6.4+(p['rail_l']-6.4)*math.cos(a)
    rear=6.4+(p['box_x0']+p['Lid_depth']/2-50-6.4)*math.cos(a)
    assert 24.99<end-cg<25.01 and rear<cg<rear+100*math.cos(a)
    # One shared bracket carries half of each 2 kg box.
    load=2*9.81
    dx=(p['rail_l']-8-6.4)*math.cos(a)+17*math.sin(a)
    dz=70+(p['rail_l']-8-6.4)*math.sin(a)-17*math.cos(a)
    length=math.hypot(dx,dz)
    axial=load*cg/(70-1.3)
    compression=axial*length/dx
    # Equivalent rectangular skin. Ignore gyroid and use a reduced effective depth.
    w,h,t=p["strut_w"],p["strut_t"]-.8,.84
    I=(w*h**3-(w-2*t)*(h-2*t)**3)/12
    factor=math.pi**2*1700*I/length**2/compression
    print(folder.name,'CG',round(cg,1),'tip',round(end,1),'peg N',round(load*cg/84,1),'Euler ratio',round(factor,2))
    assert factor>=6
    for name,fw,gw,share in [('middle',p['rail_w'],p['ridge_w'],1),('end',p['rail_w']/2+5.2,p['ridge_w']/2+5.2,.5)]:
        rect=[(fw,-2.6,0),(2.2,-17,-2.6),(gw,0,10),(-(gw-2.6),-1,8.7)]
        area=sum(b*(y-x) for b,x,y in rect)
        z=sum(b*(y*y-x*x)/2 for b,x,y in rect)/area
        inertia=sum(b*((y-z)**3-(x-z)**3)/3 for b,x,y in rect)
        stress=share*(load*dx*(17+z)/4/inertia+axial/area)
        print(name,'nominal MPa',round(stress,2))
        assert stress<3
for name in ['shared','praki','compact']:
    evaluate(Path(__file__).parent/name)
