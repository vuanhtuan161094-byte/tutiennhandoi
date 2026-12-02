extends Node2D
## Data-driven dash composer. Studio source atlas + existing native frame-by-frame actors.
const ACTOR=preload("res://art/native_reuse/aschar48/animations.tres")
const MONSTER=preload("res://art/native_reuse/monster/animations.tres")
const SLASH=preload("res://dash/generated/slash.png")
const HIT=preload("res://dash/generated/hit.png")
const THRUST=preload("res://dash/generated/thrust.png")
const CHARGE=preload("res://dash/generated/charge.png")
var cfg:Dictionary
var meta:Dictionary
var origin:Vector2
var feet:Array[Vector2]=[]
var segments:Array[Dictionary]=[]
var caster:AnimatedSprite2D
var mobs:Array[AnimatedSprite2D]=[]
var ghosts:Array[AnimatedSprite2D]=[]
var trails:Array[Sprite2D]=[]
var cuts:Array[Sprite2D]=[]
var sparks:Array[Sprite2D]=[]
var gather:Sprite2D
var start_s:float
var travel_s:float
var hold_s:float
var total:float
var speed:=1.0
var t:=0.0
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



func vec(a:Array)->Vector2:
	return Vector2(float(a[0]),float(a[1]))

func facing(v:Vector2)->String:
	if absf(v.x)>=absf(v.y)*1.15:
		return "right" if v.x>=0.0 else "left"
	return "front" if v.y>=0.0 else "back"

func frame(s:Sprite2D,name:String,index:int,at:Vector2,sz:float,alpha:float)->void:
	cel(s,index,int(meta[name]["frames"]),at,sz,alpha)

func _ready()->void:
	for arg in OS.get_cmdline_user_args():
		if arg=="slow": speed=0.35
		if arg=="mid": RenderingServer.set_default_clear_color(Color(0.24,0.27,0.29))
	cfg=JSON.parse_string(FileAccess.get_file_as_string("res://dash/case.json"))
	meta=JSON.parse_string(FileAccess.get_file_as_string("res://dash/generated/fundamentals-manifest.json"))
	start_s=float(cfg.start_s)
	travel_s=float(cfg.travel_s)
	hold_s=float(cfg.hold_s)
	origin=vec(cfg.origin)
	for a in cfg.monsters:
		feet.append(vec(a))
	var pos:=origin
	var seen:Dictionary={}
	for i in range(cfg.route.size()):
		var idx:=int(cfg.route[i])
		assert(idx>=0 and idx<feet.size())
		assert(pos.distance_to(feet[idx])>float(cfg.stand_off_px))
		var axis:=pos.direction_to(feet[idx])
		var dest:=feet[idx]-axis*float(cfg.stand_off_px)
		var begin:=start_s+float(i)*(travel_s+hold_s)
		segments.append({"from":pos,"to":dest,"axis":axis,"target":idx,"begin":begin,"contact":begin+travel_s})
		pos=dest
		seen[idx]=true
	assert(feet.size()==5 and segments.size()==8 and seen.size()==5)
	total=start_s+float(segments.size())*(travel_s+hold_s)+float(cfg.recovery_s)
	gather=sprite(CHARGE,2,true)
	for i in range(segments.size()):
		trails.append(sprite(THRUST,2,true))
		cuts.append(sprite(SLASH,4,true))
		sparks.append(sprite(HIT,5,true))
	for i in range(int(cfg.ghost_count)):
		var a:=actor(ACTOR,&"walk_right",origin)
		a.z_index=1
		ghosts.append(a)
	caster=actor(ACTOR,&"idle_right",origin)
	for at in feet:
		mobs.append(actor(MONSTER,&"stand",at))
	render_at(0.0)

func sample(time:float)->Dictionary:
	if time<start_s:
		return {"pos":origin,"axis":Vector2.RIGHT,"clip":"cast" if time>start_s-0.23 else "idle","age":maxf(0.0,time-start_s+0.23),"moving":false}
	var i:=clampi(int((time-start_s)/(travel_s+hold_s)),0,segments.size()-1)
	var seg:Dictionary=segments[i]
	var a:=time-float(seg.begin)
	var q:=clampf(a/travel_s,0.0,1.0)
	var u:=smoothstep(0.0,1.0,q)
	var moving:=a>=0.0 and a<travel_s
	var phase:="walk" if moving else ("attack" if a<travel_s+hold_s else "idle")
	return {"pos":Vector2(seg.from).lerp(Vector2(seg.to),u),"axis":Vector2(seg.axis),"clip":phase,"age":a if moving else maxf(0.0,a-travel_s),"moving":moving}

func render_at(time:float)->void:
	var state:=sample(time)
	caster.position=state.pos
	pose(caster,StringName(str(state.clip)+"_"+facing(state.axis)),float(state.age))
	var charge_age:=time-(start_s-0.28)
	frame(gather,"charge",int(clampf(charge_age/0.28,0.0,1.0)*28.0),origin+Vector2(20,-16),1.0,0.85*smoothstep(0.0,0.10,charge_age)*(1.0-smoothstep(0.20,0.28,charge_age)) if charge_age>=0.0 and time<start_s else 0.0)
	# Temporal pose sampling: authentic old actor cels, no generated silhouettes.
	for i in range(ghosts.size()):
		var a:=ghosts[i]
		var old:=sample(time-float(i+1)*float(cfg.ghost_spacing_s))
		a.position=old.pos
		pose(a,StringName("walk_"+facing(old.axis)),float(old.age))
		a.visible=bool(old.moving) and a.position.distance_to(caster.position)>11.0
		a.modulate=Color(0.38,0.80,1.0,0.34*(1.0-float(i)*0.18))
	# Each contact uses its own source cel, but all instances share three atlas textures.
	for i in range(segments.size()):
		var seg:Dictionary=segments[i]
		var age:=time-float(seg.begin)
		var post:=time-float(seg.contact)
		var axis:Vector2=seg.axis
		var q:=smoothstep(0.0,1.0,clampf(age/travel_s,0.0,1.0))
		var head:=Vector2(seg.from).lerp(Vector2(seg.to),q)
		var trail_alpha:=smoothstep(0.0,0.04,age)*(1.0-smoothstep(0.015,0.125,post)) if age>=0.0 and post<0.125 else 0.0
		frame(trails[i],"thrust",2+int(clampf(age/travel_s,0.0,1.0)*5.0)+int(maxf(0.0,post)*25.0),head-axis*46.0+Vector2(0,-33),float(cfg.trail_scale),trail_alpha*0.78)
		trails[i].rotation=axis.angle()
		var peak:=int(meta["slash"]["peak_frame"])
		var cut_age:=post+0.035
		frame(cuts[i],"slash",maxi(0,peak-1)+int(maxf(0.0,cut_age)*38.0),seg.to,float(cfg.slash_scale),(1.0-smoothstep(0.065,0.21,post)) if cut_age>=0.0 and post<0.21 else 0.0)
		cuts[i].rotation=axis.angle()
		frame(sparks[i],"hit",int(maxf(0.0,post)*40.0),feet[int(seg.target)],float(cfg.hit_scale),(1.0-smoothstep(0.07,0.22,post)) if post>=0.0 and post<0.22 else 0.0)
	for i in range(mobs.size()):
		var a:=mobs[i]
		var last:=-100.0
		var axis:=Vector2.ZERO
		for seg in segments:
			var contact:=float(seg.contact)
			if int(seg.target)==i and contact<=time and contact>last:
				last=contact
				axis=seg.axis
		var post:=time-last
		a.position=feet[i]
		a.modulate=Color.WHITE
		if post>=0.0 and post<0.20:
			pose(a,&"hit",post)
			a.position+=axis*7.0*(1.0-smoothstep(0.015,0.20,post))
			a.modulate=Color(0.74,0.91,1.0).lerp(Color.WHITE,smoothstep(0.02,0.16,post))
		else:
			pose(a,&"stand",time)
	# Actual runtime events logged once, with exact target/landing, for verification.
	while logged<segments.size() and time>=float(segments[logged].contact):
		var seg:Dictionary=segments[logged]
		print("DASH_CONTACT ",logged+1," target=",int(seg.target)+1," at=",float(seg.contact)," landing=",seg.to)
		logged+=1

func _process(delta:float)->void:
	t+=delta*speed
	render_at(minf(t,total))
