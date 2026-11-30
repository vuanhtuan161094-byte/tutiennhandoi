# Thiên Kiếm Quy Nhất — R2 browser evidence

This is a **runtime candidate**, not final approval. The game build remains a local candidate; Pages was not deployed.

## What each file proves

- `gameplay-live-post-resolve.png`: a real natural-play Web capture. Playwright observed cast root `12`, resolve tick `333`, and two actual hits on that same root. Taking the screenshot advanced the SwiftShader-rendered game to a post-resolve frame; do not treat it as a precise cast-phase still.
- `phase-01` through `phase-08`: isolated Web VFX Lab stills using the same `native_ultimate_vfx.gd` runtime at 1280×720. The visible scrubber reports the preview time; the fixture has no combat settlement, reward or save path.
- `isolated-vfx-normal.webm` and `isolated-vfx-slow-motion.webm`: recordings from the isolated Web VFX Lab. Slow motion is derived from the normal clip at 2.5× duration.
- `natural-gameplay-recording-unaligned.webm`: raw natural play recording. The Chromium recording clock did not line up reliably with the action telemetry, so this file is not proof of VFX phase timing.
- `r1-impact-reference.png` and `r1-vs-r2-live.png`: actual baseline and candidate gameplay captures. The R1 capture is the older bright, gold-heavy effect; the R2 capture is the ink-and-jade effect after resolve.
- `runtime-contact-sheet.png`: contact sheet of candidate source assets, not a gameplay render.

## Capture environment and limits

- Godot 4.7.2 Web export, 1280×720, Compatibility renderer.
- Playwright Chromium 134 using WebGL 2 with SwiftShader software rendering.
- The natural cast used the runtime's 0.70-second duration (14 ticks at 50 ms); resolved action identity and both actual hits shared root `12`.
- During the cast and post-resolve sample, measured mean frame time was 33.33 ms (30.0 FPS), with 83.3 ms p95. The pre-cast sample was 64.39 ms mean (15.5 FPS), 100.1 ms p95. These short software-renderer samples are noisy and do not certify performance on physical GPUs.
- `natural-gameplay-result.json` and `lab-capture-result.json` retain raw status and timing evidence.

This evidence does not meet the requested 85/100 art target. The remaining shape, impact and hardware-capture gates are listed in `docs/design/ULTIMATE_SWORD_ART_R2_CANDIDATE.md`.
