extends "res://preview.gd"
## Presentation candidates only. No damage or gameplay authority.
const THRUST = preload("res://sprites/thrust.png")
const WINDUP := 0.60
const LOOP := 2.85
const ORIGIN := Vector2(405,415)
const FIELD := Vector2(760,415)
var mode := "pierce"
var cast_duration := 0.35
var configured := false
var victims: Array[AnimatedSprite2D] = []
var victim_positions: Array[Vector2] = []
var impacts: Array[Sprite2D] = []
var cuts: Array[Sprite2D] = []
var thrusts: Array[Sprite2D] = []
var fx_nodes: Array[Sprite2D] = []

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg in ["pierce","fan","array"]:
			mode=arg
	super._ready()
	match mode:
		"pierce":
			cast_duration=0.35
			victim_positions.assign([Vector2(630,415),Vector2(770,415),Vector2(910,415)])
		"fan":
			# Native 20 Hz resolve rounds nominal 0.42 s to 0.45 s.
			cast_duration=0.45
			victim_positions.assign([Vector2(650,415),Vector2(635,315),Vector2(635,515),Vector2(785,415)])
		"array":
			cast_duration=0.40
			victim_positions.assign([FIELD,FIELD+Vector2(-75,-48),FIELD+Vector2(75,-48),FIELD+Vector2(0,65)])
	monster.position=victim_positions[0]
	victims.append(monster)
	for i in range(1,victim_positions.size()):
		var mob:=make_actor(MONSTER,&"stand",victim_positions[i])
		mob.visible=not isolated
		victims.append(mob)
	for i in range(victims.size()):
		impacts.append(make_fx(HIT,5))
	for i in range(3):
		cuts.append(make_fx(SLASH,4))
		var s:=make_fx(THRUST,4)
		s.offset=Vector2(-112,-208)
		thrusts.append(s)
	for child in get_children():
		if child is Sprite2D:
			fx_nodes.append(child as Sprite2D)
	configured=true
	render_at(0.0)

func render_at(time: float) -> void:
	if not configured:
		return
	for s in fx_nodes:
		s.hide()
	var age:=time-WINDUP
	var p:=clampf(age/cast_duration,0.0,1.0)
	var post:=age-cast_duration
	caster.position=ORIGIN
	if age<0.0:
		pose(caster,&"idle_right",time,100.0)
	elif post<0.0:
		pose(caster,&"cast_right",age,100.0)
	elif post<0.17 and mode!="array":
		pose(caster,&"attack_right",post,100.0)
	elif mode=="array" and post<0.9:
		pose(caster,&"cast_right",age,100.0)
	else:
		pose(caster,&"idle_right",post,100.0)
	if age>=0.0 and post<0.0:
		show_frame(charge,"spell-charge",int(p*25.0),ORIGIN+Vector2(24,-30),1.05)
		charge.modulate.a=0.7
	match mode:
		"pierce": render_pierce(time,age,p,post)
		"fan": render_fan(time,age,p,post)
		"array": render_array(time,age,p,post)
	for i in range(victims.size()):
		var mob:=victims[i]
		var hit_age:=post
		if mode=="array":
			hit_age=-1.0
			for j in range(1,4):
				var candidate:=post-0.30*float(j)
				if candidate>=0.0:
					hit_age=candidate
		mob.position=victim_positions[i]
		mob.modulate=Color.WHITE
		if hit_age>=0.0 and hit_age<0.17:
			pose(mob,&"hit",hit_age,100.0)
			mob.modulate=Color(0.72,0.94,1.0).lerp(Color.WHITE,smoothstep(0.02,0.16,hit_age))
			show_frame(impacts[i],"hit-spark",int(hit_age*48.0),mob.position+Vector2(0,-38),1.1)
			impacts[i].modulate.a=0.90
		else:
			pose(mob,&"stand",time,100.0)

func render_pierce(time: float,age: float,p: float,post: float) -> void:
	# Directed, narrow projectile: no radial explosion.
	var from:=ORIGIN+Vector2(40,-45)
	var tip:=victim_positions[2]+Vector2(30,-45)
	if age>=0.0 and post<0.0:
		var gather:=smoothstep(0.0,0.6,p)
		blade(hero,from+Vector2(25*gather,0),PI/2.0,0.82,true)
		hero.modulate.a=smoothstep(0.05,0.38,p)
		energize(hero,time,0.85)
	if post>=0.0 and post<0.28:
		# Source thrust contains directional streaks and pierce ring. Tile
		# along the line, not an arbitrary mask or stretched blade image.
		for i in range(3):
			var s:=thrusts[i]
			show_frame(s,"thrust",2+int(post*55.0),from+Vector2(145*i,0),1.45)
			s.rotation=0.0
			s.modulate.a=1.0-smoothstep(0.09,0.28,post)
		var position:=from.lerp(tip,clampf(post/0.12,0.0,1.0))
		blade(hero,position,PI/2.0,1.18,post<0.15)
		hero.modulate.a=1.0-smoothstep(0.11,0.15,post)
		energize(hero,time,1.0)

func render_fan(time: float,age: float,p: float,post: float) -> void:
	# Three independently aimed sword arcs; fan origin is the caster.
	if age>=0.0 and post<0.0:
		for i in range(3):
			var theta:=(float(i)-1.0)*0.40
			var dir:=Vector2.RIGHT.rotated(theta)
			var point:=ORIGIN+Vector2(12,-48)+dir*(35+40*p)
			blade(swords[i],point,theta+PI/2.0,0.48,true)
			swords[i].modulate.a=smoothstep(0.1,0.5,p)
			energize(swords[i],time,0.8)
	if post>=0.0 and post<0.38:
		for i in range(3):
			var theta:=(float(i)-1.0)*0.40
			var dir:=Vector2.RIGHT.rotated(theta)
			var point:=ORIGIN+Vector2(16,-44)+dir*lerpf(75,255,smoothstep(0.0,0.18,post))
			var cut:=cuts[i]
			show_frame(cut,"sword-slash",3+int(post*38.0),point,2.15)
			cut.rotation=theta
			cut.modulate.a=1.0-smoothstep(0.17,0.38,post)
			blade(swords[i],point+dir*28,theta+PI/2.0,0.64,post<0.18)
			swords[i].modulate.a=1.0-smoothstep(0.10,0.18,post)
			energize(swords[i],time,0.9)

func render_array(time: float,age: float,p: float,post: float) -> void:
	# Field remains anchored to the selected location. 3 pulses at
	# +0.30/+0.60/+0.90 s after cast resolve, matching native_action_schedule.
	if age<0.0 or post>1.23:
		return
	var envelope:=smoothstep(0.0,0.25,p)*(1.0-smoothstep(0.93,1.23,post))
	var idx:=int(maxf(age,0.0)*40.0)%int(metadata["rune-circle"]["frames"])
	show_frame(rune,"rune-circle",idx,FIELD,2.55)
	rune.modulate.a=envelope
	show_frame(circle,"magic-circle-cast",mini(36,int(p*36.0)),FIELD,2.3)
	circle.modulate.a=envelope*0.48
	var cycle:=clampf(post,0.0,0.90)
	var wave:=fmod(cycle+0.0001,0.30)
	var drop:=smoothstep(0.15,0.30,wave) if post>=0.0 and post<0.90 else 0.0
	var after:=post-0.90
	for i in range(5):
		var theta:=TAU*float(i)/5.0+age*2.3
		var point:=FIELD+Vector2(cos(theta)*105,sin(theta)*46-75+drop*53)
		blade(swords[i],point,PI,0.62,post<0.94)
		swords[i].modulate.a=envelope*(1.0-smoothstep(0.90,0.94,post))
		energize(swords[i],time,0.90)
	if post>=0.30:
		var latest:=minf(0.90,floorf((post+0.0001)/0.30)*0.30)
		var since:=post-latest
		show_frame(burst,"mana-burst",10+int(since*45.0),FIELD+Vector2(0,-18),1.4)
		burst.modulate.a=0.75*(1.0-smoothstep(0.12,0.30,since))
		burst.visible=since<0.30
		show_frame(slam,"ground-slam",7+int(since*45.0),FIELD,1.5)
		slam.modulate.a=0.60*(1.0-smoothstep(0.10,0.28,since))
		slam.visible=since<0.28

func _process(delta: float) -> void:
	t+=delta*speed
	render_at(fmod(t,LOOP))
