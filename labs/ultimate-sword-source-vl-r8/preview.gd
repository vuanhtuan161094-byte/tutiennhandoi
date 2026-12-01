extends Node2D
const CAST := 0.70
const TOTAL := 1.90
const CASTER := Vector2(640,328)
const FIELD := Vector2(530,356)
const ATLAS_CAST = preload("res://source/wd_150_jianchuixinghe_a.webp")
const ATLAS_HIT = preload("res://source/wd_150_jianchuixinghe_d.webp")
const BG = preload("res://game.png")
var cast_rects: Array = []
var hit_rects: Array = []
var minor: Array[Sprite2D] = []
var aura: Sprite2D
var hero: Sprite2D
var hit: Sprite2D
var clock := 0.0
var rate := 1.0
var blend: CanvasItemMaterial

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "slow":
			rate = 0.4
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://source/vfx_manifest.json"))
	cast_rects = data["effects"]["sword_cast"]["rects"]
	hit_rects = data["effects"]["sword_hit"]["rects"]
	assert(cast_rects.size() == 36*6 and hit_rects.size() == 21*6)
	var bg := Sprite2D.new()
	bg.texture = BG
	bg.centered = false
	bg.scale = Vector2(1280,720)/BG.get_size()
	bg.z_index = -10
	add_child(bg)
	blend = CanvasItemMaterial.new()
	blend.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	aura = make_sprite(ATLAS_CAST,1)
	for i in range(5):
		minor.append(make_sprite(ATLAS_CAST,2))
	hero = make_sprite(ATLAS_CAST,3)
	hit = make_sprite(ATLAS_HIT,4)
	render_at(0.0)

func make_sprite(tex: Texture2D, layer: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.material = blend
	s.centered = false
	s.region_enabled = true
	s.region_filter_clip_enabled = true
	s.z_index = layer
	s.visible = false
	add_child(s)
	return s

# Each authored source rect includes its original pivot; no uniformly sliced cells.
func frame(s: Sprite2D, rects: Array, i: int, at: Vector2, size: float, alpha: float, rot: float = 0.0) -> void:
	s.visible = alpha > 0.005 and i >= 0 and i*6+5 < rects.size()
	if not s.visible:
		return
	var k := i*6
	s.region_rect = Rect2(float(rects[k]),float(rects[k+1]),float(rects[k+2]),float(rects[k+3]))
	s.offset = -Vector2(float(rects[k+4]),float(rects[k+5]))
	s.position = at
	s.scale = Vector2.ONE*size
	s.rotation = rot
	s.modulate = Color(1,1,1,alpha)

# Source crop: luminous blade from an original VL frame, not new geometric art.
func blade(s: Sprite2D, at: Vector2, size: float, rot: float, alpha: float) -> void:
	s.visible = alpha > 0.005
	s.region_rect = Rect2(1201,15,30,120)
	s.offset = Vector2(-15,-60)
	s.position = at
	s.scale = Vector2.ONE*size
	s.rotation = rot
	s.modulate = Color(1,1,1,alpha)

func render_at(t: float) -> void:
	var p := clampf(t/CAST,0.0,1.0)
	var fade := 1.0-smoothstep(0.06,0.30,t-CAST)
	var aura_alpha := smoothstep(0.0,0.13,p)*(1.0-smoothstep(0.48,0.76,p))
	frame(aura,cast_rects,clampi(int(p*30.0),0,29),CASTER+Vector2(0,28),0.55,aura_alpha*0.85)
	var summon := smoothstep(0.08,0.28,p)
	var gather := smoothstep(0.35,0.69,p)
	var small_alpha := summon*(1.0-smoothstep(0.55,0.73,p))
	var focus := FIELD+Vector2(0,-155)
	for i in range(minor.size()):
		var a := TAU*float(i)/float(minor.size())+p*2.0
		var start := CASTER+Vector2(cos(a)*58,sin(a)*22-23)
		var end := focus+Vector2(cos(a)*25,sin(a)*12)
		blade(minor[i],start.lerp(end,gather),0.43,a*0.55,small_alpha)
	var form := smoothstep(0.55,0.76,p)
	var fall := pow(clampf((p-0.76)/0.24,0.0,1.0),2.0)
	# Original blade points upward. Rotate to point down for the strike.
	blade(hero,FIELD+Vector2(0,-70-95*(1.0-fall)),1.20,PI,form*fade)
	var hit_age := t-CAST
	frame(hit,hit_rects,int(floor(hit_age/0.030)),FIELD+Vector2(0,10),1.65,1.0 if hit_age>=0.0 else 0.0)

func _process(delta: float) -> void:
	clock += delta*rate
	render_at(fmod(clock,TOTAL))
