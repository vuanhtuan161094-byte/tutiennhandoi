# Batch A W0/W1 — static candidate, 2026-11-29
Baseline b164907768490c4647344de7ef2f7a2a7c2b4866. Direct ChatGPT; no Codex, no automatic CI. No legacy production path changed.
## Implemented candidate
- Native xorshift32 RNG and six pure combat rules, directly ported from dist/core/rng.js and combat-rules.js. Oracle generator imports actual JS and native test checks outputs; this is NOT eight-Dao combat parity.
- Isolated native spatial state: 512×512 tile bounds, 32×32 logical chunks, fixed 20Hz stepping, deterministic debug collision, click/WASD, isometric projection, camera zoom and explicit scene. Chunk list is not actual production resource streaming. Debug terrain is not final art.
- Reuses existing approved character still at res://art/approved/character/animation_v2/stills/character_idle_01.webp, not four-direction animation. No new art.
- Candidate position save with backup, legacy web envelope inspection only (no canonical migration/cutover). No reward/clock writer or fake battle.
- Launch tools/native/RUN_NATIVE_W1.cmd; test tools/native/TEST_NATIVE_W1.cmd, then required existing KIEM_TRA_GAME.cmd for legacy regression. Native candidate scene explicit, original default main scene unchanged.
## Source inventory / reuse
- TND baseline: approved character idle/motion SpriteFrames and WebP atlases under godot/art/approved/character/animation_v2; Home rest/cultivation under godot/art/approved/home/animation_v3; equipment under godot/art/approved/character/equipment. Motion semantics and 4-direction suitability not established.
- TongMonBaDao pinned 3069ef2e41914b112407205621940ac0facb48a8: godot/assets/actors/v5_sa_monster_1113031_1/animations.tres + atlas_000/001/002.webp; godot/assets/actors/v5_sa_boss_410041_1/animations.tres; godot/art/source_a_env02a/env01_assets/terrain/stone_courtyard.png; godot/assets/p3/vfx/factory_r2 and source_vl/vfx_manifest.json. Candidate sources only; inspect rights, import dependencies and actual image frames before copying. Naru/Dacky/ngoalong inventory not yet complete. No external binary copied.
## Remaining blockers and next executable batch
- Runtime NOT RUN: current environment has no Godot executable and cannot clone GitHub directly. No Windows export, FPS proof, native parser proof or visual approval.
- W0 incomplete: full dependency inventory, legacy save mapping, actual JS oracle and native smoke execution, 8-Dao executor port and parity.
- W1 incomplete: real chunk resource streaming, art/map integration, 6 enemy archetypes, AI/pathfinding, 4 companions, real combat/rewards/safe return and canonical save; 32/80 stress. Do not release/replace default scene. Continue actual ports from combat-m1-base, kernel and session settlement with parity tests; never invent damage/reward formulas.

## Batch A2 continuation
Implemented chunk view node lifecycle (up to 9 visible logical terrain chunks, cached debug geometry), axis collision sliding, reused existing approved idle SpriteFrames with still fallback, and seven additional pure combat rule ports with JS oracle fixture cases. Native scene remains explicit; no canonical combat settlement, no full combat parity, no external asset transfer. Engine unavailable; all Godot validation NOT RUN. Terrain is still debug art, directional locomotion and pathfinding pending.

## Batch A3 continuation
Native spatial spawn service: six canonical archetype IDs/names from dist/content/endless-hunt.js; deterministic chunk-local spawn IDs, at most 32 active records, passive/territorial/aggressive movement, leash/return, safe-zone avoidance and 10/30/60s respawn timers (defeat is fixture-only, not live combat). Existing approved enemy texture resolver when present; explicit debug labels when missing. Spawn placement, grade distribution, ranges and speeds are reversible candidate values, not approved balance. No damage, HP, loot, real combat settlement or persistence of spawn state yet. No runtime proof; static candidate only.
