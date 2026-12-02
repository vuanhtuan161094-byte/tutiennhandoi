extends Node2D
## Studio source-baked sword fundamentals, staged visual preview only.
const ACTOR=preload("res://art/native_reuse/aschar48/animations.tres")
const MONSTER=preload("res://art/native_reuse/monster/animations.tres")
const SLASH=preload("res://dark/fundamentals-generated/slash.png")
const HIT=preload("res://dark/fundamentals-generated/hit.png")
const THRUST=preload("res://dark/fundamentals-generated/thrust.png")
const CHARGE=preload("res://dark/fundamentals-generated/charge.png")
const START:=0.60
const TOTAL:=2.40
var mode:="basic"
var speed:=1.0
var t:=0.0
var cast_duration:=0.25
var origin:=Vector2(560,420)
var target:=Vector2(645,420)
var landing:=Vector2(560,420)
var caster:AnimatedSprite2D
var monster:AnimatedSprite2D
var ghosts:Array[AnimatedSprite2D]=[]
var slash:Sprite2D
var spark:Sprite2D
var streak:Sprite2D
var charge:Sprite2D
var meta:Dictionary

func sprite(tex: Texture2D,z: int,atlas: bool=false) -> Sprite2D:
	var s:=Sprite2D.new()
	s.texture=tex
	s.z_index=z
	s.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	if atlas:
		s.region_enabled=true
		s.region_filter_clip_enabled=true
		s.centered=false
		s.offset=Vector2(-160,-236)
	add_child(s)
	return s

func actor(frames: SpriteFrames,clip: StringName,at: Vector2) -> AnimatedSprite2D:
	var a:=AnimatedSprite2D.new()
	a.sprite_frames=frames
	a.centered=false
	a.position=at
	a.z_index=3
	a.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(a)
	pose(a,clip,0.0)
	return a

func pose(a: AnimatedSprite2D,clip: StringName,age: float) -> void:
	var n:=a.sprite_frames.get_frame_count(clip)
	assert(n>0,String(clip))
	var f:=int(maxf(0.0,age)*a.sprite_frames.get_animation_speed(clip))
	a.animation=clip
	a.frame=f%n if a.sprite_frames.get_animation_loop(clip) else mini(n-1,f)
	var tex:=a.sprite_frames.get_frame_texture(clip,a.frame)
	a.offset=Vector2(-tex.get_width()*0.5,-tex.get_height()*0.9375)
	a.scale=Vector2.ONE*100.0/float(tex.get_height())

func cel(s: Sprite2D,f: int,n: int,pos: Vector2,sz: float,alpha: float=1.0) -> void:
	s.visible=f>=0 and f<n and alpha>0.0
	if not s.visible: return
	s.region_rect=Rect2((f%8)*320,int(f/8)*288,320,288)
	s.position=pos.round()
	s.scale=Vector2.ONE*sz
	s.modulate=Color(1,1,1,clampf(alpha,0.0,1.0))


func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg=="step": mode="step"
		if arg=="slow": speed=0.35
		if arg=="mid": RenderingServer.set_default_clear_color(Color(0.24,0.27,0.29))
	if mode=="step":
		cast_duration=0.20
		origin=Vector2(440,420)
		target=Vector2(720,420)
		# Clear path example, 60px/world unit. Actual V3 stops 1.55 units short.
		landing=target-Vector2(93,0)
	meta=JSON.parse_string(FileAccess.get_file_as_string("res://dark/fundamentals-generated/fundamentals-manifest.json"))
	streak=sprite(THRUST,2,true)
	charge=sprite(CHARGE,2,true)
	slash=sprite(SLASH,4,true)
	spark=sprite(HIT,5,true)
	for i in range(3):
		var a:=actor(ACTOR,&"walk_right",origin)
		a.z_index=1
		ghosts.append(a)
	caster=actor(ACTOR,&"idle_right",origin)
	monster=actor(MONSTER,&"stand",target)
	render_at(0.0)

func frame(s:Sprite2D,name:String,index:int,at:Vector2,sz:float,alpha:float) -> void:
	cel(s,index,int(meta[name]["frames"]),at,sz,alpha)

func progress(age:float)->float:
	# Interpolation is visual only; real native dash relocates on resolve.
	return smoothstep(cast_duration-0.075,cast_duration,age)

func render_at(time:float)->void:
	var age:=time-START
	var post:=age-cast_duration
	var p:=clampf(age/cast_duration,0.0,1.0)
	var is_step:=mode=="step"
	var move:=progress(age) if is_step else 0.0
	var at:=origin.lerp(landing,move)
	caster.position=at
	if age<0.0:
		pose(caster,&"idle_right",time)
	elif post<0.0:
		if is_step and p>0.60:
			pose(caster,&"walk_right",age)
		else:
			pose(caster,&"attack_right",age)
	elif post<0.20:
		pose(caster,&"attack_right",cast_duration+post)
	else:
		pose(caster,&"idle_right",post)
	# Modest anticipation for repeated basic attacks, slightly stronger dash wind-up.
	frame(charge,"charge",int(p*22.0),origin+Vector2(20,-19),0.68 if is_step else 0.45,(0.65 if is_step else 0.38)*smoothstep(0.0,0.30,p)*(1.0-smoothstep(0.65,1.0,p)) if age>=0.0 and post<0.0 else 0.0)
	# Three old actor poses are actual sprite cels, never generated silhouettes.
	for i in range(ghosts.size()):
		var a:=ghosts[i]
		var delayed:=age-0.025*float(i+1)
		var ghost_move:=progress(delayed)
		a.position=origin.lerp(landing,ghost_move)
		pose(a,&"walk_right",maxf(0.0,delayed))
		a.visible=is_step and p>0.63 and post<0.09 and move-ghost_move>0.025
		a.modulate=Color(0.35,0.76,1.0,0.34*(1.0-float(i)*0.22)*(1.0-smoothstep(0.0,0.09,post)))
	# Source thrust streaks stay on the travelled line and do not hit extra actors.
	var dash_age:=age-(cast_duration-0.075)
	frame(streak,"thrust",int(maxf(0.0,dash_age)*36.0)+1,origin.lerp(landing,0.42)+Vector2(0,-12),1.40,0.76*(1.0-smoothstep(0.015,0.18,post)) if is_step and dash_age>=0.0 and post<0.18 else 0.0)
	# Use the source sweep's measured peak near the actual contact time.
	var cut_peak:=int(meta["slash"]["peak_frame"])
	var cut_start:=maxi(0,cut_peak-2)
	frame(slash,"slash",cut_start+int(maxf(0.0,post+0.045)*40.0),at,1.85 if is_step else 1.65,(1.0-smoothstep(0.10,0.33,post)) if post>=-0.045 and post<0.33 else 0.0)
	monster.position=target
	monster.modulate=Color.WHITE
	if post>=0.0 and post<0.22:
		pose(monster,&"hit",post)
		monster.position+=Vector2(9.0 if is_step else 5.0,0)*(1.0-smoothstep(0.04,0.22,post))
		monster.modulate=Color(0.72,0.91,1.0).lerp(Color.WHITE,smoothstep(0.02,0.16,post))
	else:
		pose(monster,&"stand",time)
	frame(spark,"hit",int(maxf(0.0,post)*40.0),target,1.65 if is_step else 1.30,(1.0-smoothstep(0.12,0.32,post)) if post>=0.0 and post<0.32 else 0.0)

func _process(delta:float)->void:
	t+=delta*speed
	render_at(fmod(t,TOTAL))
