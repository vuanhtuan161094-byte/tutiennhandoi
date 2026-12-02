extends Node2D
## Studio Phap Dao channel: four discrete source-baked fireballs, contact on authored beat.
const ACTOR=preload("res://art/native_reuse/aschar48/animations.tres")
const MONSTER=preload("res://art/native_reuse/monster/animations.tres")
const CHARGE=preload("res://spell/generated/charge.png")
const ORB=preload("res://spell/generated/orb.png")
const BURST=preload("res://spell/generated/burst.png")
const SEAL=preload("res://spell/generated/seal-flame.png")
var cfg:Dictionary
var meta:Dictionary
var caster:AnimatedSprite2D
var monster:AnimatedSprite2D
var charge:Sprite2D
var seals:Array[Sprite2D]=[]
var balls:Array[Sprite2D]=[]
var impacts:Array[Sprite2D]=[]
var source:=Vector2(430,425)
var target:=Vector2(820,425)
var t:=0.0
var speed:=1.0
var start:=0.45
var cast_s:=0.40
var duration:=2.0
var hits:=4
var flight:=0.27
var logged:=0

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



func frame(s:Sprite2D,name:String,index:int,at:Vector2,sz:float,alpha:float)->void:
	cel(s,index,int(meta[name]["frames"]),at,sz,alpha)

func _ready()->void:
	for arg in OS.get_cmdline_user_args():
		if arg=="slow": speed=0.35
		if arg=="mid": RenderingServer.set_default_clear_color(Color(0.24,0.27,0.29))
	cfg=JSON.parse_string(FileAccess.get_file_as_string("res://spell/case.json"))
	meta=JSON.parse_string(FileAccess.get_file_as_string("res://spell/generated/spell-manifest.json"))
	start=float(cfg.lead_in)
	cast_s=float(cfg.cast)
	duration=float(cfg.channel)
	hits=int(cfg.hits)
	flight=float(cfg.flight)
	source=Vector2(float(cfg.origin[0]),float(cfg.origin[1]))
	target=Vector2(float(cfg.target[0]),float(cfg.target[1]))
	assert(hits==4 and is_equal_approx(duration,2.0))
	charge=sprite(CHARGE,4,true)
	caster=actor(ACTOR,&"idle_right",source)
	monster=actor(MONSTER,&"stand",target)
	for i in range(hits):
		seals.append(sprite(SEAL,2,true))
		balls.append(sprite(ORB,4,true))
		impacts.append(sprite(BURST,5,true))
	render_at(0.0)

func render_at(time:float)->void:
	var age:=time-start
	var channel_age:=age-cast_s
	var interval:=duration/float(hits)
	var active:=age>=0.0 and channel_age<duration
	var next_contact:=(floorf(maxf(0.0,channel_age)/interval)+1.0)*interval
	var next_launch:=next_contact-flight
	var wind:=clampf((channel_age-next_launch+0.20)/0.20,0.0,1.0)
	var hand:=source+Vector2(31,-55)
	var chest:=target+Vector2(0,-48)
	if active:
		var launch_age:=channel_age-next_launch
		var action:=&"attack_right" if launch_age>=0.0 and launch_age<0.12 else &"cast_right"
		pose(caster,action,maxf(0.0,channel_age-next_launch+0.16))
	else:
		pose(caster,&"idle_right",time)
	var charge_alpha:=smoothstep(0.0,0.14,age)*(0.42+0.58*wind) if active else 0.0
	if channel_age>=0.0 and channel_age>=next_launch and channel_age<next_launch+0.12:
		charge_alpha*=0.25
	frame(charge,"charge",int(maxf(0.0,age)*38.0)%int(meta["charge"]["frames"]),hand,1.28,charge_alpha)
	var last_contact:=-100.0
	for i in range(hits):
		var contact:=float(i+1)*interval
		var launch:=contact-flight
		var q:=clampf((channel_age-launch)/flight,0.0,1.0)
		# Four spiritual flame tokens orbit the caster, each collapses into the hand
		# just before its corresponding projectile. No unrelated ground circle.
		var born:=0.045+float(i)*0.07
		var build:=smoothstep(born,born+0.13,age)
		var theta:=float(i)*TAU/float(hits)+age*0.86-PI/2.0
		var orbit:=source+Vector2(cos(theta)*66.0,sin(theta)*31.0-80.0)
		var merge:=smoothstep(launch-0.15,launch,channel_age)
		var seal_at:=orbit.lerp(hand,merge)
		var seal_alpha:=build*(1.0-smoothstep(launch-0.045,launch,channel_age)) if age>=0.0 else 0.0
		frame(seals[i],"seal-flame",(i*19+int(maxf(0.0,age)*30.0))%int(meta["seal-flame"]["frames"]),seal_at,0.67+0.13*merge,seal_alpha*0.87)
		seals[i].z_index=2 if sin(theta)<0.0 else 4
		var flying:=channel_age>=launch and channel_age<contact
		var arc_height:=18.0+float(i%2)*15.0
		var pos:=hand.lerp(chest,q)+Vector2(0,-sin(q*PI)*arc_height)
		var direction:=Vector2(chest.x-hand.x,chest.y-hand.y-cos(q*PI)*PI*arc_height)
		frame(balls[i],"orb",(i*7+int(maxf(0.0,channel_age-launch)*60.0))%int(meta["orb"]["frames"]),pos,2.15+float(i)*0.09,1.0 if flying else 0.0)
		balls[i].rotation=direction.angle()
		var post:=channel_age-contact
		var peak:=int(meta["burst"]["peak_frame"])
		frame(impacts[i],"burst",maxi(0,peak-1)+int(maxf(0.0,post)*40.0),chest,1.22+float(i)*0.075,(1.0-smoothstep(0.18,0.40,post)) if post>=0.0 and post<0.40 else 0.0)
		if post>=0.0:last_contact=contact
	var since:=channel_age-last_contact
	monster.position=target
	monster.modulate=Color.WHITE
	if since>=0.0 and since<0.23:
		pose(monster,&"hit",since)
		monster.position+=Vector2(7,0)*(1.0-smoothstep(0.04,0.23,since))
		monster.modulate=Color(1.0,0.72,0.42).lerp(Color.WHITE,smoothstep(0.02,0.18,since))
	else:
		pose(monster,&"stand",time)
	while logged<hits and channel_age>=float(logged+1)*interval:
		logged+=1
		print("SPELL_CONTACT ",logged," at=",start+cast_s+float(logged)*interval)

func _process(delta:float)->void:
	t+=delta*speed
	render_at(t)
