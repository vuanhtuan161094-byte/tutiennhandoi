---
name: tnd-asset-pipeline
description: Acquire, organize, validate and integrate art/audio with reproducible conversion and provenance.
---

# tnd-asset-pipeline

Read assets/_pipeline/ conventions and existing Godot registries/import metadata. Catalog source URL, source hash, rights/provenance, dimensions, role, candidate status and runtime path. Prefer approved art and licensed or owner-authorized sources; record uncertainty and do not import unknown-rights material into production. Preserve master files, stable canvas, foot anchor, alpha and atlas size; lazy load and deduplicate where compatible. Batch process only compatible assets; no destructive cleanup, no fabricated file references. Follow draft -> candidate -> approved -> integrated -> locked. Record missing asset IDs; unblock unrelated work.
