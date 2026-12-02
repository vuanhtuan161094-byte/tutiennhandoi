---
name: tnd-vfx-art
description: Produce cultivation skill VFX with source-first masters and unified Studio.
---
# Active VFX workflow
Read root AGENTS.md, current native/gameplay authority, docs/design/ART_STYLE_LOCK_V1_20261201.md for style, and tools/game-production/vfx-studio/PRODUCTION_CONTRACT.md for production. The latter replaces conflicting historical VFX procedural instructions; unchanged gameplay/release constraints remain.
Run production.py list/check before work. Use cultivation-motifs.json and actual skill events. Select existing approved assets, pinned source effects or reviewed source-first artwork; ImageGen isolated masters only when authorized. Never automatically generate geometric anatomy, ornate artifacts or fallback when source is blocked. Import and inspect at native size before baking. Use one explicit queue job or manual unified workflow, do not rerun old experiments. Godot native frame-by-frame, 1280x720, no rig. Preserve existing actor/world, approved sword and golden body. No Codex Cloud, no gameplay/save changes, no main merge. Review actual footage, register exact SHA/run/artifact and scope; no CI-only art approval. 
