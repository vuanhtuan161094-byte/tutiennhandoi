# TND — WORLD SPATIAL DESIGN LOCK V2.2
Date: 2026-11-29. OWNER APPROVED decisions 61–90. Together with PRODUCT_DESIGN_LOCK_V2_0.md and WORLD_SPATIAL_DESIGN_LOCK_V2_1.md: 90 approved decisions. Direct ChatGPT only, no Codex.

| ID | Topic | Approved value |
|---|---|---|
| 61B | Reference outdoor map | 512×512 tiles |
| 62B | Chunk | 32×32 tiles |
| 63C | Concurrent enemies | 32 |
| 64B | Visible actor benchmark | 80 |
| 65C | Active companions | Maximum 4 |
| 66C | Companion slots | Shared slots with type-specific caps |
| 67C | Companion control | Shared AI + individual commands |
| 68B | Slot unlock | Progression |
| 69B | JS simulation | 20 Hz |
| 70B | Snapshot transport | 10 Hz |
| 71C | Rendering | Adaptive 30/60 FPS |
| 72A | Reference viewport | 1280×720 landscape |
| 73A | Skills | Retain existing eight-Dao loadouts |
| 74C | Targeting | Smart priority/threat |
| 75B | HP/resources | Persist across fights |
| 76B | Leash | Return to spawn and recover |
| 77B | Respawn | Nearest discovered safe waypoint |
| 78B | Ground loot expiry | 120 seconds |
| 79A | Monster respawn | Common/enhanced/elite: 10/30/60 seconds |
| 80B | Offline | Event-based simulation |
| 81C | Cultivation during hunting | 75% of dedicated baseline |
| 82B | World clock | 24:1 |
| 83C | First map | Mountain village + wilderness |
| 84B | Base monster archetypes | 6 |
| 85B | Behavior | Passive, territorial, aggressive |
| 86B | Skill migration | Representative skills from all eight Dao first |
| 87B | VFX | Pixel + controlled glow/particles |
| 88B | Map production | Authored landmarks + deterministic terrain fill |
| 89A | Platform order | Windows first, then Android and Web |
| 90B | Offline consumption | Actual inventory resources |

## Binding interpretation
63C sets 32 concurrent enemy actors, not a per-skill AoE target cap; 64B is the initial visible-actor budget, not a claim of measured capacity. 65C sets four active companions plus main player; type-specific caps and unlock thresholds are TBD. Separate accounting for summons, projectiles and persistent effects; never silently consume companion slots with effects. 81C sets 75% of the comparable dedicated cultivation rate during hunting, including applicable offline events, with no extra rate stacking or double settlement. 82B game calendar advances 24x; combat, loot expiry, respawn and offline cap use elapsed real/simulation seconds unless separately approved; this clock interpretation is a proposed technical convention, not additional owner approval. Offline maximum remains 24 elapsed hours. 512x512/32x32 yields 16x16 chunks, 256 chunks total. No realm/CP barrier for map exploration. Runtime performance values are benchmark targets, not measured PASS; report deviations and do not silently lower approved scope. Preserve JS authority, eight Dao formula/identity, migration, no rig, manual CI and owner approval. Windows first does not remove Android or Web targets.
## Implementation
W0/W1 packet: WORLD_W0_W1_EXECUTION_PACKET_20261129.md. No additional blanket design round; resolve only material decisions or blockers as discovered. Non-destructive implementation may begin under approved scope; no release or runtime claim from docs.

## Asset reuse owner amendment — 2026-11-29
For W0/W1 and subsequent world-map work, reuse compatible existing assets from this project and the owner's active game repositories (prioritize TongMonBaDao; assess Naru, Dacky and ngoalong where suitable). This supersedes any assumption of new art production for action animations in the current phase. Inventory source paths, pinned revisions and usage rights; normalize existing sprite frames, atlases, directions, pivots, timing and VFX without generating new artwork. Keep HD Pixel / four directions / no rig as the target; do not claim incompatible or incomplete sets meet it. Reuse existing fallback assets for missing actions and record gaps for later production; do not block gameplay implementation. Keep candidate/approval/runtime evidence gates. No change to gameplay, save authority, engine decision 29A or other numerical parameters is implied by this asset amendment.

## V2.3 — Native architecture owner direction (2026-11-29)
Owner accepted the recommended Godot Native + GDScript direction in conversation. Supersedes 29A (JS + Godot), 59B (JS transport), and the JS-specific implementations of 69B/70B, and conflicting transport/native-rewrite restrictions in prior locks and W0/W1 packet. Target a single Godot runtime with GDScript gameplay/save authority after verified cutover; existing JS remains the live legacy authority and parity oracle until each migration is proven, never two reward/save writers. Preserve the 20 Hz world simulation target, adaptive 30/60 render and interpolation; 10 Hz interprocess snapshot transport is no longer required; internal UI update cadence is a technical choice, not a new gameplay parameter. Preserve original eight Dao formulas, RNG semantics, stable IDs, progression, economy and save migration. No C++ unless measured need; no mandatory server. First perform W0 native audit, fixture/parity and save migration spike, asset inventory in parallel; then W1 playable map with real representative combat and native save/load. Maintain all unchanged V2.0–2.2 decisions and asset reuse amendment, direct ChatGPT, no Codex, manual CI, single main. No executable migration or performance PASS implied. Open gameplay parameters remain unapproved; technical defaults may be benchmarked without reopening balance.
