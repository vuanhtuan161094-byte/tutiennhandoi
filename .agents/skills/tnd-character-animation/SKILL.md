---
name: tnd-character-animation
description: Process source video and design coherent character motion using the approved master, not rig trials.
---

# tnd-character-animation

## Active V2.3 native override (2026-11-29)
Read docs/operations/agent-final/NATIVE_BATCH_EXECUTION_V2_3.md and the V2.3 amendment in docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_2.md first. This overrides conflicting historical JS-only, portrait, stage-playback and new-art guidance below. Godot Native/GDScript target, JS legacy oracle until verified cutover, direct ChatGPT only, one main writer. All unchanged approved decisions remain binding.

Reuse existing frame sequences/atlases; no new art, rig, video generation or warped poses. Normalize four directions, foot anchor, timings and action IDs; missing action uses recorded existing compatible fallback. Native combat events drive animation, not vice versa.

Retain applicable non-conflicting legacy procedures from Git history and repository contracts; never weaken approval, save or runtime gates.
