# VFX Studio v1 — reusable production pipeline
This is a CLI inside the existing game-production toolkit, not a new game, editor or renderer. Godot remains the runtime. Approved blue WOW is the visual benchmark; the dark R7 preset is technical PASS only, not art approval. Preserve old exact SHAs. Do not modify main or accepted candidates without owner authorization.

## Run
```sh
python tools/game-production/vfx-studio/studio.py list
python tools/game-production/vfx-studio/studio.py check-presets
git clone https://github.com/patch-gg/pixelfx.git /tmp/pixelfx
git -C /tmp/pixelfx checkout --detach 5294518ce7c72e48b6100a744596e0acf57f2826
p=labs/ultimate-sword-pixel-r10/dark
python "$p/eclipse-art.py"
python tools/game-production/vfx-studio/studio.py bake --preset tools/game-production/vfx-studio/presets/dark-sword-r7.json --source /tmp/pixelfx --out "$p/generated"
python tools/game-production/vfx-studio/studio.py verify --preset tools/game-production/vfx-studio/presets/dark-sword-r7.json --out "$p/generated"
```
Requires Node and Python Pillow. Output: PNG atlases, frame/pivot/peak manifest, provenance hashes, validation report. Existing dark workflow invokes the shared CLI and renders real Godot normal/slow/mid footage. Edge-touch warnings require review; technical checks do not approve art. The old blue pipeline remains frozen in history; its results are the comparison standard. For new effects clone the preset, choose pinned upstream recipes, specify seed, palette, contact window, cell/pivot and source approval. New choreography is a scoped Godot script/scene: no automatic skill gameplay generation. Use the existing tools/game-production assets.py for contact sheets and FFmpeg for runtime evidence. Keep source references/licenses.
## Mandatory production loop
1. Read actual skill authority: shape, targets, cast, resolve, channel, duration, approved assets. No gameplay changes while doing art.
2. Select existing successful recipe by function (charge, projected rune, slash/thrust, hit, burst, slam, elemental). Prefer source or existing approved atlas over untested geometry. If no suitable recipe, author a new one as a candidate and compare against benchmark.
3. Bake with pinned source, explicit seed/palette/pivot. Six-level grade and keep dark cores when required. No alpha erosion, no nonuniform blade scaling, no baking actors into VFX; weapons have own silhouette and minor sprite.
4. Compose according to actual movement and contact: wind-up, telegraph, release, collision, recovery. Match trails to velocity; ground plane projected before draw, not upright opaque disc. Preserve character, map, event authority; sparse effects and selective light.
5. Verify exact candidate SHA; inspect atlas edges, frame timing, original scale, actual dark/mid gameplay preview, normal and slow videos. Compare same phase/camera with owner-approved WOW. If artistic regression, classify asset vs palette vs choreography, patch smallest layer, do not rewrite working pipeline. Reject posters, mockups or CI-only approval.
6. On owner approval register exact commit/run/artifact and scope in registry; retain original reference and source license. Approval of concept != approval of runtime != production integration. Integration requires event wiring and separate test. No automatic expansion to all skills or main merge.
## Limits
Current executable preset is dark R7; blue WOW is recorded benchmark, not yet ported into this CLI. No GUI editor, no batch conversion of all skill families, no automatic release. New skills need their own preset and choreography. Studio pipeline itself needs exact-SHA runtime verification before declaring it operational; art quality is judged by footage, not generated frame count.

## Sword fundamentals preset
`presets/sword-fundamentals.json` reuses the approved blue contrast ramp with source slash, thrust, hit-spark and charge. Run the same Studio CLI with that preset and output `labs/ultimate-sword-pixel-r10/dark/fundamentals-generated`. Existing workflow renders `dark/fundamentals.tscn` with `-- basic normal` or `-- step slow`. Basic uses native 0.22 s nominal cast, 0.25 s tick-aligned resolve; step 0.20 s. Staged single-target contact and clear path only; no new gameplay mechanics or production wiring. Dark R7 Studio regression passed run 46768803139; visual approval pending.

## V2 batch production
Run `python batch.py plan --batch batches/sword-production.json` from Studio directory; use `python batch.py bake --batch batches/sword-production.json --source /tmp/pixelfx --out <directory> --cache <directory>` for effect-level content cache, separate outputs and validation. Cache key includes source pin, render parameters, seed, grade and baker/Studio versions; checksum and dimensions checked before reuse. CI verifies cold bake and warm replay. Catalog: six recipe families and six palette directions (only blue approved style). R8 minor sword derives from approved concept master and uses source thrust trail. Main skill unchanged. No automatic gameplay wiring, arbitrary runtime generation or bulk art approval; each composition still needs review.
## Cultivation signature reference library
Read `cultivation-motifs.json` before authoring new skill VFX. Source facts and original adaptation are separate; choose visual identity before recipe/palette. Do not make a ground rune mandatory. Preserve skill authority, bake from Studio and review runtime. Pháp Đạo R2 uses four suspended flame seals consumed per launch instead of a floor circle. References are candidate motifs, not production gameplay changes.

## Signature master and motion gate (three Dao R1 lessons)
Read `labs/ultimate-sword-pixel-r10/three-dao/ART_REVIEW_R1.md`. Validate subject silhouette/material at intended display size before runtime; do not upscale rough polygon placeholders. Shared baking is encouraged, identical hero choreography across distinct Dao is not. Keep art-rejected assets out of production; record owner feedback independently from technical PASS.

## V3 signature masters / motion gate
Use `master.py` for the current authored relief materials (fist, seal); inspect its `master-review.png` at native size and runtime size before approval. It renders 2D normals/UV material details and separate emissive, not generic arbitrary props. Reference `MASTER_MOTION_RESEARCH.md` in three-dao Lab for pinned sources and lessons. Separate hero trajectories by Dao; effects still baked by existing batch.py. No automatic visual pass; retain prior approved actor and body. New master families need appropriate source/reference or authored method, not a copy of this fist/treasure generator.

## V4 source-first signature assets
Read `SOURCE_FIRST_MASTER.md`. `master.py` is historical/debug only for rejected complex shapes. Use `import_master.py` for isolated original, licensed or explicitly authorized ImageGen source masters; review at real size before composing. No AI full-scene or spritesheet substitutes for Godot. Preserve proven batch baking, event choreography and approved art.
