# WORLD MAP REBUILD — V0.1
Date: 2026-11-29. Status: OWNER DIRECTION CONFIRMED (no stage-based hunting; direct ChatGPT execution). Detailed mechanics below are PROPOSED, not yet owner-approved. GX interpreted as JX/Võ Lâm Truyền Kỳ for now.
## Existing source
- dist/content/realm-maps.js: 8 zones per major realm, 100 floors per zone, 800 floors per major realm. Existing boss authority, common/enhanced/elite/boss grades, reward multipliers and realm maps.
- dist/core/hunt-real-combat-v130.js and related hunt modules: existing hunt resolution and pacing. Trace actual API call paths before changing them.
- godot/backend/combat_presentation.mjs: combat-kernel.v3 snapshot/event playback. godot/backend/bridge_server.mjs: JS canonical bridge. Neither is proof of spatial live combat.
- 8 Dao combat contracts remain locked. Spatial movement, targeting, range, spawns, aggro, encounter lifecycle are new scope. No automatic change to damage, resource, rewards or RNG.
## Proposed product
World atlas -> regional map -> continuous explorable terrain -> player-controlled or auto hunt -> rewards/inventory/progression. No forced clear-next-floor loop. Home/meditation remains distinct. Reuse existing region names and ecology where appropriate; map count and dimensions are deliberately not frozen. Existing 8 zones can seed geography but need not equal 8 physical maps. Terrain obstacles and paths, portals/entry, mob spawn areas, minimap and optional return to Home. Single-player offline-first, not multiplayer/server simulation. Keep Godot 4.7.2 and existing 390x844 portrait target provisionally; isometric/2.5D camera proposed, not locked.
## Spatial combat contract (proposal)
Player position, reachable walk path, target acquisition, attack/cast range, pursuit, mob aggro/leash, death, respawn and loot presentation. Auto hunt chooses valid nearby targets and moves to attack distance, then uses existing Dao rotation authority; auto may have a hunting radius, configurable priorities, manual interruption. Multiple visible monsters, initial one canonical active encounter at a time to preserve current combat behavior; group combat/AoE and simultaneous attacks require separately designed parity and authority changes. No teleport or cosmetic-only combat pretending to be spatial. Enemies and world state persist while on map; no transition to a separate battle screen for ordinary hunting. HUD shows actual health/resource/cooldown, target and map; no stage progress bar.
## Legacy compatibility
Keep old floor/save keys and migrations until mapped and proven. Use old tier/floor indices as internal difficulty/reward inputs, not visible stage progression. No automatic save reset or changes to drop/economy rates. Audit boss unlock/tribulation dependencies and migration; boss world encounter and optional instance content are proposals. Do not delete dungeon/legacy content before checking all consumers.
## Execution sequence
W0 trace live hunt/game API/bridge, save, progression and encounter settlement; define spatial state schema and single-writer ownership.
W1 one small real map prototype: terrain/collision, movement, camera/minimap, spawns, targeting, respawn, safe return. Use existing approved assets or explicit dev-only placeholders. Verify native runtime.
W2 integrate one canonical fight on map: real target/health/events, reward once, death/respawn, save reload. Do not merely replay a separate fight with cosmetic mobs.
W3 auto hunt, range/pursuit, real eight Dao representative fights, map transitions, resource/loot policy, difficulty migration. Design AoE/group combat only after scope confirmation and parity evidence.
W4 expand regions, monster ecology, bosses, NPCs, world art, realm-specific ambience, navigation and performance.
W5 integrated player journey and actual build, native screenshot/video, save compatibility and mandatory scoped gates.
## Open design decisions
Camera/portrait vs landscape, world/map topology, travel rule, number of simultaneous attackers and AoE, direct control vs auto default, death penalty, boss recurrence, loot pickup/offline hunting rules. Propose concrete values only after source audit; no silent balance changes.

## V2.0 owner lock (2026-11-29)
Read docs/design/PRODUCT_DESIGN_LOCK_V2_0.md as current product authority; supersedes conflicting earlier portrait, stage-first, art and single-target final-scope proposals. Direct ChatGPT only, no Codex. Landscape Isometric 2.5D, very large linked maps, simultaneous multi-monster combat, HD Pixel four directions, advanced auto, 24h offline, canonical JS + Godot, Windows/Android/Web targets. Prior portrait evidence is legacy; preserve gates and establish new landscape gates before V2 closure (1280x720 provisional). No native gameplay rewrite, no arbitrary formula/economy changes, preserve legacy saves and eight Dao identity. Detailed V2.1 options pending. W0 source/transport/migration audit next. No executable/runtime change implied.
