---
name: tnd-gameplay-authority
description: Implement or audit progression, economy, equipment, world, social and gameplay without breaking locked authority.
---

# tnd-gameplay-authority

## Active V2.3 native override (2026-11-29)
Read docs/operations/agent-final/NATIVE_BATCH_EXECUTION_V2_3.md and the V2.3 amendment in docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_2.md first. This overrides conflicting historical JS-only, portrait, stage-playback and new-art guidance below. Godot Native/GDScript target, JS legacy oracle until verified cutover, direct ChatGPT only, one main writer. All unchanged approved decisions remain binding.

Port existing JS logic incrementally to typed GDScript services; stable IDs, formula/RNG parity, one authority per slice. No balance redesign. JS oracle fixtures and native tests required before cutover; audit actual rewards, progression and save.

Retain applicable non-conflicting legacy procedures from Git history and repository contracts; never weaken approval, save or runtime gates.
