# Thiên Kiếm Quy Nhất — Ink & Jade R2 candidate

Status: **runtime candidate; art approval and final Web capture pending**. This is not an art approval or a Pages release. Baseline: `11c5c8d5dfc8599158b73dbd5c29592f20588b6d`, `main`.

## Research translated into the effect

- Tu Tiên's public page now redirects from [`tutien2d.com/kiem-tu-quy-tu`](https://tutien2d.com/kiem-tu-quy-tu) to [`tutienpixel.online/kiem-tu-quy-tu`](https://tutienpixel.online/kiem-tu-quy-tu). Its four references distinguish readable shape and order: Thiên Kiếm Giáng Thế uses a sky seal then one descending great sword; Vạn Kiếm Quy Tông establishes a group of orbiting swords then convergence; Lục Tinh Kiếm Luân separates a stable formation from swords that travel; Nguyệt Ảnh Nhất Thiểm reserves a distinct finishing beat. Their target caps, resource rules and damage values are not copied into this game.
- Riot's [VFX education](https://www.riotgames.com/en/artedu/visual-effects), [clarity article](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/) and [VFX update notes](https://www.leagueoflegends.com/en-us/news/dev/dev-behind-the-scenes-of-vfx-updates/) support a single dominant blade silhouette, contrast at the resolve point, a readable order of events and restrained secondary detail. R2 uses one blade as the focal point, five short-lived projectiles and a broken ground-plane mark.
- The [Real-Time VFX venom slash breakdown](https://realtimevfx.com/t/venom-slash-breakdown-of-the-effect-included/18903) uses masks, moving noise and a color ramp to make a slash erode. The R2 ink source is advected through a changing vector field and its edge mask changes for 16 frames. It is not a zoomed or rotated still.
- [Effekseer's recorder](https://effekseer.github.io/Help_Tool/en/ToolReference/record.html) can bake sprite-sheet output. I evaluated the workflow but did not install Effekseer: the local Godot pipeline already imports RGBA frame PNGs, and Pillow/OpenCV/NumPy gave direct control over fixed pivots and palette cleanup.
- The requested Godot particle/shader/Web documentation URLs returned access errors in this runtime. I therefore checked the repository's Godot 4.7.2 shader/Web notes and validated the actual Compatibility/WebGL2 candidate export. R2 uses Sprite2D/Line2D, alpha-mixed PNGs and no compute, Forward+ or runtime Blender renderer.

## Method trials

All previews use the same captured 1280×720 candidate-world background and the same 80px game actor scale; the comparison image is labelled static art preview, not runtime proof.

| Method | Trial | Finding |
|---|---|---|
| A — painterly sprite | Python-painted jian silhouette plus 16-frame ink texture | Best ink character; blade lacks the jade facets and depth needed for the hero focal point. Kept as a rejected comparison source. |
| B — Blender pre-render | Orthographic, transparent, bevelled jade jian with ink spine, asymmetric cloud guard, wrapped grip and jade pommel | Strongest blade volume and stable silhouette; standalone render feels too sterile and has no evolving ink. Kept as a source component. |
| C — hybrid | Blender jian + the A ink flipbook + broken isometric seal + runtime sword paths and impact | Chosen for this technical candidate. It keeps ink shadow detail, adds a distinct jade body and lets combat ticks own arrival. It is the only method wired to the game candidate. |

The transparent source cloud was despilled and palette-mapped before use. The Blender model is rendered offline; the Web runtime only loads the resulting PNGs. A static atlas was produced for comparison in the pipeline folder, but is not shipped because the runtime benefits from individual frame textures and a 2048 atlas cannot contain sixteen untrimmed 512×512 frames with padding.

## Runtime contract

- Read the active cast start and `resolve_tick` from `native_basic_combat`; normalize the visual phases between those ticks. Current authored V3 ultimate cast time is 0.70s at the existing 20Hz sim tick. No skill values were changed.
- The cast transaction's `DaoCore.root` is carried into the VFX, the valid ultimate resolve event and every actual direct-hit record. A valid resolve may show the area strike even when targets dodge. Per-target flash and damage label require an actual positive damage event with the same root.
- Empty target set, cancellation, target death before resolve, death/safe-zone interruption and scene reload cancel the pending presentation. The VFX owns and frees its nodes; it does not create packets, alter RNG, award loot or write saves.
- Ground artwork follows an isometric 2:1 diamond footprint. Ink, mist and sword bodies use standard alpha mix; only brief pale jade glints are high-value. There is no whole-effect additive pass or camera shake.

## Source, candidate and proof

- Runtime candidate: `godot/art/candidate/vfx/ultimate_sword_r2/`.
- Reproducible texture processing: `tools/native/ultimate_vfx_art.py`; Blender source: `tools/native/ultimate_vfx_jian.blender.py`.
- Source texture SHA-256: `7c64fc4f66f28a517f342e452156fd752fbac08e702d316791c5e24b5e39d434`.
- Palette, frame order, FPS, pivots and blend mode: `godot/art/candidate/vfx/ultimate_sword_r2/manifest.json`.
- Asset lifecycle is **candidate**. User visual approval, production promotion and Pages deployment remain pending.
- Browser evidence uses naturally earned combat resources in the Native Web candidate. Test-fixture resource setup, when used by the internal lab, never connects loot settlement or saves.

## Runtime evidence (2026-11-30)

- Built with Godot 4.7.2 and exported through the repository's Web preset. The live capture used Playwright Chromium 134, WebGL 2 and SwiftShader software rendering at 1280×720.
- A natural combat run recorded cast root `12`, resolve tick `333` from cast start tick `319` (14 × 50 ms = `0.700 s`), and two positive hits with the same action root. `gameplayStatus`, `captureStatus`, and `actualHitStatus` each passed; there were no browser console or page errors. The actual-game screenshot is after resolve: taking a screenshot advances this software-rendered game while Playwright waits, so it is not labeled as an exact cast phase.
- The isolated VFX Lab uses the same `native_ultimate_vfx.gd` runtime and V3 skill duration. It has a game-background fixture, bright and dark backgrounds, layer toggles, a 60 Hz timeline scrubber, frame stepping and 0.25×/0.5×/1× playback. Its phase screenshots and two clips are useful for art inspection, not proof of real combat or rewards.
- Playwright's full natural-play recording was saved, but its video clock did not align reliably with the VFX event telemetry (`runtimeVideoStatus: CAPTURED_UNALIGNED_TO_VFX_EVENTS`). It is retained as a natural-play recording and is not used as proof of VFX phase timing. The direct live screenshot and action-root telemetry provide the gameplay evidence.
- The live frame sample under this software renderer measured 30.0 average FPS and 83.3 ms p95 during the cast/after window; the earlier pre-cast window measured 15.5 average FPS and 100.1 ms p95. This is a small, noisy software-renderer sample, not a hardware performance claim or a valid 30/60 FPS acceptance result.
- The exported PCK was `31,031,264` bytes versus `27,505,092` bytes in the baseline Web export, an increase of `3,526,172` bytes (`3.36 MiB`). The WebAssembly runtime and HTML launcher are unchanged in size. The increase is primarily the 16-frame evolving ink texture and Blender-rendered sword assets.

Evidence is in [`evidence/ultimate-sword-r2/`](evidence/ultimate-sword-r2/): [R1/R2 live comparison](evidence/ultimate-sword-r2/r1-vs-r2-live.png), [live gameplay image](evidence/ultimate-sword-r2/gameplay-live-post-resolve.png), [asset contact sheet](evidence/ultimate-sword-r2/runtime-contact-sheet.png), [normal-speed lab clip](evidence/ultimate-sword-r2/isolated-vfx-normal.webm), [slow-motion lab clip](evidence/ultimate-sword-r2/isolated-vfx-slow-motion.webm), and phase images `phase-01` through `phase-08`.

## Visual self-review and remaining acceptance gate

Self-score for this candidate: **72/100**, not an art approval: art direction 15/20; shape and texture 13/20; motion and timing 16/20; impact 10/15; palette and value 8/10; readability 7/10; performance evidence 3/5. The clearest remaining weaknesses are that the converging minor blades briefly overlap into flat slashes, the ground fractures still read as thin procedural lines rather than ink-brush breaks, and the ink cloud dominates the impact more than the short jade contact core. The palette and contrast are readable but still less distinctive than the intended ink-and-jade master.

The impact pass was revised after inspection: the isometric shockwave now expands during the first 280 ms, six uneven ground cracks reveal over 160 ms, and a restrained white-jade contact glint fades by 160 ms. Resolve ticks, damage formulas, cooldowns and combat rewards were not changed. This improves the hit read but does not remove the remaining shape issues.

Do not call the candidate complete or deploy it yet. The final acceptance gates are: refine the convergence/impact shapes against the self-review above; record a clearly synchronized natural-gameplay VFX video on a non-software WebGL 2 renderer; evaluate stable performance on representative hardware; and obtain the owner's art approval. The repository's Pages artifact remains untouched.
