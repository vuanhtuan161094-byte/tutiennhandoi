# WORLD SPATIAL DETAIL OPTIONS V2.1
2026-11-29. PROPOSAL ONLY, all detailed choices pending owner decision. V2.0 decisions 01–30 are locked.

| ID | Topic | Options | Recommended |
|---|---|---|---|
| 31 | Map dimensions | A 128² tiles; B 256²; C 512²; D variable | D |
| 32 | Map loading | A whole map; B chunks; C endless procedural | B |
| 33 | Movement progression | A walking; B progression-based modes; C all modes immediately | B |
| 34 | Teleport | A anywhere; B discovered waypoints; C NPC/portals only | B |
| 35 | Terrain | A visual; B collision; C collision + elevation + effects | C |
| 36 | World time | A real clock; B accelerated; C fixed | B |
| 37 | Weather | A global; B region-local; C local + seasons | B |
| 38 | Environment effects | A movement/vision; B elemental/resources; C both | C |
| 39 | Input | A click/tap; B joystick/keyboard; C both | C |
| 40 | Camera | A fixed; B follow + zoom; C rotate | B |
| 41 | Concurrent enemies | A one; B bounded cap; C unlimited | B |
| 42 | Skill geometry | A circle; B line/cone/circle/target; C plus persistent zones/projectiles | C |
| 43 | Action timing | A instant; B windup/contact/recovery; C animation cancel system | B |
| 44 | Cast movement | A stationary; B per-skill; C always mobile | B |
| 45 | AoE limits | A none; B per-skill falloff/cap; C shared cap | B |
| 46 | Group AI | A independent; B local aggro/leash; C bounded coordinated roles | C |
| 47 | Companions active | A cosmetic; B one combat companion; C multiple | B |
| 48 | Companion types | A spirit beasts; B tri ky; C both | C |
| 49 | Auto priority | A nearest; B filters; C custom rule engine | C |
| 50 | Auto anchor | A roaming; B fixed zone; C configurable | C |
| 51 | Loot | A direct; B ground pickup radius; C ground + filter + expiry | C |
| 52 | Respawn layout | A points; B areas; C ecosystem population | B |
| 53 | Boss recurrence | A timers; B timers + hidden conditions; C fully random | B |
| 54 | Offline algorithm | A average DPS; B bounded event simulation; C full replay | B |
| 55 | Offline location | A last location; B selected eligible zone; C safe zones only | B |
| 56 | Offline death | A ignore; B stop and return safe; C auto repeat | B |
| 57 | Cultivation while hunting | A full; B reduced rate; C exclusive | B |
| 58 | Save migration | A reset; B compatibility mapping; C separate slot | B |
| 59 | Platform transport | A Node everywhere; B shared JS + local adapters; C remote server | B |
| 60 | First prototype | A art first; B full world first; C playable large-map slice | C |

## Architecture candidate
Godot input, camera, streaming, interpolation -> local platform transport -> canonical JS spatial world state, combat, AI, loot, offline and save -> events/snapshots -> Godot. Authoritative position, skill validity, hit/reward settlement and clocks consistent in JS. No duplicate engine. Use stable IDs. Desktop localhost Node bridge is starting point; Android and Web hosting require independent feasibility proof.
## W0
Trace game API, session, hunt, boss, floors, combat, rewards, save, bridge and existing gates. Identify stage dependencies, migration and target-platform risks. Preserve 1v1 parity while adding multi-target behavior. W1 playable large-map slice, W2 multi-target spatial combat, W3 auto/offline/loot/companions, W4 art/world content, W5 cross-platform delivery. Exact numbers and multipliers require approval and benchmarks. No runtime evidence yet.

## V2.1 owner lock (2026-11-29)
Read docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_1.md alongside PRODUCT_DESIGN_LOCK_V2_0.md. All 60 decisions approved. Multiple active Linh Thu/Tri Ky companions (47C) supersedes one-companion proposal; count/type allocation pending. Chunk loading, progression-based movement, discovered teleport, regional weather, bounded multi-target combat, coordinated AI, event-based offline, reduced parallel cultivation and platform adapters are locked. Next proposed parameters: docs/design/WORLD_SPATIAL_PARAMETERS_OPTIONS_V2_2.md (61–90 NOT approved). W0 audit then one playable large map. Preserve JS authority, eight Dao identity/formulas, saves, single-writer main, manual CI, owner approvals. Direct ChatGPT only; no Codex. No runtime change implied.
