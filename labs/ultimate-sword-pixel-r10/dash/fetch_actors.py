"""Fetch only the locked combat actors for Studio dash Lab; no world/UI assets."""
import hashlib, json, pathlib, urllib.request, time
from concurrent.futures import ThreadPoolExecutor
root=pathlib.Path(__file__).resolve().parents[3]
lock=json.loads((root/"tools/native/asset_reuse_lock.json").read_text())
base=root/"labs/ultimate-sword-pixel-r10/art/native_reuse/aschar48"
items=[i for i in lock["files"] if not i["destination"].startswith("../") or i["destination"].startswith("../monster/")]
def fetch(i):
    dst=base/i["destination"];dst.parent.mkdir(parents=True,exist_ok=True)
    def valid(d):
        return len(d)==i["bytes"] and hashlib.sha1(b"blob "+str(len(d)).encode()+b"\0"+d).hexdigest()==i["blob"]
    data=dst.read_bytes() if dst.exists() else b""
    if not valid(data):
        url="https://raw.githubusercontent.com/"+lock["repository"]+"/"+lock["revision"]+"/"+i["source"]
        for n in range(3):
            try:
                with urllib.request.urlopen(url,timeout=20) as response:
                    data=response.read()
                if not valid(data):raise ValueError("Blob mismatch "+i["source"])
                break
            except Exception:
                if n==2:raise
                time.sleep(1)
        dst.write_bytes(data)
    return i["destination"]
with ThreadPoolExecutor(max_workers=6) as pool:
    for name in pool.map(fetch,items):print("Verified",name,flush=True)
src=base/"AS48_V9_4DIR_CLIPS_CANDIDATE.tres"
(base/"animations.tres").write_text(src.read_text().replace("res://assets/p3/baked_candidates/aschar48/","res://art/native_reuse/aschar48/"))
src.unlink()
p=base.parent/"monster/animations.tres"
p.write_text(p.read_text().replace("res://assets/actors/v5_sa_monster_1113031_1/","res://art/native_reuse/monster/"))
print("PASS",len(items),"locked actor assets",flush=True)
