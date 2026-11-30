# Thiên Kiếm Quy Nhất — R2 runtime evidence

**Runtime status: VERIFIED on Chromium SwiftShader. Art approval and production promotion are pending. Pages was not deployed.**

## Gameplay evidence

- [Natural gameplay cast clip](ultimate-gameplay-cast-normal.webm) is cut from [the full natural-play Web recording](natural-gameplay-full.webm). The capture-only overlay reads live root, tick and actual hit count. It shows root `12`, resolve tick `331`, and two actual hits. The [2.5× slow-motion clip](ultimate-gameplay-cast-slow-motion.webm) is derived from that same cast segment.
- [Resolve frame](gameplay-live-resolve.png) is an actual frame from the recorded gameplay WebM. The overlay shows `RESOLVE tick 331 · actual hits 2`; the game emits two damage values and the sword point meets the impact center.
- [Natural cast-window screenshot](gameplay-live-natural-cast-window.png) is useful as an in-game scale reference, but the screenshot request advanced the software-rendered scene. Its overlay reads the last state before capture; use the WebM for sequence timing and do not label this still as an exact phase.
- [Natural-play result JSON](natural-gameplay-result.json) contains root correlation, cast ticks, hit count, frame-time samples and browser errors. `gameplayStatus`, `captureStatus` and `actualHitStatus` are `PASS`; root `12` resolves with root `12` and two positive hits.

## Isolated VFX Lab

The Lab runs the same `native_ultimate_vfx.gd` in an isolated fixture with no reward or save path. It is art inspection evidence and does not replace the natural gameplay proof.

### Phase stills

1. [Khởi Ý](phase-01-khoi-y.png)
2. [Ngự Kiếm](phase-02-ngu-kiem.png)
3. [Quy Nhất](phase-03-quy-nhat.png)
4. [Thiên Kiếm Giáng](phase-04-thien-kiem-giang.png)
5. [Pre-resolve](phase-05-pre-resolve.png)
6. [Resolve](phase-06-resolve.png)
7. [Aftershock](phase-07-aftershock.png)
8. [Dissipation](phase-08-dissipation.png)

- [Lab in-game background](lab-background-game.png), [bright background](lab-background-bright.png) and [dark background](lab-background-dark.png) show alpha readability.
- [Normal Lab recording](isolated-vfx-normal.webm), [2.5× slow-motion Lab recording](isolated-vfx-slow-motion.webm), and [capture result](lab-capture-result.json).
- [Runtime asset contact sheet](runtime-contact-sheet.png) highlights the hero/minor swords, seal, ink frames and impact frames. The complete [asset-tool contact sheet](runtime-assets-full-contact-sheet.png) and the lossless review atlas are pipeline outputs, not runtime atlases.
- [R1/R2 live comparison](r1-vs-r2-live.png) uses the R1 baseline and the R2 natural resolve frame with capture telemetry. R1's bright gold geometry is visible beside R2's alpha-mixed ink and jade layers.

## Capture environment and limits

- Godot 4.7.2 Web export, Compatibility renderer, WebGL 2, 1280×720. Playwright Chromium 134 with SwiftShader software rendering.
- Runtime VFX is verified from an actual natural combat cast. Browser recording time is not used to infer simulation ticks; the overlay shows the live root and tick in each recorded game frame.
- Mean frame rate during cast/aftershock was 28.5 FPS (35.04 ms mean, 100 ms p95); the short pre-cast sample was 16.2 FPS (61.66 ms mean, 100 ms p95). This software-renderer sample is noisy and does not certify the target on physical hardware.
- The Lab's timeline stills represent isolated phase playback. Only the gameplay WebM/result JSON establish the actual combat cast, resolve and hit events.
