"""Stage an export projection from the same game sources, without changing the legacy route."""
import pathlib, shutil, sys, re, subprocess
root = pathlib.Path(__file__).resolve().parents[2]
src = root / "godot"
dst = pathlib.Path(sys.argv[1]).resolve()
if dst.exists():
    raise SystemExit("Staging directory must be new")
dst.mkdir(parents=True)
required = [
    "art/approved/vfx/ultimate_sword",
    "scripts/native", "scripts/combat/combat_asset_resolver.gd", "scripts/combat/sword_slash_vfx.gd",
    "third_party/godot_vfx_library_curated",
    "scenes/native", "tests/native", "data/combat_asset_manifest.json",
    "art/approved/character/animation_v2/presets/character_idle_01.tres",
    "art/approved/character/animation_v2/presets/character_idle_01_atlas.webp",
    "art/approved/character/animation_v2/stills/character_idle_01.webp",
]
optional = ["data/native_dao_catalog.json", "data/combat_asset_overrides.json", "art/approved/combat/enemies", "art/native_reuse"]
for rel in required + optional:
    p = src / rel
    if not p.exists():
        if rel in required:
            raise SystemExit("Missing required candidate resource: " + rel)
        continue
    target = dst / rel
    target.parent.mkdir(parents=True, exist_ok=True)
    if p.is_dir():
        shutil.copytree(p, target, ignore=shutil.ignore_patterns(".godot", "*.import"))
    else:
        shutil.copy2(p, target)
# Canonical V138 skill icons from this same checked-out revision.
icons = root / "assets/runtime/v138/icons/skills"
assert icons.is_dir(), "Canonical skill icons missing"
shutil.copytree(icons, dst / "art/native_reuse/skill_icons")
assert len(list((dst / "art/native_reuse/skill_icons").glob("*/*.webp"))) >= 80
# Match the original V138 character identity in the PvE HUD.
portrait = root / "assets/runtime/v138/characters/immortal_swordsman_01/portrait.webp"
ui_dir = dst / "art/native_reuse/ui"
ui_dir.mkdir(parents=True, exist_ok=True)
shutil.copy2(portrait, ui_dir / "player_portrait.webp")
# Extract chromatic strokes from original Hunt V2 art with a pale baked matte.
# Keep original art unchanged; generated transparent PNGs are for this preview only.
from PIL import Image
fx_dir = dst / "art/native_reuse/vfx_clean"
fx_dir.mkdir(parents=True, exist_ok=True)
for family in ("spell", "poison"):
    for phase in ("cast", "travel", "impact"):
        name = family + "-" + phase
        src_img = Image.open(root / "assets/huntv2/fx" / (name + ".webp")).convert("RGBA")
        out = Image.new("RGBA", src_img.size)
        pixels = []
        for r,g,b,a in src_img.getdata():
            chroma = (b - min(r,g)) if family == "spell" else (g - max(r,b))
            strength = max(0.0, min(1.0, (chroma - 12) / 65.0))
            alpha = round(a * strength)
            tint = (134, 124, 255) if family == "spell" else (118, 226, 60)
            glow = min(1.0, max(r,g,b) / 230.0)
            rgb = tuple(round(c * (0.72 + 0.28 * glow)) for c in tint)
            pixels.append((*rgb, alpha))
        out.putdata(pixels)
        bbox = out.getchannel("A").getbbox()
        if bbox:
            out.crop(bbox).save(fx_dir / (name + ".png"))
subprocess.run([sys.executable, str(root / "tools/native/render_ink_jade.py"), str(dst / "art/approved/vfx/ultimate_sword_r2"), str(root / "artifacts/ink-jade-source")], check=True)
config = (src / "project.godot").read_text()
config = re.sub(r'(?ms)^\[autoload\]\s*.*?(?=^\[)', '', config)
config = config.replace("res://scenes/main/main.tscn", "res://scenes/native/world_candidate.tscn")
for key, value in [("viewport_width",1280),("viewport_height",720),("window_width_override",1280),("window_height_override",720)]:
    config = re.sub(r'(?m)(window/size/'+key+r'=)\d+', lambda m: m[1]+str(value), config)
(dst / "project.godot").write_text(config)
shutil.copy2(root / "tools/native/candidate_export_presets.cfg", dst / "export_presets.cfg")
print("Staged native candidate at", dst)
