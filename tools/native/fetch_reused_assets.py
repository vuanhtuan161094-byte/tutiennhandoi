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
groups = {}
for item in lock["files"]:
    rel = item["destination"]
    groups.setdefault(rel.split("/")[1], []).append(rel)
lines = ['[gd_resource type="SpriteFrames" load_steps=%d format=3]' % (len(lock["files"])+1), '']
ids = {}
for i, item in enumerate(lock["files"]):
    rel = item["destination"]
    ids[rel] = str(i+1)
    lines.append('[ext_resource type="Texture2D" path="res://art/native_reuse/aschar48/%s" id="%s"]' % (rel, ids[rel]))
lines += ['', '[resource]', 'animations = [']
clips = []
for name, paths in sorted(groups.items()):
    action = name.split("_")[0]
    fps = {"idle":5,"walk":8,"attack":8,"cast":8,"hit":10,"downed":6}[action]
    frames = ', '.join('{"duration": 1.0, "texture": ExtResource("%s")}' % ids[p] for p in sorted(paths))
    clips.append('{"frames": [%s], "loop": %s, "name": &"%s", "speed": %s.0}' % (frames, str(action in ("idle","walk")).lower(), action, fps))
lines.append(',\n'.join(clips))
lines.append(']')
(base / "animations.tres").write_text('\n'.join(lines)+'\n')
print("Verified", len(lock["files"]), "existing AS48 frame blobs; 6 front clips")
