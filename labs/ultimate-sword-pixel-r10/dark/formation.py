from PIL import Image, ImageDraw, ImageFilter
import math as m, random, pathlib, sys
W,H,AX,AY=320,288,160,220
N=64
P=['#0a0714','#23113c','#432475','#7434b5','#aa48ec','#e98dfb','#fff1ff','#665bdb']
def smooth(a,b,x):
 q=max(0,min(1,(x-a)/(b-a)));return q*q*(3-2*q)
def frame(t):
 im=Image.new('RGBA',(W,H)); d=ImageDraw.Draw(im)
 k=smooth(0,.28,t); post=max(0,t-.9); decay=1-smooth(.1,.94,post); burst=smooth(0,.24,post)
 def pos(x,y):return (round(AX+x),round(AY+y))
 def poly(a,c):d.polygon([pos(*p) for p in a],fill=P[c])
 def line(a,c,w=1):d.line([pos(*p) for p in a],fill=P[c],width=w)
 def polar(a,r):return (r*m.cos(a),.43*r*m.sin(a))
 def ribbon(a0,a1,r,width):
  if a1-a0<.02:return
  a=[a0+(a1-a0)*i/45 for i in range(46)]
  widths=[width*(m.sin(m.pi*i/45)**.65) for i in range(46)]
  outer=[polar(x,r+w) for x,w in zip(a,widths)]; inner=[polar(x,r-w) for x,w in zip(a,widths)]
  poly(outer+inner[::-1],1)
  mid=[polar(x,r+w*.65) for x,w in zip(a,widths)]
  poly(outer+mid[::-1],3); line(outer[4:-4],4,1)
  line(outer[15:31],5); line(inner[7:38],2)
  for i in [20,21]:line([outer[i],mid[i]],6)
 for j in range(4):
  a=j*m.tau/4-t*3.0
  u=smooth(.15,.5,t)
  if u>0:ribbon(a,a+1.12*u,22+burst*12,5)
 for j in range(4):
  a=j*m.tau/4+.07; f=smooth(j*.045,j*.045+.16,t)
  if f<=0:continue
  r=87+burst*(8+j*2); a+=burst*(j-1.5)*.05
  def q(rr,aa=0):return polar(a+aa,rr*f)
  pts=[q(126),q(r,.10),q(69,.21),q(75,.10),q(47),q(75,-.10),q(69,-.21),q(r,-.10)]
  poly(pts,1);line(pts+[pts[0]],3)
  poly([q(126),q(r,.10),q(82),q(r,-.10)],2)
  line([q(126),q(82),q(47)],5,1)
  line([q(126),q(r,.10),q(69,.21)],4)
  poly([q(98),q(87,.065),q(76),q(87,-.065)],5)
  line([q(98),q(76)],6)
  if k>0:
   ribbon(a+.18,a+.18+.96*k,91+burst*16,10)
   ribbon(a-.98,a-.98+.68*k,65+burst*8,5)
  for h in range(3):
   ang=a+.33+h*.25; x,y=polar(ang,78+burst*9)
   if k>.45:
    poly([(x,y-3),(x+4,y),(x,y+3),(x-4,y)],2)
    line([(x-3,y),(x,y-2),(x+3,y)],5)
 if k>.5:
  for j in range(4):
   a=j*m.tau/4+.07; a0=polar(a,47+burst*14); b0=polar(a+m.tau/4,47+burst*14); mid=polar(a+m.pi/4,52+burst*14)
   line([a0,mid,b0],2,3);line([a0,mid,b0],4)
   x,y=mid;poly([(x,y-4),(x+6,y),(x,y+4),(x-6,y)],3);line([(x-4,y),(x,y-2),(x+4,y)],6)
 rng=random.Random(83)
 for j in range(26):
  a=rng.random()*m.tau+t*.3;r=rng.uniform(53,114)+burst*rng.uniform(8,24)
  x,y=polar(a,r)
  if k>.45 and rng.random()<decay:line([(x,y),(x+1,y)],4 if j%4 else 6)
 if decay<1:im.putalpha(im.getchannel('A').point(lambda v:round(v*decay)))
 glow=Image.new('RGB',(W,H));g=ImageDraw.Draw(glow)
 for y in range(AY-60,AY+51):
  for x in range(AX-150,AX+151):
   r,gc,c,a=im.getpixel((x,y))
   if a and r>120 and c>140:g.point((x,y),fill=(int(r*a/255*.42),int(gc*a/255*.24),int(c*a/255*.50)))
 return im,glow.filter(ImageFilter.GaussianBlur(2))
def bake(out):
 out=pathlib.Path(out);out.mkdir(parents=True,exist_ok=True)
 color=Image.new('RGBA',(W*8,H*8));light=Image.new('RGB',color.size)
 for i in range(N):
  c,l=frame(i/30);xy=(i%8*W,i//8*H)
  bb=c.getchannel('A').getbbox()
  assert not bb or (bb[0]>0 and bb[1]>0 and bb[2]<W and bb[3]<H),(i,bb)
  color.paste(c,xy);light.paste(l,xy)
 color.save(out/'formation-color.png');light.save(out/'formation-light.png')
if __name__=='__main__':bake(sys.argv[1])
