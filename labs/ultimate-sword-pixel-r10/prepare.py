from pathlib import Path
from PIL import Image
import re, json, hashlib
root=Path(__file__).resolve().parent
src=root/'source'; out=root/'sprites'; out.mkdir(exist_ok=True)
# Unity source sheets are irregularly packed. Decode original pivot and sequence,
# not fixed-grid guesses. All output cels share anchor (128,184).
manifest={}
for name in ['spell-charge','magic-circle-cast','smite','hit-spark']:
    img=Image.open(src/(name+'.png')).convert('RGBA')
    meta=(src/(name+'.png.meta')).read_text()
    data=(src/(name+'.asset')).read_text()
    order=re.findall(r'fileID:\s*(-?\d+),\s*guid:',data.split('  frames:',1)[1].split('\n  ',1)[0]) if False else re.findall(r'^  - \{fileID: (-?\d+), guid:',data,re.M)
    rows={}
    for block in re.split(r'\n    - serializedVersion:',meta):
        m=re.search(r'name:\s*'+re.escape(name)+r'_(\d+)\s*\n\s*rect:\s*\n\s*serializedVersion:\s*\d+\s*\n\s*x:\s*(\d+)\s*\n\s*y:\s*(\d+)\s*\n\s*width:\s*(\d+)\s*\n\s*height:\s*(\d+).*?pivot:\s*\{x:\s*([-\d.eE+]+),\s*y:\s*([-\d.eE+]+)\}.*?internalID:\s*(-?\d+)',block,re.S)
        if m:
            _,x,y,w,h,px,py,ident=m.groups()
            rows[ident]=(int(x),int(y),int(w),int(h),float(px),float(py))
    assert order and rows, (name,len(order),len(rows))
    # Parse only the frames list, excluding later fields.
    tail=data.split('  frames:',1)[1]
    order=re.findall(r'^  - \{fileID: (-?\d+), guid:',tail.split('\n  fps:',1)[0],re.M)
    order=[i for i in order if i in rows]
    assert len(order)>5,(name,len(order))
    atlas=Image.new('RGBA',(6*256,((len(order)+5)//6)*256))
    nonblank=0
    for i,ident in enumerate(order):
        x,y,w,h,px,py=rows[ident]
        assert x+w<=img.width and y+h<=img.height
        frame=img.crop((x,img.height-y-h,x+w,img.height-y))
        # Remove baked low-level bloom, preserve pixel silhouette; jade/gold palette.
        pixels=[]
        palette=[(25,65,57),(42,119,100),(91,185,145),(181,225,176),(253,240,184),(255,255,237)]
        for r,g,b,a in frame.getdata():
            v=max(r,g,b)
            if v<54 or (a<10 and v<112):
                pixels.append((0,0,0,0)); continue
            q=min(5,max(0,(v-54)//34))
            pixels.append((*palette[q],255 if v>120 else 190))
        frame.putdata(pixels)
        ax=128-round(px*w); ay=184-round((1-py)*h)
        # Clip is prohibited for visible pixels, even if source pivot is outside cel.
        bb=frame.getbbox()
        if bb:
            assert ax+bb[0]>=0 and ay+bb[1]>=0 and ax+bb[2]<=256 and ay+bb[3]<=256,(name,i,bb,ax,ay)
            nonblank+=1
        cel=Image.new('RGBA',(256,256)); cel.paste(frame,(ax,ay))
        atlas.paste(cel,((i%6)*256,(i//6)*256))
    assert nonblank>5,(name,nonblank)
    atlas.save(out/(name+'.png'))
    manifest[name]={'frames':len(order),'nonblank':nonblank,'anchor':[128,184],'cell':256,'columns':6,'source_size':list(img.size)}
for n in ['minor','hero']:
    im=Image.open(src/(n+'.png')).convert('RGBA')
    assert im.size==(32,32) and im.getchannel('A').getbbox()
    # Keep original sword silhouette and pixel positions. No drawing or interpolation.
    if n=='hero':
        pix=[]
        for r,g,b,a in im.getdata():
            if not a: pix.append((0,0,0,0)); continue
            lum=max(r,g,b)
            if r>g*1.25 and g>b*1.25: c=(r,g,b)
            else:
                c=(int(lum*.63),int(lum*.92),int(lum*.77)) if lum<225 else (238,252,213)
            pix.append((*c,a))
        im.putdata(pix)
    im.save(out/(n+'.png'))
(out/'manifest.json').write_text(json.dumps(manifest,indent=2))
print(json.dumps(manifest,indent=2))
