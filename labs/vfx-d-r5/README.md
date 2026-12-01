# D-R5 — isolated source material lab
Implementation candidate, NOT visual acceptance. No gameplay integration. Source textures from pinned Effekseer CC0 source; no prior AI sprite or R4 renderer. FBX meshes retained as .source reference (not imported). Test is textured sword-energy sweep, not a physical jian or full sword array. Dark/mid/bright diagnostic contrast backgrounds, not final scenery.
Run: godot --path labs/vfx-d-r5
Capture: godot --path labs/vfx-d-r5 --write-movie /absolute/path/r5.avi --fixed-fps 60 --quit-after 192 -- dark
Change trailing dark to mid or bright. Movie writer needs graphics context, e.g. Xvfb+Mesa.
Source: https://github.com/effekseer/EffectMaterials/tree/8bf8edfedb51ac09af3d4cf788cb81746ea75a82
Source blobs verified by Git SHA equality. Source textures remain unmodified. Material shaders map masks to color and sweep UV. No geometric sword art is drawn.
No acceptance until rendered footage reviewed. Main remains unchanged.
