# CURRENT CHECKPOINT

This file is the compact source of truth for a new chat. Current `main` and live production code/tests outrank older conversation memory.

## Operating state

- Repository: `vuanhtuan161094-byte/tutiennhandoi`.
- Branch: `main` only.
- Required flow: refresh `main` → read `AGENTS.md` + this checkpoint + `docs/DEVELOPMENT_PROTOCOL.md` → read the active workflow/spec → search → narrow → patch → targeted proof → active gate → scoped closure.
- Main Dao workflow: `docs/runtime/DAO_PRODUCTION_WORKFLOW_V3_20260926.md`.
- Canonical launchers: `DONG_BO_VA_TEST_GAME.cmd` and `DONG_BO_VA_TEST_FEATURE.cmd <feature-id>`.
- GitHub Actions is manual-only. Normal final backend feature verification is local FULL CLEAN + registered scoped closure.
- Never reopen a `CLOSED / LOCKED` system without a proven regression or explicit user instruction.
- Canonical JS runtime/save/gameplay authority through V179 remains locked; Godot is presentation/client unless a separately scoped parity-proven port is opened.

## CLOSED / LOCKED systems

### Combat Backend V3
- Record: `docs/runtime/COMBAT_BACKEND_V3_CLOSURE_20260924.md`.
- Verified runtime SHA: `00f944feeebe99778beec0c1d727060e47dfc5ec`.

### Sword Dao Production V1
- Contract: `docs/runtime/SWORD_DAO_PRODUCTION_CONTRACT_20260925.md`.
- Final verified gameplay SHA: `edf479ff465c262d105020d96dc23a31ba7b66c1`.
- Regression-only during later Dao work.

### Fist / Quyền Dao Production V1
- Contract: `docs/runtime/FIST_DAO_PRODUCTION_CONTRACT_20260926.md`.
- Exact scoped closure evidence: `7c8b777c7f5a527e8871ab783bc64a9add4e94dd`.
- Regression-only during later Dao work.

### Body / Thể Dao Production V1
- Contract: `docs/runtime/BODY_DAO_PRODUCTION_CONTRACT_20260930.md`.
- Closure record: `docs/runtime/BODY_DAO_PRODUCTION_CLOSURE_20261003.md`.
- Exact verified gameplay/closure SHA: `dbb823404afbe7c82811a3b7700eacc12dd8d265`.
- Final local evidence: `DONG_BO_VA_TEST_FEATURE.cmd dao-body` → **FEATURE FULL CLEAN + SCOPED CLOSURE: PASS**.
- Scoped backend result: **V140 BACKEND FEATURE DAO-BODY: 23/23 PASS**.
- Locked identity: **Chịu → Hóa → Phản**, optional **Huyết–Công**; sole short-cycle resource `Phản Thế` stored in `counterForce`.
- Historical Main-Body Huyết Khí combat authority remains retired.
- Tri Kỷ, Linh Thú, Pháp Bảo/Chí Bảo balance, Equipment balance, Alchemy balance, Economy and Reincarnation/global collection balance remain deferred and were not tuned for Body closure.
- Later docs/metadata commits do not replace the verified gameplay SHA above.
- Regression-only unless a proven Body regression or explicit user instruction reopens it.

### Ngũ Hành Equipment Retirement
- Record: `docs/runtime/NGU_HANH_EQUIPMENT_RETIREMENT_20260927.md`.
- Exact closure SHA: `39781155b11b1c48edce11fb141cd204a71df71c`.
- Do not restore equipment Gems/Sets/elemental-affix combat authority during Dao work.

## Dao Production Workflow V3 — ACTIVE / LOCKED

### Pháp Đạo — CLOSED / LOCKED
- User exact-SHA Windows acceptance: `d1573bdf046a734c7493a4a3f45aaedc5faf4805`.
- `V140 BACKEND FEATURE DAO-SPELL: 39/39 PASS`; `FEATURE FULL CLEAN + SCOPED CLOSURE: PASS`.
- Record: `docs/runtime/SPELL_DAO_PRODUCTION_CLOSURE_20261005.md`. Regression-only.

### Độc Đạo — CLOSED / LOCKED
- Feature: `dao-poison`; contract `docs/runtime/POISON_DAO_PRODUCTION_CONTRACT_20261005.md`.
- `closureReady:true`; all44prerequisites and identity-valid36-run bands PASS. Preparation: `docs/runtime/POISON_DAO_CLOSURE_PREPARATION_20261005.md`.
- User exact-SHA Windows acceptance: `f2da1808772ab2396f310d2082b0ff91fe55807f`; `V140 BACKEND FEATURE DAO-POISON: 44/44 PASS`; `FEATURE FULL CLEAN + SCOPED CLOSURE: PASS`.
- Record: `docs/runtime/POISON_DAO_PRODUCTION_CLOSURE_20261005.md`. Regression-only; later metadata commits do not replace the accepted gameplay SHA.

### Trận Đạo — CLOSED / LOCKED
- Feature: `dao-formation`; identity **BỐ → DƯỠNG ↔ HỘ → KÍCH**.
- Contract/reference/benchmark: `docs/runtime/FORMATION_DAO_*_20261005.*`.
- User exact-SHA Windows acceptance: `43f10efd1406ecde843808a4d8a8e5cc092097ba`.
- `V140 BACKEND FEATURE DAO-FORMATION: 47/47 PASS`; `FEATURE FULL CLEAN + SCOPED CLOSURE: PASS`.
- Record: `docs/runtime/FORMATION_DAO_PRODUCTION_CLOSURE_20261005.md`.
- Regression-only unless a proven Formation regression or explicit user instruction reopens it.

### Ngự Khí Đạo — CLOSED / LOCKED
- Feature: `dao-artifact`; identity **PHÂN → NGỰ → HỢP / THU**.
- Internal Khí Linh starts 1 / cap 3; one source-scaling authority; one bounded shared follow-up/root; Merge is real topology change; external Pháp Bảo/Chí Bảo collection authority remains separate.
- Contract/reference/benchmark: `docs/runtime/ARTIFACT_DAO_*_20261005.*`.
- User exact-SHA Windows acceptance: `43f10efd1406ecde843808a4d8a8e5cc092097ba`.
- `V140 BACKEND FEATURE DAO-ARTIFACT: 50/50 PASS`; `FEATURE FULL CLEAN + SCOPED CLOSURE: PASS`.
- Record: `docs/runtime/ARTIFACT_DAO_PRODUCTION_CLOSURE_20261005.md`.
- Regression-only unless a proven Artifact Dao regression or explicit user instruction reopens it.

### 8 Main Dao milestone — CLOSED / LOCKED
- Kiếm, Quyền, Thể, Thần Niệm, Pháp, Độc, Trận, Ngự Khí are all production-closed.
- Do not start Core Balance or auxiliary-system balance until explicitly opened.
- Current product priority is **Combat UI/UX V1**, presentation-only over locked gameplay authority.

- Feature manifests: `qa/runners/feature-closure-manifest.js`.
- Final feature closure: `DONG_BO_VA_TEST_FEATURE.cmd <feature-id>`.
- New/open Dao stays `closureReady:false` until correctness, parity, identity-valid benchmark evidence and required regressions are complete.
- Whole-game closure remains a separate audit; do not retune unrelated deferred systems just to make a scoped Dao green.

## Linh Căn authority — LIVE V145

Only Linh Căn V145 is current gameplay authority:
`Lv Linh Căn → Linh Tủy → mỗi 100 Lv Tiến Cấp → Điểm Căn Mạch + Căn Ngộ → Cực Căn → Vô Cực Căn / Chuyển`.

Locks:
- Linh Tủy from Hunt;
- Bản Nguyên Linh Căn used for Tiến Cấp;
- deterministic/pity sources, not roulette upgrading;
- V131/V132/V133 remain LEGACY / FROZEN COMPATIBILITY while save/regression dependencies remain.

Reincarnation carry patch: `e3a3e4f0391944597925a99ad94e178ce3288129`; `dist/core/life.js` deep-clones `spiritualRootV145` into the new life. Regression test: `qa/tests/v145-spiritual-root-reincarnation-test.js`.

## Luân Hồi terminology

- **Mệnh Lộ** = Tu Mệnh / Chiến Mệnh / Thể Mệnh / Tài Mệnh / Nhàn Mệnh.
- **Mệnh Thai** = new-life selection.
- **Mệnh Cách** = identity/property inside Mệnh Thai.
- **Linh Căn** = V145 permanent progression.
- Preserve current IDs/API/save keys when only display terminology changes.

## Repository cleanup rule

Delete only when there is no caller/save/regression dependency and a newer authority replaces the old one. Otherwise retain explicit LEGACY / FROZEN / COMPATIBILITY semantics. Do not delete tests merely because their filename contains `migration`; live manifests/contracts decide retention.

## Thần Niệm Dao — CLOSED / LOCKED

Feature id: `dao-mind`  
Feature manifest: **`closureReady:true`**  
Production contract: `docs/runtime/MIND_DAO_PRODUCTION_CONTRACT_20260929.md`  
Closure record: `docs/runtime/MIND_DAO_PRODUCTION_CLOSURE_20261004.md`

Verified production closure:
- exact gameplay/closure SHA: `d69b33c80b874fb28471855324afbdf95712b730`;
- `DONG_BO_VA_TEST_FEATURE.cmd dao-mind`: **FEATURE FULL CLEAN + SCOPED CLOSURE PASS**;
- scoped backend: **24/24 PASS**;
- strict browser smoke: **4/4 PASS**, runtime errors **0**;
- full-game backend/frontend closure remains a separate audit.

Locked identity: **ẤN → NHIỄU → ẢNH / KÍCH**.

Locked M5 tuning:
- Observe channel damage **1.10**;
- Burst sanitized snapshot multiplier **1.30**;
- Nhiễu Thần Chỉ direct damage **2.80**.

Accepted deterministic matrix:
- Bạo Ấn **1033.595 DPS / 100%**;
- Niệm Ảnh **940.190 / 90.96% / 15.23% echo**;
- Nhiễu Thức **782.540 / 75.71% / interference 19.565**;
- **36/36 identity-valid**.

Do not retune or reopen Mind unless there is a proven regression against the locked contract or the user explicitly reopens the scope. Later docs/metadata commits do not replace the verified gameplay SHA above.

## Full-game audit debt

Whole-game backend/frontend closure is separate from scoped Dao closure. Deferred/global balance debt must be classified rather than opportunistically patched. In particular, do not use full-game audit failures as permission to rebalance Tri Kỷ, Linh Thú, Artifact/Relic, Equipment, Alchemy, Economy, Reincarnation or Collection while closing an unrelated Dao.

## Current active product slice — Combat UI/UX V1

- Governance root: `GAME_MASTER_MAP.md`.
- Module owner: `docs/systems/combat-ui/MODULE.md`.
- Detailed execution plan: `docs/ui/COMBAT_UI_UX_V1_PLAN_20261005.md`.
- Current phase: **GCombat-0/C0B PASS; GCombat-1 PASS; GCombat-2 RUNTIME PASS — VISUAL CANDIDATE; GCombat-3 RUNTIME PASS — VISUAL CANDIDATE**. GCombat-4 has not been opened; Ngự Khí is the compact reference only.
- Ngự Khí combat animation narrow candidate (2026-10-06): source clips were processed into 1 Idle + 10 canonical skill SpriteFrames candidates; presentation routing commit `9e7fd49a7dc25fb481647186b4477df254965c25` consumes authoritative `skill.cast.start.skillId` and safely falls back when candidate resources are absent. Binary atlases are still external candidate intake pending installation/import. **STATIC CANDIDATE ONLY — no Windows Godot gate, runtime visual approval, approved-art promotion or GCombat-4 closure claimed.** Record: `docs/ui/GODOT_COMBAT_NGU_KHI_ANIMATION_CANDIDATE_20261006.md`.
- Windows runtime proof (2026-10-05): `KIEM_TRA_GAME.cmd` exit 0 at exact implementation SHA `6d0a3a5d460f1e957d5a893ec69b07e5469d39c6`; Godot 4.7.2, GdUnit 63/63, bridge/P2 smoke PASS, Stagehand Home 50/50 and Combat 27/27 PASS. Record: `docs/ui/GODOT_COMBAT_RUNTIME_GATE_20261005.md`.
- Latest production HUD/rail Windows proof (2026-10-05): clean implementation SHA `7e820641ff56d15d2d18439fb091e828ea167b58`; `KIEM_TRA_GAME.cmd` exit 0, GdUnit 66/66, bridge/P2 PASS, Home 50/50, Combat 27/27, Home capture 9/9 and actual Combat capture 35/35. Record: `docs/ui/GODOT_COMBAT_PRODUCTION_HUD_RAIL_GATE_20261005.md`. Later documentation commits do not replace this tested SHA.
- Actual canonical Combat prefight/playback captured at 390×844, with prefight captures at 360×800, 412×915 and 430×932: **VISUAL CANDIDATE — NOT APPROVED**. No approved baseline was created/refreshed. Cooldown/readiness/channel and CN timeline fields not exported by the current transport remain uninvented; see the proof record's limitations. Combat UI awaits user visual review before any closure or later presentation phase.
- Current screenshot pipeline proof: clean SHA `75f737adee63f400e8b1df7f856b6543f11755ce`, `KIEM_TRA_GAME.cmd` exit 0; GdUnit 68/68, bridge/P2 PASS, Home 50/50, Combat 28/28, Home capture 9/9, Combat capture 23/23 plus exported pixel validation PASS. Record: `docs/ui/GODOT_COMBAT_SCREENSHOT_PIPELINE_20261005.md`. Old sized-but-transparent captures are rejected; historical Stagehand PASS alone is not pixel evidence.
- Combat Asset Architecture **PASS** (2026-10-06): 28 canonical biome names → **8 master biome families** + generic fallback; zone is intensity metadata, primaryElement is info metadata, neither selects map assets. Six enemy archetypes + generic; 80 registry skill icon entries across 8 Dao. Resolver integrated through native placeholders. Exact clean runtime SHA `b1f0b3c678b49b413a5d80f480c5ad11e3f79928`; `KIEM_TRA_GAME.cmd` exit 0, GdUnit 76/76, targeted 18/18, Node mapping contract PASS, gameplay/RNG regression 6/6, bridge/P2/bounded, Home 50/50, Combat 28/28, Combat capture 23/23 + pixels PASS. Proof: `docs/ui/GODOT_COMBAT_BIOME_FAMILY_ARCHITECTURE_20261006.md`. **Background / Monster / Skill icon production art NOT STARTED; GCombat-4 NOT STARTED**.
- Combat Visual Metadata Contract **IMPLEMENTED / PASS**: clean implementation SHA `54b1a422691de2f337c650162fd5f0b935b0906b`; canonical currentMap environment + selected monster archetype flow through DTO/VM, legacy metadata stays unknown without save mutation. Prepatch/postpatch 480 generation cases and 12 V3 fights preserve exact gameplay outputs/RNG. `KIEM_TRA_GAME.cmd -SkipVisual` exit 0, GdUnit 70/70, bridge/P2/bounded PASS, Home 50/50, Combat 28/28. Proof: `docs/ui/GODOT_COMBAT_VISUAL_METADATA_CONTRACT_20261006.md`. No visual redesign or asset integration; **GCombat-4 NOT STARTED**.
- Latest visual shell proof: clean SHA `22eb0a785d4f77d0c3b67573ff844c841a6e06e8`, `KIEM_TRA_GAME.cmd` exit 0; GdUnit 68/68, bridge/P2/bounded smoke PASS, Home 50/50, Combat 28/28, Home capture 9/9 and Combat capture 23/23 plus both 390×844 PNG pixel checks PASS. Native layered battlefield, replaceable actor silhouettes, compact HUD/Tactical and engraved rail glyphs are presentation-only. Record: `docs/ui/GODOT_COMBAT_VISUAL_SHELL_20261005.md`. Unchanged rerun passed after one native-input capture timeout. **VISUAL CANDIDATE — NOT APPROVED; GCombat-4 NOT STARTED**.
- Normal visual workflow now exports only prefight/playback **390×844**. Responsive geometry still tests four sizes; 360×800 / 430×932 screenshots are milestone/major-layout diagnostics, and 412×915 PNG is not mandatory. No visual approval or GCombat-4 work was opened.
- Core Balance 8 Đạo: **DEFERRED** until the user explicitly opens it.
- Auxiliary-system rework/balance: **DEFERRED**.
- C0 audit: docs/ui/COMBAT_UI_C0_ARCHITECTURE_AUDIT_20261005.md; logical wireframe: docs/ui/COMBAT_UI_LAYOUT_WIREFRAME_V1_20261005.md.
- Combat UI must not reopen locked combat gameplay, damage, resource, outcome, save, or Dao authority.
- UI-visible closure still requires actual runtime evidence and explicit user visual approval.

## Godot / UI

- Ngự Khí persistent artifact actors (2026-10-07): exact runtime/test SHA `4f78097d0cb55a95a69040abbc8391475c0b2e90`, `KIEM_TRA_GAME.cmd` exit 0, GdUnit 92/92, bridge/P2/bounded PASS, Home 50/50, Combat 28/28, native captures 9/9 + 20/20 and pixels PASS; debug showcase 23/23. Three source actors and Great Artifact follow real resource/Merge projection; V3 painted overlays retired. V1 Idle + ten clips/registry retained, backend/gameplay/save/balance untouched. **VISUAL CANDIDATE — NOT APPROVED; no FULL CLEAN or Combat closure claim** (pre-existing candidate art/WIP preserved). Proof: `docs/ui/GODOT_COMBAT_NGU_KHI_PERSISTENT_ACTORS_20261007.md`.

- Godot target: 4.7.2 stable; primary viewport 390×844.
- Home = seated meditation; Character = standing.
- Godot remains presentation/client against locked JS gameplay authority unless a separate parity-proven port is opened.
- Godot executable work requires `KIEM_TRA_GAME.cmd`; UI-visible work requires actual runtime evidence and explicit user visual approval.

## Source-of-truth rule for the next chat

Do not reconstruct gameplay from older chat messages. Refresh `main`, read this checkpoint, then read the current workflow/spec and live source/tests. If `main` has advanced beyond any SHA recorded here, the newer `main` is authoritative.

## V2.0 owner lock (2026-11-29)
Read docs/design/PRODUCT_DESIGN_LOCK_V2_0.md as current product authority; supersedes conflicting earlier portrait, stage-first, art and single-target final-scope proposals. Direct ChatGPT only, no Codex. Landscape Isometric 2.5D, very large linked maps, simultaneous multi-monster combat, HD Pixel four directions, advanced auto, 24h offline, canonical JS + Godot, Windows/Android/Web targets. Prior portrait evidence is legacy; preserve gates and establish new landscape gates before V2 closure (1280x720 provisional). No native gameplay rewrite, no arbitrary formula/economy changes, preserve legacy saves and eight Dao identity. Detailed V2.1 options pending. W0 source/transport/migration audit next. No executable/runtime change implied.

## V2.1 owner lock (2026-11-29)
Read docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_1.md alongside PRODUCT_DESIGN_LOCK_V2_0.md. All 60 decisions approved. Multiple active Linh Thu/Tri Ky companions (47C) supersedes one-companion proposal; count/type allocation pending. Chunk loading, progression-based movement, discovered teleport, regional weather, bounded multi-target combat, coordinated AI, event-based offline, reduced parallel cultivation and platform adapters are locked. Next proposed parameters: docs/design/WORLD_SPATIAL_PARAMETERS_OPTIONS_V2_2.md (61–90 NOT approved). W0 audit then one playable large map. Preserve JS authority, eight Dao identity/formulas, saves, single-writer main, manual CI, owner approvals. Direct ChatGPT only; no Codex. No runtime change implied.

## V2.2 owner lock — 2026-11-29
Read docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_2.md and previous V2.0/V2.1 locks. 90 decisions approved: 512x512 reference, 32x32 chunks, 32 concurrent enemies, 80 visible actor benchmark, 4 active companions, 20Hz JS/10Hz snapshots, adaptive 30/60, 1280x720, 75% hunting cultivation, world clock 24:1, 120s loot, 10/30/60s common/enhanced/elite respawn, six archetypes, Windows first. Direct ChatGPT only. W0/W1 packet docs/design/WORLD_W0_W1_EXECUTION_PACKET_20261129.md now active; partial static audit only, W1 not started. Prior proposal V2.2 superseded, 1280x720 no longer provisional. Preserve legacy tests, JS authority, eight Dao formulas, saves and approval gates; do not infer unspecified balance values or measured performance. No Codex delegation.

## V2.3 native architecture — 2026-11-29
Read the V2.3 amendment at the end of docs/design/WORLD_SPATIAL_DESIGN_LOCK_V2_2.md first; it supersedes conflicting JS transport and no-native-port directions in previous locks, AGENTS and execution packet. Target Godot Native/GDScript with parity-proven migration; JS remains legacy live authority and reference until cutover. W0 native migration/asset audit and parity spike next, W1 not started. Reuse existing assets from current projects; no new artwork in this phase. No executable change or benchmark claim. Retain all unchanged V2.2 decisions and direct ChatGPT/no Codex.

## Batch A W0/W1 native candidate — 2026-11-29
Static implementation SHA `39da7f2fb972c7feb15cb3dc548769ab9fb37ff3`: native RNG/pure rule ports, JS oracle generator, isolated spatial movement/save candidate scene, existing character still reuse, partial TND/TMB asset inventory. See `docs/design/NATIVE_W0_W1_BATCH_A_STATUS_20261129.md`. W0/W1 remain incomplete; Godot not available in execution environment, all native runtime/parse/parity gates NOT RUN. Default main and legacy JS authority unchanged. No live combat/rewards or canonical save migration yet. Run `tools/native/TEST_NATIVE_W1.cmd` and `tools/native/RUN_NATIVE_W1.cmd` in a Godot-enabled environment; continue native combat/session settlement port with parity, external asset reuse and full spatial integration. Do not mark closed or ship this candidate as final.

## Batch A2 continuation — 2026-11-29
W1 candidate now creates/removes chunk nodes on chunk boundary, uses existing idle SpriteFrames when available, and extends W0 pure combat rules/oracle tests (five-stat scaling, cooldown, control contest/duration, crit, element damage/counter). No default-route or legacy gameplay change; no native validation or full combat parity claim. See native batch status. Continue real canonical combat port and asset integration.

## Batch A3 continuation — 2026-11-29
Added native spawn service and scene integration: canonical six archetype IDs, deterministic chunk spawn records, bounded actor count, AI chase/return/safe-area behavior, fixture-only respawn timer, existing asset resolver/debug fallback. No live combat or reward cutover. Native tests NOT RUN; current legacy route unchanged.

## Batch A4 continuation — 2026-11-30
Native W1 scene now has isolated basic-hit combat candidate (Linh Kình, HP, manual/auto, enemy counterattack, defeat/respawn and safe return); synthetic fixture stats, no canonical rewards or save. Actual legacy engine basic-hit oracle generator and comparator, TEST_NATIVE_COMBAT.cmd. Runtime/parity NOT RUN; W0/W1 not closed. Continue full Dao/runtime migration and actual compatible asset intake. Original main scene/JS authority unchanged.

## A0 owner-approved CI override — 2026-11-30
Native CI uses GitHub-hosted runners and path-filtered push/manual execution via `.github/workflows/native-ci.yml`. This supersedes manual-only/local-only restrictions for Native; old Web/JS self-hosted CI remains manual. Exact SHA, pinned engine checksum, import/parse/runtime/parity evidence, short artifact retention and separate candidate export remain mandatory. Do not publish or replace legacy main route automatically; no Codex, force push or fabricated PASS. Build artifacts are development candidates until runtime/visual approval. Fix CI failures and continue independent work. No indefinite unattended promise.

## A4.2 + A5 continuation — 2026-11-30
A0 run 46333050257 passed import, parsing, native parity and boot; visual step failed on ALSA audio (dummy fallback was flagged by strict log scan). A4.2 exports exact 8 Dao catalogs / 80 skill definitions from JS registry during CI, provides explicit neutral first-direct-hit preview using authored data where supported; not complete Dao skill execution or identity parity. A5 fetches pinned existing AS48 front frames (24, six clips, Git blob verification), builds SpriteFrames and routes idle/walk/attack in W1 candidate, no new art; approval and four-direction coverage pending. Fixed capture audio driver. Await exact new CI; no production cutover.

## A4.3 + A5.2 — 2026-11-30
Previous exact CI 46333428943 success including Windows/Web exports and runtime image. Added direct-packet skill selection across 8 Dao, all authored direct damage effects per action, per-skill cooldown, provisional opt-in 4-target radius test, auto approach, click target, HP bars and hit flash. No full skill/passive/DoT/resource/formation/artifact mechanics claim, no balance approval or canonical rewards. Asset lock extends AS48 to original 4-direction SpriteFrames plus 3 atlas sheets (24 directional clips/96 frames), runtime directional idle/walk/attack/cast/hit routing. Front/upstream anchors provisional; no new art. New exact CI pending. A5 monster/terrain/VFX intake pending, do not call full expansion closed.

## A4.4 + A5.3 — 2026-11-30
Prior CI 46333990165 passed import/parity/spatial/art smoke/boot/capture but failed export because raw upstream AS48 .tres was staged alongside rewritten resource; raw file now removed after validation. Added restricted main-Dao tier-0 transaction service: sword/fist gains/spends, spell non-channel wheel, poison basic target-bound stage, artifact deploy/merge, formation deploy, mind basic mark and body mitigation helper (not yet wired to live mitigation). Root commits guarded. Not full Dao parity; omitted passives, channels, followups, costs, ultimate, payoff and canonical rewards. Added pinned internal candidate source-A road/stone/vegetation/building and one baked generic monster animation pack, original rights unresolved; not authorized for distribution. Terrain uses textures on existing logical grid; generic monster visual is shared, not species-matched; no new art. Exact CI pending.

## A4.5 + A5.4 + A6 continuation — 2026-11-30
Prior CI 46335121171 PASS including both exports. Added isolated W1 journey ledger, ground loot 120s, pickup once, source V77 floor-1 base stone/core values, V140 first 9 Qi stage base cultivation with approved 75% hunting rate, minor stage advance only, no major gate. Per-kill conversion is a candidate adaptation of time-farm, not economy parity. Save schema2 persists position, tick, inventory, drops, cultivation, HP/CN, RNG, kill/death count, respawn timers and selected Dao; combat actions/DoTs/shields/Dao core and cooldowns reset on reload, no legacy migration. Extended effects with bounded DoT, heal, spirit restoration, one shield and source fixture skill cost; no full Dao/ultimate/channel/passive parity. Candidate source-A art unchanged, ground loot labels only, no additional VFX/monster pack yet. Added actual service integration test; exact CI pending. Legacy production route untouched.
## A7 playable candidate closure pass — 2026-11-30
A6 run 46336435210 failed one journey assertion (aggregate log only); added named diagnostics and normalized JSON int/float restoration, fixed mixed cultivation weighting. Added persistent manual target approach, safe recovery (reversible candidate rates), auto-hunt entry and return, explicit HP/CN/Tu Vi bars, pickup toggle, floating damage and 8 pinned existing qi impact SVG frames. CI adds actual scene capture at generated mob, no forced HP or fake kills, 160 fixed ticks/20fps video. Does not establish live FPS benchmark. No full Dao parity, old-save migration, canonical economy or six species art yet. New CI pending; no claim A7 closed. Old game unchanged.
## A8 parity pass — 2026-11-30
A7 exact CI 46337628794 PASS; capture log 160 ticks, 1 kill, 5 impacts, 1 pickup; 63 preview skills, not 80 fully ported. A8 corrects V1 mind basic mark divergence (V2 counter), adds tier-0 formation nurture/spend/wear/repair/refund and artifact recall/refund/command bonuses using source formulas; fixes effect bonus application beyond base coefficient. New oracle invokes actual JS formation/artifact transactions and compares Native states/bonus/refund. Candidate safe-village save restriction and skill cooldown persistence are reversible technical safety choices, not owner-approved final save rules. Full eight-Dao parity (passives, channels, follow-ups, ultimate, Mind echoes), canonical progression/economy/save migration, six distinct monsters and actual performance/visual acceptance remain open. New CI pending. No production cutover.
## Batch B1 — native action scheduler — 2026-11-30
A8 exact CI 46339956733 PASS. B1 adds shared fixed-tick cast/channel/recovery schedule, authored channel hit counts and per-tick spirit charge, cancellation without completion reward, root-level gauge gain/spend exported from skill-runtime-v117 (neutral/no modifiers), completed spell wheel and tier-0 Diễn Pháp snapshot/commit, formation channel completion. Existing partial effects remain candidate; poison insects intentionally excluded pending V2 epoch/first-hit special handling. Companion species registry exported read-only; no companion runtime or four-slot implementation. No full kernel/Dao parity, passive modifiers, skill geometry, canonical loadout/progression, companion combat or official save migration claim. Exact new CI pending, legacy route untouched.
## B2/B3/B4 combat mechanics pass — 2026-11-30
B1 exact CI 46341523011 PASS. Added neutral poise state (5s broken, 3s stable, 30% defense reduction, interrupt/redecision), tier-0 Body actual mitigation conversion, intentional cashout and immovable-channel DR; poison production target-bound stage, hit-conditional consume, bounded one packet per root and insects completion, snapshot power/live stage DoT. Exported source practice/growth modifiers for 6 milestone tiers per 80 skills; runtime applies selected milestone profile but player defaults tier 0; no XP progression or passive ownership/64 passive implementation. Not full parity: control chain, counter windows, body blood rush, other Dao and passive/mastery unique effects remain open. New exact CI pending, no production cutover.
## M01 screen-first pass — 2026-11-30
B2/B3/B4 exact run 46342095172 success. Owner requests each screen completed and real runtime screenshots; direct ChatGPT only, no Codex. Replaced visible debug panel with screen-edge HUD, live target/poise, minimap, 6 text skill slots Q/1–4/R (default candidate Sword), loadout overlay, cooldown/CN/gauge state, save/load and hunt controls; enlarged hero, terrain variation. No new art; individual skill icons not yet available, generic monster asset still shared. Capture script requests eight real runtime PNGs from normal combat with capture-only staging teleport; separate screenshot artifact. No fabricated screenshots, full M01 not closed until images inspected/owner approval. Companion and distinct monster art, true spatial skills, remaining combat parity and canonical progression remain open. Exact CI pending.
## M01-R2 art pass — 2026-11-30
R1 runtime screenshots inspected: white rectangle at village, tiled checkerboard, overflowing text skill hotbar, generic demon, repetitive trees. R2 switches to continuous world-space terrain shader, organic paths, 14 existing vegetation sources, border-matte repair for three existing building sprites (skip blank), native V138 skill icons copied from same repo (80+), compact HUD and icon-only key/cooldown hotbar, shorter outlined mob labels, stronger impacts and loot feedback. Source A rights remain unresolved. Generic enemy still not species-correct; no companion system. Ground shader is a provisional presentation choice, not final hand-painted terrain. Exact CI and 8 runtime screenshots required before aesthetic acceptance. No Codex, same main.