"""Encode R7 source cels, retain accepted sword silhouette, brighten its material."""
from pathlib import Path
from PIL import Image
import json,hashlib
root=Path(__file__).parent
p=root/'generated'
m=json.loads((p/'r7-manifest.json').read_text())
for name,v in m.items():
 raw=p/(name+'.rgba'); im=Image.frombytes('RGBA',tuple(v['size']),raw.read_bytes())
 path=p/(name+'.png'); im.save(path); raw.unlink()
 v['sha256']=hashlib.sha256(path.read_bytes()).hexdigest()
(p/'r7-manifest.json').write_text(json.dumps(m,indent=2))
for src,dest in [(root/'reference'/'approved-blade.png','hero-grade'),(p/'eclipse-shard.png','minor-grade')]:
 im=Image.open(src).convert('RGBA')
 a=im.getchannel('A')
 data=[]
 for r,g,b,alpha in im.getdata():
  if not alpha: data.append((0,0,0,0));continue
  v=max(r,g,b)
  # Keep black obsidian, lift violet metal midtones and bevel highlights;
  # no geometric changes or mask erosion.
  gain=1.12 if v<35 else 1.65 if v<140 else 1.28
  data.append((min(255,round(r*gain)),min(255,round(g*gain)),min(255,round(b*gain)),alpha))
 im.putdata(data); assert im.getchannel('A').tobytes()==a.tobytes()
 im.save(p/(dest+'.png'))
