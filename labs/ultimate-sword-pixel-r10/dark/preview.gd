extends Node2D
## R5: Eclipse Fang, broken ground formation, source-engine choreography. Presentation only.
const ACTOR=preload("res://art/native_reuse/aschar48/animations.tres")
const MONSTER=preload("res://art/native_reuse/monster/animations.tres")
const BLADE=preload("res://dark/reference/approved-blade.png")
const MINOR=preload("res://dark/generated/eclipse-shard.png")
const FX_SHADER=preload("res://dark/light_layers.gdshader")
const SEAL=preload("res://dark/generated/formation-color.png")
const RELAY=preload("res://dark/generated/relay-color.png")
const VORTEX=preload("res://dark/generated/flame-color.png")
const DESCENT=preload("res://dark/generated/wake-color.png")
const IMPACT=preload("res://dark/generated/slam-color.png")
const CHARGE=preload("res://dark/generated/charge-color.png")
const SHATTER=preload("res://dark/generated/shatter-color.png")
const HIT=preload("res://dark/generated/hit-color.png")
const ORIGIN:=Vector2(420,420)
const TARGET:=Vector2(790,420)
const START:=0.45
const CAST:=0.90
const TOTAL:=3.20
var t:=0.0
var speed:=1.0
var caster: AnimatedSprite2D
var mobs: Array[AnimatedSprite2D]=[]
var feet: Array[Vector2]=[TARGET,TARGET+Vector2(95,-40),TARGET+Vector2(-82,55)]
var main: Sprite2D
var orbit: Array[Sprite2D]=[]
var mist: Sprite2D
var field: Sprite2D
var gather: Sprite2D
var link: Sprite2D
var trail: Sprite2D
var strike: Sprite2D
var echo: Sprite2D
var secondary: Sprite2D
var flame_left: Sprite2D
var flame_right: Sprite2D
var flashes: Array[Sprite2D]=[]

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
		var mat:=ShaderMaterial.new()
		mat.shader=FX_SHADER
		var light_path:=tex.resource_path.replace("-color.png","-light.png")
		mat.set_shader_parameter("light_tex",load(light_path))
		s.material=mat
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

func blade(s: Sprite2D,pos: Vector2,angle: float,sz: float,alpha: float) -> void:
	s.visible=alpha>0.0
	s.position=pos.round()
	s.rotation=angle
	s.scale=Vector2.ONE*sz
	s.modulate=Color(1,1,1,clampf(alpha,0.0,1.0))

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg=="slow": speed=0.35
		if arg=="mid": RenderingServer.set_default_clear_color(Color(0.24,0.27,0.29))
	field=sprite(SEAL,0,true)
	field.offset=Vector2(-160,-220)
	link=sprite(RELAY,4,true)
	mist=sprite(VORTEX,1,true)
	gather=sprite(CHARGE,2,true)
	flame_left=sprite(VORTEX,2,true)
	flame_right=sprite(VORTEX,2,true)
	trail=sprite(DESCENT,2,true)
	strike=sprite(IMPACT,2,true)
	secondary=sprite(SHATTER,4,true)
	echo=sprite(BLADE,3)
	main=sprite(BLADE,4)
	for i in range(5):
		orbit.append(sprite(MINOR,3))
	caster=actor(ACTOR,&"idle_right",ORIGIN)
	for at in feet:
		mobs.append(actor(MONSTER,&"stand",at))
		flashes.append(sprite(HIT,5,true))
	render_at(0.0)

func render_at(time: float) -> void:
	var age:=time-START
	var p:=clampf(age/CAST,0.0,1.0)
	var post:=age-CAST
	if age<0.0: pose(caster,&"idle_right",time)
	elif post<0.0: pose(caster,&"cast_right",age)
	elif post<0.16: pose(caster,&"attack_right",post)
	else: pose(caster,&"idle_right",post)
	var active:=age>=0.0
	# Hand charge passes into the field, rather than two unrelated effects.
	cel(gather,int(p*31.0) if active and p<0.36 else -1,32,ORIGIN+Vector2(32,-33),1.25,smoothstep(0.0,0.10,p)*(1.0-smoothstep(0.23,0.36,p)))
	var send:=smoothstep(0.12,0.36,p)
	var link_at:=(ORIGIN+Vector2(30,-38)).lerp(TARGET+Vector2(0,-13),send)
	cel(link,int(clampf((p-0.12)/0.24,0.0,1.0)*21.0) if active and p>=0.12 and p<0.36 else -1,28,link_at,1.45,1.0)
	# Ground projected geometry is baked in its own coordinates, no disk.
	var field_time:=maxf(0.0,age-0.19)
	var field_frame:=int((field_time*0.90/0.71 if post<0.0 else 0.90+post)*30.0)
	cel(field,field_frame if active and age>0.19 else -1,64,TARGET,1.65,0.90)
	var fire_f:=int(maxf(0.0,age)*30.0)%48 if active else -1
	var fire_a:=smoothstep(0.25,0.44,p)*(1.0-smoothstep(0.67,0.85,p))
	cel(mist,fire_f,48,TARGET+Vector2(0,-8),1.35,fire_a*0.73)
	cel(flame_left,(fire_f+11)%48 if active else -1,48,TARGET+Vector2(-82,17),1.05,fire_a*0.7)
	cel(flame_right,(fire_f+24)%48 if active else -1,48,TARGET+Vector2(82,17),1.05,fire_a*0.7)
	var merge:=smoothstep(0.49,0.75,p)
	var form:=smoothstep(0.66,0.76,p)
	var fall:=pow(clampf((p-0.79)/0.21,0.0,1.0),2.0)
	var sz:=1.18
	var rise:=135.0*(1.0-fall)
	var h:=TARGET+Vector2(0,-float(BLADE.get_height())*0.5*sz-rise)
	for i in range(5):
		var a:=TAU*float(i)/5.0+p*5.0
		var point:=TARGET+Vector2(cos(a)*118.0,sin(a)*52.0-100.0)
		var at:=point.lerp(h,merge)
		var aim:=lerp_angle(a+PI/2.0,PI,merge)
		blade(orbit[i],at,aim,0.95,smoothstep(0.25+0.025*i,0.36+0.025*i,p)*(1.0-smoothstep(0.72,0.77,p)) if active else 0.0)
		orbit[i].z_index=2 if sin(a)<0.0 else 4
	blade(main,h,PI,sz,form*(1.0-smoothstep(0.10,0.32,post)) if active else 0.0)
	blade(echo,h+Vector2(0,-25),PI,sz,0.15*smoothstep(0.85,0.94,p)*(1.0-smoothstep(0.0,0.08,post)) if active else 0.0)
	# Wake follows the descending sword tip; the long axis is never scaled nonuniformly.
	cel(trail,int(clampf((p-0.79)/0.21,0.0,1.0)*15.0)+int(maxf(0.0,post)*60.0) if active and p>0.79 and post<0.20 else -1,32,TARGET+Vector2(0,-rise-22),1.25,0.74*(1.0-smoothstep(0.02,0.20,post)))
	cel(strike,int(post*40.0) if post>=0.0 else -1,68,TARGET,1.55,0.82*(1.0-smoothstep(0.85,1.5,post)))
	cel(secondary,int(post*32.0) if post>=0.0 else -1,48,TARGET,1.20,0.76*(1.0-smoothstep(0.85,1.35,post)))
	for i in range(mobs.size()):
		var a:=mobs[i]
		a.position=feet[i]
		a.modulate=Color.WHITE
		var hit_age:=post-feet[i].distance_to(TARGET)/850.0
		if hit_age>=0.0 and hit_age<0.28:
			pose(a,&"hit",hit_age)
			var away:=Vector2(1,0) if i==0 else TARGET.direction_to(feet[i])
			a.position+=away*12.0*(1.0-smoothstep(0.04,0.28,hit_age))
			a.modulate=Color(0.92,0.74,1.0).lerp(Color.WHITE,smoothstep(0.04,0.20,hit_age))
		else: pose(a,&"stand",time)
		cel(flashes[i],int(hit_age*48.0) if hit_age>=0.0 and hit_age<0.28 else -1,24,feet[i]+Vector2(0,-37),0.62,0.52*(1.0-smoothstep(0.09,0.28,hit_age)))

func _process(delta: float) -> void:
	t+=delta*speed
	render_at(fmod(t,TOTAL))
