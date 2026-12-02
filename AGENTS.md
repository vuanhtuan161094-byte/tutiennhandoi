# AGENTS.md — Tu Tiên Nhàn Dỗi AI Development Contract

## Active V2.3 native override (2026-11-29)
Read docs/operations/agent-final/NATIVE_BATCH_EXECUTION_V2_3.md and the V2.3 amendment in docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_2.md first. This overrides conflicting historical JS-only, portrait, stage-playback and new-art guidance below. Godot Native/GDScript target, JS legacy oracle until verified cutover, direct ChatGPT only, one main writer. All unchanged approved decisions remain binding.


This file is the repo-level operating contract for AI coding agents.

## 0. NON-NEGOTIABLE WORKFLOW LOCK

For any production/runtime/UI/asset change:

1. read the current checkpoint and development protocol before editing;
2. patch the smallest coherent change on current `main`;
3. verify the candidate with the **currently enabled project gate**;
4. when GitHub Actions push automation is disabled or unavailable, use clean local evidence instead of forcing Actions;
5. inspect runtime evidence when the change is UI-visible or a smoke gate fails;
6. do not report `done`, `complete`, `healthy`, or equivalent while a required gate is red;
7. if a required gate fails, classify it and patch the smallest responsible layer;
8. do **not** stop and wait for the user to say `continue` during normal fix iterations;
9. UI/UX closure still requires explicit user visual approval of actual runtime screenshots;
10. backend/gameplay feature closure uses the registered **feature-scoped closure manifest** after an approved candidate; whole-game closure remains a separate audit unless the opened scope is explicitly whole-game.

**No exact candidate evidence = no completion claim.**

Current operating mode:
- GitHub Actions is **manual-only** to avoid automatic artifact/storage consumption.
- Web/runtime candidates use `tools/web/TEST_GAME_LOCAL.cmd`; closure evidence starts from Mode 5 — FULL CLEAN on a clean checkout. FULL/FULL CLEAN means Fast + representative runtime browser smoke; heavyweight deep visual diagnostics remain explicit/on-demand via Visual mode.
- Registered backend feature slices use `DONG_BO_VA_TEST_FEATURE.cmd <feature-id>` for final exact-SHA FULL CLEAN + scoped closure. The manifest must remain `closureReady:false` until correctness, parity, and identity-valid benchmark evidence are complete.
- Godot candidates use `KIEM_TRA_GAME.cmd`.
- Full-game Canonical backend/frontend closure remains available as a separate audit and must not be made green by opportunistically retuning unrelated systems.
- Manual GitHub Actions may be used only when explicitly desired and account storage is available.

Deep multi-state/multi-viewport capture tools under `qa/visual/` remain diagnostic/on-demand tools, not a mandatory per-push gate.

## 1. Source of truth

Authority order:

1. current user instruction;
2. current `main` HEAD and `/CURRENT_CHECKPOINT.md`;
3. live production code + tests;
4. the active canonical workflow/spec referenced by the checkpoint;
5. older docs/history only when needed for evidence.

Conversation memory is never a substitute for current `main`.

## 2. Start every task

Before editing:

1. confirm current `main` HEAD;
2. read `/CURRENT_CHECKPOINT.md`;
3. read `/docs/DEVELOPMENT_PROTOCOL.md`;
4. for project-wide planning/status or when opening a new major system, read `/GAME_MASTER_MAP.md`;
5. for module work, route through `docs/systems/INDEX.md` and read the owning `MODULE.md`;
6. for Dao production work, read `docs/runtime/DAO_PRODUCTION_WORKFLOW_V3_20260926.md`;
7. for UI/UX, read the current canonical UI workflow;
8. inspect only the exact source/test regions needed.

Use `search -> narrow -> read -> patch -> targeted proof`.

For gameplay/system-design discussion, inspect the relevant current backend/runtime authority before answering. Clearly separate **current backend behavior** from **proposed redesign**; do not use conversation memory or an older design as a substitute for current source.

## 3. Locked authority protection

Anything marked `CLOSED / LOCKED` is read-only unless there is a proven regression or the user explicitly changes scope.

For presentation work:
- do not change gameplay/save/runtime authority;
- do not invent UI-owned truth;
- preserve deterministic/runtime-authored values;
- use real runtime evidence before visual closure.

For gameplay/backend feature slices:
- declare allowed/shared/deferred scope before production tuning;
- do not patch an unrelated subsystem merely because a whole-game audit exposes its pre-existing or post-migration debt;
- a red locked-feature regression is blocking; a desire to rebalance that locked feature is not.

## 4. Concurrent-chat safety on `main`

This repo intentionally works directly on `main`.

When another chat/agent is active:
- split ownership by path/slice;
- refresh `main` immediately before each write;
- never force-update `main`;
- never overwrite a file another active chat owns;
- avoid checkpoint edits until the owning slice is ready to close.

## 5. Testing model

The repository has local candidate gates, scoped feature closure, and a separate full-game audit.

### Local verification — current default
- `tools/web/TEST_GAME_LOCAL.cmd` covers Fast, Browser, Visual and Full local web/runtime proof.
- Mode 5 — FULL CLEAN is the default exact-clean candidate gate while Actions push automation is disabled.
- `KIEM_TRA_GAME.cmd` is the mandatory Godot import/parse/unit/bridge/runtime/Stagehand gate.

### Feature-scoped backend closure
- Feature manifests live in `qa/runners/feature-closure-manifest.js`.
- Inspect a manifest with `node qa/runners/v140-backend-gates.js feature-info <feature-id>`.
- Final scoped gate: `node qa/runners/v140-backend-gates.js feature <feature-id>`.
- One-click Windows closure: `DONG_BO_VA_TEST_FEATURE.cmd <feature-id>`.
- A feature registered with `closureReady:false` must fail closed until correctness/parity/identity-valid benchmark evidence is complete.
- Benchmark identity must be behaviorally valid before DPS/balance evidence is accepted.

### Full-game backend closure
- `node qa/runners/v140-backend-gates.js closure` remains the independent directory sweep.
- It is a whole-game audit, not the default blocking gate for a narrowly reopened feature slice.
- Classify out-of-scope failures; do not silently weaken the audit and do not retune unrelated gameplay to satisfy it.

### `.github/workflows/ci.yml`
- manual dispatch only;
- `mode=fast` -> Fast backend + Fast frontend + representative Runtime Smoke;
- `mode=closure` -> the same Fast/Smoke gate followed by full Canonical backend + frontend QA;
- artifact retention is intentionally short to limit Actions storage use.

### `.github/workflows/runner-diagnostics.yml`
- manual only;
- verifies self-hosted runner, Node, Git/Bash, Chrome and launcher health;
- does not duplicate the game QA suite.

For normal UI work, the Runtime Smoke screenshots are the default visual proof. Capture extra viewport/state evidence only when the actual change is responsive/layout-sensitive, animation-specific, or a defect requires it.

## 6. Assets

Use `assets/_pipeline/` for generated/edited visual assets that may enter production.

Lifecycle:
`draft -> candidate -> approved -> integrated -> locked`

Rules:
- generated art stays `draft/candidate` until user approval;
- only approved assets may enter production paths;
- `locked` requires exact-SHA runtime evidence and owning-slice approval/closure;
- concept art is never runtime proof.

## 7. Development loop

Preferred backend/gameplay loop:

`checkpoint -> scope lock -> contract -> runtime seam audit -> correctness -> parity -> identity-valid benchmark -> minimal tune -> Fast/Full Clean -> feature-scoped closure -> checkpoint`

Preferred UI loop:

`checkpoint -> audit -> narrow patch -> targeted test if useful -> Game CI -> inspect runtime evidence -> iterate -> user visual approval -> [closure] -> scoped/Canonical QA as required -> checkpoint`

Do not run heavyweight visual/state matrices just because code changed. Use the smallest proof that covers the changed risk.

## 8. Closure

For backend/gameplay feature slices:
- exact gameplay candidate evidence is required;
- correctness and parity must be green before balance tuning is accepted;
- deterministic benchmark evidence must prove the defining archetype mechanics actually executed;
- tune the smallest feature-owned lever and stop when the target band passes;
- final closure uses the registered feature manifest and exact clean SHA;
- full-game audit debt outside the declared scope is recorded/deferred, not opportunistically patched;
- write a dated closure record and keep the root checkpoint compact.

Never mark a UI slice `LOCKED` without:
- exact candidate SHA with green Game CI;
- real runtime screenshot evidence;
- explicit user visual approval;
- required scoped/Canonical Closure QA;
- checkpoint update by the slice owner.

Do not use `[closure]` merely because a candidate compiles or looks plausible.

## 9. Godot migration work

For any change under `godot/**`:

1. read `godot/AGENTS.md`;
2. load the relevant vendored project-local skill(s) under `skills/godot-*/SKILL.md`;
3. keep Godot presentation separated from locked JS gameplay authority unless a parity-proven porting slice is explicitly opened;
4. use the Godot verification gate defined in `godot/AGENTS.md`;
5. do not use static source review as runtime or visual proof.

The vendored Godot skill snapshot is pinned in `skills/README.md`. Do not silently follow upstream `main`.

Until Godot validation is wired into the unified Game CI, the local Godot import/parse/smoke gate is mandatory for Godot candidates. Existing web/backend Game CI remains authoritative for the locked web/runtime surfaces it covers.

## 10. Agent FINAL routing (2026-11-29)
For substantial production or recovery tasks, begin with `.agents/skills/tnd-luna-final/SKILL.md` and `docs/operations/agent-final/START.md`. Use the routed specialists only for active domains; keep existing `skills/godot-*` activation and all approval, scope, single-main and local gate rules above. This routing layer is not a new gameplay or release authorization. `docs/operations/agent-final/AUDIT_AND_ROADMAP.md` is a dated static audit; refresh live evidence. Continue independent authorized work if a missing asset blocks one slice. No automatic cloud launch or third-party installation. See `HANDOFF_PROMPT.md` in that directory for local Codex handoff.

## 11. Owner direction — DIRECT CHATGPT / WORLD MAP (2026-11-29)
The owner assigns the project directly to ChatGPT; do not delegate to Codex or launch Codex Cloud. The user opens a major gameplay change: replace stage/floor-based hunting as the primary player-facing gameplay with a JX-style spatial world map (GX interpreted provisionally as JX). Read docs/design/WORLD_MAP_REBUILD_V0_1.md before world/combat work. This direction supersedes the old stage-first roadmap and Codex handoff. The V0.1 design parameters are proposals until confirmed; do not treat them as owner-approved numbers. Preserve existing locked eight Dao mechanics, canonical save and combat formulas wherever compatible; spatial orchestration is a newly opened scope, not permission to silently change damage/economy. Direct implementation in repository, single-writer main, no force push. Actual runtime validation remains mandatory for closure.

## V2.0 owner lock (2026-11-29)
Read docs/design/PRODUCT_DESIGN_LOCK_V2_0.md as current product authority; supersedes conflicting earlier portrait, stage-first, art and single-target final-scope proposals. Direct ChatGPT only, no Codex. Landscape Isometric 2.5D, very large linked maps, simultaneous multi-monster combat, HD Pixel four directions, advanced auto, 24h offline, canonical JS + Godot, Windows/Android/Web targets. Prior portrait evidence is legacy; preserve gates and establish new landscape gates before V2 closure (1280x720 provisional). No native gameplay rewrite, no arbitrary formula/economy changes, preserve legacy saves and eight Dao identity. Detailed V2.1 options pending. W0 source/transport/migration audit next. No executable/runtime change implied.

## V2.1 owner lock (2026-11-29)
Read docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_1.md alongside PRODUCT_DESIGN_LOCK_V2_0.md. All 60 decisions approved. Multiple active Linh Thu/Tri Ky companions (47C) supersedes one-companion proposal; count/type allocation pending. Chunk loading, progression-based movement, discovered teleport, regional weather, bounded multi-target combat, coordinated AI, event-based offline, reduced parallel cultivation and platform adapters are locked. Next proposed parameters: docs/design/WORLD_SPATIAL_PARAMETERS_OPTIONS_V2_2.md (61–90 NOT approved). W0 audit then one playable large map. Preserve JS authority, eight Dao identity/formulas, saves, single-writer main, manual CI, owner approvals. Direct ChatGPT only; no Codex. No runtime change implied.

## V2.2 owner lock — 2026-11-29
Read docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_2.md and previous V2.0/V2.1 locks. 90 decisions approved: 512x512 reference, 32x32 chunks, 32 concurrent enemies, 80 visible actor benchmark, 4 active companions, 20Hz JS/10Hz snapshots, adaptive 30/60, 1280x720, 75% hunting cultivation, world clock 24:1, 120s loot, 10/30/60s common/enhanced/elite respawn, six archetypes, Windows first. Direct ChatGPT only. W0/W1 packet docs/design/WORLD_W0_W1_EXECUTION_PACKET_20261129.md now active; partial static audit only, W1 not started. Prior proposal V2.2 superseded, 1280x720 no longer provisional. Preserve legacy tests, JS authority, eight Dao formulas, saves and approval gates; do not infer unspecified balance values or measured performance. No Codex delegation.

## A0 owner-approved CI override — 2026-11-30
Native CI uses GitHub-hosted runners and path-filtered push/manual execution via `.github/workflows/native-ci.yml`. This supersedes manual-only/local-only restrictions for Native; old Web/JS self-hosted CI remains manual. Exact SHA, pinned engine checksum, import/parse/runtime/parity evidence, short artifact retention and separate candidate export remain mandatory. Do not publish or replace legacy main route automatically; no Codex, force push or fabricated PASS. Build artifacts are development candidates until runtime/visual approval. Fix CI failures and continue independent work. No indefinite unattended promise.

## Shared game production toolchain — owner update 2026-11-30
Read [.agents/skills/game-production-toolchain/SKILL.md](.agents/skills/game-production-toolchain/SKILL.md) and [tool commands](tools/game-production/README.md) before relevant art, UI, map, sprite, VFX or Web tasks. Use actual tools and integrate results into the existing game. Install only relevant profiles. Keep existing engine, scope, branch, save and release authority. No full CI per ordinary commit. Tool smoke is not game QA. This kit does not authorize engine migration or additional agents.

## ART STYLE V1 — owner-approved 2026-12-01
Read `docs/design/ART_STYLE_LOCK_V1_20261201.md` before art/VFX/character tasks. High-fidelity 2D pixel fantasy, high-contrast energy, cultivation theme without mandatory antique Chinese weapon design. This supersedes conflicting old visual-direction guidance, not gameplay or release locks. Current open VFX scope is Thiên Kiếm Quy Nhất only; retain the blue reference, actual Godot evidence, and owner visual approval. No ImageGen substitutes, no new tool, no rig, no cultivation actor in PvE. Style approved does not mean the skill is approved.

## ART STYLE V1 scope amendment (2026-12-01)
Latest owner permits additional Sword V3 VFX candidates. High-contrast palette applies to weapons/VFX; keep world and existing actor assets unchanged. See ART_STYLE_LOCK_V1_20261201.md amendment. No production integration without approval.

## VFX Studio v1 — continuous production (owner requested)
For all scoped skill VFX work read `tools/game-production/vfx-studio/README.md` and run `python tools/game-production/vfx-studio/studio.py list` before creating assets. Use shared presets and pinned source baker, preserve approved blue WOW and approved weapon references, compare exact runtime footage, register user approvals by SHA. Do not default to procedural geometric weapons/formation, posters, new tools or full rework. Art style lock is weapons/VFX only. R7 dark candidate is technical PASS, not owner art approval. Existing Lab branch scope, no main merge, no gameplay/save changes. This newer workflow supersedes obsolete one-ultimate-only scope or no-new-tool text for the explicitly authorized VFX Studio, not production gates.

## Studio V3 master / motion
For signature VFX read Studio README and three-dao/MASTER_MOTION_RESEARCH.md; require master review sheet, provenance and independent runtime motion. Reject shared generic heavy choreography across Dao. Keep owner approved body and existing sword assets. No gameplay changes or main merge.

## Studio V4 source-first
For complex signature art, follow `tools/game-production/vfx-studio/SOURCE_FIRST_MASTER.md`; approved source artwork before Studio import/bake, actual Godot evidence before acceptance. ImageGen isolated masters only when authorized; not generated battle footage. Historical procedural master.py is not default for fist/treasure art.
