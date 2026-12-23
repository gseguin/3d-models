"""Check mixed bays with disposable flap gauges and build a small physical fit gauge."""
import json, subprocess
from pathlib import Path
folder=Path(__file__).resolve().parent/'shared'
values={r['name']:r['value'] for r in json.loads((folder/'checks.json').read_text()) if 'value' in r and 'name' in r}
gap=values['pitch']-values['rail_w']
span=values['pitch']-values['ridge_w']
assert (gap,span)==(99,120.5)
ops=[]
def add(command,**params):
    ops.append(dict(command=command,params=params))
def rect(name,corner,l,w,h,part=None):
    add('solid.box',name=name,corner=corner,length=l,width=w,height=h,
        operation='join' if part else 'new',**({'targets':[part]} if part else {'body_name':name}))
def run(args):
    result=subprocess.run(['solidcraft-cli','run','-',*args,'--results'],input=json.dumps({'commands':ops}),text=True,capture_output=True)
    if result.returncode: raise ValueError(result.stderr[-500:])
    return json.loads(result.stdout)
# Flat on the bed. Slide over the closed end of the lid. No lifting.
rect('Bridge',[-63.25,40,0],126.5,3,12)
for s in [-1,1]:
    rect('Guide '+str(s),[s*span/2-(3 if s<0 else 0),0,0],3,40,12,'Bridge')
    rect('Seat '+str(s),[-span/2-.5 if s<0 else gap/2,-2.6,0],(span-gap)/2+.5,2.6,12,'Bridge')
add('inspect.measure')
q=run(['--save',folder/'fit-gauge.sc','--out',folder/'fit-gauge.stl'])
assert len(q[-1]['bodies'])==1 and q[-1]['bodies'][0]['closed']
# Each tuple specifies a test envelope. Width under the YOOPAI flap is a limit.
specs=[('PRAKI',92,111,240,342,26),('Ultra',97,119,243,228,26)]
for order in [specs,specs[::-1]]:
    ops.clear()
    for center,(name,neck,lid,depth,height,top) in zip([-70,70],order):
        travel=min((gap-neck)/2,(span-lid)/2)
        overlap=(lid-gap)/2-travel
        assert travel>=.75 and overlap>=2
        print(name,'side play +/-',travel,'minimum overlap',overlap)
        x=values['box_x0']
        rect(name,[x,center-neck/2,top-height],depth,neck,height)
        rect(name+' flaps',[x+depth/2-50,center-lid/2,0],100,lid,top,name)
        add('solid.move',name='Seat '+name,bodies=[name],axis=[0,1,0],angle='-Rail_tilt',origin=['plate_t',0,0])
    add('inspect.interference')
    for direction in (1,-2):
        for i,(name,neck,lid,*rest) in enumerate(order):
            movement=min((gap-neck)/2,(span-lid)/2)-.01
            add('solid.move',name='Travel '+name+str(direction),bodies=[name],translate=[0,(-1)**i*direction*movement,0])
        add('inspect.interference')
    q=run(['--in',folder/'rack-v2.sc'])
    checks=[r for r in q if 'interferences' in r]
    assert len(checks)==3 and all(r['checked']==5 and not r['count'] and not r['unchecked'] for r in checks),checks
