#!/usr/bin/env python3
"""Build registered Ink & Jade VFX candidate frames from an isolated source texture."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import argparse, json, hashlib, math, random
import cv2
import numpy as np

PALETTE = [(23,41,35),(59,96,87),(89,143,126),(155,207,188),(216,237,226),(244,243,232)]

def recolor(raw):
    rgba=np.asarray(Image.open(raw).convert('RGBA')).astype(np.float32)
    rgb=rgba[...,:3]; alpha=rgba[...,3]/255.0
    # Remove generated chroma fringe and opaque white matte fragments.
    green=np.maximum(0.0,rgb[...,1]-np.maximum(rgb[...,0],rgb[...,2])-8.0)/58.0
    cyan=np.maximum(0.0,rgb[...,2]-np.maximum(rgb[...,0],rgb[...,1])-30.0)/110.0
    alpha*=np.clip(1.0-green,0,1)*np.clip(1.0-cyan,0,1)
    luminance=rgb[...,0]*.2126+rgb[...,1]*.7152+rgb[...,2]*.0722
    x=np.clip((luminance-18.0)/214.0,0,1)*4.0
    lo=np.floor(x).astype(np.int32); hi=np.minimum(4,lo+1); t=(x-lo)[...,None]
    pal=np.array(PALETTE[:5],dtype=np.float32)
    out=pal[lo]*(1-t)+pal[hi]*t
    # Keep bright jade rare and let it remain translucent.
    alpha*=np.clip((luminance-7.0)/36.0,0,1)
    return np.dstack((out,np.clip(alpha,0,1)*255)).astype(np.uint8)

def fit_registered(rgba,size=512):
    im=Image.fromarray(rgba,'RGBA')
    a=im.getchannel('A')
    bbox=a.point(lambda p: 255 if p>8 else 0).getbbox()
    if not bbox: raise SystemExit('No usable source alpha after chroma cleanup')
    im=im.crop(bbox)
    im.thumbnail((size-32,size-32),Image.Resampling.LANCZOS)
    canvas=Image.new('RGBA',(size,size))
    canvas.alpha_composite(im,((size-im.width)//2,(size-im.height)//2))
    return np.asarray(canvas)

def noise_field(rng,w,h,small=18):
    n=rng.normal(0,1,(small,small)).astype(np.float32)
    n=cv2.resize(n,(w,h),interpolation=cv2.INTER_CUBIC)
    return cv2.GaussianBlur(n,(0,0),max(1,w/150))

def make_flipbook(src,out,frames=16,size=512):
    base=fit_registered(recolor(src),size)
    h,w=base.shape[:2]
    yy,xx=np.mgrid[0:h,0:w].astype(np.float32)
    cx=(w-1)*.5; cy=(h-1)*.5
    folder=out/'ink_frames'; folder.mkdir(parents=True,exist_ok=True)
    for i in range(frames):
        phase=2*math.pi*i/frames
        rng=np.random.default_rng(8400+i)
        n1=noise_field(rng,w,h,12); n2=noise_field(rng,w,h,25)
        dx=(13*np.sin((yy-cy)/50+phase)+7*np.sin((xx+yy)/83-phase*.7)+n1*7).astype(np.float32)
        dy=(-14*np.cos((xx-cx)/75-phase*.8)+8*np.sin((yy+xx)/94+phase)+n2*6-4*math.sin(phase)).astype(np.float32)
        warped=cv2.remap(base,xx+dx,yy+dy,cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT,borderValue=(0,0,0,0))
        # Advect and erode the boundary with a changing field, not whole-image scale/rotation.
        edge=noise_field(rng,w,h,34)
        a=warped[...,3].astype(np.float32)/255.0
        erosion=np.clip(0.84+edge*.21+0.08*np.sin((xx*.045+yy*.03)+phase*1.3),0.35,1.0)
        a*=erosion
        warped[...,3]=np.clip(a*255,0,255).astype(np.uint8)
        Image.fromarray(warped,'RGBA').save(folder/f'ink_{i:02d}.png',optimize=True)
    return folder

def brush_line(draw,points,width,fill,rng):
    # Short, uneven bristle marks produce broken brush edges.
    p0,p1=points
    steps=max(6,int(math.dist(p0,p1)/9))
    pts=[]
    for i in range(steps+1):
        t=i/steps; x=p0[0]*(1-t)+p1[0]*t; y=p0[1]*(1-t)+p1[1]*t
        jitter=math.sin(t*math.pi)*rng.uniform(-2.2,2.2)
        pts.append((x+jitter,y+jitter*.55))
    draw.line(pts,fill=fill,width=width,joint='curve')

def make_seal(path):
    s=512; im=Image.new('RGBA',(s,s)); d=ImageDraw.Draw(im); rng=random.Random(1144)
    # Isometric diamond: 2:1 screen footprint, with deliberate gaps.
    v=[(256,166),(429,256),(256,346),(83,256)]
    for i in range(4):
        a,b=v[i],v[(i+1)%4]
        start=rng.uniform(.03,.13); end=rng.uniform(.76,.96)
        p0=(a[0]*(1-start)+b[0]*start,a[1]*(1-start)+b[1]*start)
        p1=(a[0]*(1-end)+b[0]*end,a[1]*(1-end)+b[1]*end)
        brush_line(d,(p0,p1),rng.choice([5,7,9]),(23,41,35,rng.randint(150,220)),rng)
    # A few jade guide strokes align to the ground plane without a circular magic ring.
    for p0,p1 in [((170,256),(256,211)),((256,211),(342,256)),((190,276),(256,310)),((256,310),(323,276))]:
        brush_line(d,(p0,p1),3,(155,207,188,150),rng)
    # Sparse detached bristles imply an old ink seal.
    for _ in range(26):
        x,y=rng.choice(v); x+=rng.randint(-24,24); y+=rng.randint(-12,12)
        if rng.random()<.55:
            d.line((x,y,x+rng.randint(-10,10),y+rng.randint(-5,5)),fill=(59,96,87,rng.randint(55,135)),width=2)
    im.save(path,optimize=True)

def make_painterly_blade(path):
    # Method A comparator: deliberately hand-painted registered jian silhouette.
    w,h=256,768; im=Image.new('RGBA',(w,h)); d=ImageDraw.Draw(im)
    dark=(23,41,35,255); body=(89,143,126,255); light=(216,237,226,245); jade=(155,207,188,220)
    d.polygon([(128,12),(148,74),(143,440),(128,482),(113,440),(108,74)],fill=body)
    d.polygon([(128,12),(114,82),(119,423),(128,461)],fill=dark)
    d.polygon([(128,22),(137,85),(134,425),(128,451)],fill=light)
    d.line([(128,70),(128,454)],fill=jade,width=3)
    d.polygon([(75,475),(110,464),(146,464),(181,475),(170,491),(86,491)],fill=dark)
    d.polygon([(101,494),(155,494),(151,563),(145,608),(135,638),(121,638),(111,608),(105,563)],fill=(59,96,87,255))
    for y in range(508,575,13): d.line((106,y,150,y+8),fill=jade,width=3)
    d.ellipse((117,632,139,654),fill=dark); d.polygon([(128,652),(138,673),(128,702),(118,673)],fill=body)
    # Surface brush scratches stay inside the transparent silhouette.
    layer=Image.new('RGBA',(w,h)); q=ImageDraw.Draw(layer)
    for x,y in [(117,150),(121,255),(132,322),(119,382),(137,405)]: q.line((x,y,x+random.randint(1,5),y+random.randint(10,36)),fill=(244,243,232,70),width=1)
    im=Image.alpha_composite(im,layer.filter(ImageFilter.GaussianBlur(.45)))
    im.save(path,optimize=True)

def make_contact(folder,out):
    frames=sorted((folder/'ink_frames').glob('*.png'))
    tiles=[]
    for p in [folder/'painterly_jian.png',folder/'blender_jian.png',folder/'minor_jian.png',folder/'ground_seal.png',*frames[:8]]:
        if not p.exists(): continue
        im=Image.open(p).convert('RGBA'); im.thumbnail((180,180),Image.Resampling.LANCZOS)
        tile=Image.new('RGBA',(200,210),(29,43,39,255)); tile.alpha_composite(im,((200-im.width)//2,5+(180-im.height)//2))
        ImageDraw.Draw(tile).text((5,190),p.name[:25],fill='white'); tiles.append(tile)
    if tiles:
        sheet=Image.new('RGBA',(800,math.ceil(len(tiles)/4)*210),(35,48,43,255))
        for i,t in enumerate(tiles): sheet.alpha_composite(t,((i%4)*200,(i//4)*210))
        sheet.convert('RGB').save(out)

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--source',required=True); ap.add_argument('--out',required=True); ap.add_argument('--blender-jian',required=False); ap.add_argument('--blender-generator',required=False); ap.add_argument('--method-a-out',required=True); ap.add_argument('--contact-out',required=False); args=ap.parse_args()
    src=Path(args.source); out=Path(args.out); out.mkdir(parents=True,exist_ok=True)
    make_flipbook(src,out); make_seal(out/'ground_seal.png'); Path(args.method_a_out).parent.mkdir(parents=True,exist_ok=True); make_painterly_blade(Path(args.method_a_out))
    if args.blender_jian:
        import shutil
        blender_source=Path(args.blender_jian).resolve()
        blender_target=(out/'blender_jian.png').resolve()
        if blender_source != blender_target: shutil.copy2(blender_source,blender_target)
        hero=Image.open(blender_target).convert('RGBA').resize((256,768),Image.Resampling.LANCZOS)
        hp=np.asarray(hero).astype(np.float32)
        peak=hp[...,:3].max(axis=2)
        tint=np.clip((peak-170.0)/85.0,0.0,1.0)*0.46
        jade=np.array((89.0,143.0,126.0),dtype=np.float32)
        hp[...,:3]=hp[...,:3]*(1.0-tint[...,None])+jade*tint[...,None]
        hero=Image.fromarray(np.clip(hp,0,255).astype(np.uint8))
        hero.save(blender_target,optimize=True)
        # Reduced practical projectile silhouette is its own registered render output.
        img=hero.copy(); img.thumbnail((120,384),Image.Resampling.LANCZOS)
        small=Image.new('RGBA',(128,384)); small.alpha_composite(img,((128-img.width)//2,(384-img.height)//2)); small.save(out/'minor_jian.png',optimize=True)
    raw_hash=hashlib.sha256(src.read_bytes()).hexdigest()
    blender_source=Path(args.blender_generator) if args.blender_generator else None
    blender_meta={'engine':'Blender 4.3.2','source':str(blender_source),'source_sha256':hashlib.sha256(blender_source.read_bytes()).hexdigest()} if blender_source and blender_source.exists() else None
    meta={'id':'ultimate-sword-ink-jade-r2','status':'candidate','source':str(src),'source_sha256':raw_hash,'blenderRender':blender_meta,'source_prompt':'Isolated asymmetric Chinese ink-wash ground-impact plume, dark greens and celadon jade, painterly cloud with transparent background, no text, no sword, no UI; ImageGen output used only as a source texture and recolored/despilled before runtime use.','palette':{'inkShadow':'#172923','inkMist':'#3B6057','jadeBody':'#598F7E','jadeLight':'#9BCFBC','whiteJade':'#D8EDE2','impactHighlight':'#F4F3E8'},'inkFlipbook':{'frames':[p.name for p in sorted((out/'ink_frames').glob('*.png'))],'fps':16,'durationSeconds':1.0,'canvas':[512,512],'pivot':[256,256],'blend':'alpha_mix','loop':False,'morphology':'per-frame vector-field remap, evolving noise erosion and advected edge deformation'},'sword':{'hero':'blender_jian.png' if (out/'blender_jian.png').exists() else 'painterly_jian.png','minor':'minor_jian.png' if (out/'minor_jian.png').exists() else 'painterly_jian.png','canvas':[256,768],'pivot':[128,384],'blend':'alpha_mix'},'formation':{'file':'ground_seal.png','canvas':[512,512],'ground_projection':'isometric diamond 2:1 footprint'},'approval':{'approvedByUser':False,'productionPath':None}}
    (out/'manifest.json').write_text(json.dumps(meta,ensure_ascii=False,indent=2),encoding='utf-8')
    if args.contact_out: Path(args.contact_out).parent.mkdir(parents=True,exist_ok=True); make_contact(out,Path(args.contact_out))
    print(json.dumps({'out':str(out),'frames':len(meta['inkFlipbook']['frames']),'source_sha256':raw_hash,'files':sum(1 for p in out.rglob('*') if p.is_file())},indent=2))
if __name__=='__main__': main()
