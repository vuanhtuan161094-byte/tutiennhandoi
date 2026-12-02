"""Import isolated, original or licensed signature masters into VFX Studio.
Only normalize approved source artwork; never generate a shape or label art PASS.
"""
import argparse, hashlib, json
from pathlib import Path
from PIL import Image, ImageDraw

def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def load_alpha(p):
    with Image.open(p) as raw:
        if "A" not in raw.getbands() and "transparency" not in raw.info:
            raise ValueError(f"{p}: true transparent source required; no implicit background removal")
        im=raw.convert("RGBA")
    a=im.getchannel("A")
    if a.getextrema()[0]!=0 or a.getextrema()[1]<224:
        raise ValueError(f"{p}: must have transparent background and substantial opaque detail")
    box=a.getbbox()
    if not box or box[0]==0 or box[1]==0 or box[2]==im.width or box[3]==im.height:
        raise ValueError(f"{p}: silhouette touches source edge; re-export padded")
    return im,box

def main():
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument("--source",type=Path,required=True)
    p.add_argument("--emissive",type=Path,help="optional aligned transparent energy layer, same source canvas")
    p.add_argument("--out",type=Path,required=True)
    p.add_argument("--name",required=True)
    p.add_argument("--size",type=int,nargs=2,required=True,metavar=("W","H"))
    p.add_argument("--anchor",type=float,nargs=2,required=True,help="source-pixel anchor x y")
    p.add_argument("--origin",choices=["imagegen","original","licensed"],required=True)
    p.add_argument("--provenance",required=True,help="generation reference or source URL/license/author")
    a=p.parse_args()
    if not a.name.replace("-","").replace("_","").isalnum():raise ValueError("unsafe name")
    W,H=a.size
    if not 16<=W<=1024 or not 16<=H<=1024:raise ValueError("bad canvas size")
    src,box=load_alpha(a.source)
    if not (0<=a.anchor[0]<src.width and 0<=a.anchor[1]<src.height):raise ValueError("bad source anchor")
    # Same crop/scale for both layers. Preserve aspect and all source detail;
    # no arbitrary alpha threshold, hue remap or forced color quantization.
    em=None
    if a.emissive:
        em,eb=load_alpha(a.emissive)
        if em.size!=src.size:raise ValueError("emissive must share source canvas")
        box=(min(box[0],eb[0]),min(box[1],eb[1]),max(box[2],eb[2]),max(box[3],eb[3]))
    bw,bh=box[2]-box[0],box[3]-box[1]
    k=min((W-8)/bw,(H-8)/bh)
    if k>1:raise ValueError("source too small: use higher-detail source rather than enlarge")
    nw,nh=max(1,round(bw*k)),max(1,round(bh*k))
    ox,oy=(W-nw)//2,(H-nh)//2
    anchor=[round(ox+(a.anchor[0]-box[0])*nw/bw,3),round(oy+(a.anchor[1]-box[1])*nh/bh,3)]
    if not (0<=anchor[0]<W and 0<=anchor[1]<H):raise ValueError("anchor falls outside output")
    a.out.mkdir(parents=True,exist_ok=True)
    rows=[]
    def normalize(im,path,source):
        result=Image.new("RGBA",(W,H))
        result.paste(im.crop(box).resize((nw,nh),Image.Resampling.LANCZOS),(ox,oy))
        result.save(path)
        b=result.getchannel("A").getbbox()
        assert b and b[0]>0 and b[1]>0 and b[2]<W and b[3]<H
        rows.append({"file":path.name,"source_sha256":digest(source),"sha256":digest(path),"bbox":b})
        return result
    sprite=normalize(src,a.out/(a.name+".png"),a.source)
    if em is not None:normalize(em,a.out/(a.name+"-energy.png"),a.emissive)
    # actual 1x and 2x display over both backgrounds; not a gameplay mockup.
    sheet=Image.new("RGB",(W*3+32,H*4+48),(20,27,31))
    draw=ImageDraw.Draw(sheet)
    for j,bg in enumerate([(20,27,31),(76,79,83)]):
        y=j*(H*2+20)+20
        draw.rectangle((0,y,W*3+31,y+H*2-1),fill=bg)
        sheet.paste(sprite,(8,y+H//2),sprite)
        zoom=sprite.resize((W*2,H*2),Image.Resampling.NEAREST)
        sheet.paste(zoom,(W+20,y),zoom)
        draw.text((8,y-15),"1x / 2x - "+("dark" if j==0 else "mid"),fill=(235,235,235))
    sheet.save(a.out/(a.name+"-review.png"))
    report={"schema":1,"name":a.name,"source_kind":a.origin,"provenance":a.provenance,"source_size":src.size,"source_crop":box,"canvas":[W,H],"anchor":anchor,"status":"candidate-art-review-required","assets":rows}
    (a.out/(a.name+"-import.json")).write_text(json.dumps(report,ensure_ascii=False,indent=2))
    print(json.dumps(report,ensure_ascii=False))
if __name__=="__main__":main()
