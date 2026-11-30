---
name: tnd-performance-release
description: Profile portrait runtime, optimize assets and produce reproducible playable deliverables.
---

# tnd-performance-release

## Active V2.3 native override (2026-11-29)
Read docs/operations/agent-final/NATIVE_BATCH_EXECUTION_V2_3.md and the V2.3 amendment in docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_2.md first. This overrides conflicting historical JS-only, portrait, stage-playback and new-art guidance below. Godot Native/GDScript target, JS legacy oracle until verified cutover, direct ChatGPT only, one main writer. All unchanged approved decisions remain binding.

Profile native 20Hz simulation, adaptive 30/60 render, 32 enemies, 4 companions and 80 visible actors. Use chunk streaming, bounded AI/path queries, atlas reuse, pooling only where measured, avoid per-frame full-world scans. Windows first; Android/Web export must be proven separately, no Node sidecar in native target. No claimed speedup without measured evidence.

Retain applicable non-conflicting legacy procedures from Git history and repository contracts; never weaken approval, save or runtime gates.

## A0 owner-approved CI override — 2026-11-30
Native CI uses GitHub-hosted runners and path-filtered push/manual execution via `.github/workflows/native-ci.yml`. This supersedes manual-only/local-only restrictions for Native; old Web/JS self-hosted CI remains manual. Exact SHA, pinned engine checksum, import/parse/runtime/parity evidence, short artifact retention and separate candidate export remain mandatory. Do not publish or replace legacy main route automatically; no Codex, force push or fabricated PASS. Build artifacts are development candidates until runtime/visual approval. Fix CI failures and continue independent work. No indefinite unattended promise.
