# Kiếm Đạo V3 — audit 2026-11-30 (E1.1)
Baseline c74459a0f4dda50d0ca3b9b1b8cef155936ded68; original locked V2 reference: docs/runtime/SWORD_DAO_REFERENCE_SPEC_V1_20260929.md. Owner requested V3 redesign with high-quality individually distinct skills, not deletion of legacy backend. Retain V2 as comparison and rollback. Do not declare visual acceptance on CI.
## Findings
- V2: 10 active/basic/ultimate skills, 8 passives, five mastery milestones per skill, three build archetypes, Khí→Ý→Trảm. Native E1 implements six spatial skills and two provisional manual variants but no full mastery/passive/affix progression, one six-point fuel resource called Kiếm Ý, no longer-term Intent. V2 depth must not be lost.
- E1 auto chooses spenders as soon as available, may starve ultimate. Manual input may be replaced by auto; array was attached to a primary target; blocked dash could still deal distant contact damage; misses could generate gauge. In this change fix these mechanisms, retain legacy branch behaviour. V3-only candidate spirit recovery 2/s during hunt (historical benchmark), provisional.
- Current six VFX map to old slash presets plus generic impact. Not six bespoke effects. No V3 character/sprite production yet. CI does not verify visual quality; focused E1 test did not cover full cast/animation/skill use.
## Six-skill production direction (design targets, not all implemented)
| Skill | Gameplay identity | Premium VFX contract |
|---|---|---|
| Thanh Phong | quick generator; mastery adds bounded alternating follow-up | fast clean short arc following blade direction; tiny contact flash |
| Xuyên Vân | piercing line, reserve and consume short-cycle fuel; narrow actual width | compress light into blade then sharp long projectile, separate contact per actual hit |
| Vạn Diệp | cone multi-target generator; gain once/root, not per enemy | distinct fan of individual sword shadows and precise staggered contacts |
| Lưu Quang Thân Pháp | movement + contact only on reaching enemy; possible later defensive window | clear starting pose, afterimages along actual traversed path, arrival slash; no teleport through obstacles |
| Huyền Kiếm Trận | fixed location three-wave field, continue after primary dies, interrupt if caster moves | ground seal behind actors; blades form and descend exactly on scheduled waves; finite fade |
| Thiên Kiếm Quy Nhất | reserved-resource climax, AoE, long CD | distinct windup, converging swords, one decisive large strike on resolve; no all-screen spam |
## Restore depth from V2 in future V3 skills
V2 roles: Thanh Minh generator; Lưu Quang adaptive fast slash; Tàng Phong charge generator; Phá Vọng break/setup; Liên Kiếm real multi-hit; Hồi Phong reactive counter; Đoạn Cương heavy break; Quyết Sinh conditional finisher; Vạn Kiếm sustained sword rain; Đoạn Thiên ultimate. Preserve distinct roles as learnable variants when they have actual geometry/events and approved visual identity. V3 six slots stay at one basic + four selectable + one ultimate; expand learnable catalog after benchmark. No automatic new stat or balance authority. Long-term Khí/Ý separation, conditional affixes, mastery and save require explicit implemented transactions, not renamed bars.
## Evidence gate
Per skill require actual input/auto, resource/cooldown, targeting and hit/whiff, action pose, VFX cast/travel/impact and visual screenshot/video. Inspect single target, multi-target, blocked path, target death and resource starvation. One integrated browser capture batch. E1.1 tests cover selected logic, not all six end-to-end. No public Pages update until candidate is reviewed.
