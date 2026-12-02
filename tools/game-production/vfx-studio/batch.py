"""Batch production using the existing Studio. No automatic artistic approval."""
import argparse,json,pathlib,sys
import studio
H=pathlib.Path(__file__).resolve().parent
def main():
 p=argparse.ArgumentParser(description=__doc__);p.add_argument("command",choices=["plan","bake"])
 p.add_argument("--batch",required=True,type=pathlib.Path);p.add_argument("--source",type=pathlib.Path)
 p.add_argument("--out",type=pathlib.Path);p.add_argument("--cache",type=pathlib.Path)
 a=p.parse_args();spec=studio.load(a.batch)
 studio.require(spec["schema"]==1 and studio.safe_name(spec["id"]),"invalid batch")
 rows=[];seen=set()
 for j in spec["jobs"]:
  preset=(H/"presets"/(j["preset"]+".json")).resolve()
  studio.require(preset.parent==H/"presets" and studio.safe_name(j["preset"]),"bad preset")
  c=studio.validate(studio.load(preset));target=j["output"]
  studio.require(studio.safe_name(target) and target not in seen,"duplicate/bad output")
  seen.add(target);rows.append((preset,c,target))
 plan={"batch":spec["id"],"presets":len(rows),"effects":sum(len(c["effects"]) for _,c,_ in rows),"frames":sum(e["frames"] for _,c,_ in rows for e in c["effects"]),"jobs":[{"id":c["id"],"output":target,"effects":len(c["effects"])} for _,c,target in rows]}
 print(json.dumps(plan,indent=2))
 if a.command=="plan":return
 studio.require(a.source and a.out and a.cache,"bake requires source/out/cache")
 out=a.out.resolve();out.mkdir(parents=True,exist_ok=True);results=[]
 for preset,c,target in rows:
  dst=out/target
  try:
   studio.bake(c,preset,a.source.resolve(),dst,a.cache.resolve())
   report=studio.load(dst/"studio-cache.json")
   results.append(dict(report,status="technical-pass",warnings=studio.load(dst/"studio-validation.json")["warnings"]))
  except Exception as exc:
   results.append({"preset":c["id"],"status":"failed","error":str(exc)})
 report=dict(plan,results=results,art_approval=False,hits=sum(x.get("hits",0) for x in results),baked=sum(x.get("baked",0) for x in results))
 studio.dump(out/"studio-batch-report.json",report)
 print(json.dumps(report,ensure_ascii=False))
 if any(x["status"]=="failed" for x in results):sys.exit(1)
if __name__=="__main__":main()
