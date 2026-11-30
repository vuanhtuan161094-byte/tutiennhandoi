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

## Batch A4 — 2026-11-30
Added isolated real-time basic-hit candidate using source skill.basic_strike (coefficient 1.05, cast .38s, cooldown 1.35s), ported neutral damage and dodge/heart/crit flow, HP, manual/auto close-range attacks, enemy counterattack, candidate kills/respawn and safe return. Synthetic test stats and provisional range are deliberately not canonical progression or balance. No rewards, Dao mechanics, shields, full kernel, or production save authority. Existing idle/asset fallback unchanged, no new art. Actual legacy CombatEngine.applyDamage oracle generator and native comparator added; run TEST_NATIVE_COMBAT.cmd and TEST_NATIVE_W1.cmd on Godot-enabled environment. No Godot/parser/oracle execution in current environment; candidate may contain mismatches. Save remains position-only, resets test combat. No default route change.

## A4.2 / A5 candidate
Registry export preserves canonical 8 Dao data including 80 skills, progression, passives and effect inventory; only first direct damage effect preview is enabled, all specialized state/effects remain unported. AS48 source manifest identifies existing ImageGen candidate; 24 exact blob-pinned front frames fetched during CI, six clips assembled; W1 candidate uses idle/walk/attack, not full four-direction animation. No new art, no unsupported external art imports. A0 visual failure due ALSA; explicit Dummy audio fix. CI must verify export, import, parity, actual asset use and build. No native canonical rewards/save.

## A4.3 + A5.2 candidate
Previous CI PASS including exports. Extended direct damage preview to selectable canonical skills with damage packets, per-skill cooldown, all direct damage packets and explicit test-only AoE (2.5 tiles radius/4 targets), stable ordering, targeting and actor HP presentation. Unsupported effects remain unported; preview does not enforce canonical Dao resource/loadout or unlock progression. Original AS48 directional atlas dependencies and .tres pinned; 24 clips/96 frames checked by expansion smoke. New CI pending; no full combat or art acceptance.

## A4.4 + A5.3 candidate
Fixed stale upstream AS48 resource packaging; added restricted tier-0 core transaction service and smoke. All eight Dao have state/partial helpers; body mitigation helper not wired, spell channels and Diễn Pháp payoff, poison consume, artifact recall, formation nurture/payoff and mind echoes remain unported, not full mechanics. Added pinned internal candidate environment and generic baked monster pack; source rights/visual approval unresolved. No canonical reward/save cutover. New exact CI pending.
