extends Node2D
const CAST := 0.70
const START := 0.65
const TOTAL := 2.85
const CASTER := Vector2(475,415)
const TARGET := Vector2(735,415)
const ACTOR = preload("res://art/native_reuse/aschar48/animations.tres")
const MONSTER = preload("res://art/native_reuse/monster/animations.tres")
const MINOR = preload("res://sprites/minor.png")
const HERO = preload("res://sprites/hero.png")
const CHARGE = preload("res://sprites/spell-charge.png")
const CIRCLE = preload("res://sprites/magic-circle-cast.png")
const SMITE = preload("res://sprites/smite.png")
const HIT = preload("res://sprites/hit-spark.png")
var metadata: Dictionary
var caster: AnimatedSprite2D
var monster: AnimatedSprite2D
var swords: Array[Sprite2D] = []
var hero: Sprite2D
var charge: Sprite2D
var circle: Sprite2D
var smite: Sprite2D
var hit: Sprite2D
var echoes: Array[Sprite2D] = []
var t := 0.0
var speed := 1.0
var isolated := false

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg=="slow": speed=0.35
		if arg=="isolated": isolated=true
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	metadata=JSON.parse_string(FileAccess.get_file_as_string("res://sprites/manifest.json"))
	circle=make_fx(CIRCLE,0)
	charge=make_fx(CHARGE,2)
	smite=make_fx(SMITE,4)
	hit=make_fx(HIT,5)
	for i in range(5):
		swords.append(make_sprite(MINOR,3))
		var echo:=make_sprite(MINOR,2)
		echo.modulate=Color(0.38,0.72,1.0,0.24)
		echoes.append(echo)
	hero=make_sprite(HERO,4)
	for direction in ["front","back","left","right"]:
		for action in ["idle","walk","attack","cast","hit","downed"]:
			var clip:=StringName(action+"_"+direction)
			assert(ACTOR.has_animation(clip) and ACTOR.get_frame_count(clip)>0,String(clip))
	caster=make_actor(ACTOR,&"idle_right",CASTER)
	monster=make_actor(MONSTER,&"stand",TARGET)
	caster.visible=not isolated
	monster.visible=not isolated
	render_at(0.0)

func make_sprite(tex: Texture2D,z: int) -> Sprite2D:
	var s:=Sprite2D.new()
	s.texture=tex
	s.z_index=z
	s.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(s)
	return s

func make_fx(tex: Texture2D,z: int) -> Sprite2D:
	var s:=make_sprite(tex,z)
	s.region_enabled=true
	s.region_filter_clip_enabled=true
	s.centered=false
	s.offset=Vector2(-128,-208)
	return s

func pose(actor: AnimatedSprite2D,clip: StringName,age: float,height: float) -> void:
	var n:=actor.sprite_frames.get_frame_count(clip)
	var f:=int(maxf(0.0,age)*actor.sprite_frames.get_animation_speed(clip))
	f=f%n if actor.sprite_frames.get_animation_loop(clip) else mini(f,n-1)
	actor.animation=clip
	actor.frame=f
	var tex:=actor.sprite_frames.get_frame_texture(clip,f)
	actor.offset=Vector2(-tex.get_width()*0.5,-tex.get_height()*0.9375)
	actor.scale=Vector2.ONE*height/float(tex.get_height())

func make_actor(frames: SpriteFrames,clip: StringName,at: Vector2) -> AnimatedSprite2D:
	var s:=AnimatedSprite2D.new()
	s.sprite_frames=frames
	s.centered=false
	s.position=at
	s.z_index=3
	s.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(s)
	pose(s,clip,0.0,100.0)
	return s

func show_frame(s: Sprite2D,name: String,index: int,at: Vector2,scale_value: float) -> void:
	var count:=int(metadata[name]["frames"])
	s.visible=index>=0 and index<count
	if not s.visible: return
	var columns:=int(metadata[name]["columns"])
	s.region_rect=Rect2((index%columns)*256,int(index/columns)*256,256,256)
	s.position=at.round()
	s.scale=Vector2.ONE*scale_value

func blade(s: Sprite2D,at: Vector2,angle: float,scale_value: float,show: bool) -> void:
	s.visible=show
	s.position=at.round()
	s.rotation=angle
	s.scale=Vector2.ONE*scale_value

func render_at(time: float) -> void:
	var age:=time-START
	var p:=clampf(age/CAST,0.0,1.0)
	var post:=age-CAST
	var focus:=TARGET+Vector2(0,-175)
	var gather:=smoothstep(0.28,0.67,p)
	for i in range(swords.size()):
		var angle:=TAU*float(i)/float(swords.size())+p*3.8
		var pos:=CASTER+Vector2(cos(angle)*80,sin(angle)*29-72)
		var end:=focus+Vector2(cos(angle)*35,sin(angle)*22)
		var aim:=(end-pos).angle()+PI/2.0
		var active:=age>=0.0 and p>=0.045+0.018*i and p<0.69
		var point:=pos.lerp(end,gather)
		blade(swords[i],point,aim,0.5,active)
		blade(echoes[i],point-Vector2.RIGHT.rotated(aim-PI/2.0)*16,aim,0.5,active and p>0.13)
	var form:=p>=0.58 and age>=0.0
	var fall:=pow(clampf((p-0.72)/0.28,0.0,1.0),2.0)
	# Full reference sprite points upward. Tip reaches target at resolve.
	var hero_scale:=lerpf(1.15,2.0,smoothstep(0.58,0.74,p))
	blade(hero,TARGET+Vector2(0,-94.0-125.0*(1.0-fall)),PI,hero_scale,form and post<0.11)
	hero.modulate.a=(1.0-smoothstep(0.02,0.11,post))*smoothstep(0.58,0.66,p)
	var charge_count:=int(metadata["spell-charge"]["frames"])
	var circle_count:=int(metadata["magic-circle-cast"]["frames"])
	show_frame(charge,"spell-charge",int(p*float(charge_count-1)),CASTER+Vector2(30,-25),1.5)
	charge.visible=age>=0.0 and p<0.62
	show_frame(circle,"magic-circle-cast",mini(36,int(clampf(p*0.83+maxf(0.0,post)*0.4,0.0,1.0)*36.0)),TARGET,1.5)
	circle.modulate.a=1.0-smoothstep(0.15,0.95,post)
	circle.visible=circle.visible and age>=0.12
	# Start actual impact only at cast resolve; no premature damage flash.
	show_frame(smite,"smite",int(floor(post*60.0))+1 if post>=0.0 else -1,TARGET,1.5)
	show_frame(hit,"hit-spark",int(floor(post*30.0)) if post>=0.0 else -1,TARGET+Vector2(0,-40),1.5)
	caster.position=CASTER+Vector2(-35.0*(1.0-smoothstep(0.0,START,time)),0)
	if age<0.0: pose(caster,&"walk_right",time,100.0)
	elif post<0.0: pose(caster,&"cast_right",age,100.0)
	else: pose(caster,&"idle_right",post,100.0)
	if post>=0.0 and post<0.34: pose(monster,&"hit",post,100.0)
	else: pose(monster,&"stand",time,100.0)

func _process(delta: float) -> void:
	t+=delta*speed
	render_at(fmod(t,TOTAL))
