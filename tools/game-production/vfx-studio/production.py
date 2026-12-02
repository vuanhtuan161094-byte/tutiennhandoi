"""One production entrypoint: policy check -> source validation -> bake -> isolated Godot -> evidence."""
import argparse, json, pathlib, shutil, subprocess, sys, re, hashlib
import studio
HERE=pathlib.Path(__file__).resolve().parent
ROOT=HERE.parents[2]
LAB=ROOT/"labs/ultimate-sword-pixel-r10"
SPEC=HERE/"production.json"
def require(ok,msg):
 if not ok: raise ValueError(msg)
def hashfile(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def rel(p):
 require(isinstance(p,str) and not pathlib.Path(p).is_absolute() and ".." not in pathlib.Path(p).parts,"unsafe relative path")
 return p
def load_jobs():
 c=studio.load(SPEC);require(c["schema"]==1,"production schema")
 require(c["engine"]["fps"]==60 and c["engine"]["viewport"]==[1280,720],"engine contract")
 seen={}
 for j in c["jobs"]:
  id=j["id"];require(studio.safe_name(id) and id not in seen,"job id")
  require(j["status"] in ("ready","blocked-source"),"job status")
  require(j["master_policy"] in ("existing-actor","source-effects","source-first"),"master policy")
  require(studio.safe_name(j["preset"]) and studio.safe_name(j["scene"]) and studio.safe_name(j["generated"]),"unsafe project path")
  studio.validate(studio.load(HERE/"presets"/(j["preset"]+".json")))
  require(60<=j["frames"]<=1200 and all(0<=x<j["frames"]/60 for x in j["stamps"]),"capture timeline")
  for f in j["files"]:
   require((LAB/j["scene"]/rel(f)).is_file(),"missing scene "+f)
  if j["master_policy"]=="source-first":
   require(j.get("masters") and all(studio.safe_name(n) for n in j["masters"]),"master contract")
   if j["status"]=="ready": check_masters(j)
  else:require(not j.get("masters") and j["status"]=="ready","invalid master-free job")
  seen[id]=j
 return c,seen
def check_masters(j):
 # Reviewed source is NOT owner approval of final gameplay. Explicit review
 # record pins the exact raw source/import result; no generated fallback.
 d=HERE/"masters"/j["id"]
 for n in j["masters"]:
  p=d/(n+"-import.json");review=d/(n+"-review.json")
  require(p.is_file() and review.is_file(),"missing reviewed source master "+n)
  m=studio.load(p);v=studio.load(review)
  require(m["name"]==n and m["source_kind"] in ("imagegen","original","licensed") and bool(m["provenance"]),"invalid provenance")
  require(v["status"]=="reviewed-candidate" and v["import_sha256"]==hashfile(p) and bool(v.get("reviewer")) and bool(v.get("notes")),"unreviewed master "+n)
  require((d/(n+"-review.png")).is_file(),"missing master contact sheet")
  require(any(x["file"]==n+".png" for x in m["assets"]),"missing master bitmap")
  for x in m["assets"]:
   require(x["file"] in [n+".png",n+"-energy.png"],"unsafe master file")
   q=d/x["file"];require(q.is_file() and hashfile(q)==x["sha256"],"master hash mismatch "+str(q))
   from PIL import Image
   with Image.open(q) as im:
    require(im.mode=="RGBA" and list(im.size)==m["canvas"],"master dimensions")
    bb=im.getchannel("A").getbbox()
    require(bb and list(bb)==x["bbox"] and bb[0]>0 and bb[1]>0 and bb[2]<im.width and bb[3]<im.height,"master clipped")
 return d
def run(cmd,log=None):
 print("+", " ".join(map(str,cmd)),flush=True)
 if log is None:subprocess.run([str(x) for x in cmd],check=True);return
 with log.open("w",encoding="utf-8") as f:
  proc=subprocess.Popen([str(x) for x in cmd],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,encoding="utf-8",errors="replace")
  for line in proc.stdout:
   f.write(line);print(line,end="",flush=True)
  require(proc.wait()==0,"command failed: "+str(log))
def ensure_log(log):
 txt=log.read_text(encoding="utf-8")
 require(not re.search(r"SCRIPT ERROR:|Parse Error:|SHADER ERROR:|Assertion failed",txt),"Godot errors "+str(log))
 return txt
def prepare(j,project,source,cache,evidence):
 require(j["status"]=="ready","BLOCKED: "+j["id"]+" requires reviewed source master; no procedural fallback")
 master_dir=check_masters(j) if j["master_policy"]=="source-first" else None
 require(not project.exists(),"use clean isolated project")
 scene=project/j["scene"];scene.mkdir(parents=True)
 for f in j["files"]:shutil.copy2(LAB/j["scene"]/f,scene/f)
 cfg=(LAB/"project.godot").read_text().replace("res://preview.tscn","res://"+j["scene"]+"/preview.tscn")
 (project/"project.godot").write_text(cfg)
 if master_dir:
  dest=scene/"masters";dest.mkdir()
  for n in j["masters"]:
   report=studio.load(master_dir/(n+"-import.json"))
   for x in report["assets"]:shutil.copy2(master_dir/x["file"],dest/x["file"])
   for suffix in ("-import.json","-review.json","-review.png"):shutil.copy2(master_dir/(n+suffix),dest/(n+suffix))
  shutil.copytree(dest,evidence/"masters")
 preset=HERE/"presets"/(j["preset"]+".json")
 out=scene/j["generated"]
 studio.bake(studio.validate(studio.load(preset)),preset,source,out,cache)
 for p in out.glob("*.json"):shutil.copy2(p,evidence/p.name)
 # Actor fetch retains original verified source blobs; no new actor artwork.
 run([sys.executable,LAB/"dash/fetch_actors.py"],evidence/"actors.log")
 shutil.copytree(LAB/"art/native_reuse",project/"art/native_reuse")
 studio.dump(evidence/"job.json",j)
def render(j,project,evidence,mode):
 run(["godot","--headless","--path",project,"--import"],evidence/"import.log");ensure_log(evidence/"import.log")
 run(["godot","--headless","--path",project,"--check-only","--script","res://"+j["scene"]+"/preview.gd"],evidence/"parse.log");ensure_log(evidence/"parse.log")
 frames=j["frames"] if mode=="normal" else int(j["frames"]/0.35)+1
 avi=project.parent/(mode+".avi")
 run(["xvfb-run","-a","-s","-screen 0 1280x720x24","godot","--path",project,"--write-movie",avi,"--fixed-fps","60","--quit-after",frames,"--",*j["args"],mode],evidence/(mode+".log"))
 txt=ensure_log(evidence/(mode+".log"))
 for event,count in j["events"].items():
  require(sum(event in line for line in txt.splitlines())==count,"wrong event count "+event)
 if j["id"]=="dash-chain-5m-8h":
  case=studio.load(project/"dash/case.json");actual=re.findall(r"DASH_CONTACT (\d+) target=(\d+)",txt)
  require(actual==[(str(i+1),str(x+1)) for i,x in enumerate(case["route"])],"dash route mismatch")
 mp4=evidence/(mode+".mp4")
 run(["ffmpeg","-hide_banner","-loglevel","error","-y","-i",avi,"-c:v","libx264","-pix_fmt","yuv420p","-crf","17","-movflags","+faststart",mp4])
 avi.unlink()
 if mode=="normal":
  for stamp in j["stamps"]:
   run(["ffmpeg","-hide_banner","-loglevel","error","-y","-ss",str(stamp),"-i",mp4,"-frames:v","1",evidence/("phase-"+str(stamp)+".png")])
 require(mp4.stat().st_size>1024,"empty video")
 studio.dump(evidence/("result-"+mode+".json"),{"job":j["id"],"mode":mode,"technical":"pass","art_approval":False,"video_sha256":hashfile(mp4)})
def main():
 p=argparse.ArgumentParser(description=__doc__);sub=p.add_subparsers(dest="command",required=True)
 sub.add_parser("check");sub.add_parser("list")
 for name in ("prepare","render"):
  q=sub.add_parser(name);q.add_argument("--job",required=True);q.add_argument("--project",required=True,type=pathlib.Path);q.add_argument("--evidence",required=True,type=pathlib.Path)
  if name=="prepare":q.add_argument("--source",required=True,type=pathlib.Path);q.add_argument("--cache",required=True,type=pathlib.Path)
  else:q.add_argument("--mode",choices=["normal","slow"],default="normal")
 a=p.parse_args();c,jobs=load_jobs()
 if a.command in ("check","list"):
  print(json.dumps({"jobs":[{"id":j["id"],"status":j["status"],"master_policy":j["master_policy"]} for j in jobs.values()],"benchmarks":c["benchmark_routes"]},indent=2));return
 require(a.job in jobs,"unknown job");j=jobs[a.job]
 require(j["status"]=="ready","BLOCKED: "+a.job+" requires reviewed source artwork")
 a.evidence.mkdir(parents=True,exist_ok=True)
 if a.command=="prepare":prepare(j,a.project.resolve(),a.source.resolve(),a.cache.resolve(),a.evidence.resolve())
 else:render(j,a.project.resolve(),a.evidence.resolve(),a.mode)
if __name__=="__main__":main()
