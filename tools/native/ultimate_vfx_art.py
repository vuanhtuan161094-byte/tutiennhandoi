#!/usr/bin/env python3
"""Build registered Ink & Jade VFX candidate frames from an isolated source texture."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter
import argparse, json, hashlib, math, random
import numpy as np

PALETTE = [(23,41,35),(59,96,87),(89,143,126),(155,207,188),(216,237,226),(244,243,232)]
PALETTE_STOPS = [0,32,78,132,196,255]

def tone_to_jade(raw):
    """Map generated RGBA art into the project palette while preserving value and alpha."""
    rgba=np.asarray(Image.open(raw).convert('RGBA')).astype(np.float32)
    rgb=rgba[...,:3]
    luminance=rgb[...,0]*.2126+rgb[...,1]*.7152+rgb[...,2]*.0722
    out=np.empty_like(rgb)
    for channel in range(3):
        out[...,channel]=np.interp(luminance,PALETTE_STOPS,[c[channel] for c in PALETTE])
    alpha=rgba[...,3]/255.0
    # Remove low-alpha generation fringe without clipping the textured brush edge.
    alpha*=np.clip((rgba[...,3]-3.0)/28.0,0.0,1.0)
    return np.dstack((out,np.clip(alpha,0.0,1.0)*255)).astype(np.uint8)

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

def fit_canvas_rgba(rgba,size,threshold=16,margin=12):
    im=Image.fromarray(rgba,'RGBA')
    a=im.getchannel('A')
    bbox=a.point(lambda p:255 if p>threshold else 0).getbbox()
    if not bbox: raise SystemExit('No usable source alpha after palette mapping')
    l,t,r,b=bbox
    l=max(0,l-margin); t=max(0,t-margin); r=min(im.width,r+margin); b=min(im.height,b+margin)
    im=im.crop((l,t,r,b))
    im.thumbnail(size,Image.Resampling.LANCZOS)
    canvas=Image.new('RGBA',size)
    canvas.alpha_composite(im,((size[0]-im.width)//2,(size[1]-im.height)//2))
    return canvas

def make_hero_jian(source,out):
    # ImageGen source is a point-down hero blade. Keep the full shape on a stable 256×768 pivot.
    hero=fit_canvas_rgba(tone_to_jade(source),(256,768),threshold=24,margin=8)
    hero.save(out/'hero_jian.png',optimize=True)
    a=hero.getchannel('A')
    bbox=a.point(lambda p:255 if p>32 else 0).getbbox()
    tip_y=(bbox[3]-1) if bbox else 767
    # Minor projectiles point tip-first along their paths, so flip only the projectile copy.
    mini=hero.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    mini.thumbnail((100,350),Image.Resampling.LANCZOS)
    canvas=Image.new('RGBA',(128,384))
    canvas.alpha_composite(mini,((128-mini.width)//2,(384-mini.height)//2))
    canvas.save(out/'minor_jian.png',optimize=True)
    return tip_y

def make_impact_flipbook(source,out,frames=4,fps=24,size=(512,256)):
    base=fit_canvas_rgba(tone_to_jade(source),size,threshold=18,margin=12)
    arr=np.asarray(base).copy()
    h,w=arr.shape[:2]
    yy,xx=np.mgrid[0:h,0:w].astype(np.float32)
    dist=np.sqrt(((xx-(w-1)*.5)/((w-1)*.5))**2+((yy-(h-1)*.5)/((h-1)*.5))**2)
    rng=np.random.default_rng(1942)
    edge=noise_field(rng,w,h,20)
    folder=out/'impact_frames'; folder.mkdir(parents=True,exist_ok=True)
    for i in range(frames):
        progress=(i+1)/frames
        front=progress+edge*0.045
        t=np.clip((front-dist+0.04)/0.09,0.0,1.0)
        reveal=t*t*(3.0-2.0*t)
        rgba=arr.copy()
        rgba[...,3]=np.clip(arr[...,3].astype(np.float32)*reveal,0,255).astype(np.uint8)
        Image.fromarray(rgba,'RGBA').save(folder/f'impact_{i:02d}.png',optimize=True)
    return {'frames':[p.name for p in sorted(folder.glob('impact_*.png'))],'fps':fps,'durationSeconds':frames/fps,'canvas':list(size),'pivot':[size[0]//2,size[1]//2],'blend':'alpha_mix','morphology':'center-out progressive reveal through an advected noise edge on a painterly ink fracture mask'}

def noise_field(rng,w,h,small=18):
    n=rng.normal(0,1,(small,small)).astype(np.float32)
    image=Image.fromarray(n,mode='F').resize((w,h),Image.Resampling.BICUBIC)
    return gaussian_blur(np.asarray(image,dtype=np.float32),max(1,w/150))

def gaussian_blur(array,sigma):
    radius=max(1,int(sigma*2.5))
    x=np.arange(-radius,radius+1,dtype=np.float32)
    kernel=np.exp(-(x*x)/(2*sigma*sigma)); kernel/=kernel.sum()
    horizontal=np.pad(array,((0,0),(radius,radius)),mode='edge')
    tmp=np.zeros_like(array,dtype=np.float32)
    for i,weight in enumerate(kernel): tmp+=horizontal[:,i:i+array.shape[1]]*weight
    vertical=np.pad(tmp,((radius,radius),(0,0)),mode='edge')
    out=np.zeros_like(array,dtype=np.float32)
    for i,weight in enumerate(kernel): out+=vertical[i:i+array.shape[0],:]*weight
    return out

def remap_rgba(base,map_x,map_y):
    """Bilinear RGBA remap with transparent out-of-bounds pixels, using NumPy only."""
    h,w=base.shape[:2]
    valid=(map_x>=0)&(map_x<=w-1)&(map_y>=0)&(map_y<=h-1)
    x=np.clip(map_x,0,w-1); y=np.clip(map_y,0,h-1)
    x0=np.floor(x).astype(np.int32); y0=np.floor(y).astype(np.int32)
    x1=np.minimum(x0+1,w-1); y1=np.minimum(y0+1,h-1)
    fx=(x-x0)[...,None]; fy=(y-y0)[...,None]
    top=base[y0,x0].astype(np.float32)*(1-fx)+base[y0,x1].astype(np.float32)*fx
    bottom=base[y1,x0].astype(np.float32)*(1-fx)+base[y1,x1].astype(np.float32)*fx
    out=top*(1-fy)+bottom*fy
    out[~valid]=0
    return np.clip(out,0,255).astype(np.uint8)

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
        warped=remap_rgba(base,xx+dx,yy+dy)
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

def brush_path(draw,points,width,fill,rng,bristles=3):
    """Variable-width, interrupted brush path with dry-bristle edge breakup."""
    for i in range(len(points)-1):
        a=np.asarray(points[i],dtype=np.float32); b=np.asarray(points[i+1],dtype=np.float32)
        delta=b-a; length=float(np.linalg.norm(delta))
        if length<0.5: continue
        normal=np.array([-delta[1],delta[0]],dtype=np.float32)/length
        steps=max(2,int(length/6))
        center=[]; left=[]; right=[]
        for j in range(steps+1):
            t=j/steps
            p=a*(1-t)+b*t
            taper=0.25+0.75*min(1.0,t*5.0,(1.0-t)*5.0)
            p+=normal*rng.uniform(-1.25,1.25)
            half=max(0.7,width*0.5*taper+rng.uniform(-1.2,1.2))
            center.append(tuple(p)); left.append(tuple(p+normal*half)); right.append(tuple(p-normal*half))
        draw.polygon(left+right[::-1],fill=fill)
        for _ in range(bristles):
            offset=rng.uniform(-width*0.65,width*0.65)
            strand=[tuple(np.asarray(p)+normal*offset) for p in center[::2]]
            if len(strand)>1 and rng.random()<0.72:
                alpha=max(20,int(fill[3]*rng.uniform(0.20,0.48)))
                draw.line(strand,fill=(*fill[:3],alpha),width=max(1,int(width*rng.uniform(0.06,0.14))))

def make_seal(path):
    s=512; im=Image.new('RGBA',(s,s)); d=ImageDraw.Draw(im); rng=random.Random(1144)
    # Broken, hand-inked 2:1 ground diamond: each side bows differently and misses corners.
    v=[(256,164),(431,256),(256,348),(81,256)]
    for i in range(4):
        a=np.asarray(v[i],dtype=np.float32); b=np.asarray(v[(i+1)%4],dtype=np.float32)
        delta=b-a; normal=np.array([-delta[1],delta[0]],dtype=np.float32)/np.linalg.norm(delta)
        t0=rng.uniform(.035,.12); t1=rng.uniform(.79,.94)
        p0=a*(1-t0)+b*t0; p3=a*(1-t1)+b*t1
        bulge=rng.uniform(-15,15)
        p1=p0+(p3-p0)*.33+normal*bulge; p2=p0+(p3-p0)*.67+normal*bulge*rng.uniform(.55,1.25)
        samples=[]
        for j in range(25):
            t=j/24; u=1-t
            p=p0*u**3+p1*3*u*u*t+p2*3*u*t*t+p3*t**3
            samples.append(tuple(p))
        brush_path(d,samples,rng.randint(9,14),(23,41,35,rng.randint(176,222)),rng,bristles=4)
        if i in (0,2):
            start=rng.randint(6,10); end=rng.randint(15,19)
            brush_path(d,samples[start:end],3,(155,207,188,rng.randint(85,125)),rng,bristles=1)
    # Scattered bristle flecks break the silhouette without turning it into a magic sigil.
    for _ in range(44):
        x,y=rng.choice(v); x+=rng.randint(-25,25); y+=rng.randint(-13,13)
        if rng.random()<.63:
            d.line((x,y,x+rng.randint(-12,12),y+rng.randint(-6,6)),fill=(59,96,87,rng.randint(60,145)),width=rng.choice((1,2,3)))
    im.save(path,optimize=True)

def make_shockwave_frames(out,frames=7,fps=24,size=(512,256)):
    folder=out/'shockwave_frames'; folder.mkdir(parents=True,exist_ok=True)
    cx,cy=(size[0]-1)*0.5,(size[1]-1)*0.5
    for frame in range(frames):
        im=Image.new('RGBA',size); d=ImageDraw.Draw(im); rng=random.Random(7600+frame)
        progress=(frame+1)/frames; radius=24+190*progress
        # Independently shaped broken arcs expand over 292 ms; this is not one image scaled.
        arc_specs=[(0.15+frame*.045,1.25,0.0),(2.05-frame*.035,1.00,0.18),(3.85+frame*.025,1.38,-0.12),(5.35-frame*.04,.78,0.10)]
        for start,span,radial_bias in arc_specs:
            end=start+span*rng.uniform(.68,1.0); pts=[]
            count=max(8,int(span*22)); phase=rng.uniform(0,math.tau)
            for j in range(count+1):
                t=j/count; angle=start+(end-start)*t
                wobble=math.sin(angle*3+phase)*3.8+math.sin(angle*7-phase)*1.6
                r=radius+radial_bias*11+wobble+rng.uniform(-1.2,1.2)
                pts.append((cx+math.cos(angle)*r,cy+math.sin(angle)*r*.5))
            alpha=int(150+30*math.sin(progress*math.pi))
            brush_path(d,pts,rng.randint(10,14),(23,41,35,alpha),rng,bristles=4)
            # A thin mist-colored inner edge keeps the impact wave readable on dark ground;
            # only short sections catch jade, so it stays ink-led rather than luminous.
            brush_path(d,pts,5,(59,96,87,185),rng,bristles=2)
            if frame<6 and rng.random()<.85:
                a=int(len(pts)*rng.uniform(.12,.4)); b=min(len(pts),a+rng.randint(7,13))
                brush_path(d,pts[a:b],3,(155,207,188,150),rng,bristles=1)
        for _ in range(18):
            angle=rng.uniform(0,math.tau); r=radius*rng.uniform(.72,1.08)
            x=cx+math.cos(angle)*r; y=cy+math.sin(angle)*r*.5
            length=rng.uniform(4,13); dx=math.cos(angle)*length; dy=math.sin(angle)*length*.5
            d.line((x,y,x+dx,y+dy),fill=(59,96,87,rng.randint(55,125)),width=rng.choice((1,2,3)))
        im.save(folder/f'shockwave_{frame:02d}.png',optimize=True)
    return {'frames':[p.name for p in sorted(folder.glob('shockwave_*.png'))],'fps':fps,'durationSeconds':frames/fps,'canvas':list(size),'pivot':[size[0]//2,size[1]//2],'blend':'alpha_mix','morphology':'independently authored expanding broken ink arcs with evolving dry-brush edges and sparse jade mineral seams'}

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
    impact=sorted((folder/'impact_frames').glob('*.png'))
    shock=sorted((folder/'shockwave_frames').glob('*.png'))
    tiles=[]
    selected=[folder/'painterly_jian.png',folder/'hero_jian.png',folder/'minor_jian.png',folder/'ground_seal.png']
    if impact: selected += [impact[0],impact[len(impact)//2],impact[-1]]
    if shock: selected += [shock[0],shock[len(shock)//2],shock[-1]]
    selected += frames[::2][:8]
    for p in selected:
        if not p.exists(): continue
        im=Image.open(p).convert('RGBA'); im.thumbnail((180,180),Image.Resampling.LANCZOS)
        tile=Image.new('RGBA',(200,210),(29,43,39,255)); tile.alpha_composite(im,((200-im.width)//2,5+(180-im.height)//2))
        ImageDraw.Draw(tile).text((5,190),p.name[:25],fill='white'); tiles.append(tile)
    if tiles:
        sheet=Image.new('RGBA',(800,math.ceil(len(tiles)/4)*210),(35,48,43,255))
        for i,t in enumerate(tiles): sheet.alpha_composite(t,((i%4)*200,(i//4)*210))
        sheet.convert('RGB').save(out)

def write_inventory(folder,out):
    files=[]
    for p in sorted(folder.rglob('*.png')):
        im=Image.open(p).convert('RGBA')
        bbox=im.getchannel('A').point(lambda a:255 if a>8 else 0).getbbox()
        files.append({'file':str(p),'size':list(im.size),'alpha_bbox':list(bbox) if bbox else None,'bytes':p.stat().st_size,'sha256':hashlib.sha256(p.read_bytes()).hexdigest()})
    Path(out).parent.mkdir(parents=True,exist_ok=True)
    Path(out).write_text(json.dumps(files,indent=2),encoding='utf-8')

def main():
    ap=argparse.ArgumentParser(); ap.add_argument('--source',required=True); ap.add_argument('--out',required=True); ap.add_argument('--hero-source',required=True); ap.add_argument('--impact-source',required=True); ap.add_argument('--blender-trial',required=False); ap.add_argument('--blender-generator',required=False); ap.add_argument('--method-a-out',required=True); ap.add_argument('--contact-out',required=False); ap.add_argument('--inventory-out',required=False); args=ap.parse_args()
    src=Path(args.source); out=Path(args.out); out.mkdir(parents=True,exist_ok=True)
    make_flipbook(src,out); make_seal(out/'ground_seal.png'); shock_meta=make_shockwave_frames(out); Path(args.method_a_out).parent.mkdir(parents=True,exist_ok=True); make_painterly_blade(Path(args.method_a_out))
    tip_y=make_hero_jian(Path(args.hero_source),out)
    impact_meta=make_impact_flipbook(Path(args.impact_source),out)
    raw_hash=hashlib.sha256(src.read_bytes()).hexdigest()
    blender_script=Path(args.blender_generator) if args.blender_generator else None
    blender_trial=Path(args.blender_trial) if args.blender_trial else None
    blender_meta={'engine':'Blender 4.3.2','source_script':str(blender_script),'source_script_sha256':hashlib.sha256(blender_script.read_bytes()).hexdigest() if blender_script and blender_script.exists() else None,'trial_image':str(blender_trial),'trial_image_sha256':hashlib.sha256(blender_trial.read_bytes()).hexdigest() if blender_trial and blender_trial.exists() else None} if blender_script or blender_trial else None
    hero_source=Path(args.hero_source); impact_source=Path(args.impact_source)
    meta={'id':'ultimate-sword-ink-jade-r2','status':'candidate','source':str(src),'source_sha256':raw_hash,'blenderRender':blender_meta,'generatedSources':{'heroJian':{'file':str(hero_source),'sha256':hashlib.sha256(hero_source.read_bytes()).hexdigest(),'prompt':'isolated point-down Chinese xianxia jian, celadon jade, ink shadow, cloud-carved brush guard, transparent RGBA'},'impactFracture':{'file':str(impact_source),'sha256':hashlib.sha256(impact_source.read_bytes()).hexdigest(),'prompt':'asymmetric 2:1 grounded sword-strike ink fracture with restrained jade seams, transparent RGBA'}},'palette':{'inkShadow':'#172923','inkMist':'#3B6057','jadeBody':'#598F7E','jadeLight':'#9BCFBC','whiteJade':'#D8EDE2','impactHighlight':'#F4F3E8'},'inkFlipbook':{'frames':[p.name for p in sorted((out/'ink_frames').glob('*.png'))],'fps':16,'durationSeconds':1.0,'canvas':[512,512],'pivot':[256,256],'blend':'alpha_mix','loop':False,'morphology':'per-frame vector-field remap, evolving noise erosion and advected edge deformation'},'sword':{'hero':'hero_jian.png','minor':'minor_jian.png','canvas':[256,768],'pivot':[128,384],'tipDown':True,'tipYFromCanvasTop':tip_y,'blend':'alpha_mix'},'impact':impact_meta,'shockwave':shock_meta,'formation':{'file':'ground_seal.png','canvas':[512,512],'ground_projection':'isometric diamond 2:1 footprint with interrupted bristle contours'},'approval':{'approvedByUser':False,'productionPath':None}}
    (out/'manifest.json').write_text(json.dumps(meta,ensure_ascii=False,indent=2),encoding='utf-8')
    if args.contact_out: Path(args.contact_out).parent.mkdir(parents=True,exist_ok=True); make_contact(out,Path(args.contact_out))
    if args.inventory_out: write_inventory(out,args.inventory_out)
    print(json.dumps({'out':str(out),'frames':len(meta['inkFlipbook']['frames']),'source_sha256':raw_hash,'files':sum(1 for p in out.rglob('*') if p.is_file())},indent=2))
if __name__=='__main__': main()
