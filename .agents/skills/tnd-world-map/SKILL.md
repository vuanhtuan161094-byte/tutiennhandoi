---
name: tnd-world-map
description: Rebuild stage hunting into spatial map exploration, roaming monsters, auto hunt and persistent world combat while preserving canonical authority.
---

# tnd-world-map

## Active V2.3 native override (2026-11-29)
Read docs/operations/agent-final/NATIVE_BATCH_EXECUTION_V2_3.md and the V2.3 amendment in docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_2.md first. This overrides conflicting historical JS-only, portrait, stage-playback and new-art guidance below. Godot Native/GDScript target, JS legacy oracle until verified cutover, direct ChatGPT only, one main writer. All unchanged approved decisions remain binding.

Native world: 512x512 tiles / 32x32 chunks; separate terrain loading from 20Hz authoritative simulation; deterministic spawns, bounded AI, movement, real combat and safe return. Preserve legacy floor IDs for migration. 32 enemies/80 visible actors benchmarks, 4 companions; no fake rewards or static demo as final.

Retain applicable non-conflicting legacy procedures from Git history and repository contracts; never weaken approval, save or runtime gates.
