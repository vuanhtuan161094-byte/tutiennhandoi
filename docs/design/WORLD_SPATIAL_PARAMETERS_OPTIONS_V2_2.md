# TND — V2.2 IMPLEMENTATION PARAMETERS OPTIONS
Date: 2026-11-29. PROPOSAL ONLY. All 61–90 are pending owner decisions; numerical values are initial benchmark candidates, not performance guarantees or balance locks. V2.0 and V2.1 override earlier proposals.

| ID | Decision | Options | Proposed |
|---|---|---|---|
| 61 | Outdoor benchmark dimensions | A 256x256; B 512x512; C 1024x1024 tiles | B |
| 62 | Chunk dimensions | A 16x16; B 32x32; C 64x64 tiles | B |
| 63 | Active enemy limit per encounter | A 8; B 16; C 32 | B |
| 64 | Visible actor budget (initial benchmark) | A 40; B 80; C 160 | B |
| 65 | Companion active slots | A 2; B 3; C 4; D 6 | C |
| 66 | Companion slot policy | A any type; B fixed slots by type; C shared slots with type caps | C |
| 67 | Companion control | A automatic; B individual orders; C shared AI + individual orders | C |
| 68 | Companion progression | A all at start; B slots unlocked by progression; C slots via items | B |
| 69 | Simulation tick benchmark | A 10 Hz; B 20 Hz; C 30 Hz | B |
| 70 | Snapshot delivery benchmark | A 5 Hz; B 10 Hz; C 20 Hz | B |
| 71 | Rendering target | A 30 FPS; B 60 FPS; C adaptive 30/60 | C |
| 72 | Landscape reference resolution | A 1280x720; B 1920x1080; C 1600x900 | A |
| 73 | Combat controls | A existing 8-Dao loadouts; B add separate active hotbar; C change skill count globally | A |
| 74 | Targeting assist | A manual; B nearest; C threat/priority smart selection | C |
| 75 | Encounter lifecycle | A reset HP after each kill; B persistent HP/resources; C full regen out of combat instantly | B |
| 76 | Mob leash behavior | A no leash; B return and recover; C chase across map | B |
| 77 | Player death | A checkpoint respawn; B nearest discovered safe waypoint; C Home | B |
| 78 | Loot expiry benchmark | A 30s; B 120s; C 300s | B |
| 79 | Respawn benchmark tiers | A 10/30/60s; B 30/60/120s; C 60/120/300s (common/enhanced/elite) | A |
| 80 | Offline simulation granularity | A fixed minute; B combat/loot/respawn events; C every physics tick | B |
| 81 | Parallel cultivation rate starting benchmark | A 25%; B 50%; C 75% of dedicated rate | B |
| 82 | World clock ratio | A 12:1; B 24:1; C 48:1 | B |
| 83 | First map theme | A forest foothills; B ancient ruins; C mountain village and wilderness | C |
| 84 | First map encounter variety | A 3; B 6; C 10 monster archetypes (not counting grades) | B |
| 85 | First map ecology | A passive; B passive + territorial + aggressive; C dynamic ecosystem | B |
| 86 | Skill geometry migration | A all at once; B representative skills in all eight Dao first; C one Dao only | B |
| 87 | Asset rendering | A pixel-only; B pixel art + controlled glow/particles; C mixed HD illustration sprites | B |
| 88 | Map production | A manually authored; B authored landmarks + deterministic terrain fill; C fully procedural | B |
| 89 | Platform delivery priority | A Windows first then Android/Web; B all three at once; C Web first | A |
| 90 | Offline resource rule | A no consumables; B same inventory consumption as online; C virtual consumables | B |

## W0 / W1 acceptance plan
W0 audit actual JS kernel, hunt, progression, companion contracts, save schema, bridge and platform assumptions. Identify canonical tick and authority boundaries. Test platform hosting before claiming portability. W1 one large map with authored landmarks, chunk streaming, collision/navigation, camera, spawns, safe waypoint, loot and a real main-character-plus-multiple-companion fight. Use approved art or explicitly labeled dev placeholders; no fake combat. W2 extend eight Dao spatial geometry/roles without 1v1 regressions. W3 auto/offline/rewards and migration; W4 map content and art; W5 delivery. Proposed initial benchmarks are adjustable when measured; gameplay/economy changes require approval.
## Technical note
Proposed 20 Hz JS fixed simulation clock with 10 Hz snapshots and interpolation; combat events have unique IDs and ordered timestamps. Commands validate reachability, cooldown, range, target state, faction and inventory; settlement idempotent. Chunk rendering in Godot does not own gameplay state. Tick rate does not establish skill duration: preserve existing canonical timing, use deterministic event timestamps. The precise tile size, camera zoom range, monster hitboxes, skill catalog mapping and performance budgets require W0 audit and targeted proof. Do not infer a full runtime PASS.

## V2.2 owner lock — 2026-11-29
Read docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_2.md and previous V2.0/V2.1 locks. 90 decisions approved: 512x512 reference, 32x32 chunks, 32 concurrent enemies, 80 visible actor benchmark, 4 active companions, 20Hz JS/10Hz snapshots, adaptive 30/60, 1280x720, 75% hunting cultivation, world clock 24:1, 120s loot, 10/30/60s common/enhanced/elite respawn, six archetypes, Windows first. Direct ChatGPT only. W0/W1 packet docs/design/WORLD_W0_W1_EXECUTION_PACKET_20261129.md now active; partial static audit only, W1 not started. Prior proposal V2.2 superseded, 1280x720 no longer provisional. Preserve legacy tests, JS authority, eight Dao formulas, saves and approval gates; do not infer unspecified balance values or measured performance. No Codex delegation.
