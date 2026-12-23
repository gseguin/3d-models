"""Mesh, fit and analytic screening of V2. No third-party packages needed."""
from collections import Counter
import math, json, struct
from pathlib import Path

def mesh(path):
    data=path.read_bytes()
    edges=Counter()
    over=Counter()
    volume=0
    for row in struct.iter_unpack('<12fH',data[84:]):
        a,b,c=row[3:6],row[6:9],row[9:12]
        for p,q in ((a,b),(b,c),(c,a)):
            edges[p,q]+=1
        u=[p-q for p,q in zip(b,a)]
        v=[p-q for p,q in zip(c,a)]
        n=[u[i-2]*v[i-1]-u[i-1]*v[i-2] for i in range(3)]
        volume+=sum(p*q for p,q in zip(a,n))/6
        if n[2]<-.71*math.hypot(*n) and min(a[2],b[2],c[2])>.05:
            over[round(a[2])]+=math.hypot(*n)/2
    bad=sum(1 for (p,q),k in edges.items() if k!=1 or edges[q,p]!=1 or p==q)
    print(path,round(volume/1000,2),bad,[(z,round(a,2)) for z,a in over.items() if a>1])
    return volume,bad

def verify(folder):
    d=json.loads((folder/'checks.json').read_text())
    p={r['name']:r['value'] for r in d if 'value' in r and 'name' in r}
    assert d[-1]['count']==0 and not d[-1]['unchecked'] and d[-1]['checked']==3
    assert len(d[-2]['bodies'])==3
    assert (p['Lid_width']-p['Body_width'])/2-p['Body_clearance']-p['Lid_clearance']>=2
    assert p['peg_z']-p['peg_lo']==84 and p['plate_top']-p['plate_bot']==140
    assert p['flange_t']-p['relief']>=1.6 and p['ridge_wall']>=1.3
    assert p['pitch']-p['rail_w']==p['Body_width']+2
    assert p['pitch']-p['ridge_w']==p['Lid_width']+1.5
    for b in d[-2]['bodies']:
        assert b['closed'] and b['kernel']['shells']==2
        v,bad=mesh(folder/(b['name'].split()[0].lower()+'.stl'))
        assert abs(v/b['volume_mm3']-1)<.003 and bad==0
if __name__=='__main__':
    for variant in ('shared','praki','compact'):
        verify(Path(__file__).parent/variant)
