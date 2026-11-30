# Thiên Kiếm Quy Nhất — Ink & Jade R2 candidate

Status: **runtime verified as a candidate; art approval and production promotion pending**. The 85/100 art target is not met. No Pages deployment was made. Baseline: `11c5c8d5dfc8599158b73dbd5c29592f20588b6d` on `main`.

## Research decisions

- Tu Tiên's requested page redirects to `tutienpixel.online`. Its four public skill references support distinct shapes and ordered beats: a single descending hero sword, orbiting swords that converge, a ground formation separate from traveling swords, and a reserved finishing beat. R2 uses these as composition references; it does not copy game values or assets.
- Riot's VFX and clarity material led to one dominant sword silhouette, readable staging, limited secondary contrast, and an impact centered on the actual resolve point. The 5 minor swords support the hero blade instead of competing with it.
- The Real-Time VFX venom-slash breakdown informed the 16-frame, registered ink flipbook: per-frame vector-field remap, changing edge erosion, alpha mix, fixed pivot. Impact fractures reveal center-out through an advected noisy edge. Neither is an enlarged or rotated single still.
- Blender 4.3.2 was used for Method B's isolated orthographic trial. Effekseer was evaluated but not installed: the current pipeline consumes registered PNGs directly. OpenCV is not a runtime or build dependency; the final art processor uses Pillow and NumPy.
- Godot's particle, canvas shader and Web export documentation endpoints were inaccessible in this execution. The repository's Godot 4.7.2 Compatibility/Web preset and actual WebGL 2 export were used for compatibility validation. Runtime VFX uses alpha-mixed `Sprite2D`, `Polygon2D` and limited `Line2D`; no compute, Forward+ renderer or Blender runtime is used.

## Production method trials

The three trials share a 1280×720 captured game background and the same actor scale. `assets/_pipeline/candidates/ultimate-sword-ink-jade-r2/method-trials-preview.png` is a static art-direction comparison only.

| Method | Trial and result |
|---|---|
| A — painterly sprite | Pillow-painted sword plus the ink flipbook. Strong ink character; insufficient blade facets and depth for the hero. Kept as a rejected comparison. |
| B — Blender pre-render | Orthographic jade jian with ink spine, cloud guard, wrapped grip and pommel. Good volume and registration, but too sterile alone. Kept as a source trial; no Blender model enters the Web runtime. |
| C — hybrid, selected | ImageGen hero jian and impact fracture, palette/alpha processing, evolving ink, four progressive fracture frames, seven authored shockwave frames and runtime paths. The seven shockwave silhouettes are independently drawn and change contour; they are not one expanding ring image. |

## Runtime and combat contract

- Cast duration is read from V3 combat runtime: 14 simulation ticks × 50 ms = **0.700 s**. Presentation phases normalize against its existing start and resolve ticks; combat timing was not changed.
- The cast, valid ultimate resolve and direct-hit records share the `DaoCore.root`. An eligible resolve may display the area sword strike; target flash and damage numbers still depend on actual positive hits. The VFX does not create damage, rewards, RNG or save writes.
- Empty target set, cancel, target death, death/safe-zone interruption and scene reload cancel or clean up the presentation. The hero point is placed at the live resolve center; flight and convergence move with cast ticks. The hero scale was reduced after capture review to keep its hilt in frame at the default camera while retaining the live impact anchor.
- World depth uses separate bands for ground seal/mist, minor swords, hero sword/impact and hit flashes. Ink, smoke and sword bodies are alpha mixed. There is no whole-effect additive pass or camera shake.

## Assets and tools

- Runtime library: `godot/art/candidate/vfx/ultimate_sword_r2/`. Manifest stores source hashes, frame sequence, FPS, alpha blend, canvas, pivot and authored hero-tip offset.
- Ink source SHA-256: `7c64fc4f66f28a517f342e452156fd752fbac08e702d316791c5e24b5e39d434`.
- Generated hero-jian source SHA-256: `781c0b7d6d33bac8489d4847889613cf89a1700f29142aa95f37724c3aacc4ff`.
- Generated fracture source SHA-256: `b9a7da1f614a4ffcfbf9243650d0e0865a5f57bc8727d8aabf1d4c2074eea659`.
- Runtime animation: 16 ink frames at 16 FPS; 4 progressive impact masks at 24 FPS; 7 broken-brush shockwave frames at 24 FPS; stable registered pivots. The contact sheets and lossless review atlas are pipeline outputs, not runtime textures.
- Tools used: ImageGen for isolated artwork, Blender 4.3.2 for the rejected comparison trial, Pillow and NumPy for RGBA processing, `tools/game-production/assets.py` for the current contact sheet and atlas, Godot 4.7.2 for Web import/export, Playwright Chromium for natural gameplay and lab capture, and FFmpeg for normal/slow-motion evidence. The Python asset utility's optional `rectpack` dependency was installed only under `/tmp` for atlas generation.
- No external unlicensed sprite source was added. ImageGen sources and the Blender comparison output are retained under the candidate pipeline folder.

## Runtime evidence — 2026-11-30

- Godot 4.7.2 Web export, Compatibility renderer, WebGL 2, 1280×720. Natural gameplay was captured with Playwright Chromium 134 using SwiftShader software rendering.
- Natural cast root `12` resolved as root `12` at tick `331` (start tick `317`, 14 × 50 ms). Two positive hits were recorded under that root. `gameplayStatus`, `captureStatus` and `actualHitStatus` are `PASS`; browser page and console error arrays are empty.
- The gameplay WebM includes a capture-only overlay that reads the live root, cast progress/tick and resolve hit count from the game state. The event-focused normal and 2.5× slow-motion clips were cut from that recording after visual inspection. `gameplay-live-resolve.png` is a frame from the WebM showing `RESOLVE tick 331 · actual hits 2`; it is a real gameplay frame, not an isolated lab still.
- The internal VFX Lab uses the same `native_ultimate_vfx.gd` runtime and 0.70-second V3 timing. It includes game, bright and dark backgrounds, a timeline, slow playback, frame stepping and layer toggles. It does not run reward settlement or save paths. Its stills and clips are art inspection evidence, not gameplay evidence.
- On this SwiftShader sample, average frame rate was 28.5 FPS (35.04 ms mean; 100 ms p95) during cast/aftershock, versus 16.2 FPS (61.66 ms mean; 100 ms p95) in the short pre-cast sample. The software renderer is a noisy, limiting environment; these numbers do not certify physical GPU performance or the target 30/60 FPS.
- Candidate Web PCK: `31,054,892` bytes versus baseline PCK `27,505,092` bytes, an increase of `3,549,800` bytes (**3.39 MiB**). The Lab-only test scene is not in the game export.

Evidence: [gameplay cast clip](evidence/ultimate-sword-r2/ultimate-gameplay-cast-normal.webm), [slow-motion gameplay clip](evidence/ultimate-sword-r2/ultimate-gameplay-cast-slow-motion.webm), [full natural gameplay recording](evidence/ultimate-sword-r2/natural-gameplay-full.webm), [isolated Lab clip](evidence/ultimate-sword-r2/isolated-vfx-normal.webm), [Lab slow motion](evidence/ultimate-sword-r2/isolated-vfx-slow-motion.webm), [R1/R2 comparison](evidence/ultimate-sword-r2/r1-vs-r2-live.png), and [all eight Lab phases](evidence/ultimate-sword-r2/README.md#phase-stills). The R2 side of the comparison is a captured resolve frame with the in-video event clock.

## Visual self-review and remaining gates

Self-score: **84/100**, not user approval: art direction 17/20; shape and texture 16/20; motion and timing 17/20; impact 13/15; palette and value 9/10; readability 9/10; performance evidence 3/5. The jade sword silhouette and shifting dark ink now read clearly in real Web gameplay, and the broken ink/jade shockwave reads at the impact without overpowering it. The remaining visual weakness is that the ground seal can still read as a thin diamond under the broader cloud, and the impact could use a sharper, more distinctive jade contact beat. The single natural run shows five distinct minor swords and a live, root-matched resolve, but does not establish representative hardware performance.

The candidate is therefore **not approved for production**. Remaining gates are owner art review, performance capture on representative non-software WebGL 2 hardware, and another art pass if review confirms the ground-seal/contact-core weakness. Pages remains untouched. No combat or economy rules were changed.
