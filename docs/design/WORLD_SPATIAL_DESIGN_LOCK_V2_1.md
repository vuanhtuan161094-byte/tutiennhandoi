# TND — WORLD SPATIAL DESIGN LOCK V2.1
Date: 2026-11-29. OWNER APPROVED 30/30 additional decisions (31–60). Together with PRODUCT_DESIGN_LOCK_V2_0.md: 60 approved product/operating decisions. Direct ChatGPT only; no Codex.

| ID | Topic | Approved decision |
|---|---|---|
| 31D | Map dimensions | Variable by map; large outdoor maps |
| 32B | Loading | Chunk streaming |
| 33B | Movement | Progression-based movement modes |
| 34B | Teleport | Discovered waypoints |
| 35C | Terrain | Collision, elevation and effects |
| 36B | Time | Accelerated game clock |
| 37B | Weather | Region-local |
| 38C | Environment | Movement/vision plus elemental/resource effects |
| 39C | Input | Click/tap and joystick/keyboard |
| 40B | Camera | Follow + zoom |
| 41B | Enemies | Bounded simultaneous opponents |
| 42C | Skills | Full geometry including projectiles and persistent zones |
| 43B | Timing | Windup, contact, recovery |
| 44B | Movement during cast | Skill-specific |
| 45B | AoE | Per-skill caps/falloff |
| 46C | Monster group AI | Coordinated roles |
| 47C | Companions | Multiple simultaneous active companions |
| 48C | Companion types | Spirit beasts and Tri Ky |
| 49C | Auto AI | Custom rule engine |
| 50C | Auto territory | Configurable fixed/roaming area |
| 51C | Loot | Ground drops, pickup filters, expiry |
| 52B | Spawn | Spawn areas |
| 53B | Boss | Timers plus hidden conditions |
| 54B | Offline | Bounded event-based simulation |
| 55B | Offline location | Selected eligible hunting area |
| 56B | Offline death | Stop and return to safety |
| 57B | Cultivation while hunting | Reduced efficiency |
| 58B | Save | Compatible migration |
| 59B | Transport | Shared JS runtime, platform-specific adapters |
| 60C | First delivery | One playable large-map vertical slice |

## Binding implications
- 47C overrides prior proposed one active combat companion. Both spirit beasts and Tri Ky can participate; exact slot count, mix, unlock conditions and AI interfaces remain unapproved. Do not reinterpret companion plurality as cosmetic.
- Chunk streaming separates visual loading from authoritative simulation; JS owns positions, collision/terrain effects, clocks, AI, combat/rewards and save. Godot submits intent and interpolates visual state. Maintain one canonical JS core with per-platform transport; no GDScript damage engine. Desktop, Android and Web feasibility require evidence.
- Multiple concurrent enemies are bounded, but no cap has been approved. Skill geometry, timing, motion, AoE target count/falloff and companion effects require individual contract and balance review. Preserve eight Dao 1v1 formulas/identities and existing approved skill loadouts; new spatial behavior is approved scope, not arbitrary retuning.
- Time acceleration, regional weather and environmental impacts are approved; ratios, weather frequency, modifiers and map content remain pending. Teleports require discovery; progression unlocks movement modes, not mandatory realm/CP gates for map access.
- Offline selected eligible zone, event-based simulation, 24h cap, stop on death and safe return. Exact accounting and reduced cultivation ratio pending; use same canonical authority, no duplicate rewards. Legacy save mapping must be reversible/tested.
- First delivery: one large playable map with representative multi-entity combat, not a static map or isolated demo. No automatic release/visual approval. Existing portrait baselines and old floor data are compatibility history; retain tests.
- Next: W0 source/transport/migration audit and proposed V2.2 numerical/content parameters. Exact runtime limits must be benchmarked; no runtime implementation or test result implied by this lock.
