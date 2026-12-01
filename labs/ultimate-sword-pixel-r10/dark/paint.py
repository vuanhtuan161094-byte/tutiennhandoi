"""Original hand-authored pixel cel art for Hac Thien Diet Kiem.
No imported images, AI images, recoloring, external VFX or source atlas. R2 uses authored raster strips and noise-field material shading.
Pillow paints at native resolution; transparent cels, deterministic seed.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import math as m, random, json, hashlib
root=Path(__file__).resolve().parent
out=root/'generated'
out.mkdir(exist_ok=True)
P=['#110b1c','#231032','#431566','#7927ad','#b844ea','#ef4dbd','#ffafea','#fff4ff']
S=192
A=(96,128)
def canvas(w=S,h=S): return Image.new('RGBA',(w,h))
def poly(d,pts,c): d.polygon([(round(x),round(y)) for x,y in pts],fill=P[c])
def line(d,pts,c,w=1): d.line([(round(x),round(y)) for x,y in pts],fill=P[c],width=w)
def dot(d,x,y,c,n=1): d.rectangle((round(x),round(y),round(x)+n-1,round(y)+n-1),fill=P[c])
def polar(a,r,ry=1,c=A): return (c[0]+r*m.cos(a),c[1]+r*ry*m.sin(a))
def smooth(x): x=max(0,min(1,x)); return x*x*(3-2*x)
# Explicit raster design, each character is one authored native pixel.
# '.' transparent; lower-case facets, upper-case bright edge, X dark silhouette.
# Rows are authored clusters, not polygon outlines or a recolored source blade.
# Horizontal positions are padded to 34 px; the weapon is displayed at 2x.
PALETTE={'.':(0,0,0,0),'X':'#10091b','a':'#251331','b':'#3c2057','c':'#55347f','d':'#8051b3','e':'#bf77ed','f':'#f49fe7','g':'#fff0fa','p':'#b1228b','q':'#ed43bf','h':'#2d2849','i':'#5e4b84','j':'#aa98cc'}
# These strips start at a specified x-coordinate; repeated rows express
# stepped pixel clusters. Each line is (repeat, x, explicit raster strip).
ROWS=[
(1,16,'g'),(1,15,'efg'),(1,15,'efgX'),(2,14,'eacfgX'),
(2,14,'eabcfX'),(2,13,'deabcfpX'),(2,13,'deabcpqX'),
(2,12,'XdeabcpqfX'),(2,12,'XdeabccpfX'),(2,12,'XdeahcbqfX'),
(2,11,'XcdeahcbqfeX'),(2,11,'XcdeahccpqfX'),(1,10,'XcdeabhcbpqfeX'),
(1,10,'XcdeabcbbpqfeX'),(1,9,'XcdeXabcbpqfeX'),(1,10,'XdeXabcbpqfX'),
(1,11,'XedabccqfX'),(2,11,'XedabcqpfX'),(2,10,'XcedabcbqfeX'),
(2,10,'XcedabcbpfeX'),(1,9,'XcedabccbpqfeX'),(1,8,'XcdeXabccbpqfeXX'),
(1,7,'XcdeXXabccbpqfeXX'),(1,8,'XXeXabccbpqeXX'),(1,10,'XcdeabccqfX'),
(1,11,'XdeabcqfeX'),(1,11,'XdeaabqfeX'),(1,12,'XdeabqfX'),
(1,12,'XcdaaqfX'),(1,12,'XcdbqfeX'),
(1,1,'eX...........XbqeX..........Xe'),
(1,1,'feX.........XcdbqeX........Xef'),
(1,2,'eecX......XcdeaqfeX......Xcee'),
(1,3,'edcX....XcdeaaqfeeX....Xcde'),
(1,4,'edccXX.XcdeabqfgecX.XXccde'),
(1,5,'edcbbXXcdeaqfgfebXXbbcd'),
(1,6,'XcdebbbcdeqfgfeecbbbedcX'),
(1,7,'XcdbabccdeqfeecbaabdcX'),
(1,8,'XXcbabXcdeqfeXbabdXX'),
(1,10,'XXbXXcdeqeXXbXX'),
(1,12,'XbXcdeqeXbX'),
(1,13,'XcdeqeX'),
(1,14,'XdeqeX'),
(1,14,'XbbhbX'),
(1,14,'XibhiX'),
(1,14,'XhijhX'),
(1,14,'XihhjX'),
(1,14,'XbhihX'),
(1,14,'XijhbX'),
(1,14,'XhhijX'),
(1,14,'XbhihX'),
(1,13,'XcdeecX'),
(1,12,'XcdeqfedX'),
(1,12,'XdeqgfedX'),
(1,13,'XdeqfeX'),
(1,14,'XdeqX'),
(1,15,'XfX'),
(1,16,'X'),
]
def sword():
    rows=[]
    for count,x,strip in ROWS:
        assert x+len(strip)<=34,(x,strip)
        rows.extend(['.'*x+strip+'.'*(34-x-len(strip))]*count)
    im=Image.new('RGBA',(34,len(rows)))
    from PIL import ImageColor
    im.putdata([PALETTE[c] if isinstance(PALETTE[c],tuple) else ImageColor.getrgb(PALETTE[c])+(255,) for row in rows for c in row])
    # explicit centered 68x148 sprite; no filtering.
    return im.resize((68,2*im.height),Image.Resampling.NEAREST)

# Pixel field renderer: coherent, advected multi-frequency value noise.
# Native pixel resolution, opaque dark cores and discrete luminous facets.
import numpy as np
from PIL import ImageColor
Y,X=np.mgrid[0:S,0:S].astype(np.float32)
xx=X-96; yy=Y-128
PA=np.array([ImageColor.getrgb(c) for c in ['#110b1c','#231032','#431566','#7927ad','#b844ea','#ef4dbd','#ffafea','#fff4ff']],dtype=np.uint8)
def smooth_field(t):
    t=np.clip(t,0,1);return t*t*(3-2*t)
def noise(x,y,t):
    return (.47*np.sin(x*.118+y*.073+t*2.8)+.25*np.sin(x*.241-y*.19-t*4.1)+.17*np.sin(x*.43+y*.25+t*5.3)+.11*np.cos(x*.78-y*.51-t*2.1))
def field_image(density,light,fade=1.0):
    den=np.clip(density,0,1)
    # A deliberately limited ramp. Core is black-violet, bright rims
    # and hot turbulent ridges are separate from density.
    level=np.floor(np.clip(light,0,.999)*8).astype(np.uint8)
    rgba=np.zeros((S,S,4),np.uint8)
    rgba[:,:,:3]=PA[level]
    rgba[:,:,3]=(np.clip((den-.09)*2.25,0,1)*255*fade).astype(np.uint8)
    rgba[:,:,:3][rgba[:,:,3]==0]=0
    rgba[:2,:,:]=0;rgba[-2:,:,:]=0;rgba[:,:2,:]=0;rgba[:,-2:,:]=0
    return Image.fromarray(rgba)
def combine(*ims):
    out=canvas()
    for im in ims: out=Image.alpha_composite(out,im)
    return out

def vortex(f,n):
    u=f/(n-1); t=u*3.2
    # Broad coiling shadow masses: five vertically staggered, rotating
    # elliptical lobes with ragged surfaces and a bright turbulent rim.
    r=np.sqrt(xx**2+((yy+29)*1.58)**2)
    a=np.arctan2((yy+29)*1.58,xx)
    den=np.zeros_like(xx); lit=np.zeros_like(xx)
    no=noise(xx,yy,t)
    for k in range(3):
        center_y=-14-k*22
        rr=np.sqrt(xx**2+((yy-center_y)*1.95)**2)
        aa=np.arctan2((yy-center_y)*1.95,xx)
        radius=62-10*k-9*u+9*np.sin(aa*2+t+k)
        phase=aa-2.8*t+k*1.5
        gate=smooth_field((np.cos(phase)+.60)*1.8)
        width=17-2*k+4*no
        d=(1-np.abs(rr-radius)/(width+1))*gate
        d=np.maximum(0,d+.34*no*gate)
        edge=np.exp(-((rr-radius-width*.50-3*no)/(3.1+2*gate))**2)*gate
        d*=smooth_field((yy+119)/12)*smooth_field((48-yy)/14)
        den=np.maximum(den,d)
        lit=np.maximum(lit,(.15+.32*smooth_field(d)+.55*edge)*gate)
    # Internal twisting plumes expand and erode naturally.
    plume=(.68-np.sqrt((xx/(35+10*np.cos(yy*.07-t)))**2+((yy+39)/54)**2)*.59+no*.40)
    plume*=smooth_field((yy+113)/18)*smooth_field((21-yy)/12)
    den=np.maximum(den,plume*.76)
    lit=np.maximum(lit,.22+.25*no+.24*np.clip(plume,0,1))
    im=field_image(den,lit)
    d=ImageDraw.Draw(im);rng=random.Random(618)
    for j in range(28):
        a0=rng.uniform(0,m.tau)+t*2; rr=rng.uniform(29,69)*(1-.35*u)
        x,y=polar(a0,rr,.57,(96,97-24*u))
        dot(d,x,y,4+j%3,1+(j%8==0))
    return im

def seal(f,n):
    u=f/(n-1); r=34+43*smooth(u*3)
    rr=np.sqrt(xx**2+(yy/0.40)**2); aa=np.arctan2(yy/.40,xx)
    no=noise(xx,yy,u*1.8)
    rim=np.exp(-((rr-r+2*no)/3.3)**2)
    inner=np.exp(-((rr-r*.73)/1.8)**2)
    sector=.55+.45*np.cos(aa*10-u*2)
    den=np.clip(rim*.92+inner*.74+np.exp(-((rr-r*.86)/9)**2)*.19,0,1)
    lit=np.clip(.22+rim*(.39+.34*sector)+inner*.56,0,.97)
    im=field_image(den,lit)
    d=ImageDraw.Draw(im)
    for j in range(8):
        a=j*m.tau/8+u*.15;x,y=polar(a,r*.86,.40)
        poly(d,[(x,y-4),(x+4,y),(x,y+4),(x-4,y)],2)
        line(d,[(x-3,y),(x,y-3),(x+3,y),(x,y+2)],5)
        dot(d,x,y,6)
    return im

def descent(f,n):
    u=f/(n-1); t=u*2.8
    # Tapered dark comet wake with torn ribbons and continuous edge ridges.
    h=(yy+115)/121
    width=38*(1-h)**.6+9
    sway=np.sin(yy*.058+t)*9
    no=noise(xx,yy*1.5,t)
    side=np.abs(xx-sway)
    env=smooth_field((yy+117)/13)*smooth_field((16-yy)/20)
    den=(1-side/width+.32*no)*env
    edge=np.exp(-((side-width*.63-5*no)/4.8)**2)*env
    core=np.exp(-((xx-sway)/8.0)**2)*env
    lit=.17+.33*np.clip(den,0,1)+.47*edge+.19*core
    # axial streak breakup, not discrete triangular bars
    streak=.12*np.sin(xx*.63+yy*.054+t*4.3)
    return field_image(den,np.clip(lit+streak,0,.98))

def impact(f,n):
    u=f/(n-1); t=u*3.0
    # Rapid broad bloom, jagged vertical eruption, then receding annulus.
    rr=np.sqrt(xx**2+(yy/.46)**2); aa=np.arctan2(yy/.46,xx)
    no=noise(xx,yy,t)
    r=10+69*smooth(min(1,u*2.6))
    rim=np.exp(-((rr-r-4*no)/max(2,8-6*u))**2)
    den=rim*(.98-.42*u)
    lit=.15+rim*.67
    # dark smoke under luminous, irregular upward plumes.
    bloom=smooth(min(1,u*8))*(1-smooth((u-.40)/.60))
    h=12+72*bloom
    plume=(1-np.sqrt((xx/(20+38*bloom))**2+((yy+h*.44)/(h+3))**2)+.39*no)
    plume*=smooth_field((10-yy)/14)*smooth_field((yy+119)/10)
    den=np.maximum(den,np.clip(plume,0,1)*(.75+.25*bloom))
    ridge=np.exp(-((plume-.33)/.15)**2)*smooth_field(plume*4)
    lit=np.maximum(lit,.15+.36*np.clip(plume,0,1)+.50*ridge)
    # hot contact core lasts only first few frames.
    core=np.exp(-(xx**2/((11+13*bloom)**2)+(yy+5)**2/((5+18*bloom)**2)))
    flash=(1-smooth(u/.24))
    den=np.maximum(den,core*flash)
    lit=np.maximum(lit,core*.99*flash)
    im=field_image(den,lit,1-smooth((u-.72)/.28)*.98)
    # Angular fissures and chips, secondary to volumetric burst.
    d=ImageDraw.Draw(im);rng=random.Random(181)
    for j in range(8):
        a=j*m.tau/8+rng.uniform(-.13,.13)
        pts=[A,polar(a+.08,r*.32,.46),polar(a-.09,r*.64,.46),polar(a+.06,r,.46)]
        line(d,pts,1,3)
        line(d,pts,4 if u<.54 else 2)
        if j%2==0: line(d,[pts[2],polar(a+.26,r*.88,.46)],3)
    for j in range(30):
        a=rng.uniform(0,m.tau);v=rng.uniform(25,78)
        x,y=polar(a,v*smooth(u+.10),.56)
        y-=rng.uniform(12,52)*m.sin(m.pi*u)
        if j%4==0:
            poly(d,[(x-4,y),(x,y-6),(x+4,y-1),(x+2,y+4)],1)
            line(d,[(x,y-6),(x+4,y-1)],4)
        else: dot(d,x,y,3+j%3,1+(j%7==0))
    return im

def pack(name,fn,n):
    im=canvas(S*8,S*m.ceil(n/8)); peaks=[]
    for f in range(n):
        cel=fn(f,n); b=cel.getchannel('A').getbbox()
        assert b and b[0]>0 and b[1]>0 and b[2]<S and b[3]<S,(name,f,b)
        im.paste(cel,((f%8)*S,(f//8)*S))
        peaks.append(sum(1 for r,g,b,a in cel.getdata() if a and r>150))
    path=out/(name+'.png'); im.save(path)
    return dict(frames=n,cell=S,anchor=list(A),columns=8,peak=max(range(n),key=lambda i:peaks[i]),sha256=hashlib.sha256(path.read_bytes()).hexdigest())

blade=sword(); blade.save(out/'obsidian.png')
import sys
if '--blade-only' in sys.argv:
    print('Original raster blade:',blade.size)
    raise SystemExit(0)
manifest={name:pack(name,fn,n) for name,fn,n in [('seal',seal,32),('vortex',vortex,32),('descent',descent,20),('impact',impact,36)]}
manifest['obsidian']={'size':list(blade.size),'sha256':hashlib.sha256((out/'obsidian.png').read_bytes()).hexdigest()}
(out/'manifest.json').write_text(json.dumps(manifest,indent=2))
print(json.dumps(manifest,indent=2))
