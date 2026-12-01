"""Encode source-engine color/light buffers without deleting alpha-zero glow."""
from PIL import Image
from pathlib import Path
import json,hashlib
p=Path(__file__).parent/'generated'
m=json.loads((p/'source-manifest.json').read_text())
for name,v in m.items():
    size=tuple(v['size'])
    for suffix,mode,label in [('rgba','RGBA','color'),('rgb','RGB','light')]:
        raw=p/(name+'.'+suffix)
        im=Image.frombytes(mode,size,raw.read_bytes())
        target=p/(name+'-'+label+'.png')
        im.save(target)
        v[label+'_sha256']=hashlib.sha256(target.read_bytes()).hexdigest()
        raw.unlink()
(p/'source-manifest.json').write_text(json.dumps(m,indent=2))
