extends Node2D
const CAST := 0.70
const START := 0.85
const PERIOD := 3.40
const CASTER := Vector2(760,390)
const FIELD := Vector2(590,390)
const CAST_ATLAS = preload("res://source/wd_150_jianchuixinghe_a.webp")
const HIT_ATLAS = preload("res://source/wd_150_jianchuixinghe_d.webp")
const ACTOR = preload("res://art/native_reuse/aschar48/animations.tres")
const MONSTER = preload("res://art/native_reuse/monster/animations.tres")
const FLOOR = preload("res://floor.png")
var cast_rects: Array
var hit_rects: Array
var caster: AnimatedSprite2D
var enemy: AnimatedSprite2D
var cast_fx: Sprite2D
var hit_fx: Sprite2D
var clock := 0.0
var rate := 1.0

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "slow":
			rate = 0.4
	for direction in ["front","back","left","right"]:
		for action in ["idle","walk","attack","cast","hit","downed"]:
			var clip := StringName(action+"_"+direction)
			assert(ACTOR.has_animation(clip) and ACTOR.get_frame_count(clip)>0,String(clip))
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://source/vfx_manifest.json"))
	cast_rects = data["effects"]["sword_cast"]["rects"]
	hit_rects = data["effects"]["sword_hit"]["rects"]
	assert(cast_rects.size()==216 and hit_rects.size()==126)
	var ground := Sprite2D.new()
	ground.texture = FLOOR
	ground.centered = false
	ground.scale = Vector2(1280,720)/FLOOR.get_size()
	add_child(ground)
	caster = make_actor(ACTOR,&"idle_left",CASTER,100.0)
	enemy = make_actor(MONSTER,&"stand",FIELD,100.0)
	cast_fx = make_fx(CAST_ATLAS,2)
	hit_fx = make_fx(HIT_ATLAS,4)
	render_at(0.0)

func make_actor(frames: SpriteFrames,clip: StringName,at: Vector2,height: float) -> AnimatedSprite2D:
	var actor := AnimatedSprite2D.new()
	actor.sprite_frames = frames
	actor.centered = false
	actor.position = at
	actor.z_index = 3
	add_child(actor)
	actor.animation = clip
	var tex := frames.get_frame_texture(clip,0)
	actor.offset = Vector2(-tex.get_width()*0.5,-tex.get_height()*0.9375)
	actor.scale = Vector2.ONE*height/float(tex.get_height())
	return actor

func pose(actor: AnimatedSprite2D,clip: StringName,age: float,height: float) -> void:
	var count := actor.sprite_frames.get_frame_count(clip)
	var frame_index := clampi(int(maxf(0.0,age)*actor.sprite_frames.get_animation_speed(clip)),0,count-1)
	if actor.sprite_frames.get_animation_loop(clip):
		frame_index = int(maxf(0.0,age)*actor.sprite_frames.get_animation_speed(clip))%count
	actor.animation = clip
	actor.frame = frame_index
	var tex := actor.sprite_frames.get_frame_texture(clip,frame_index)
	actor.offset = Vector2(-tex.get_width()*0.5,-tex.get_height()*0.9375)
	actor.scale = Vector2.ONE*height/float(tex.get_height())

func make_fx(tex: Texture2D,layer: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.region_enabled = true
	s.region_filter_clip_enabled = true
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.material = mat
	s.z_index = layer
	add_child(s)
	return s

func source_frame(s: Sprite2D,rects: Array,i: int,at: Vector2,extent: float,alpha: float) -> void:
	s.visible = i>=0 and i*6+5<rects.size() and alpha>0.005
	if not s.visible:
		return
	var k := i*6
	s.region_rect = Rect2(float(rects[k]),float(rects[k+1]),float(rects[k+2]),float(rects[k+3]))
	s.offset = -Vector2(float(rects[k+4]),float(rects[k+5]))
	s.position = at
	s.scale = Vector2.ONE*extent
	s.modulate = Color(1,1,1,alpha)

func render_at(t: float) -> void:
	var age := t-START
	var impact := age-CAST
	caster.position = CASTER+Vector2(65.0*(1.0-smoothstep(0.0,START,t)),0)
	if age<0:
		pose(caster,&"walk_left",t,100.0)
	elif impact<0:
		pose(caster,&"cast_left",age,100.0)
	else:
		pose(caster,&"idle_left",impact,100.0)
	if impact>=0.0 and impact<0.35:
		pose(enemy,&"hit",impact,100.0)
	else:
		pose(enemy,&"stand",t,100.0)
	# Whole authored source cells only. Never crop an arbitrary rectangle around a sword.
	var idx := int(floor(age/CAST*30.0)) if impact<0 else 30+int(floor(impact/0.030))
	source_frame(cast_fx,cast_rects,idx,FIELD,0.85,0.72 if age>=0 else 0.0)
	source_frame(hit_fx,hit_rects,int(floor(impact/0.030)),FIELD,1.25,0.82 if impact>=0 else 0.0)

func _process(delta: float) -> void:
	clock += delta*rate
	render_at(fmod(clock,PERIOD))
