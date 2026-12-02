# VFX Studio — unified source-first production
Read [PRODUCTION_CONTRACT.md](PRODUCTION_CONTRACT.md) first. One entrypoint, one job manifest, one active render workflow. Existing low-level source baker and batch cache retained; old R1–R3 experiments are history in git, not current production instructions.
- production.py check/list/prepare/render: active route.
- production.json: scene, preset, master policy, status, event and capture contracts.
- queue.json: explicit requested single render.
- import_master.py: source art normalization and anchor metadata.
- studio.py / batch.py / bake.mjs: pinned Pixelfx atlas processing.
- registry.json: owner feedback, separate from technical evidence.
- cultivation-motifs.json: visual inspiration, not gameplay.
- SOURCE_FIRST_MASTER.md: source criteria; PRODUCTION_CONTRACT.md is operational authority.
- master.py: rejected historic procedural approach, not production.
Approved blue sword assets untouched; legacy benchmark routes manual. No production integration or main merge. No rig, no AI video substitutes.
