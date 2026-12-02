extends Node2D
## R7: source-recipe contrast benchmark, presentation only.
const ACTOR=preload("res://art/native_reuse/aschar48/animations.tres")
const MONSTER=preload("res://art/native_reuse/monster/animations.tres")
const BLADE=preload("res://dark/generated/hero-grade.png")
const MINOR=preload("res://dark/generated/minor-grade.png")
const RUNE=preload("res://dark/generated/rune.png")
const CIRCLE=preload("res://dark/generated/circle.png")
const VOID=preload("res://dark/generated/void.png")
const SLASH=preload("res://dark/generated/flight.png")
const IMPACT=preload("res://dark/generated/slam.png")
const CHARGE=preload("res://dark/generated/charge.png")
const BURST=preload("res://dark/generated/burst.png")
const DARK=preload("res://dark/generated/darkburst.png")
const HIT=preload("res://dark/generated/hit.png")
const ORIGIN:=Vector2(465,420)
const TARGET:=Vector2(750,420)
const START:=0.45
const CAST:=0.90
const TOTAL:=3.20
var t:=0.0
var speed:=1.0
var metadata: Dictionary
var caster: AnimatedSprite2D
var mobs: Array[AnimatedSprite2D]=[]
var feet: Array[Vector2]=[TARGET,TARGET+Vector2(84,-35),TARGET+Vector2(-72,42)]
var main: Sprite2D
var orbit: Array[Sprite2D]=[]
var cuts: Array[Sprite2D]=[]
var field: Sprite2D
var inner: Sprite2D
var circle: Sprite2D
var gather: Sprite2D
var focus: Sprite2D
var void_orb: Sprite2D
var strike: Sprite2D
var echo: Sprite2D
var burst: Sprite2D
var darkburst: Sprite2D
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
	metadata=JSON.parse_string(FileAccess.get_file_as_string("res://dark/generated/r8-manifest.json"))
	field=sprite(RUNE,0,true)
	inner=sprite(RUNE,1,true)
	circle=sprite(CIRCLE,0,true)
	gather=sprite(CHARGE,4,true)
	focus=sprite(CHARGE,2,true)
	void_orb=sprite(VOID,2,true)
	strike=sprite(IMPACT,4,true)
	burst=sprite(BURST,4,true)
	darkburst=sprite(DARK,2,true)
	echo=sprite(BLADE,3)
	main=sprite(BLADE,4)
	for i in range(5):
		orbit.append(sprite(MINOR,3))
		cuts.append(sprite(SLASH,2,true))
	caster=actor(ACTOR,&"idle_right",ORIGIN)
	for at in feet:
		mobs.append(actor(MONSTER,&"stand",at))
		flashes.append(sprite(HIT,5,true))
	render_at(0.0)

func point(i: int,p: float) -> Vector2:
	var theta:=TAU*float(i)/5.0+p*3.8
	var from:=ORIGIN+Vector2(cos(theta)*72,sin(theta)*36-75)
	var to:=TARGET+Vector2(cos(theta)*100,sin(theta)*49-132)
	var merge:=smoothstep(0.53,0.75,p)
	var travel:=smoothstep(0.16,0.54,p)
	return from.lerp(to,travel).lerp(TARGET+Vector2(0,-232),merge)

func render_at(time: float) -> void:
	var age:=time-START
	var p:=clampf(age/CAST,0.0,1.0)
	var post:=age-CAST
	var active:=age>=0.0
	if age<0.0: pose(caster,&"idle_right",time)
	elif post<0.0: pose(caster,&"cast_right",age)
	elif post<0.16: pose(caster,&"attack_right",post)
	else: pose(caster,&"idle_right",post)
	# The exact successful source formation recipe: projected runes,
	# staggered circle build and reverse-phase inner ring. No flat poster.
	var seal_alpha:=smoothstep(0.13,0.38,p)*(1.0-smoothstep(0.18,0.72,post)) if active else 0.0
	var rf:=int(maxf(0.0,age)*46.0)%120
	cel(field,rf,120,TARGET,2.65,seal_alpha)
	cel(inner,(rf+31)%120,120,TARGET,1.83,seal_alpha*0.65)
	cel(circle,mini(38,int(p*38.0)),118,TARGET,2.28,seal_alpha*0.77)
	cel(gather,int(p*46.0),48,ORIGIN+Vector2(28,-25),1.70,smoothstep(0.0,0.09,p)*(1.0-smoothstep(0.47,0.66,p)) if active else 0.0)
	var lock:=smoothstep(0.32,0.54,p)*(1.0-smoothstep(0.69,0.80,p))
	cel(void_orb,int(maxf(age,0.0)*38.0)%96,96,TARGET+Vector2(0,-92),1.55,lock if active else 0.0)
	cel(focus,int(clampf((p-0.42)/0.36,0.0,1.0)*40.0),48,TARGET+Vector2(0,-232),1.50,smoothstep(0.42,0.58,p)*(1.0-smoothstep(0.71,0.80,p)) if active else 0.0)
	for i in range(5):
		var at:=point(i,p)
		var v:=at-point(i,maxf(0.0,p-0.025))
		var aim:=v.angle()+PI/2.0 if v.length_squared()>0.1 else PI
		var born:=0.04+0.035*float(i)
		var a:=smoothstep(born,born+0.07,p)*(1.0-smoothstep(0.68,0.76,p)) if active else 0.0
		blade(orbit[i],at,aim,0.82,a)
		var direction:=v.normalized() if v.length_squared()>0.1 else Vector2.RIGHT
		var speed_alpha:=clampf(v.length()/9.0,0.0,1.0)
		cel(cuts[i],2+int(p*21.0+i)%4,24,at-direction*48.0,0.74,a*speed_alpha*0.58)
		cuts[i].rotation=direction.angle()
		orbit[i].z_index=4 if sin(TAU*float(i)/5.0+p*3.8)>0.0 else 2
	var form:=smoothstep(0.62,0.75,p)
	var fall:=pow(clampf((p-0.77)/0.23,0.0,1.0),2.2)
	var sz:=lerpf(0.96,1.48,form)
	var h:=TARGET+Vector2(0,-float(BLADE.get_height())*0.5*sz-150.0*(1.0-fall))
	blade(main,h,PI,sz,form*(1.0-smoothstep(0.055,0.24,post)) if active else 0.0)
	blade(echo,h+Vector2(0,-34),PI,sz,0.18*smoothstep(0.80,0.90,p)*(1.0-smoothstep(0.0,0.075,post)) if active else 0.0)
	# Release frame measured at bake, then separate shock front and dark core.
	var bp:=int(metadata["burst"]["peak_frame"])
	var dp:=int(metadata["darkburst"]["peak_frame"])
	cel(burst,maxi(0,bp-2)+int(post*42.0) if post>=0.0 else -1,55,TARGET+Vector2(0,-10),1.85,0.92*(1.0-smoothstep(0.14,0.40,post)))
	cel(strike,5+int(post*38.0) if post>=0.0 else -1,97,TARGET,1.75,0.92*(1.0-smoothstep(0.21,0.75,post)))
	# A dark core with illuminated rim makes the impact dark magic, not
	# a blue recolor; start after contact so it doesn't cover the blade.
	cel(darkburst,dp+int((post-0.09)*55.0) if post>=0.09 else -1,114,TARGET+Vector2(0,34),1.45,0.82*(1.0-smoothstep(0.35,0.85,post)))
	for i in range(mobs.size()):
		var a:=mobs[i]
		a.position=feet[i]
		a.modulate=Color.WHITE
		var hit_age:=post-feet[i].distance_to(TARGET)/850.0
		if hit_age>=0.0 and hit_age<0.24:
			pose(a,&"hit",hit_age)
			var away:=Vector2.RIGHT if i==0 else TARGET.direction_to(feet[i])
			a.position+=away*10.0*(1.0-smoothstep(0.04,0.24,hit_age))
			a.modulate=Color(0.94,0.76,1.0).lerp(Color.WHITE,smoothstep(0.02,0.18,hit_age))
		else: pose(a,&"stand",time)
		cel(flashes[i],int(hit_age*42.0) if hit_age>=0.0 and hit_age<0.28 else -1,24,feet[i]+Vector2(0,-37),0.80,0.80*(1.0-smoothstep(0.10,0.28,hit_age)))

func _process(delta: float) -> void:
	t+=delta*speed
	render_at(fmod(t,TOTAL))
