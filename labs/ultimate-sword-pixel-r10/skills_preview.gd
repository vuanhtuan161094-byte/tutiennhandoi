extends "res://preview.gd"
## Presentation candidates only. No damage or gameplay authority.
const THRUST = preload("res://sprites/thrust.png")
const SPIN = preload("res://sprites/spin-slash.png")
const IMPACT_STAR = preload("res://sprites/crit-hit.png")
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
var rings: Array[Sprite2D] = []
var stars: Array[Sprite2D] = []
var secondary_rune: Sprite2D
var launch_ring: Sprite2D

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
		stars.append(make_fx(IMPACT_STAR,4))
	secondary_rune=make_fx(RUNE,0)
	launch_ring=make_fx(SPIN,2)
	for i in range(5):
		cuts.append(make_fx(SLASH,4))
		var s:=make_fx(THRUST,4)
		s.offset=Vector2(-112,-208)
		thrusts.append(s)
		rings.append(make_fx(SPIN,2))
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
		s.rotation=0.0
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
		show_frame(charge,"spell-charge",int(p*32.0),ORIGIN+Vector2(24,-30),1.30)
		charge.modulate.a=0.86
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
		if hit_age>=0.0 and hit_age<0.23:
			var push_dir:=Vector2.RIGHT if mode!="array" else FIELD.direction_to(victim_positions[i])
			mob.position+=push_dir*6.0*(1.0-smoothstep(0.04,0.23,hit_age))
			pose(mob,&"hit",hit_age,100.0)
			mob.modulate=Color(0.72,0.94,1.0).lerp(Color.WHITE,smoothstep(0.02,0.16,hit_age))
			show_frame(impacts[i],"hit-spark",int(hit_age*48.0),victim_positions[i]+Vector2(0,-38),1.35)
			impacts[i].modulate.a=0.95
			var peak:=int(metadata["crit-hit"]["peak_frame"])
			show_frame(stars[i],"crit-hit",maxi(0,peak-2)+int(hit_age*52.0),victim_positions[i]+Vector2(0,-32),0.82 if mode=="array" else 1.05)
			stars[i].modulate=Color(0.83,0.95,1.0,0.78*(1.0-smoothstep(0.08,0.23,hit_age)))
		else:
			pose(mob,&"stand",time,100.0)

func render_pierce(time: float,age: float,p: float,post: float) -> void:
	# Single horizontal attack. No extra damage events or splash radius.
	var origin:=ORIGIN+Vector2(40,-45)
	var tip:=victim_positions[2]+Vector2(35,-45)
	if age>=0.0 and post<0.0:
		var gather:=smoothstep(0.04,0.52,p)
		var launch:=smoothstep(0.73,1.0,p)
		blade(hero,(origin+Vector2(25*gather,0)).lerp(tip,launch),PI/2.0,lerpf(0.90,1.32,gather),true)
		hero.modulate.a=smoothstep(0.05,0.35,p)
		energize(hero,time,1.0)
		show_frame(launch_ring,"spin-slash",int(p*12.0),origin,0.92)
		launch_ring.modulate.a=0.65*(1.0-smoothstep(0.62,0.88,p))
		# Pre-resolve trail follows the leading sword, not the targets.
		if p>=0.73:
			for i in range(3):
				var dist:=float(i)*144.0
				var s:=thrusts[i]
				var active:=launch*origin.distance_to(tip)>=dist
				show_frame(s,"thrust",3+int(p*5.0),origin+Vector2(dist,0),1.47)
				s.visible=s.visible and active
				s.modulate.a=0.86
	if post>=0.0 and post<0.32:
		var peak:=int(metadata["thrust"]["peak_frame"])
		for i in range(3):
			var s:=thrusts[i]
			show_frame(s,"thrust",maxi(0,peak-2)+int(post*48.0),origin+Vector2(146*i,0),1.52)
			s.modulate.a=1.0-smoothstep(0.07,0.32,post)
		blade(hero,tip+Vector2(45*smoothstep(0.0,0.08,post),0),PI/2.0,1.32,post<0.10)
		hero.modulate.a=1.0-smoothstep(0.015,0.10,post)
		energize(hero,time,1.0)
		show_frame(surge,"sword-slash",4+int(post*40.0),tip,1.35)
		surge.rotation=PI/2.0
		surge.modulate.a=0.68*(1.0-smoothstep(0.10,0.27,post))

func render_fan(time: float,age: float,p: float,post: float) -> void:
	var center:=ORIGIN+Vector2(24,-44)
	# Five visual rays, not five additional hits. The existing cone is unchanged.
	for i in range(5):
		var theta:=(float(i)-2.0)*0.23
		var dir:=Vector2.RIGHT.rotated(theta)
		var born:=0.05+absf(float(i)-2.0)*0.06
		if age>=0.0 and post<0.0 and p>=born:
			var dist:=lerpf(36.0,88.0,smoothstep(born,0.66,p))
			var launch:=smoothstep(0.69,1.0,p)
			dist=lerpf(dist,284.0,launch)
			var at:=center+dir*dist
			blade(swords[i],at,theta+PI/2.0,0.59,true)
			swords[i].modulate.a=smoothstep(born,born+0.15,p)
			energize(swords[i],time,1.0)
			if p>=0.69:
				show_frame(cuts[i],"sword-slash",3+int(p*7.0),at-dir*32.0,1.36)
				cuts[i].rotation=theta
				cuts[i].modulate.a=0.78
		if post>=0.0 and post<0.40:
			var at:=center+dir*lerpf(284.0,360.0,smoothstep(0.0,0.17,post))
			show_frame(cuts[i],"sword-slash",4+int(post*43.0),at-dir*42.0,1.72)
			cuts[i].rotation=theta
			cuts[i].modulate.a=(1.0-smoothstep(0.13,0.40,post))*(1.0 if i%2==0 else 0.78)
			blade(swords[i],at,theta+PI/2.0,0.67,post<0.15)
			swords[i].modulate.a=1.0-smoothstep(0.035,0.15,post)
			energize(swords[i],time,1.0)
	if age>=0.0 and post<0.18:
		var f:=int(p*12.0) if post<0.0 else 12+int(post*52.0)
		show_frame(launch_ring,"spin-slash",f,center,1.4)
		launch_ring.modulate.a=0.8*(1.0-smoothstep(0.035,0.18,post))

func render_array(time: float,age: float,p: float,post: float) -> void:
	# Original anchored field, original three pulses, no added damage.
	if age<0.0 or post>1.38:
		return
	var envelope:=smoothstep(0.0,0.25,p)*(1.0-smoothstep(0.99,1.38,post))
	var count:=int(metadata["rune-circle"]["frames"])
	var idx:=int(maxf(age,0.0)*42.0)%count
	show_frame(rune,"rune-circle",idx,FIELD,2.85)
	rune.modulate.a=envelope
	show_frame(secondary_rune,"rune-circle",(idx+29)%count,FIELD,1.95)
	secondary_rune.modulate=Color(0.74,0.62,1.0,envelope*0.76)
	show_frame(circle,"magic-circle-cast",mini(36,int(p*36.0)),FIELD,2.55)
	circle.modulate.a=envelope*0.62
	var pulse:=clampi(int(floor(maxf(0.0,post)/0.30)),0,3)
	var wave:=fmod(maxf(0.0,post),0.30)
	var descending:=smoothstep(0.14,0.30,wave) if post>=0.0 and post<0.90 else 0.0
	for i in range(5):
		var theta:=TAU*float(i)/5.0+age*1.9
		var radius:=lerpf(128.0,88.0,descending)
		var height:=100.0-descending*53.0
		var at:=FIELD+Vector2(cos(theta)*radius,sin(theta)*49-height)
		blade(swords[i],at,PI,0.84,post<0.98)
		swords[i].modulate.a=envelope*(1.0-smoothstep(0.90,0.98,post))
		energize(swords[i],time,1.0)
		if post>=0.0 and post<0.90 and wave>0.16:
			show_frame(cuts[i],"sword-slash",3+int((wave-0.16)*48.0),at+Vector2(0,10),0.88)
			cuts[i].rotation=PI/2.0
			cuts[i].modulate.a=envelope*0.65
	if pulse>=1:
		var since:=post-float(pulse)*0.30
		var strength:=1.0 if pulse==3 else (0.72 if pulse==2 else 0.56)
		var extent:=2.1 if pulse==3 else (1.65 if pulse==2 else 1.38)
		var burst_peak:=int(metadata["mana-burst"]["peak_frame"])
		show_frame(burst,"mana-burst",maxi(0,burst_peak-3)+int(since*46.0),FIELD+Vector2(0,-18),extent)
		burst.modulate.a=strength*(1.0-smoothstep(0.10,0.35,since))
		burst.visible=burst.visible and since<0.35
		show_frame(slam,"ground-slam",7+int(since*42.0),FIELD,extent)
		slam.modulate.a=strength*0.86*(1.0-smoothstep(0.10,0.37,since))
		slam.visible=slam.visible and since<0.37
		var ring_peak:=int(metadata["spin-slash"]["peak_frame"])
		show_frame(rings[0],"spin-slash",maxi(0,ring_peak-2)+int(since*45.0),FIELD,extent*1.05)
		rings[0].modulate.a=strength*(1.0-smoothstep(0.08,0.30,since))
		rings[0].visible=rings[0].visible and since<0.30

func _process(delta: float) -> void:
	t+=delta*speed
	render_at(fmod(t,LOOP))
