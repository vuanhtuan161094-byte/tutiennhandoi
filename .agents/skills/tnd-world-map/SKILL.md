---
name: tnd-world-map
description: Rebuild stage hunting into spatial map exploration, roaming monsters, auto hunt and persistent world combat while preserving canonical authority.
---
# World map specialist
Read docs/design/WORLD_MAP_REBUILD_V0_1.md, docs/systems/world-activities/MODULE.md, dist/content/realm-maps.js, relevant actual hunt/bridge/combat code and existing Godot contracts. Separate region/map/terrain/spawn/collision/position from encounter and reward authority. Use stable IDs, deterministic spawning for tests, bounded entity counts and reusable maps. Client movement must not grant rewards or duplicate hits. First build one real playable vertical slice with movement, respawn and one canonical combat path. Measure actual runtime. Treat design numbers as proposals; preserve locked eight Dao and migration-safe legacy floor IDs until approved migration. No second damage engine, no placeholder pretending to be final art, no Codex delegation. For map art use approved or properly sourced assets; inspect camera, navigation, sorting, HUD and touch interaction in real Godot. Do not call static prototype runtime PASS.
