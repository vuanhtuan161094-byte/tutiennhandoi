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
const BURST = preload("res://sprites/mana-burst.png")
const RUNE = preload("res://sprites/rune-circle.png")
const HIT = preload("res://sprites/hit-spark.png")
const SLAM = preload("res://sprites/ground-slam.png")
const SLASH = preload("res://sprites/sword-slash.png")
const EMISSIVE = preload("res://blade_emissive.gdshader")
var metadata: Dictionary
var caster: AnimatedSprite2D
var monster: AnimatedSprite2D
var swords: Array[Sprite2D] = []
var hero: Sprite2D
var charge: Sprite2D
var circle: Sprite2D
var burst: Sprite2D
var rune: Sprite2D
var convergence: Sprite2D
var contact: Sprite2D
var hit: Sprite2D
var trails: Array[Sprite2D] = []
var descent_echo: Sprite2D
var descent_echo_far: Sprite2D
var slam: Sprite2D
var surge: Sprite2D
var rebound: Sprite2D
var t := 0.0
var speed := 1.0
var isolated := false

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg=="slow": speed=0.35
		if arg=="isolated": isolated=true
		if arg=="mid": RenderingServer.set_default_clear_color(Color(0.23,0.26,0.28))
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	metadata=JSON.parse_string(FileAccess.get_file_as_string("res://sprites/manifest.json"))
	circle=make_fx(CIRCLE,0)
	charge=make_fx(CHARGE,2)
	burst=make_fx(BURST,4)
	rune=make_fx(RUNE,1)
	convergence=make_fx(CHARGE,2)
	contact=make_fx(HIT,5)
	hit=make_fx(HIT,5)
	slam=make_fx(SLAM,4)
	surge=make_fx(SLASH,2)
	rebound=make_fx(HIT,5)
	for i in range(5):
		var sword:=make_sprite(MINOR,3)
		enable_emissive(sword,float(i)*0.17)
		swords.append(sword)
		var trail:=make_fx(SLASH,2)
		trail.modulate=Color(0.70,0.89,1.0,0.68)
		trails.append(trail)
	descent_echo_far=make_sprite(HERO,2)
	descent_echo_far.modulate=Color(0.32,0.46,1.0,0.08)
	descent_echo=make_sprite(HERO,3)
	descent_echo.modulate=Color(0.54,0.8,1.0,0.18)
	hero=make_sprite(HERO,4)
	enable_emissive(hero,0.0)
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

func enable_emissive(s: Sprite2D,phase: float) -> void:
	var mat:=ShaderMaterial.new()
	mat.shader=EMISSIVE
	mat.set_shader_parameter("phase",phase)
	s.material=mat

func energize(s: Sprite2D,time: float,strength: float) -> void:
	var mat:=s.material as ShaderMaterial
	mat.set_shader_parameter("clock",time)
	mat.set_shader_parameter("strength",strength)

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

func orbit_point(i: int,p: float) -> Vector2:
	var a:=TAU*float(i)/5.0+p*5.8
	var gather:=smoothstep(0.35,0.72,p)
	var caster_orbit:=CASTER+Vector2(cos(a)*108,sin(a)*47-79)
	var focus:=TARGET+Vector2(0,-174)
	var end_orbit:=focus+Vector2(cos(a)*78,sin(a)*38)*(1.0-smoothstep(0.58,0.74,p))
	return caster_orbit.lerp(end_orbit,gather)

func render_at(time: float) -> void:
	var age:=time-START
	var p:=clampf(age/CAST,0.0,1.0)
	var post:=age-CAST
	for i in range(swords.size()):
		var point:=orbit_point(i,p)
		var prev:=orbit_point(i,maxf(0.0,p-0.025))
		var velocity:=point-prev
		var aim:=velocity.angle()+PI/2.0 if velocity.length_squared()>0.01 else PI
		var born:=0.035+0.023*float(i)
		var active:=age>=0.0 and p>=born and p<0.73
		var alpha:=smoothstep(born,born+0.045,p)*(1.0-smoothstep(0.60,0.73,p))
		blade(swords[i],point,aim,0.58,active)
		swords[i].modulate.a=alpha
		energize(swords[i],time,0.96)
		# Authored crescent animation, no duplicated solid swords in orbit.
		var trail_age:=int(floor((p*24.0+float(i)*3.0)))
		show_frame(trails[i],"sword-slash",2+trail_age%11,point-velocity.normalized()*22.0,0.65)
		trails[i].rotation=aim-PI/2.0
		trails[i].modulate.a=alpha*0.55
		trails[i].visible=active and p>born+0.05
	var form:=p>=0.58 and age>=0.0
	var fall:=pow(clampf((p-0.76)/0.24,0.0,1.0),2.2)
	var hero_scale:=lerpf(1.15,2.15,smoothstep(0.58,0.75,p))
	var hpos:=TARGET+Vector2(0,-47.0*hero_scale-130.0*(1.0-fall))
	var h_alpha:=(1.0-smoothstep(0.045,0.18,post))*smoothstep(0.58,0.67,p)
	blade(hero,hpos,PI,hero_scale,form and post<0.18)
	hero.modulate.a=h_alpha
	energize(hero,time,lerpf(0.55,1.0,smoothstep(0.64,0.98,p)))
	# Brief directional ghost during descent only, not throughout the cast.
	var moving:=form and p>0.79 and post<0.045
	blade(descent_echo,hpos+Vector2(0,-28.0),PI,hero_scale,moving)
	blade(descent_echo_far,hpos+Vector2(0,-56.0),PI,hero_scale,moving)
	var charge_count:=int(metadata["spell-charge"]["frames"])
	show_frame(charge,"spell-charge",int(p*float(charge_count-1)),CASTER+Vector2(30,-25),1.65)
	charge.visible=age>=0.0 and p<0.66
	charge.modulate.a=1.0-smoothstep(0.45,0.66,p)
	# Keep the seal in its ground-only authored sequence.
	show_frame(circle,"magic-circle-cast",mini(36,int(clampf(p*0.95+maxf(0.0,post)*0.5,0.0,1.0)*36.0)),TARGET,1.8)
	circle.modulate.a=1.0-smoothstep(0.18,0.92,post)
	circle.visible=circle.visible and age>=0.08
	var rune_count:=int(metadata["rune-circle"]["frames"])
	show_frame(rune,"rune-circle",int(maxf(0.0,age)*45.0)%rune_count,TARGET,1.65)
	rune.modulate=Color(0.72,0.86,1.0,smoothstep(0.08,0.25,p)*(1.0-smoothstep(0.12,0.65,post))*0.72)
	rune.visible=rune.visible and age>=0.0
	var cp:=clampf((p-0.44)/0.30,0.0,1.0)
	show_frame(convergence,"spell-charge",int(cp*float(charge_count-1)),TARGET+Vector2(0,-174),1.15)
	convergence.modulate.a=smoothstep(0.44,0.55,p)*(1.0-smoothstep(0.69,0.76,p))
	convergence.visible=age>=0.0 and p>=0.44 and p<0.76
	show_frame(surge,"sword-slash",int((p-0.48)*50.0),TARGET+Vector2(0,-145),1.15)
	surge.visible=age>=0.0 and p>=0.48 and p<0.77
	surge.modulate.a=0.72
	# The column from Smite visually obscured the sword; use the source radial burst.
	# Align first visible flash with contact, with separate expanding ground response.
	var peak:=int(metadata["mana-burst"]["peak_frame"])
	var burst_start:=maxi(0,peak-3)
	show_frame(burst,"mana-burst",burst_start+int(floor(post*42.0)) if post>=0.0 else -1,TARGET+Vector2(0,-8),1.8)
	burst.modulate.a=0.90*(1.0-smoothstep(0.38,0.80,post))
	show_frame(slam,"ground-slam",int(floor(post*42.0)) if post>=0.0 else -1,TARGET,1.75)
	slam.modulate.a=0.92*(1.0-smoothstep(0.22,0.60,post))
	show_frame(contact,"hit-spark",int(floor(post*55.0)) if post>=0.0 else -1,TARGET,2.0)
	contact.modulate.a=1.0-smoothstep(0.07,0.20,post)
	show_frame(hit,"hit-spark",int(floor(post*42.0)) if post>=0.0 else -1,TARGET+Vector2(0,-40),1.35)
	hit.modulate.a=0.8
	show_frame(rebound,"hit-spark",int(floor((post-0.08)*36.0)) if post>=0.08 else -1,TARGET+Vector2(20,-23),1.0)
	rebound.modulate=Color(0.64,0.49,1.0,0.62)
	caster.position=CASTER+Vector2(-35.0*(1.0-smoothstep(0.0,START,time)),0)
	if age<0.0: pose(caster,&"walk_right",time,100.0)
	elif post<0.0: pose(caster,&"cast_right",age,100.0)
	else: pose(caster,&"idle_right",post,100.0)
	if post>=0.0 and post<0.34:
		pose(monster,&"hit",maxf(0.0,post-0.045),100.0)
		monster.modulate=Color(0.75,0.96,1.0).lerp(Color.WHITE,smoothstep(0.03,0.14,post))
		monster.position=TARGET+Vector2(10.0*(1.0-smoothstep(0.06,0.28,post)),0)
	else:
		pose(monster,&"stand",time,100.0)
		monster.modulate=Color.WHITE
		monster.position=TARGET

func _process(delta: float) -> void:
	t+=delta*speed
	render_at(fmod(t,TOTAL))
