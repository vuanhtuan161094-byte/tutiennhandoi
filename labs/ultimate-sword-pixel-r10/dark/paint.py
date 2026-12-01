"""Original hand-authored pixel cel art for Hac Thien Diet Kiem.
No imported images, AI images, recoloring, external VFX or source atlas.
Pillow paints at native resolution; transparent cels, deterministic seed.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import math as m, random, json, hashlib
root=Path(__file__).resolve().parent
out=root/'generated'
out.mkdir(exist_ok=True)
P=['#100919','#24112f','#41165c','#7021a2','#ad36e4','#f044b7','#ff91eb','#fff0fa']
S=192
A=(96,128)
def canvas(w=S,h=S): return Image.new('RGBA',(w,h))
def poly(d,pts,c): d.polygon([(round(x),round(y)) for x,y in pts],fill=P[c])
def line(d,pts,c,w=1): d.line([(round(x),round(y)) for x,y in pts],fill=P[c],width=w)
def dot(d,x,y,c,n=1): d.rectangle((round(x),round(y),round(x)+n-1,round(y)+n-1),fill=P[c])
def polar(a,r,ry=1,c=A): return (c[0]+r*m.cos(a),c[1]+r*ry*m.sin(a))
def smooth(x): x=max(0,min(1,x)); return x*x*(3-2*x)
def sword():
    # Authored dark obsidian blade. Point up; stepped asymmetric crystal
    # shoulders, facets, hooked crossguard, dark wrapped grip, amethyst pommel.
    im=canvas(64,120); d=ImageDraw.Draw(im)
    poly(d,[(32,2),(36,14),(40,33),(41,44),(45,56),(40,60),(41,73),(37,80),(41,84),(48,77),(53,76),(61,86),(55,84),(49,88),(44,96),(37,91),(36,105),(40,111),(34,117),(30,117),(24,111),(28,105),(27,91),(20,96),(15,88),(9,84),(3,86),(11,76),(16,77),(23,84),(27,80),(23,73),(24,60),(19,56),(23,44),(24,33),(28,14)],0)
    poly(d,[(32,3),(36,15),(39,33),(40,45),(44,56),(38,60),(39,73),(34,82),(30,82),(25,73),(26,60),(21,56),(24,45),(25,33),(28,15)],3)
    poly(d,[(32,7),(34,22),(34,47),(38,59),(34,77),(29,79),(28,70),(29,58),(26,48),(28,29)],1)
    poly(d,[(32,5),(35,17),(38,38),(38,47),(42,55),(38,57),(35,47),(35,31)],5)
    poly(d,[(31,13),(30,37),(28,47),(31,56),(29,69),(31,78),(33,70),(32,57),(35,47),(33,34)],2)
    line(d,[(32,6),(31,23),(31,36),(29,46)],6,1)
    line(d,[(38,36),(39,47),(42,55)],6,1)
    line(d,[(27,34),(25,47),(22,55),(26,59)],4,1)
    for pts in [[(34,26),(32,29),(34,36)],[(33,46),(30,50),(32,55),(31,62)],[(36,62),(34,66),(35,73)]]:
        line(d,pts,5,1)
    # Hooked guard, individually designed angular facets and dark inner metal.
    for s in [-1,1]:
        def mirror(pts): return [(32+s*x,y) for x,y in pts]
        poly(d,mirror([(4,81),(10,84),(16,78),(21,78),(28,85),(21,83),(16,88),(12,94),(6,90)]),3)
        poly(d,mirror([(5,84),(12,87),(17,81),(21,80),(17,85),(12,91),(8,88)]),1)
        line(d,mirror([(4,81),(10,84),(16,78),(21,78),(27,85)]),6)
        line(d,mirror([(12,94),(16,88),(21,83)]),4)
    poly(d,[(32,76),(39,84),(32,93),(25,84)],4)
    poly(d,[(32,79),(36,84),(32,89),(28,84)],6)
    dot(d,31,83,7,2)
    poly(d,[(29,92),(35,92),(35,106),(29,106)],2)
    for y in range(94,106,3):
        line(d,[(29,y+1),(34,y)],4)
    poly(d,[(32,104),(39,111),(32,118),(25,111)],3)
    poly(d,[(32,107),(35,111),(32,115),(29,111)],5)
    dot(d,31,110,6)
    return im

def ribbon(d,a0,a1,r,width,phase,ry=.52,c=A):
    # jagged tapered energy ribbons; discrete pixels, variable silhouette.
    outer=[]; inner=[]; edge=[]
    for i in range(41):
        u=i/40; a=a0+(a1-a0)*u
        taper=m.sin(m.pi*u)**.64
        wave=2.2*m.sin(a*8+phase)+1.2*m.sin(a*19-phase)
        rr=r+wave
        ww=width*taper*(.8+.2*m.sin(a*11+phase))
        outer.append(polar(a,rr+ww,ry,c)); inner.append(polar(a,rr-ww*.65,ry,c))
        edge.append(polar(a,rr+ww*.55,ry,c))
    poly(d,outer+inner[::-1],1)
    poly(d,outer[4:-3]+edge[4:-3][::-1],3)
    line(d,edge[8:-7],4,2)
    line(d,edge[18:30],5,1)

def seal(f,n):
    im=canvas(); d=ImageDraw.Draw(im); u=f/(n-1); grow=smooth(u*3)
    r=30+48*grow
    for k in range(3):
        for j in range(5):
            a=j*m.tau/5+u*.6*(1 if k%2==0 else -1)
            ribbon(d,a,a+1.02,r-k*9,1.8 if k==0 else 1.1,u*8,.40)
    for j in range(8):
        a=j*m.tau/8+u*.38; x,y=polar(a,r*.82,.40)
        # small angular rune sigils
        poly(d,[(x,y-4),(x+3,y),(x,y+4),(x-3,y)],3)
        line(d,[(x-2,y),(x,y-3),(x+2,y)],5)
        dot(d,x,y,6)
    for j in range(5):
        a=j*m.tau/5+u*.28
        a1=polar(a,r*.64,.4); a2=polar(a+m.tau*2/5,r*.64,.4)
        line(d,[a1,a2],2)
    return im

def vortex(f,n):
    im=canvas(); d=ImageDraw.Draw(im); u=f/(n-1)
    for k in range(5):
        a=u*m.tau*1.4+k*m.tau/5
        center=(96,111-k*8)
        r=65-7*k-14*smooth(u)
        ribbon(d,a,a+2.0,r,6-0.6*k,u*12+k,.49,center)
    rng=random.Random(618)
    for j in range(29):
        a=rng.uniform(0,m.tau)+u*8; r=rng.uniform(22,79)*(1-.62*u)
        x,y=polar(a,r,.64,(96,102-35*u))
        dot(d,x,y,3+j%3,1+(j%7==0))
    return im

def descent(f,n):
    im=canvas(); d=ImageDraw.Draw(im); u=f/(n-1)
    rng=random.Random(47)
    for j in range(15):
        dx=rng.uniform(-40,40); length=rng.uniform(28,99)
        x=96+dx*(.65+.35*u); y=109-rng.uniform(0,26)
        y0=max(5,y-length*(.42+.58*u)); width=2+int(rng.random()*5)
        poly(d,[(x-dx*.45,y0),(x+width,y-9),(x,y),(x-width,y-12)],1+j%2)
        line(d,[(x-dx*.35,y0+13),(x,y-10)],4 if j%3 else 5)
        if j%4==0: line(d,[(x,y-34),(x,y-13)],6)
    return im

def impact(f,n):
    im=canvas(); d=ImageDraw.Draw(im); u=f/(n-1)
    # Three-stage: narrow contact flash, expanding fractured ring, fading chips.
    power=(1-u)**1.6
    rng=random.Random(181)
    r=9+70*smooth(u*1.7)
    for j in range(8):
        a=j*m.tau/8+rng.uniform(-.13,.13)
        pts=[A,polar(a+.11,r*.34,.46),polar(a-.06,r*.65,.46),polar(a+.04,r,.46)]
        line(d,pts,2,3)
        line(d,pts,4 if u<.67 else 3)
        if j%2==0: line(d,[pts[2],polar(a+.28,r*.89,.46)],3)
    for j in range(6):
        a=j*m.tau/6+u*.27
        ribbon(d,a,a+.91,r,3*power+1,u*17+j,.43)
    for j in range(12):
        a=j*m.tau/12+rng.uniform(-.16,.16); dx=m.cos(a)
        x=96+dx*(8+49*smooth(u)); h=rng.uniform(27,83)*m.sin(m.pi*min(1,.24+u*.76))
        y=127+m.sin(a)*r*.29
        if u<.76:
            poly(d,[(x-8*power,y),(x+dx*17,y-h),(x+4*power,y-12),(x+8*power,y)],1)
            poly(d,[(x-4*power,y),(x+dx*14,y-h*.88),(x+2*power,y-10)],3)
            line(d,[(x+dx*14,y-h*.8),(x,y-5)],5 if u<.35 else 4)
    for j in range(24):
        a=rng.uniform(0,m.tau); v=rng.uniform(25,78)
        x,y=polar(a,v*smooth(u+.08),.56)
        y-=rng.uniform(12,57)*m.sin(m.pi*u)
        if j%5==0:
            poly(d,[(x-3,y),(x,y-5),(x+3,y-1),(x+1,y+4)],2)
            line(d,[(x,y-5),(x+3,y-1)],4)
        else: dot(d,x,y,3+j%3,1+(j%6==0))
    if u<.23:
        h=20*power
        poly(d,[(96,128-h),(100,124),(96+2*h,128),(100,132),(96,128+h*.55),(92,132),(96-2*h,128),(92,124)],5)
        poly(d,[(96,128-h*.55),(98,126),(96+h,128),(98,130),(96,128+h*.35),(94,130),(96-h,128),(94,126)],7)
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
manifest={name:pack(name,fn,n) for name,fn,n in [('seal',seal,32),('vortex',vortex,32),('descent',descent,20),('impact',impact,36)]}
manifest['obsidian']={'size':list(blade.size),'sha256':hashlib.sha256((out/'obsidian.png').read_bytes()).hexdigest()}
(out/'manifest.json').write_text(json.dumps(manifest,indent=2))
print(json.dumps(manifest,indent=2))
