"""VFX Studio: pinned source -> preset -> validated PNG atlas -> review evidence."""
import argparse, hashlib, json, pathlib, re, subprocess, sys, shutil, tempfile
HERE=pathlib.Path(__file__).resolve().parent
ROOT=HERE.parents[2]
PIN="5294518ce7c72e48b6100a744596e0acf57f2826"
def load(p):return json.loads(p.read_text(encoding="utf-8"))
def digest(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,data):p.write_text(json.dumps(data,indent=2,ensure_ascii=False)+"\n",encoding="utf-8")
def require(ok,msg):
 if not ok:raise ValueError(msg)
def safe_name(s):return isinstance(s,str) and re.fullmatch(r"[a-z0-9][a-z0-9-]*",s) is not None
def validate(c):
 require(c["schema"]==1 and safe_name(c["id"]),"invalid preset")
 require(c["source"]["sha"]==PIN and c["source"]["url"]=="https://github.com/patch-gg/pixelfx.git","unreviewed source")
 w,h=c["cell"];x,y=c["anchor"];cols=c["columns"]
 require(32<=w<=512 and 32<=h<=512 and 0<x<w and 0<y<h and 1<=cols<=16 and w*cols<=4096,"invalid cell/anchor/cols")
 require(1<=c["fps"]<=120 and re.fullmatch(r"[a-z0-9-]+\.json",c["manifest"]),"invalid fps/manifest")
 g=c["grade"];cuts=g["cuts"];ramp=g["ramp"]
 require(cuts==sorted(set(cuts)) and all(0<=v<=255 for v in cuts) and len(ramp)==len(cuts)+1,"invalid grade")
 require(all(len(row)==3 and all(isinstance(v,int) and 0<=v<=255 for v in row) for row in ramp),"invalid colors")
 require(all(0<=g[k]<=255 for k in ["min_alpha","min_value"]),"invalid thresholds")
 names=set()
 for e in c["effects"]:
  name=e["name"];n=e["frames"];lo,hi=e.get("peak_window",[0,n])
  require(safe_name(name) and name not in names,"duplicate/invalid effect")
  require(re.fullmatch(r"[a-z0-9-]+/[a-z0-9-]+",e["recipe"]),"invalid recipe")
  require(6<=n<=240 and ((n+cols-1)//cols)*h<=8192 and 0<=lo<hi<=n,"invalid frame/peak range")
  require(isinstance(e["options"].get("seed"),int),"deterministic seed required")
  names.add(name)
 require(names,"empty effects")
 for e in c.get("weapons",[]):
  require(safe_name(e["output"]) and e["output"] not in names and e["grade"] in ("r7","none","minor-r8"),"invalid weapon")
  prefix,rel=e["source"].split(":",1)
  require(prefix in ("repo","out") and not pathlib.Path(rel).is_absolute() and ".." not in pathlib.Path(rel).parts,"invalid weapon path")
  names.add(e["output"])
 return c
def verify(c,out):
 from PIL import Image
 m=load(out/c["manifest"])
 report={"preset":c["id"],"art_approval":False,"effects":{},"warnings":[]}
 require(set(m)=={e["name"] for e in c["effects"]},"effect manifest mismatch")
 for e in c["effects"]:
  v=m[e["name"]];p=out/(e["name"]+".png");im=Image.open(p).convert("RGBA")
  w,h=c["cell"];cols=c["columns"];n=e["frames"];visible=0;edge=0
  require(im.size==(w*cols,h*((n+cols-1)//cols)) and digest(p)==v["sha256"],"invalid atlas/hash "+e["name"])
  for i in range(n):
   x=i%cols*w;y=i//cols*h;bb=im.crop((x,y,x+w,y+h)).getchannel("A").getbbox()
   if bb:
    visible+=1
    if bb[0]==0 or bb[1]==0 or bb[2]==w or bb[3]==h:edge+=1
  require(visible==v["nonblank"] and visible>=5 and edge==v["edge_frames"],"frame audit mismatch "+e["name"])
  if edge:report["warnings"].append(e["name"]+": "+str(edge)+" edge-touch frames; inspect clipping before approval")
  report["effects"][e["name"]]={"visible":visible,"edge_frames":edge,"peak_frame":v["peak_frame"],"sha256":v["sha256"]}
 dump(out/"studio-validation.json",report)
 print(json.dumps(report,ensure_ascii=False))
 return report
def cache_key(c,e):
 import PIL
 spec={k:c[k] for k in ("source","cell","anchor","columns","fps","grade")}
 spec["effect"]={k:v for k,v in e.items() if k!="name"}
 spec["engine"]=digest(HERE/"bake.mjs")
 spec["studio"]=digest(HERE/"studio.py")
 spec["node"]=subprocess.check_output(["node","--version"],text=True).strip()
 spec["pillow"]=PIL.__version__
 return hashlib.sha256(json.dumps(spec,sort_keys=True,separators=(",",":")).encode()).hexdigest()
def cache_read(entry,c,e):
 from PIL import Image
 try:
  v=load(entry/"meta.json");p=entry/"atlas.png"
  w,h=c["cell"];cols=c["columns"];n=e["frames"]
  if digest(p)!=v["sha256"] or v["size"]!=[w*cols,h*((n+cols-1)//cols)] or v["frames"]!=n:return None
  with Image.open(p) as im:
   if list(im.size)!=v["size"]:return None
   im.verify()
  return v
 except (OSError,ValueError,KeyError,TypeError):return None
def encode_missing(c,source,out,effects):
 from PIL import Image
 if not effects:return {}
 with tempfile.TemporaryDirectory(prefix="vfx-bake-") as td:
  q=pathlib.Path(td);sub=dict(c,effects=effects,weapons=[])
  spec=q/"preset.json";dump(spec,sub)
  subprocess.run(["node",str(HERE/"bake.mjs"),str(source),str(q),str(spec)],check=True)
  m=load(q/c["manifest"])
  for name,v in m.items():
   raw=q/(name+".rgba");im=Image.frombytes("RGBA",tuple(v["size"]),raw.read_bytes())
   target=out/(name+".png");im.save(target);v["sha256"]=digest(target)
  return m
def bake(c,preset,source,out,cache=None):
 from PIL import Image
 require(subprocess.check_output(["git","-C",str(source),"rev-parse","HEAD"],text=True).strip()==PIN,"source SHA mismatch")
 require(not subprocess.check_output(["git","-C",str(source),"status","--porcelain"],text=True).strip(),"source checkout not clean")
 out.mkdir(parents=True,exist_ok=True)
 m={};keys={};missing=[];hits=0;aliases={}
 if cache:cache.mkdir(parents=True,exist_ok=True)
 for e in c["effects"]:
  name=e["name"]
  if not cache:missing.append(e);continue
  k=cache_key(c,e);keys[name]=k
  v=cache_read(cache/k,c,e)
  if v is not None:
   shutil.copyfile(cache/k/"atlas.png",out/(name+".png"));m[name]=v;hits+=1
  elif k in aliases:
   aliases[k].append(name)
  else:
   aliases[k]=[name];missing.append(e)
 m.update(encode_missing(c,source,out,missing))
 if cache:
  for e in missing:
   name=e["name"];k=keys[name];entry=cache/k
   with tempfile.TemporaryDirectory(dir=cache,prefix=".stage-") as td:
    tmp=pathlib.Path(td)/"entry";tmp.mkdir()
    shutil.copyfile(out/(name+".png"),tmp/"atlas.png");dump(tmp/"meta.json",m[name])
    if entry.exists():shutil.rmtree(entry)
    tmp.rename(entry)
   for alias in aliases[k][1:]:
    shutil.copyfile(out/(name+".png"),out/(alias+".png"));m[alias]=dict(m[name]);hits+=1
 dump(out/c["manifest"],m)
 cache_report={"preset":c["id"],"hits":hits,"baked":len(missing),"effects":len(c["effects"])}
 dump(out/"studio-cache.json",cache_report)
 print(json.dumps(cache_report))
 provenance={"preset":c["id"],"preset_sha256":digest(preset),"source":c["source"],"weapons":{}}
 for e in c.get("weapons",[]):
  prefix,rel=e["source"].split(":",1);src=(ROOT if prefix=="repo" else out)/rel
  im=Image.open(src).convert("RGBA")
  if e["grade"]=="minor-r8":
   from PIL import ImageFilter
   im=im.resize((40,98),Image.Resampling.BOX)
   alpha=im.getchannel("A").point(lambda a:255 if a>=92 else 0)
   w,h=im.size; pix=alpha.load();seen=set();groups=[]
   for yy in range(h):
    for xx in range(w):
     if not pix[xx,yy] or (xx,yy) in seen:continue
     todo=[(xx,yy)];seen.add((xx,yy));group=[]
     while todo:
      x,y=todo.pop();group.append((x,y))
      for dy in (-1,0,1):
       for dx in (-1,0,1):
        q=(x+dx,y+dy)
        if 0<=q[0]<w and 0<=q[1]<h and q not in seen and pix[q[0],q[1]]:
         seen.add(q);todo.append(q)
     groups.append(group)
   require(groups,"empty minor weapon")
   mask=Image.new("L",im.size);mp=mask.load()
   for x,y in max(groups,key=len):mp[x,y]=255
   im.putalpha(mask)
   edge=mask.filter(ImageFilter.MinFilter(3));ep=edge.load();d=im.load()
   for yy in range(h):
    for xx in range(w):
     rr,gg,bb,aa=d[xx,yy]
     if not aa:continue
     if not ep[xx,yy] and max(rr,gg,bb)>42:
      d[xx,yy]=(max(rr,150),max(gg,70),max(bb,225),aa)
  a=im.getchannel("A").tobytes()
  require(im.getchannel("A").getextrema()==(0,255),"weapon alpha invalid")
  if e["grade"] in ("r7","minor-r8"):
   data=[]
   for r,g,b,alpha in im.getdata():
    if not alpha:data.append((0,0,0,0));continue
    v=max(r,g,b);gain=1.12 if v<35 else 1.65 if v<140 else 1.28
    data.append((min(255,round(r*gain)),min(255,round(g*gain)),min(255,round(b*gain)),alpha))
   im.putdata(data)
  require(im.getchannel("A").tobytes()==a,"weapon silhouette changed")
  target=out/(e["output"]+".png");im.save(target)
  provenance["weapons"][e["output"]]={"input":e["source"],"input_sha256":digest(src),"sha256":digest(target),"approval":e["approval"]}
 dump(out/"studio-provenance.json",provenance);verify(c,out)
def main():
 p=argparse.ArgumentParser(description=__doc__)
 sub=p.add_subparsers(dest="cmd",required=True)
 sub.add_parser("list")
 sub.add_parser("check-presets")
 for cmd in ("bake","verify"):
  s=sub.add_parser(cmd);s.add_argument("--preset",required=True,type=pathlib.Path);s.add_argument("--out",required=True,type=pathlib.Path)
  if cmd=="bake":
   s.add_argument("--source",required=True,type=pathlib.Path);s.add_argument("--cache",type=pathlib.Path)
 a=p.parse_args()
 if a.cmd=="list":print(json.dumps(load(HERE/"registry.json"),indent=2,ensure_ascii=False));return
 if a.cmd=="check-presets":
  for f in sorted((HERE/"presets").glob("*.json")):validate(load(f));print("PASS",f.name)
  return
 c=validate(load(a.preset))
 if a.cmd=="bake":bake(c,a.preset.resolve(),a.source.resolve(),a.out.resolve(),a.cache.resolve() if a.cache else None)
 else:verify(c,a.out.resolve())
if __name__=="__main__":main()
