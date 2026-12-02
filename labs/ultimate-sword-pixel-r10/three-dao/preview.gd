extends Node2D
## One Studio composer, three distinct skill mechanisms. Existing actor sprites.
const ACTOR=preload("res://art/native_reuse/aschar48/animations.tres")
const MONSTER=preload("res://art/native_reuse/monster/animations.tres")
const QI_SHADER=preload("res://three-dao/qi.gdshader")
const GOLD_SHADER=preload("res://three-dao/golden.gdshader")
var mode:="fist-ultimate"
var source:=Vector2(470,425)
var target:=Vector2(760,425)
var caster:AnimatedSprite2D
var monster:AnimatedSprite2D
var avatar:AnimatedSprite2D
var hero:Sprite2D
var master_offset:=Vector2.ZERO
var energy:Sprite2D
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
		if mode=="fist-ultimate":
			material("slam",2)
			material("hit",5)
			material("wake",2)
		else:
			material("press",1)
			material("burst",5)
		var master_name:="fist" if mode=="fist-ultimate" else "seal"
		var master_path:="res://three-dao/masters/"+master_name
		var tex:=load(master_path+".png") as Texture2D
		assert(tex!=null,"Missing source-first master")
		var report:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(master_path+"-import.json"))
		var anchor:=Vector2(float(report.anchor[0]),float(report.anchor[1]))
		master_offset=tex.get_size()*0.5-anchor
		hero=sprite(tex,4)
		hero.offset=master_offset
		var spirit_mat:=ShaderMaterial.new()
		spirit_mat.shader=QI_SHADER
		spirit_mat.set_shader_parameter("master_energy",true)
		hero.material=spirit_mat
		for i in range(3):
			var echo:=sprite(tex,1)
			echo.offset=master_offset
			echo.material=spirit_mat
			echoes.append(echo)
		if mode=="fist-ultimate" and ResourceLoader.exists(master_path+"-energy.png"):
			energy=sprite(load(master_path+"-energy.png") as Texture2D,5)
			energy.offset=master_offset
			var mat:=ShaderMaterial.new()
			mat.shader=QI_SHADER
			energy.material=mat
	render_at(0.0)

func react(post:float)->void:
	monster.position=target
	monster.modulate=Color.WHITE
	if post>=0.0 and post<0.28:
		pose(monster,&"hit",post)
		monster.position+=Vector2(13,0)*(1.0-smoothstep(0.045,0.28,post))
		monster.modulate=Color(1.0,0.76,0.51).lerp(Color.WHITE,smoothstep(0.025,0.17,post))
	else: pose(monster,&"stand",t)

func fist_motion(age:float)->void:
	var post:=age-1.0
	var p:=clampf(age,0.0,1.0)
	var active:=age>=0.0
	var release:=smoothstep(0.72,1.0,p)
	var surge:=pow(clampf((p-0.74)/0.26,0.0,1.0),2.6)
	var recoil:=smoothstep(0.0,0.18,post)
	caster.position=source+Vector2(-9.0*sin(p*PI)*(1.0-release)+19.0*release*(1.0-recoil),0)
	if age<0.0: pose(caster,&"idle_right",t)
	elif p<0.72: pose(caster,&"cast_right",age)
	elif post<0.23: pose(caster,&"attack_right",maxf(0.0,age-0.72))
	else: pose(caster,&"idle_right",post)
	var hand:=caster.position+Vector2(33,-52)
	var chest:=target+Vector2(-14,-47)
	var sz:=lerpf(0.28,1.24,smoothstep(0.18,0.83,p))
	var start_at:=hand+Vector2(22*sz,0)
	var end_at:=chest-Vector2(93*sz,0)
	var at:=start_at.lerp(end_at,surge)-Vector2(19*recoil,0)
	var alpha:=smoothstep(0.18,0.42,p)*(1.0-smoothstep(0.035,0.25,post)) if active else 0.0
	solid(hero,at,sz,alpha)
	(hero.material as ShaderMaterial).set_shader_parameter("phase",age)
	if is_instance_valid(energy):
		solid(energy,at,sz,alpha)
		(energy.material as ShaderMaterial).set_shader_parameter("phase",age)
	for i in range(3):
		var u:=pow(clampf((p-0.74-0.035*float(i+1))/0.26,0.0,1.0),2.6)
		solid(echoes[i],start_at.lerp(end_at,u),sz,alpha*(0.24-0.055*float(i))*smoothstep(0.78,0.90,p)*(1.0-recoil))
	frame("charge",int(p*42.0),hand,1.25,smoothstep(0.0,0.14,p)*(1.0-release) if active else 0.0)
	var tail:=smoothstep(0.75,0.84,p)*(1.0-smoothstep(0.02,0.16,post)) if active else 0.0
	frame("wake",2+int(release*5.0),at-Vector2(50,-25),1.2,tail*0.72)
	frame("hit",int(maxf(0.0,post)*38.0),target,2.0,(1.0-smoothstep(0.14,0.48,post)) if post>=0.0 and post<0.48 else 0.0)
	frame("slam",int(maxf(0.0,post)*34.0),target,1.28,0.7*(1.0-smoothstep(0.30,0.95,post)) if post>=0.0 and post<0.95 else 0.0)
	react(post)
	if not logged and post>=0.0:
		print("DAO_EVENT impact ",mode," at=",START+1.0)
		logged=true

func artifact_motion(age:float)->void:
	var post:=age-1.1
	var p:=clampf(age/1.1,0.0,1.0)
	var active:=age>=0.0
	caster.position=source
	if age<0.0:pose(caster,&"idle_right",t)
	elif post<0.13:pose(caster,&"cast_right",age)
	else:pose(caster,&"idle_right",post)
	var hover:=source+Vector2(65,-116)
	var crown:=target+Vector2(0,-206)
	var merge:=smoothstep(0.24,0.56,p)
	var command:=smoothstep(0.44,0.77,p)
	var press:=pow(clampf((p-0.80)/0.20,0.0,1.0),1.55)
	var return_q:=smoothstep(0.19,0.70,post)
	var size:=lerpf(0.38,1.36,smoothstep(0.25,0.72,p))*(1.0-0.65*return_q)
	var at:=hover.lerp(crown,command).lerp(target+Vector2(0,-95),press).lerp(hover,return_q)
	var alpha:=smoothstep(0.06,0.26,p)*(1.0-smoothstep(0.62,0.91,post)) if active else 0.0
	solid(hero,at,size,alpha,0.035*sin(age*5.0)*(1.0-press))
	(hero.material as ShaderMaterial).set_shader_parameter("phase",age)
	for i in range(3):
		var theta:=float(i)*TAU/3.0+age*5.2
		var orbit:=source+Vector2(cos(theta)*78.0,sin(theta)*33.0-86.0)
		solid(echoes[i],orbit.lerp(hover,merge),0.29,alpha*(1.0-merge)*0.25,0.08*sin(theta))
	frame("charge",int(p*42.0),source+Vector2(22,-42),1.10,alpha*(1.0-command)*0.8)
	var lock:=smoothstep(0.63,0.88,p)*(1.0-smoothstep(0.19,0.65,post)) if active else 0.0
	frame("press",int(maxf(0.0,age)*45.0)%120,target,lerpf(2.25,1.30,press),lock*0.73)
	var peak:=int(manifest["burst"]["peak_frame"])
	frame("burst",maxi(0,peak-2)+int(maxf(0.0,post)*33.0),target+Vector2(0,-13),1.55,(1.0-smoothstep(0.23,0.67,post)) if post>=0.0 and post<0.67 else 0.0)
	react(post)
	if not logged and post>=0.0:
		print("DAO_EVENT impact ",mode," at=",START+1.1)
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
	frame("shield",int(maxf(0.0,age)*30.0)%72,source,1.8,0.23*envelope)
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
	elif mode=="fist-ultimate": fist_motion(age)
	else: artifact_motion(age)

func _process(delta:float)->void:
	t+=delta*speed
	render_at(t)
