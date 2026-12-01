extends Node2D
## Independently generated original pixel sprites. Presentation-only skill concept.
const ACTOR=preload("res://art/native_reuse/aschar48/animations.tres")
const MONSTER=preload("res://art/native_reuse/monster/animations.tres")
const BLADE=preload("res://dark/generated/obsidian.png")
const SEAL=preload("res://dark/generated/seal.png")
const VORTEX=preload("res://dark/generated/vortex.png")
const DESCENT=preload("res://dark/generated/descent.png")
const IMPACT=preload("res://dark/generated/impact.png")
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
var trail: Sprite2D
var strike: Sprite2D
var echo: Sprite2D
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
		s.offset=Vector2(-96,-128)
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
	s.region_rect=Rect2((f%8)*192,int(f/8)*192,192,192)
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
	mist=sprite(VORTEX,1,true)
	gather=sprite(VORTEX,2,true)
	trail=sprite(DESCENT,2,true)
	strike=sprite(IMPACT,4,true)
	echo=sprite(BLADE,3)
	main=sprite(BLADE,4)
	for i in range(5):
		orbit.append(sprite(BLADE,3))
	caster=actor(ACTOR,&"idle_right",ORIGIN)
	for at in feet:
		mobs.append(actor(MONSTER,&"stand",at))
		flashes.append(sprite(IMPACT,5,true))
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
	cel(gather,int(p*31.0) if active and p<0.62 else -1,32,ORIGIN+Vector2(28,-25),1.1,(1.0-smoothstep(0.4,0.62,p)))
	var field_f:=int(p*31.0) if active else -1
	cel(field,field_f,32,TARGET,1.65,smoothstep(0.05,0.30,p)*(1.0-smoothstep(0.30,0.85,post)))
	cel(mist,int(p*31.0) if active and post<0.12 else -1,32,TARGET+Vector2(0,-15),1.65,smoothstep(0.1,0.35,p)*(1.0-smoothstep(0.86,1.0,p)))
	for i in range(5):
		var a:=TAU*float(i)/5.0+p*7.0
		var r:=lerpf(105.0,28.0,smoothstep(0.56,0.77,p))
		var point:=TARGET+Vector2(cos(a)*r,sin(a)*r*0.47-125)
		blade(orbit[i],point,a+PI/2.0,0.48,smoothstep(0.23+0.035*i,0.36+0.035*i,p)*(1.0-smoothstep(0.67,0.79,p)) if active else 0.0)
	var form:=smoothstep(0.38,0.62,p)
	var fall:=pow(clampf((p-0.76)/0.24,0.0,1.0),2.3)
	var sz:=lerpf(0.72,1.42,form)
	var h:=TARGET+Vector2(0,-float(BLADE.get_height())*0.5*sz-105.0*(1.0-fall))
	blade(main,h,PI,sz,form*(1.0-smoothstep(0.05,0.24,post)) if active else 0.0)
	blade(echo,h+Vector2(0,-35),PI,sz,0.23*smoothstep(0.78,0.91,p)*(1.0-smoothstep(0.0,0.08,post)) if active else 0.0)
	cel(trail,int(clampf((p-0.75)/0.25,0.0,1.0)*19.0) if active and p>0.75 and post<0.10 else -1,20,h+Vector2(0,32),1.9,0.9*(1.0-smoothstep(0.0,0.10,post)))
	cel(strike,int(post*50.0) if post>=0.0 else -1,36,TARGET,2.0,1.0-smoothstep(0.39,0.72,post))
	for i in range(mobs.size()):
		var a:=mobs[i]
		a.position=feet[i]
		a.modulate=Color.WHITE
		if post>=0.0 and post<0.24:
			pose(a,&"hit",post)
			a.position+=Vector2(7 if i!=2 else -7,0)*(1.0-smoothstep(0.0,0.24,post))
			a.modulate=Color(0.92,0.66,1.0).lerp(Color.WHITE,smoothstep(0.04,0.20,post))
		else: pose(a,&"stand",time)
		cel(flashes[i],int(post*68.0) if post>=0.0 and post<0.20 else -1,36,feet[i]+Vector2(0,-37),0.31,0.58*(1.0-smoothstep(0.05,0.20,post)))

func _process(delta: float) -> void:
	t+=delta*speed
	render_at(fmod(t,TOTAL))
