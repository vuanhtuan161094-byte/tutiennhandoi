extends Node2D
## One Studio composer, three distinct skill mechanisms. Existing actor sprites.
const ACTOR=preload("res://art/native_reuse/aschar48/animations.tres")
const MONSTER=preload("res://art/native_reuse/monster/animations.tres")
const FIST=preload("res://three-dao/masters/fist.png")
const SEAL=preload("res://three-dao/masters/seal.png")
const GOLD_SHADER=preload("res://three-dao/golden.gdshader")
var mode:="fist-ultimate"
var source:=Vector2(470,425)
var target:=Vector2(760,425)
var caster:AnimatedSprite2D
var monster:AnimatedSprite2D
var avatar:AnimatedSprite2D
var hero:Sprite2D
var echoes:Array[Sprite2D]=[]
var materials:Dictionary={}
var manifest:Dictionary
var t:=0.0
var speed:=1.0
var logged:=false
var expired:=false
const START:=0.45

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




func material(name:String,z:int)->Sprite2D:
	var tex:=load("res://three-dao/"+mode+"/"+name+".png") as Texture2D
	assert(tex!=null)
	var node:=sprite(tex,z,true)
	materials[name]=node
	return node

func frame(name:String,index:int,at:Vector2,sz:float,alpha:float)->void:
	var n:=int(manifest[name]["frames"])
	cel(materials[name],index,n,at,sz,alpha)

func solid(node:Sprite2D,at:Vector2,sz:float,alpha:float,angle:float=0.0)->void:
	node.visible=alpha>0.001
	node.position=at.round()
	node.rotation=angle
	node.scale=Vector2.ONE*sz
	node.modulate=Color(1,1,1,clampf(alpha,0.0,1.0))

func _ready()->void:
	for arg in OS.get_cmdline_user_args():
		if arg in ["fist-ultimate","body-ultimate","artifact-suppress"]: mode=arg
		if arg=="slow": speed=0.35
	manifest=JSON.parse_string(FileAccess.get_file_as_string("res://three-dao/"+mode+"/manifest.json"))
	caster=actor(ACTOR,&"idle_right",source)
	monster=actor(MONSTER,&"stand",target)
	if mode=="body-ultimate":
		avatar=actor(ACTOR,&"idle_right",source)
		avatar.z_index=1
		avatar.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		var mat:=ShaderMaterial.new()
		mat.shader=GOLD_SHADER
		avatar.material=mat
		material("shield",2)
		material("blessing",4)
		material("heal",5)
	else:
		material("charge",4)
		material("slam",2)
		material("hit",5)
		hero=sprite(FIST if mode=="fist-ultimate" else SEAL,4)
		for i in range(3):
			echoes.append(sprite(FIST if mode=="fist-ultimate" else SEAL,1))
	render_at(0.0)

func react(post:float)->void:
	monster.position=target
	monster.modulate=Color.WHITE
	if post>=0.0 and post<0.28:
		pose(monster,&"hit",post)
		monster.position+=Vector2(13,0)*(1.0-smoothstep(0.045,0.28,post))
		monster.modulate=Color(1.0,0.76,0.51).lerp(Color.WHITE,smoothstep(0.025,0.17,post))
	else: pose(monster,&"stand",t)

func heavy(age:float)->void:
	var fist:=mode=="fist-ultimate"
	var cast_s:=1.0 if fist else 1.1
	var post:=age-cast_s
	var p:=clampf(age/cast_s,0.0,1.0)
	if age<0.0: pose(caster,&"idle_right",t)
	elif post<0.0: pose(caster,&"cast_right",age)
	elif post<0.26: pose(caster,&"attack_right",post)
	else: pose(caster,&"idle_right",post)
	var charge_alpha:=smoothstep(0.0,0.14,p)*(1.0-smoothstep(0.62,0.90,p)) if age>=0.0 else 0.0
	frame("charge",int(p*42.0),source+Vector2(27,-53),1.65,charge_alpha)
	var form:=smoothstep(0.15,0.57,p)
	var fall:=pow(clampf((p-0.73)/0.27,0.0,1.0),2.0)
	var size:=lerpf(0.45,2.15,form) if fist else lerpf(0.45,1.95,form)
	var lift:=lerpf(0.0,104.0,smoothstep(0.15,0.65,p))
	var end:=target+Vector2(0,-45.0-float(hero.texture.get_height())*size*0.30)
	var staging:=source+Vector2(65,-100-lift)
	var above:=target+Vector2(0,-210.0)
	var pos:=staging.lerp(above,smoothstep(0.35,0.70,p)).lerp(end,fall)
	var alpha:=form*(1.0-smoothstep(0.045,0.25,post)) if age>=0.0 else 0.0
	if fist:
		solid(hero,pos,size,alpha,-0.12*(1.0-fall))
		for i in range(3):
			var lag:=clampf(p-0.045*float(i+1),0.0,1.0)
			var old_fall:=pow(clampf((lag-0.73)/0.27,0.0,1.0),2.0)
			var at:=above.lerp(end,old_fall)
			solid(echoes[i],at,size,alpha*(0.24-0.05*float(i))*smoothstep(0.75,0.85,p)*(1.0-smoothstep(0.01,0.11,post)))
	else:
		# Three subordinate manifestations feed the main jade seal, no extra damage packets.
		for i in range(3):
			var theta:=float(i)*TAU/3.0+p*TAU*0.64
			var orbit:=source+Vector2(cos(theta)*74.0,sin(theta)*36.0-105.0)
			var merge:=smoothstep(0.28,0.58,p)
			solid(echoes[i],orbit.lerp(staging,merge),0.62,form*(1.0-merge),0.10*sin(theta))
		solid(hero,pos,size,alpha,0.0)
	frame("slam",int(maxf(0.0,post)*36.0),target,1.65 if fist else 1.45,(1.0-smoothstep(0.35,1.12,post)) if post>=0.0 and post<1.12 else 0.0)
	frame("hit",int(maxf(0.0,post)*40.0),target,1.6,(1.0-smoothstep(0.06,0.27,post)) if post>=0.0 and post<0.27 else 0.0)
	react(post)
	if not logged and post>=0.0:
		print("DAO_EVENT impact ",mode," at=",START+cast_s)
		logged=true

func body(age:float)->void:
	pose(caster,&"cast_right" if age>=0.0 and age<0.28 else &"idle_right",maxf(0.0,age))
	pose(monster,&"stand",t)
	var envelope:=smoothstep(0.0,0.16,age)*(1.0-smoothstep(4.75,5.0,age)) if age>=0.0 else 0.0
	pose(avatar,&"idle_right",maxf(0.0,age))
	avatar.position=source+Vector2(0,-7)
	avatar.scale*=lerpf(1.04,1.55,smoothstep(0.0,0.24,age))
	avatar.visible=envelope>0.001
	avatar.modulate=Color(1,1,1,0.40*envelope)
	frame("shield",int(maxf(0.0,age)*30.0)%72,source,1.8,0.76*envelope)
	frame("blessing",int(maxf(0.0,age)*30.0)%90,source,1.15,0.55*envelope)
	frame("heal",int(maxf(0.0,age)*30.0),source,1.2,(1.0-smoothstep(0.40,1.15,age)) if age>=0.0 and age<1.15 else 0.0)
	if age>=0.0 and not logged:
		print("DAO_EVENT shield_start ",mode," at=",START)
		logged=true
	if age>=5.0 and not expired:
		print("DAO_EVENT shield_end ",mode," at=",START+5.0)
		expired=true

func render_at(time:float)->void:
	var age:=time-START
	if mode=="body-ultimate": body(age)
	else: heavy(age)

func _process(delta:float)->void:
	t+=delta*speed
	render_at(t)
