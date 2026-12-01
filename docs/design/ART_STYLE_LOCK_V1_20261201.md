# ART STYLE LOCK V1 — High-Fidelity 2D Pixel Fantasy
Date: 2026-12-01. Owner approved the style direction in conversation. This is a visual direction lock, not approval of every existing asset or a completed VFX. No gameplay, balance, save, engine or release authority changes.

## 1. Identity
Theme: cultivation / tu tiên fantasy. Visual language: high-fidelity 2D pixel fantasy, high-contrast pixel energy. Landscape isometric 2D combat presentation under the existing V2.x spatial design. Do not equate cultivation theme with mandatory historical Chinese ornamentation. Fantasy energy weapons may be stylized and supernatural. Do not default to antique gold/jade jian, historical ornament, muted haze, 3D-rendered pseudo-pixel assets or generic AI paintings.

## 2. Visual grammar
- Crisp pixel clusters, intentional silhouettes, readable negative space, selective highlights, strong dark/mid/light separation; detailed but not noisy.
- Weapons: attractive shape first, dark structure, chromatic edges, distinctive accents; no washed-out white blade. Small swords must remain identifiable at actual combat size; do not simply enlarge a tiny weak sprite into a hero asset.
- VFX: authored 2D sprite layers, energy arcs, directional trails, impact bursts, expanding shockwaves, brief residual fragments. Controlled emissive; white only at high-energy cores. Avoid opaque rectangles, clipping, excessive additive overdraw, fuzzy smoke and full-screen flashes.
- Use nearest sampling for intentional pixel art, consistent pixel density and stable pivots. Existing actor styles may need separate approved migration; no automatic rework.
- Combat actors: four directions, complete idle/walk/attack/cast/hit/downed frame animations; no rig, warped poses or cultivation portrait fallback. Cultivation/home character presentation remains separate; do not redesign that art implicitly.

## 3. Color system
Each element/skill may have a distinctive palette rather than one global gold/jade scheme. Examples (dark to highlight; not a lock on gameplay elements or skill taxonomy):
- Electric blue: #161C43 #4239BB #245CFA #00BAFF #50EFFF #E8FFFF.
- Crimson/magenta: #290F31 #74206E #C52961 #F74352 #FF83C8 #FFF2EF.
- Void violet: #190D32 #442477 #7625CF #A64CF5 #DA90FF #F8EAFF.
- Amber flame: #342019 #8F3816 #E76B19 #FFAD29 #FFE078 #FFF8D5.
- Emerald: #0E3027 #146343 #199B53 #40E67A #A6FFB8 #EDFFF0.
The blue reference sword supplied by owner is the current weapon-style benchmark: labs/ultimate-sword-pixel-r10/reference/blue_sword.png (extracted reference, internal candidate, provenance/rights not independently established). It is not a mandate to use one sword for all skills.

## 4. Production
Use existing project tools and specialists. Source and inspect individual professional pixel assets first; retain original frame metadata and alpha; normalize pivots, palette, scale and layers. Prefer Sprite2D / AnimatedSprite2D or authored flipbooks, GDScript for choreography, shaders only for controlled presentation. No ImageGen posters/spritesheets as substitutes for runtime results; no new tools for this slice. No procedural sword silhouette, no 3D asset conversion as default. Record source, revision and modifications; preserve licenses and approval lifecycle. Missing assets remain explicit, not silently replaced by incompatible art.
Study references for techniques only: Hyper Light Drifter (contrast), Dead Cells (slash timing), Blasphemous (pixel detailing), Wizard of Legend (spell readability), Katana ZERO (impact timing), Hades (layering; not a pixel-art style target).

## 5. Current scope and acceptance
Only Thiên Kiếm Quy Nhất (skill.v3.sword.ultimate) remains open for VFX production. Preserve its existing 0.70 s cast and gameplay events. Continue from exact SHA 63cf75258c4c4470e0b1495b8d2f32b9c05cf3ce; CI run 46581203859 is the prior evidence baseline (technical PASS, independent Lab, not live PvE acceptance). Do not expand to other skills until owner approves actual VFX. Verify original asset crops, silhouette at game scale, contrast on dark and mid-tone backgrounds, correct cast/contact/aftermath, readable actors, no clipping/overdraw, runtime video normal/slow. User approval of real runtime footage required. Target artistic quality high; numerical self-scores are diagnostic, not objective gates. No claim of completed art based on CI or concept images.
Current change only locks direction and updates agent routing on the existing Lab branch; no main merge or runtime edits.

## Scope amendment — 2026-12-01 (owner)
The latest owner direction limits the vibrant pixel style to weapons and VFX; do not impose a saturated pixel palette on world maps or automatically replace existing characters. Owner now requests several additional VFX; the three Sword V3 active candidates pierce/fan/array are open in the existing Lab. This supersedes the only-ultimate scope restriction above, not runtime approval or gameplay locks. See `labs/ultimate-sword-pixel-r10/SWORD_SKILLS_EXPANSION.md`.

## Owner visual approval — 2026-12-01
Owner explicitly accepted the WOW versions of Xuyên Vân Kiếm (pierce), Vạn Diệp Kiếm (fan), Huyền Kiếm Trận (array). Approved visual baseline: exact SHA 3dbf10421bed04e5c0f3119b901433ab1f1fe432, successful CI 46618452017, artifact 15470538830. Preserve this version and its earlier comparison SHA 8c33bb5de1e72270ccb8adf3903180f5baf1e272. Approval is for Lab visual presentation only, not gameplay integration or damage/mechanics changes. Production integration still requires runtime event wiring and verification. Do not automatically recolor or overwrite these approved variants. Dark sword is a hypothetical example under discussion, not a new gameplay skill authorization.

## VFX Studio v1 — continuous production (owner requested)
For all scoped skill VFX work read `tools/game-production/vfx-studio/README.md` and run `python tools/game-production/vfx-studio/studio.py list` before creating assets. Use shared presets and pinned source baker, preserve approved blue WOW and approved weapon references, compare exact runtime footage, register user approvals by SHA. Do not default to procedural geometric weapons/formation, posters, new tools or full rework. Art style lock is weapons/VFX only. R7 dark candidate is technical PASS, not owner art approval. Existing Lab branch scope, no main merge, no gameplay/save changes. This newer workflow supersedes obsolete one-ultimate-only scope or no-new-tool text for the explicitly authorized VFX Studio, not production gates.
