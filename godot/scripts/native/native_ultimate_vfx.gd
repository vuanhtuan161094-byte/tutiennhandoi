extends Node2D
## R9 whole authored frames. No cutout swords, no gameplay authority.
const ROOT="res://art/candidate/vfx/shared_2d/"
const CAST = preload(ROOT+"wd_150_jianchuixinghe_a.webp")
const HIT = preload(ROOT+"wd_150_jianchuixinghe_d.webp")
const SEAL = preload(ROOT+"tx_magiccircle01_512.png")
var action_root: int = -1
var cast_tick := 0.0
var resolve_tick := 1.0
var cast_progress := 0.0
var resolved := false
var cancelling := false
var age := 0.0
var cloud: Sprite2D
var seal: Sprite2D
# No standalone blade in source whole-frame VFX; telemetry reports absent.
var hero_sword: Sprite2D
var wave: Sprite2D
var cast_rects: Array
var hit_rects: Array
var active_hits: Array[Sprite2D] = []
var hit_ages: Array[float] = []

func make_sprite(tex: Texture2D,layer: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.region_enabled = true
	s.region_filter_clip_enabled = true
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.material = mat
	s.z_index = layer
	s.z_as_relative = false
	s.modulate.a = 0.0
	add_child(s)
	return s

func frame(s: Sprite2D,rects: Array,i: int,at: Vector2,scale_value: float,alpha: float) -> void:
	if i<0 or i*6+5>=rects.size():
		s.modulate.a=0.0
		return
	var k := i*6
	s.region_rect=Rect2(float(rects[k]),float(rects[k+1]),float(rects[k+2]),float(rects[k+3]))
	s.offset=-Vector2(float(rects[k+4]),float(rects[k+5]))
	s.position=at
	s.scale=Vector2.ONE*scale_value
	s.modulate.a=alpha

func begin(root_id: int,_from: Vector2,center: Vector2,start_tick: int,end_tick: int) -> void:
	action_root=root_id
	cast_tick=float(start_tick)
	resolve_tick=float(maxi(start_tick+1,end_tick))
	top_level=true
	position=center
	var m: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"vfx_manifest.json"))
	cast_rects=m["effects"]["sword_cast"]["rects"]
	hit_rects=m["effects"]["sword_hit"]["rects"]
	cloud=make_sprite(CAST,2)
	wave=make_sprite(HIT,4)
	seal=make_sprite(SEAL,1)
	seal.region_rect=Rect2(Vector2.ZERO,SEAL.get_size())
	seal.offset=-SEAL.get_size()/2.0
	seal.scale=Vector2(0.36,0.18)
	frame(cloud,cast_rects,0,Vector2.ZERO,0.85,0.0)

func update_cast(root_id: int,tick: float,_from: Vector2,center: Vector2) -> void:
	if root_id!=action_root or resolved or cancelling:
		return
	position=center
	cast_progress=clampf((tick-cast_tick)/maxf(1.0,resolve_tick-cast_tick),0.0,1.0)
	frame(cloud,cast_rects,clampi(int(cast_progress*30.0),0,29),Vector2.ZERO,0.85,0.72)
	seal.modulate.a=smoothstep(0.1,0.5,cast_progress)*0.30

func resolve(root_id: int,center: Vector2) -> void:
	if root_id!=action_root or resolved or cancelling:
		return
	resolved=true
	cast_progress=1.0
	position=center
	age=0.0
	frame(wave,hit_rects,0,Vector2.ZERO,1.25,0.82)

func hit(root_id: int,target_position: Vector2,damage: float) -> void:
	if root_id==action_root and resolved and not cancelling and damage>0.0:
		preview_hit(target_position)

func preview_hit(target_position: Vector2) -> void:
	# Center already has the main hit sequence; avoid double drawing.
	if target_position.distance_to(position)<12.0:
		return
	var s:=make_sprite(HIT,4)
	s.position=target_position-position
	active_hits.append(s)
	hit_ages.append(0.0)
	frame(s,hit_rects,0,s.position,0.68,0.58)

func cancel(root_id: int) -> void:
	if root_id==action_root and not resolved:
		cancelling=true
		age=0.0

func set_preview_layer(layer: String,enabled: bool) -> void:
	match layer:
		"ground":
			seal.visible=enabled
			wave.visible=enabled
		"atmosphere","swords":
			cloud.visible=enabled
		"hit":
			for s in active_hits:
				s.visible=enabled

func _process(delta: float) -> void:
	if cancelling:
		age+=delta
		cloud.modulate.a*=maxf(0.0,1.0-delta*9.0)
		seal.modulate.a*=maxf(0.0,1.0-delta*9.0)
		if age>=0.18:
			queue_free()
		return
	if not resolved:
		return
	age+=delta
	frame(cloud,cast_rects,30+int(age/0.03),Vector2.ZERO,0.85,0.72)
	frame(wave,hit_rects,int(age/0.03),Vector2.ZERO,1.25,0.82)
	seal.modulate.a=0.30*(1.0-smoothstep(0.0,0.55,age))
	for i in range(active_hits.size()-1,-1,-1):
		hit_ages[i]+=delta
		var s:=active_hits[i]
		frame(s,hit_rects,int(hit_ages[i]/0.03),s.position,0.68,0.58)
		if hit_ages[i]>=0.63:
			s.queue_free()
			active_hits.remove_at(i)
			hit_ages.remove_at(i)
	if age>=1.20:
		queue_free()
