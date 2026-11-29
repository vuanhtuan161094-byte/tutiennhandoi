# W0–W1 EXECUTION PACKET — 2026-11-29

## Active V2.3 native override (2026-11-29)
Read docs/operations/agent-final/NATIVE_BATCH_EXECUTION_V2_3.md and the V2.3 amendment in docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_2.md first. This overrides conflicting historical JS-only, portrait, stage-playback and new-art guidance below. Godot Native/GDScript target, JS legacy oracle until verified cutover, direct ChatGPT only, one main writer. All unchanged approved decisions remain binding.

Status: READY FOR DIRECT CHATGPT IMPLEMENTATION; W0 preliminary static audit only, W1 not started. Baseline inspected dedaa0845d554fe3353338b8b1fb77dbec389411. No Codex, no merge/force push, single writer main. Read all three approved design locks; parameter JSON is a design fixture, not loaded production config.
## W0 — observed source dependencies
| Source | Static observation | Required work |
|---|---|---|
| godot/project.godot | Legacy 390x844 viewport; gl_compatibility; main scene | Add landscape world route and 1280x720 evidence; retain legacy route and baseline during migration. |
| godot/scripts/core/backend_bridge.gd | localhost port 4192; POLL_SECONDS=1.0; home/character/combat/action methods and process launch | Isolate transport; world snapshots/events at 10Hz independently of legacy Home polling; test Windows process/package lifecycle. |
| godot/backend/bridge_server.mjs | Node http server; home/character/combat/action/new routes and autosave; canonical runtime | Add versioned world command/snapshot route without duplicating legacy reward/clock; per-platform local adapters later. |
| dist/core/game-api.js; game-api-core.js | Stable API wraps canonical runtime; huntEncounter performs one encounter | New world API scope; keep old API and test compatibility. |
| dist/core/endless-hunt.js; dist/content/realm-maps.js | floor unlock, selectedFloor, activeMonster, autoAdvance, boss readiness, 800 floors per major realm | Inventory floor consumers, retain old IDs; migrate into spatial spawn/difficulty metadata, no map access gating. |
| dist/core/session.js | ensureEndlessHuntMonster -> resolveEndlessHuntWithCombatKernelV3; activeMonster; activeCompanionId references; applyCombatDeathPenalty | Trace actual settlement and death policy, remove stage dependence only via explicit migration; preserve formulas; avoid extra penalties in new safe-return path. |
| dist/core/combat-kernel-v2.js; dist/core/combat.js | CombatKernelV3 and compat executor, compile/run helpers, settlement policy; CombatEngine extends FormationCombatEngine | Inspect multi-entity support and assumptions before changing; incremental spatial execution needs 1v1 parity and per-target events; never replay a finished fight as live authority. |
| dist/core/spirit-beast-v147.js; dist/core/confidant-v87.js | bond/stat/trigger and migration helpers; confidant triggers use single activeCompanionId; V148 exists | Trace current active slot and contribution rules; extend active roster safely without duplicating passive bond/stat benefits; type caps/unlock thresholds need decision. |
| dist/core/web-save.js | wrapper clientSaveVersion 1, structuredClone(api.exportSave()), optional runtime/visual | Audit inner save schema and restore path before additive versioned world state; backup, repeatable migration, no personal saves. |
| docs/systems/social-companion/MODULE.md | historical deferred/rework | Open spatial active-companion integration only; do not infer full social redesign. |
## W0 deliverables
1. Trace actual authoritative calls for clock, movement, target selection, combat, rewards, death, cultivation, companion bonuses, save restore and offline. Identify floor-dependent consumers and legacy tests. Confirm data authority and migration seams.
2. Define versioned world state, map/chunk/spawn/entity IDs, authoritative JS fixed tick 20Hz, snapshots 10Hz, event ordering and replay IDs; client renders/interpolates only. Clock convention for calendar vs combat seconds to be validated.
3. Feasibility spike for Windows local JS transport and packaging; preserve JS source and offline-first. Android/Web local hosting are open, not proven. No remote server assumed.
4. Design target-specific gates: one-target parity, geometry, 32 enemy + 4 companion stress, actor budget 80, no duplicated reward/clock, safe death, legacy save roundtrip. Legacy portrait gate remains; landscape candidate capture new.
## W1 — playable large map vertical slice
- Reference map 512x512, chunk 32x32, mountain village + wilderness. Authored roads/landmarks/safe zone and deterministic terrain fill; exact layout, pixel tile size and load radius are implementation proposals. Use separate world scene within same Godot project; no second game.
- Six base monster archetypes with passive, territorial and aggressive behaviors; spawn regions and common/enhanced/elite timers 10/30/60s; no invented Boss timer. Main + up to four companions, test roster fixture with existing IDs and compatible progress. No new progression thresholds without design.
- Movement via click/tap and keyboard/joystick, collision/elevation, camera follow/zoom; authoritative reachable positions and path intent; discover safe waypoint. Chunk streaming visual state separate from simulation scope.
- Real canonical combat on map: representative 8 Dao loadouts routed to original formulas; begin smallest 1v1 parity seam then multi-entity execution. W1 includes real movement/target/combat/reward/safe return and save/reload, not a separate battle playback or static map. W2 expands complete spatial skill coverage and multi-entity polish. No fake damage, reward or placeholder as final art.
- Art: HD Pixel 4 directions, pixel VFX with controlled particles/glow. Existing approved assets if compatible; dev-only placeholders where policy allows; continue independent work when art absent.
## Handoff gates
W0 static audit is partial until call-path and transport spike done. W1 native actual runtime required; record exact SHA, Windows build/launch evidence where available, representative map and fight screenshots/video, save reload, 32 enemy/4 companion stress measurements and unresolved work. Targeted tests during implementation, required existing gates at closure, no fake PASS. No automatic visual approval or release. If engine unavailable, report NOT RUN and exact commands. 
## Open parameters (no new blanket questionnaire)
Companion type caps and unlock thresholds, skill-specific range/geometry/target caps/falloff, exact map landmarks and archetypes, tile pixels, chunk load radius, weather modifiers, Boss/hidden spawn schedules, offline eligibility rules and platform runtime hosting. Propose only when relevant; retain current balance pending approval. 
