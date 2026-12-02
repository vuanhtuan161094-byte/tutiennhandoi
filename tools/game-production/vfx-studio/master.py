"""Studio signature master material renderer. 2D relief, native pixel grid, no rig.
Original implementation; review sheet and source hashes are mandatory, not art approval.
"""
from PIL import Image, ImageDraw
from pathlib import Path
import math, hashlib, json, sys
from math import sin,cos,sqrt,pi
def clamp(x,a=0,b=1):return max(a,min(b,x))
def mix(a,b,t):return tuple(round(x+(y-x)*t) for x,y in zip(a,b))
def ramp(colors,v):
 q=clamp(v)*(len(colors)-1)
 return colors[round(q)]
GOLD=[(40,17,13),(83,30,18),(142,49,18),(206,84,22),(244,140,38),(255,193,72),(255,229,143),(255,250,212)]
JADE=[(13,29,33),(20,50,51),(29,78,70),(45,113,87),(70,151,112),(113,190,143),(178,226,172),(229,250,210)]
METAL=[(40,28,19),(77,49,24),(119,77,32),(166,116,45),(204,158,71),(235,195,103),(253,223,153),(255,248,206)]
def relief_fist():
 # Fist pointing right. Palm, wrist, four folded fingers, separate curved thumb.
 # The upper surface is rendered as a depth field; bright contours and knuckle
 # valleys emerge from the normal rather than flat polygon fills.
 W,H=176,116
 parts=[(36,57,32,17,13,0),(65,57,43,23,19,0),(103,54,34,32,28,0)]
 for i,(cy,rx,ry) in enumerate([(30,23,11),(47,27,12),(65,26,12),(82,21,10)]):
  parts.append((128-i*1.5,cy,rx,ry,22-i*1.4,7))
 parts.extend([(98,84,28,14,20,5),(114,91,20,12,15,5),(79,74,25,15,12,1)])
 def z_at(x,y):
  z=-1.
  for cx,cy,rx,ry,rz,base in parts:
   u=((x-cx)/rx)**2+((y-cy)/ry)**2
   if u<1:z=max(z,base+rz*sqrt(1-u))
  return z
 field=[[z_at(x+.5,y+.5) for x in range(W)] for y in range(H)]
 im=Image.new("RGBA",(W,H));light=Image.new("RGBA",(W,H));d=im.load();e=light.load()
 for y in range(1,H-1):
  for x in range(1,W-1):
   z=field[y][x]
   if z<0:continue
   neighbors=[field[y][x-1],field[y][x+1],field[y-1][x],field[y+1][x]]
   edge=min(neighbors)<0
   dx=(max(0,neighbors[0])-max(0,neighbors[1]))*.5
   dy=(max(0,neighbors[2])-max(0,neighbors[3]))*.5
   norm=sqrt(dx*dx+dy*dy+1)
   diffuse=clamp((-dx*.48-dy*.63+.61)/norm)
   spec=clamp((-dx*.35-dy*.48+.79)/norm)**9
   # Curving bands of compressed qi conform to surface depth.
   vein=abs(sin((x*.16+y*.073+z*.31)+1.5*sin(y*.09+x*.025)))
   ridge=(max(0,1-vein*5.8))*.26
   rim=clamp(1-1/norm)
   val=clamp(.19+diffuse*.51+spec*.25+ridge+rim*.14)
   if edge:val=max(val,.60 if y<58 else .39)
   # Forearm dissipates into energy; keep hand legible, not a solid glove.
   alpha=round(255*clamp((x+5)/47)*(.78+.22*diffuse))
   if x<38 and sin(y*.48+x*.22)+sin(x*.31)>1.2:alpha=round(alpha*.48)
   col=ramp(GOLD,val)
   d[x,y]=(*col,alpha)
   if ridge>.10 or (edge and val>.62) or spec>.46:
    e[x,y]=(*ramp(GOLD,clamp(val+.16)),round(alpha*clamp(ridge*2.5+spec*.65+(0.25 if edge else 0))))
 return im,light
def seal():
 # Orthographic three-face seal: each face is a local UV material, with
 # engraved maze/fret relief, bevel gradients, mineral grain and specular.
 W,H=144,160
 im=Image.new("RGBA",(W,H));d=im.load()
 def face(o,u,v,kind):
  det=u[0]*v[1]-u[1]*v[0]
  for y in range(H):
   for x in range(W):
    dx=x+.5-o[0];dy=y+.5-o[1]
    q=(dx*v[1]-dy*v[0])/det;t=(u[0]*dy-u[1]*dx)/det
    if not (0<=q<=1 and 0<=t<=1):continue
    ed=min(q,1-q,t,1-t);bevel=ed<.055
    grain=sin(q*23+sin(t*16)*1.4)*sin(t*17-q*8)*.055+sin(q*57+t*43)*.014
    # Seal-script inspired rectilinear fret, original geometric ornament.
    X=q*5;Y=t*3;cx=X%1;cy=Y%1
    fret=(.14<cx<.84 and (abs(cy-.19)<.045 or abs(cy-.81)<.045)) or (.19<cy<.81 and (abs(cx-.19)<.045 or abs(cx-.81)<.045))
    cut=(abs(cx-.48)<.043 and .18<cy<.68) or (abs(cy-.52)<.04 and .20<cx<.48)
    inset=.12<q<.88 and .16<t<.84
    if kind=="top":
     palette=JADE;val=.69+grain+.10*(1-t)-.07*q
    elif kind=="front":
     palette=JADE;val=.44+grain+.11*(1-t)
    else:
     palette=JADE;val=.31+grain+.09*(1-t)
    if bevel or t<.10 or t>.91:
     palette=METAL;val=(.83 if t<.055 else .55)+.12*(1-q)-.13*(kind=="right")
    elif inset and fret:
     palette=METAL;val=.71+.10*(1-t)-.16*(kind=="right")
    elif inset and cut:val-=.22
    if ed<.012:val=.94 if kind!="right" else .52
    d[x,y]=(*ramp(palette,val),255)
 # Base and plinth, front/right first then exposed top.
 face((12,80),(60,27),(0,47),"front")
 face((72,107),(59,-27),(0,47),"right")
 face((12,80),(60,-29),(59,29),"top")
 face((23,65),(49,23),(0,13),"front")
 face((72,88),(49,-23),(0,13),"right")
 face((23,65),(49,-24),(49,24),"top")
 # Crown: rounded gold dragon-loop handle and jade pearl, relief shading.
 def ellipsoid(cx,cy,rx,ry,palette,inner=0):
  for y in range(max(0,int(cy-ry)),min(H,int(cy+ry+1))):
   for x in range(max(0,int(cx-rx)),min(W,int(cx+rx+1))):
    xx=(x+.5-cx)/rx;yy=(y+.5-cy)/ry;q=xx*xx+yy*yy
    if q>1 or q<inner:continue
    z=sqrt(1-q);v=clamp(.16+(-xx*.40-yy*.59+z*.68)*.63+max(0,-xx*.25-yy*.4+z*.88)**12*.27)
    d[x,y]=(*ramp(palette,v),255)
 ellipsoid(72,55,28,13,METAL)
 ellipsoid(72,44,24,30,METAL,.34)
 ellipsoid(72,43,10,13,JADE)
 ellipsoid(62,20,8,10,METAL)
 ellipsoid(81,19,8,10,METAL)
 # Deliberate engraved highlight and gem facets, no surrounding glow baked in.
 draw=ImageDraw.Draw(im)
 draw.line([(66,35),(72,30),(78,36)],fill=(222,248,208,255),width=1)
 draw.point((65,37),fill=(255,255,230,255))
 return im
def main():
 out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
 fist,energy=relief_fist();seal_im=seal()
 images={"fist":fist,"fist-energy":energy,"seal":seal_im}
 report={"schema":2,"method":"2D normal-shaded relief / UV engraved material","approval":"candidate","source_sha256":hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),"assets":{}}
 sheet=Image.new("RGB",(750,360),(20,27,31));draw=ImageDraw.Draw(sheet)
 for i,(name,im) in enumerate(images.items()):
  path=out/(name+".png");im.save(path)
  bbox=im.getchannel("A").getbbox();assert bbox and im.getchannel("A").getextrema()[0]==0
  assert bbox[0]>0 and bbox[1]>0 and bbox[2]<im.width and bbox[3]<im.height, (name,bbox,im.size)
  report["assets"][name]={"size":list(im.size),"bbox":bbox,"sha256":hashlib.sha256(path.read_bytes()).hexdigest(),"alpha_levels":len(set(im.getchannel("A").getdata()))}
  draw.text((i*250+8,10),name+" 1x / 2x crop",fill=(230,235,237))
  sheet.paste(im,(i*250+12,32),im)
  crop=im.crop((im.width//4,im.height//4,im.width*3//4,im.height*3//4)).resize((im.width,im.height),Image.Resampling.NEAREST)
  sheet.paste(crop,(i*250+12,185),crop)
 sheet.save(out/"master-review.png")
 (out/"master-manifest.json").write_text(json.dumps(report,indent=2))
 print(json.dumps(report))
if __name__=="__main__":main()
