"""Fetch only pinned pre-existing candidate art; verify Git blob IDs and generate SpriteFrames."""
import hashlib, json, pathlib, urllib.request, time
root = pathlib.Path(__file__).resolve().parents[2]
lock = json.loads((root / "tools/native/asset_reuse_lock.json").read_text())
base = root / "godot/art/native_reuse/aschar48"
base.mkdir(parents=True, exist_ok=True)
for item in lock["files"]:
    dst = base / item["destination"]
    dst.parent.mkdir(parents=True, exist_ok=True)
    url = "https://raw.githubusercontent.com/" + lock["repository"] + "/" + lock["revision"] + "/" + item["source"]
    data = dst.read_bytes() if dst.exists() else b""
    def valid(d):
        return len(d) == item["bytes"] and hashlib.sha1(b"blob " + str(len(d)).encode() + b"\0" + d).hexdigest() == item["blob"]
    if not valid(data):
        for attempt in range(3):
            try:
                with urllib.request.urlopen(url, timeout=45) as response:
                    data = response.read()
                if not valid(data):
                    raise ValueError("Source identity mismatch: " + item["source"])
                break
            except Exception:
                if attempt == 2:
                    raise
                time.sleep(1)
        dst.write_bytes(data)
# Preserve the upstream AtlasTexture region geometry and clip timing exactly.
source_tres = base / "AS48_V9_4DIR_CLIPS_CANDIDATE.tres"
rewritten = source_tres.read_text().replace("res://assets/p3/baked_candidates/aschar48/", "res://art/native_reuse/aschar48/")
(base / "animations.tres").write_text(rewritten)
# Never ship raw upstream .tres with stale paths.
source_tres.unlink()
monster = base.parent / "monster"
monster_tres = monster / "animations.tres"
monster_tres.write_text(monster_tres.read_text().replace("res://assets/actors/v5_sa_monster_1113031_1/", "res://art/native_reuse/monster/"))
print("Verified", len(lock["files"]), "existing blobs; original 4-direction SpriteFrames")
