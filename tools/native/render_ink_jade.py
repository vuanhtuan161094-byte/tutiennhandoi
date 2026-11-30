"""Original Ink & Jade raster sprites. Deterministic offline renderer, no remote assets.
Usage: python3 render_ink_jade.py OUTPUT [EVIDENCE]. Actual changing silhouettes in 16-frame atlases.
"""
from pathlib import Path
import sys, math, json
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
OUT=Path(sys.argv[1]); OUT.mkdir(parents=True,exist_ok=True)
N=256
Y,X=np.mgrid[-1:1:complex(N),-1:1:complex(N)].astype(np.float32)
R=np.sqrt(X*X+Y*Y); A=np.arctan2(Y,X)
rng=np.random.default_rng(6241)
def noise(seed):
    g=np.random.default_rng(seed)
    out=np.zeros((N,N),np.float32)
    for s,amp in [(5,.44),(13,.25),(31,.17),(79,.09),(N,.05)]:
        im=Image.fromarray(np.uint8(g.random((s,s))*255)).resize((N,N),Image.Resampling.BICUBIC)
        out+=np.asarray(im,dtype=np.float32)/255*amp
    return (out-.5)*2
F=noise(14); G=noise(44); H=noise(73)
def cl(x): return np.clip(x,0,1)
def ga(x,s): return np.exp(-np.square(x/s))
def rgb_layer(canvas,alpha,dark,light=None,weight=None):
    a=cl(alpha)
    d=np.array(dark,dtype=np.float32)/255
    color=np.broadcast_to(d,(N,N,3)) if light is None else d+(np.array(light)/255-d)*cl(weight)[...,None]
    # Straight-alpha output with internal premultiplied compositing.
    canvas[:,:,:3]=color*a[...,None]+canvas[:,:,:3]*(1-a[...,None])
    canvas[:,:,3]=a+canvas[:,:,3]*(1-a)
def new(): return np.zeros((N,N,4),np.float32)
def finish(c):
    a=c[:,:,3]; rgb=np.divide(c[:,:,:3],a[...,None],out=np.zeros_like(c[:,:,:3]),where=a[...,None]>1e-6)
    return Image.fromarray(np.uint8(np.dstack([cl(rgb),cl(a)])*255+.5),"RGBA")
def edgefade(): return cl((1.0-R)/.12)
def ground(t):
    c=new(); angle=A+t*.75
    rr=R+.035*np.sin(angle*5)+.045*F
    # Distressed, broken brush ring, with dark ink bleeding beyond the jade edge.
    ink=ga(rr-.72,.115)*cl(.62+F*1.3)*(.55+.45*np.sin(angle*3+.7)**2)
    rgb_layer(c,ink*.64*edgefade(),(18,37,32),(61,91,79),G+.6)
    ring=ga(rr-.72,.022)*cl(.7+F*1.7)*cl(.65+.45*np.cos(angle*9))
    rgb_layer(c,ring*.82*edgefade(),(70,139,118),(208,236,218),cl(G+.6))
    inner=ga(rr-.50,.012)*cl(.6+F*2.0)*cl(.5+.65*np.cos(angle*6))
    rgb_layer(c,inner*.65,(64,121,105),(171,213,190),cl(F+.8))
    # Eight short calligraphic marks; broken, not uniform UI glyphs.
    ticks=ga(np.sin(angle*4),.08)*ga(R-.62,.057)*cl(.65+H*2)
    rgb_layer(c,ticks*.68,(76,143,119),(204,232,211),cl(G+.6))
    return finish(c)
def vortex(t):
    c=new()
    ang=A+3.4*R-t*3.0
    fil=ga(np.sin(ang*2+.65*F),.28)
    radius=ga(R-(.77-.34*t),.21)
    cloud=fil*radius*cl(.52+F*1.8)*edgefade()
    rgb_layer(c,cloud*.73,(16,32,28),(65,101,87),cl(G+.45))
    ribbon=ga(np.sin(ang*2+.45*G),.10)*radius*cl(.65+H*1.6)*edgefade()
    rgb_layer(c,ribbon*.70,(72,145,122),(224,240,224),cl(.5+F))
    wisps=ga(np.sin(ang*3+H),.07)*ga(R-.58+.25*t,.12)*cl(F+.4)
    rgb_layer(c,wisps*.38,(137,190,165),(237,246,231),cl(G+.65))
    return finish(c)
def impact(t):
    c=new(); p=cl(t); decay=(1-p)**1.25
    # Twelve irregular feathered brush arms expand, fray and dissolve.
    ang=A+.24*R+.21*F
    rays=np.maximum(0,np.cos(ang*6+.45*np.sin(ang*5)))**6
    envelope=ga(R-(.12+.66*p),.13+.15*p)
    ink=rays*envelope*cl(.58+F*1.9)*edgefade()
    rgb_layer(c,ink*.92*decay,(15,30,25),(56,91,75),cl(G+.55))
    fingers=np.maximum(0,np.cos(ang*9+.5*np.sin(ang*3)))**13
    jade=fingers*ga(R-(.10+.67*p),.12+.14*p)*cl(.65+G*1.1)*edgefade()
    rgb_layer(c,jade*.90*decay,(51,123,98),(193,226,202),cl(.65+F))
    edge=ga(R-(.13+.72*p+.03*H),.022+.024*p)*cl(.45+F*1.9)*edgefade()
    rgb_layer(c,edge*.69*decay,(71,143,119),(225,240,222),cl(.65+G))
    core=ga(R,.11+.14*p)*max(0,1-p*5)
    rgb_layer(c,core*.92,(210,233,217),(246,245,232),cl(.8+F))
    return finish(c)
def residue(t):
    c=new()
    a=A+.30*np.sin(A*3)+t*.5
    radius=.30+.52*t
    plume=ga(R-radius,.17+.06*t)*cl(.48+F*1.4+G*.8)*(.36+.64*np.cos(a*3)**2)*edgefade()
    rgb_layer(c,plume*.56*(1-t)**1.5,(22,43,35),(88,125,106),cl(G+.5))
    wisps=ga(np.sin(a*4+2.7*R),.22)*ga(R-radius,.19)*cl(.55+H*1.3)*edgefade()
    rgb_layer(c,wisps*.29*(1-t),(78,139,114),(180,219,195),cl(F+.6))
    return finish(c)
def atlas(name,fn):
    sheet=Image.new("RGBA",(N*4,N*4))
    for i in range(16):
        sheet.paste(fn(i/15),((i%4)*N,(i//4)*N))
    sheet.save(OUT/(name+".png"),optimize=True)
    return sheet
def blade():
    # Supersampled hand-designed silhouette: jade blade with bevel, spine, guard and grip.
    W,L=256,768
    im=Image.new("RGBA",(W,L)); d=ImageDraw.Draw(im)
    outline=[(128,12),(172,120),(160,542),(188,558),(229,549),(212,580),(169,597),(150,587),(149,704),(164,722),(128,752),(92,722),(107,704),(106,587),(87,597),(44,580),(27,549),(68,558),(96,542),(84,120)]
    d.polygon(outline,fill=(23,48,40,255))
    mask=Image.new("L",(W,L)); m=ImageDraw.Draw(mask)
    m.polygon([(128,18),(166,123),(154,545),(128,568),(102,545),(90,123)],fill=255)
    yy,xx=np.mgrid[0:L,0:W]; u=(xx-128)/42
    ridge=np.clip(1-np.abs(u),0,1)
    tex=np.asarray(Image.fromarray(np.uint8(rng.random((58,24))*255)).resize((W,L),Image.Resampling.BICUBIC),dtype=np.float32)/255
    grain=np.sin(yy*.071+tex*2.3)*.025+tex*.10
    facet=np.clip(.26+.64*ridge+grain+np.where(u<0,.11,-.06),0,1)
    shade=np.array([51,109,87])+facet[...,None]*np.array([168,125,134])
    surface=Image.fromarray(np.uint8(np.clip(shade,0,255)),"RGB").convert("RGBA")
    im.paste(surface,(0,0),mask); d=ImageDraw.Draw(im)
    d.line([(128,22),(128,543)],fill=(228,243,222,215),width=3)
    d.line([(92,125),(103,539),(128,565),(153,539),(165,125)],fill=(147,195,163,255),width=3)
    # Etched flowing motif, sparse, local contrast instead of saturated gold.
    for i in range(6):
        y=128+i*63
        d.arc((111,y,145,y+43),195,345,fill=(52,116,94,180),width=3)
        d.arc((117,y+7,139,y+36),30,165,fill=(221,239,218,200),width=2)
    d.polygon([(28,551),(68,565),(105,548),(128,561),(151,548),(188,565),(228,551),(209,578),(171,589),(151,579),(128,602),(105,579),(85,589),(47,578)],fill=(78,129,104,255))
    d.line([(32,553),(69,570),(106,552),(128,568),(150,552),(187,570),(224,553)],fill=(208,230,199,255),width=4)
    d.polygon([(111,598),(145,598),(143,705),(128,714),(113,705)],fill=(26,49,39,255))
    for y in range(601,706,12):
        d.line([(112,y),(144,y+7)],fill=(126,157,129,255),width=4)
    d.polygon([(128,711),(155,724),(128,746),(101,724)],fill=(93,150,117,255))
    d.line([(128,713),(153,724),(128,744),(103,724),(128,713)],fill=(196,222,190,255),width=3)
    return im.resize((128,384),Image.Resampling.LANCZOS)
s=blade(); s.save(OUT/"sword.png")
sheets={name:atlas(name,fn) for name,fn in [("ground",ground),("vortex",vortex),("impact",impact),("residue",residue)]}
manifest={"schema":1,"source":"original deterministic raster production","palette":["#172923","#3B6057","#598F7E","#9BCFBC","#D8EDE2","#F4F3E8"],"atlas":{"cell":[256,256],"columns":4,"frames":16,"pivot":[128,128],"alpha":"straight"},"blade":{"size":[128,384],"tip":[64,9],"pivot":[64,192]}}
(OUT/"manifest.json").write_text(json.dumps(manifest,indent=2))
if len(sys.argv)>2:
    ev=Path(sys.argv[2]); ev.mkdir(parents=True,exist_ok=True)
    # Evidence of actual generated source art; not gameplay evidence.
    contact=Image.new("RGB",(1024,768),(61,76,61)); d=ImageDraw.Draw(contact)
    contact.paste(s.resize((96,288)),(24,32),s.resize((96,288)))
    for j,(name,sheet) in enumerate(sheets.items()):
        for k,i in enumerate([0,5,10,15]):
            cell=sheet.crop(((i%4)*N,(i//4)*N,(i%4+1)*N,(i//4+1)*N)).resize((176,176))
            contact.paste(cell,(175+k*204,j*187),cell)
        d.text((130,j*187+6),name,fill=(230,240,225))
    contact.save(ev/"source-contact.png")
print("Generated",len(sheets),"16-frame atlases plus sword:",OUT)
