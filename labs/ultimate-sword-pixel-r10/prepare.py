from pathlib import Path
from PIL import Image
import re, json, hashlib
root=Path(__file__).resolve().parent
src=root/'source'; out=root/'sprites'; out.mkdir(exist_ok=True)
# Unity source sheets are irregularly packed. Decode original pivot and sequence,
# not fixed-grid guesses. All output cels share anchor (128,208).
manifest={}
for name in ['spell-charge','magic-circle-cast','smite','hit-spark','ground-slam','sword-slash','mana-burst','rune-circle','thrust','spin-slash','crit-hit']:
    img=Image.open(src/(name+'.png')).convert('RGBA')
    meta=(src/(name+'.png.meta')).read_text()
    data=(src/(name+'.asset')).read_text()
    order=re.findall(r'^  - \{fileID: (-?\d+), guid:',data,re.M)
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
    atlas=Image.new('RGBA',(10*256,((len(order)+9)//10)*256))
    anchor_x=112 if name=='thrust' else 128
    nonblank=0
    frame_energy=[]
    for i,ident in enumerate(order):
        x,y,w,h,px,py=rows[ident]
        assert x+w<=img.width and y+h<=img.height
        frame=img.crop((x,img.height-y-h,x+w,img.height-y))
        # Remove baked low-level bloom, preserve pixel silhouette; jade/gold palette.
        pixels=[]
        palette=[(24,28,92),(58,45,158),(52,80,232),(19,156,246),(63,229,255),(230,251,255)]
        for r,g,b,a in frame.getdata():
            v=max(r,g,b)
            if v<54 or a<10:
                pixels.append((0,0,0,0)); continue
            luma=(r*54+g*183+b*19)/256
            signal=0.55*v+0.45*luma
            q=sum(signal>=cut for cut in (86,120,161,201,247))
            pixels.append((*palette[q],min(a,255 if v>120 else 190)))
        frame.putdata(pixels)
        frame_energy.append(sum(a*(0.15+0.85*g/255) for r,g,b,a in pixels))
        ax=anchor_x-round(px*w); ay=208-round((1-py)*h)
        # Clip is prohibited for visible pixels, even if source pivot is outside cel.
        bb=frame.getbbox()
        if bb:
            assert ax+bb[0]>=0 and ay+bb[1]>=0 and ax+bb[2]<=256 and ay+bb[3]<=256,(name,i,bb,ax,ay)
            nonblank+=1
        cel=Image.new('RGBA',(256,256)); cel.paste(frame,(ax,ay))
        atlas.paste(cel,((i%10)*256,(i//10)*256))
    assert nonblank>5,(name,nonblank)
    atlas.save(out/(name+'.png'))
    manifest[name]={'frames':len(order),'nonblank':nonblank,'anchor':[anchor_x,208],'cell':256,'columns':10,'source_size':list(img.size),'peak_frame':max(range(len(frame_energy)),key=lambda i:frame_energy[i])}
# User-supplied blue sword reference, isolated and quantized to 46x94 pixels.
# Preserve the silhouette. The large sword uses the full-resolution source;
# small sword is nearest-neighbour scaled only at runtime.
im=Image.open(root/'reference'/'blue_sword.png').convert('RGBA')
assert im.size==(46,94) and im.getchannel('A').getbbox()
assert im.getchannel('A').getextrema()==(0,255)
im.save(out/'hero.png')
im.save(out/'minor.png')
(out/'manifest.json').write_text(json.dumps(manifest,indent=2))
print(json.dumps(manifest,indent=2))
