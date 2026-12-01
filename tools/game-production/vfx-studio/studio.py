"""VFX Studio: pinned source -> preset -> validated PNG atlas -> review evidence."""
import argparse, hashlib, json, pathlib, re, subprocess, sys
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
  require(safe_name(e["output"]) and e["output"] not in names and e["grade"] in ("r7","none"),"invalid weapon")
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
def bake(c,preset,source,out):
 from PIL import Image
 require(subprocess.check_output(["git","-C",str(source),"rev-parse","HEAD"],text=True).strip()==PIN,"source SHA mismatch")
 require(not subprocess.check_output(["git","-C",str(source),"status","--porcelain"],text=True).strip(),"source checkout not clean")
 out.mkdir(parents=True,exist_ok=True)
 subprocess.run(["node",str(HERE/"bake.mjs"),str(source),str(out),str(preset)],check=True)
 m=load(out/c["manifest"])
 for name,v in m.items():
  raw=out/(name+".rgba");im=Image.frombytes("RGBA",tuple(v["size"]),raw.read_bytes())
  target=out/(name+".png");im.save(target);raw.unlink();v["sha256"]=digest(target)
 dump(out/c["manifest"],m)
 provenance={"preset":c["id"],"preset_sha256":digest(preset),"source":c["source"],"weapons":{}}
 for e in c.get("weapons",[]):
  prefix,rel=e["source"].split(":",1);src=(ROOT if prefix=="repo" else out)/rel
  im=Image.open(src).convert("RGBA");a=im.getchannel("A").tobytes()
  require(im.getchannel("A").getextrema()==(0,255),"weapon alpha invalid")
  if e["grade"]=="r7":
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
  if cmd=="bake":s.add_argument("--source",required=True,type=pathlib.Path)
 a=p.parse_args()
 if a.cmd=="list":print(json.dumps(load(HERE/"registry.json"),indent=2,ensure_ascii=False));return
 if a.cmd=="check-presets":
  for f in sorted((HERE/"presets").glob("*.json")):validate(load(f));print("PASS",f.name)
  return
 c=validate(load(a.preset))
 if a.cmd=="bake":bake(c,a.preset.resolve(),a.source.resolve(),a.out.resolve())
 else:verify(c,a.out.resolve())
if __name__=="__main__":main()
