extends Node2D
## Candidate Ink & Jade presentation only. Combat keeps all authority over hit, resolve and cancellation.
const ROOT="res://art/candidate/vfx/ultimate_sword_r2/"
const JADE_JIAN=preload(ROOT+"hero_jian.png")
const MINI_JIAN=preload(ROOT+"minor_jian.png")
const SEAL=preload(ROOT+"ground_seal.png")
const FRACTURE_FRAMES=[
	preload(ROOT+"impact_frames/impact_00.png"),preload(ROOT+"impact_frames/impact_01.png"),
	preload(ROOT+"impact_frames/impact_02.png"),preload(ROOT+"impact_frames/impact_03.png")]
const SHOCKWAVE_FRAMES=[
	preload(ROOT+"shockwave_frames/shockwave_00.png"),preload(ROOT+"shockwave_frames/shockwave_01.png"),
	preload(ROOT+"shockwave_frames/shockwave_02.png"),preload(ROOT+"shockwave_frames/shockwave_03.png"),
	preload(ROOT+"shockwave_frames/shockwave_04.png"),preload(ROOT+"shockwave_frames/shockwave_05.png"),
	preload(ROOT+"shockwave_frames/shockwave_06.png")]
const INK_FRAMES=[
	preload(ROOT+"ink_frames/ink_00.png"),preload(ROOT+"ink_frames/ink_01.png"),
	preload(ROOT+"ink_frames/ink_02.png"),preload(ROOT+"ink_frames/ink_03.png"),
	preload(ROOT+"ink_frames/ink_04.png"),preload(ROOT+"ink_frames/ink_05.png"),
	preload(ROOT+"ink_frames/ink_06.png"),preload(ROOT+"ink_frames/ink_07.png"),
	preload(ROOT+"ink_frames/ink_08.png"),preload(ROOT+"ink_frames/ink_09.png"),
	preload(ROOT+"ink_frames/ink_10.png"),preload(ROOT+"ink_frames/ink_11.png"),
	preload(ROOT+"ink_frames/ink_12.png"),preload(ROOT+"ink_frames/ink_13.png"),
	preload(ROOT+"ink_frames/ink_14.png"),preload(ROOT+"ink_frames/ink_15.png")]
const INK=Color("#172923")
const MIST=Color("#3B6057")
const JADE=Color("#9BCFBC")
const WHITE_JADE=Color("#D8EDE2")
const HIGHLIGHT=Color("#F4F3E8")
const MINOR_COUNT=5
# hero_jian.png uses a 256×768 centered pivot; its authored tip is 379px below center.
const HERO_TIP_FROM_CENTER_Y=379.0
const IMPACT_FRAME_SECONDS=1.0/24.0
var action_root: int=-1
var cast_tick: float=0.0
var resolve_tick: float=1.0
var cast_progress: float=0.0
var age: float=0.0
var frame_clock: float=0.0
var ink_frame: int=0
var field: Vector2=Vector2.ZERO
var caster: Vector2=Vector2.ZERO
var resolved: bool=false
var cancelling: bool=false
var seal: Sprite2D
var cloud: Sprite2D
var hero_sword: Sprite2D
var minor_swords: Array[Sprite2D]=[]
var trails: Array[Line2D]=[]
var trail_points: Array[Array]=[]
var wave: Sprite2D
var descending_ink: Line2D
var descending_jade: Line2D
var impact_core: Polygon2D
var fractures: Sprite2D
var hit_flashes: Array[Polygon2D]=[]
var hit_flash_ages: Array[float]=[]

func _sprite(texture: Texture2D, layer: int, tint: Color=Color.WHITE) -> Sprite2D:
	var s:=Sprite2D.new()
	s.texture=texture
	s.z_index=layer
	# VFX layers use explicit world depth bands. The root is top-level, so each
	# child must retain its authored canvas z instead of inheriting a sort group.
	s.z_as_relative=false
	s.modulate=tint
	add_child(s)
	return s

func _make_line(layer: int, color: Color, width: float) -> Line2D:
	var line:=Line2D.new()
	line.z_index=layer
	line.z_as_relative=false
	line.width=width
	line.default_color=color
	line.antialiased=true
	add_child(line)
	return line

func begin(root_id: int, from: Vector2, center: Vector2, start_tick: int, end_tick: int) -> void:
	action_root=root_id
	caster=from
	field=center
	top_level=true
	position=field
	y_sort_enabled=false
	cast_tick=float(start_tick)
	resolve_tick=float(maxi(start_tick+1,end_tick))
	seal=_sprite(SEAL,1,Color(1,1,1,0.0))
	seal.position=Vector2.ZERO
	seal.scale=Vector2(0.58,0.29)
	cloud=_sprite(INK_FRAMES[0],2,Color(1,1,1,0.0))
	cloud.scale=Vector2(0.47,0.47)
	cloud.position=Vector2(0,-28)
	for i in range(MINOR_COUNT):
		var s:=_sprite(MINI_JIAN,3,Color(1,1,1,0.0))
		s.scale=Vector2(0.31,0.31)
		minor_swords.append(s)
		trails.append(_make_line(2,Color(0.36,0.57,0.49,0.0),3.0))
		trail_points.append([])
	hero_sword=_sprite(JADE_JIAN,4,Color(1,1,1,0.0))
	hero_sword.scale=Vector2(0.27,0.27)
	hero_sword.rotation=0.0
	descending_ink=_make_line(2,Color(0.09,0.16,0.13,0.0),9.0)
	descending_jade=_make_line(3,Color(0.36,0.57,0.49,0.0),4.0)
	wave=_sprite(SHOCKWAVE_FRAMES[0],3,Color(1,1,1,0.0))
	wave.position=Vector2.ZERO
	wave.scale=Vector2(0.60,0.60)
	fractures=_sprite(FRACTURE_FRAMES[0],3,Color(1,1,1,0.0))
	fractures.scale=Vector2(0.62,0.62)

func update_cast(root_id: int, tick: float, from: Vector2, center: Vector2) -> void:
	if action_root!=root_id or resolved or cancelling:
		return
	caster=from
	field=center
	position=field
	cast_progress=clampf((tick-cast_tick)/maxf(1.0,resolve_tick-cast_tick),0.0,1.0)
	var p:=cast_progress
	seal.position=Vector2.ZERO
	seal.modulate.a=0.12+0.57*smoothstep(0.0,0.55,p)
	cloud.position=Vector2(0,-24)
	cloud.scale=Vector2(0.44,0.30)
	cloud.modulate=Color(1,1,1,lerpf(0.10,0.34,smoothstep(0.02,0.55,p)))
	var gather=field+Vector2(0,-196)
	var phase2:=smoothstep(0.15,0.46,p)
	var phase3:=smoothstep(0.45,0.65,p)
	for i in range(MINOR_COUNT):
		var q:=float(i)/float(MINOR_COUNT)
		var angle:=TAU*q+0.6
		var start=caster+Vector2(cos(angle)*34.0,sin(angle)*17.0-28.0)
		var end=field+Vector2(cos(angle+q*0.55)*76.0,sin(angle)*34.0-172.0)
		var ctrl1=caster+Vector2(cos(angle+1.0)*120.0,sin(angle)*44.0-124.0)
		var ctrl2=field+Vector2(cos(angle-0.7)*154.0,sin(angle)*52.0-116.0)
		var moving=_bezier(start,ctrl1,ctrl2,end,phase2)
		var target=_bezier(end,gather+Vector2(cos(angle)*90.0,sin(angle)*36.0),gather+Vector2(cos(angle+1.2)*42.0,sin(angle+1.2)*25.0),gather+Vector2(cos(angle)*18.0,sin(angle)*9.0),phase3)
		var pos=moving.lerp(target,phase3)
		var tangent=_bezier(start,ctrl1,ctrl2,end,minf(1.0,phase2+0.025))-moving
		var s=minor_swords[i]
		s.position=pos-position
		s.rotation=tangent.angle()+PI*0.5
		s.modulate.a=clampf(smoothstep(0.02,0.13,p)*(1.0-smoothstep(0.54,0.66,p)),0.0,0.83)
		_update_trail(i,pos,s.modulate.a)
	var form=smoothstep(0.57,0.68,p)
	var tip_offset=HERO_TIP_FROM_CENTER_Y*hero_sword.scale.y
	var fall=smoothstep(0.65,1.0,p)
	# Keep the full silhouette in frame and land its authored tip exactly on the live resolve center.
	hero_sword.position=Vector2(0,-tip_offset-72.0*(1.0-fall))
	hero_sword.modulate=Color(1,1,1,form)
	hero_sword.rotation=sin(p*PI)*0.035
	var tip:=hero_sword.position+Vector2(0,tip_offset)
	var streak=smoothstep(0.62,0.84,p)*(1.0-smoothstep(0.94,1.0,p))
	for line in [descending_ink,descending_jade]:
		line.clear_points()
		line.add_point(Vector2(0,-365))
		line.add_point(Vector2(-5,-252))
		line.add_point(tip-Vector2(0,18))
	descending_ink.width=lerpf(12.0,7.0,fall)
	descending_ink.default_color=Color(0.09,0.16,0.13,streak*0.68)
	descending_jade.width=lerpf(5.0,2.5,fall)
	descending_jade.default_color=Color(0.36,0.57,0.49,streak*0.70)
	seal.modulate.a*=1.0-0.25*phase3

func _bezier(a: Vector2,b: Vector2,c: Vector2,d: Vector2,t: float) -> Vector2:
	var u:=1.0-t
	return a*(u*u*u)+b*(3.0*u*u*t)+c*(3.0*u*t*t)+d*(t*t*t)

func _update_trail(i: int, pos: Vector2, opacity: float) -> void:
	var line=trails[i]
	var points: Array=trail_points[i]
	points.append(pos)
	if points.size()>6:
		points.pop_front()
	line.clear_points()
	for p in points:
		line.add_point(p-position)
	line.default_color=Color(0.30,0.52,0.43,opacity*0.64)
	line.width=lerpf(1.2,4.2,opacity)

func _update_flipbook(delta: float) -> void:
	frame_clock+=delta
	while frame_clock>=1.0/16.0:
		frame_clock-=1.0/16.0
		ink_frame=(ink_frame+1)%INK_FRAMES.size()
	if is_instance_valid(cloud):
		cloud.texture=INK_FRAMES[ink_frame]

func resolve(root_id: int, center: Vector2) -> void:
	if action_root!=root_id or resolved or cancelling:
		return
	resolved=true
	age=0.0
	cast_progress=1.0
	field=center
	position=field
	hero_sword.modulate=Color.WHITE
	seal.position=Vector2.ZERO
	seal.modulate.a=0.78
	cloud.position=Vector2(0,-24)
	cloud.scale=Vector2(0.78,0.46)
	cloud.modulate=Color(1,1,1,0.76)
	wave.texture=SHOCKWAVE_FRAMES[0]
	wave.position=Vector2.ZERO
	wave.scale=Vector2(0.60,0.60)
	wave.modulate=Color.WHITE
	fractures.texture=FRACTURE_FRAMES[0]
	fractures.position=Vector2.ZERO
	fractures.modulate=Color.WHITE
	impact_core=Polygon2D.new()
	impact_core.z_index=5
	impact_core.z_as_relative=false
	impact_core.color=Color("#D8EDE2")
	impact_core.polygon=PackedVector2Array([Vector2(0,-14),Vector2(3,-4),Vector2(10,0),Vector2(3,3),Vector2(0,13),Vector2(-3,3),Vector2(-9,0),Vector2(-3,-4)])
	add_child(impact_core)

func hit(root_id: int, target_position: Vector2, damage: float) -> void:
	if action_root!=root_id or not resolved or cancelling or damage<=0.0:
		return
	_spawn_hit_flash(target_position)

func preview_hit(target_position: Vector2) -> void:
	# Isolated presentation sample: this does not emit or alter gameplay damage.
	_spawn_hit_flash(target_position)

func _spawn_hit_flash(target_position: Vector2) -> void:
	var flash:=Polygon2D.new()
	flash.z_index=5
	flash.z_as_relative=false
	flash.color=HIGHLIGHT
	flash.polygon=PackedVector2Array([Vector2(0,-13),Vector2(5,-4),Vector2(0,5),Vector2(-5,-4)])
	flash.position=target_position+Vector2(0,-38)-position
	add_child(flash)
	hit_flashes.append(flash)
	hit_flash_ages.append(0.0)

func cancel(root_id: int) -> void:
	if action_root!=root_id or resolved or cancelling:
		return
	cancelling=true
	age=0.0

func set_preview_layer(layer: String, enabled: bool) -> void:
	# Used only by the isolated test lab; gameplay never changes these layers.
	match layer:
		"ground":
			if is_instance_valid(seal): seal.visible=enabled
			if is_instance_valid(wave): wave.visible=enabled
			if is_instance_valid(impact_core): impact_core.visible=enabled
			if is_instance_valid(fractures): fractures.visible=enabled
		"atmosphere":
			if is_instance_valid(cloud): cloud.visible=enabled
		"swords":
			if is_instance_valid(hero_sword): hero_sword.visible=enabled
			for sword in minor_swords: sword.visible=enabled
		"trails":
			if is_instance_valid(descending_ink): descending_ink.visible=enabled
			if is_instance_valid(descending_jade): descending_jade.visible=enabled
			for line in trails: line.visible=enabled
		"hit":
			for flash in hit_flashes:
				if is_instance_valid(flash): flash.visible=enabled

func _process(delta: float) -> void:
	if cancelling:
		age+=delta
		var fade=clampf(1.0-age/0.18,0.0,1.0)
		seal.modulate.a=fade*0.2
		cloud.modulate.a*=fade
		for s in minor_swords: s.modulate.a*=fade
		for line in trails:
			var trail_color: Color=line.default_color
			trail_color.a*=fade
			line.default_color=trail_color
		descending_ink.default_color.a*=fade
		descending_jade.default_color.a*=fade
		hero_sword.modulate.a*=fade
		if age>=0.18: queue_free()
		return
	if not resolved:
		_update_flipbook(delta)
		return
	age+=delta
	_update_flipbook(delta)
	var fade=1.0-smoothstep(0.35,1.20,age)
	cloud.modulate.a=0.76*fade
	cloud.scale=Vector2(0.78,0.46)
	seal.modulate.a=0.78*fade
	descending_ink.default_color.a=0.0
	descending_jade.default_color.a=0.0
	var shock_index=clampi(int(floor(age/(1.0/24.0))),0,SHOCKWAVE_FRAMES.size()-1)
	wave.texture=SHOCKWAVE_FRAMES[shock_index]
	wave.modulate.a=1.0-smoothstep(0.11,0.30,age)
	var impact_frame=clampi(int(floor(age/IMPACT_FRAME_SECONDS)),0,FRACTURE_FRAMES.size()-1)
	fractures.texture=FRACTURE_FRAMES[impact_frame]
	fractures.modulate.a=1.0-smoothstep(0.20,0.58,age)
	if is_instance_valid(impact_core):
		var core_progress=clampf(age/0.16,0.0,1.0)
		impact_core.scale=Vector2.ONE*lerpf(0.50,1.15,smoothstep(0.0,1.0,core_progress))
		impact_core.modulate.a=1.0-smoothstep(0.045,0.16,age)
	for s in minor_swords: s.modulate.a=0.0
	for line in trails: line.default_color.a=0.0
	hero_sword.modulate.a=1.0-smoothstep(0.55,0.90,age)
	for i in range(hit_flashes.size()-1,-1,-1):
		if not is_instance_valid(hit_flashes[i]):
			hit_flashes.remove_at(i)
			hit_flash_ages.remove_at(i)
			continue
		hit_flash_ages[i]+=delta
		hit_flashes[i].modulate.a=clampf(1.0-hit_flash_ages[i]/0.16,0.0,1.0)
		if hit_flash_ages[i]>=0.16:
			hit_flashes[i].queue_free()
			hit_flashes.remove_at(i)
			hit_flash_ages.remove_at(i)
	if age>=1.20: queue_free()
