extends Node2D
## Ink/Jade R2. Source sprites generated offline; combat remains authoritative.
const ROOT="res://art/approved/vfx/ultimate_sword_r2/"
const SWORD=preload(ROOT+"sword.png")
const GROUND=preload(ROOT+"ground.png")
const VORTEX=preload(ROOT+"vortex.png")
const IMPACT=preload(ROOT+"impact.png")
const RESIDUE=preload(ROOT+"residue.png")
const TIP_OFFSET: float=183.0
var parts: Array[Sprite2D]=[]
var ground: Sprite2D
var vortex: Sprite2D
var blade: Sprite2D
var trail: Sprite2D
var impact: Sprite2D
var residue: Sprite2D
var age: float=0.0
var progress: float=0.0
var field: Vector2
var caster: Vector2
var resolved: bool=false
func _sprite(texture: Texture2D,at: Vector2,scale_value: Vector2,layer: int,atlas: bool=false) -> Sprite2D:
	var s:=Sprite2D.new()
	s.texture=texture
	s.position=at
	s.scale=scale_value
	s.z_index=layer
	if atlas:
		s.region_enabled=true
		s.region_rect=Rect2(0,0,256,256)
		s.region_filter_clip_enabled=true
	add_child(s)
	return s
func _frame(s: Sprite2D,p: float) -> void:
	var i: int=clampi(int(p*15.999),0,15)
	s.region_rect=Rect2((i%4)*256,(i/4)*256,256,256)
func begin(from: Vector2,center: Vector2,_cast_seconds: float) -> void:
	caster=from
	field=center
	ground=_sprite(GROUND,field,Vector2(1.44,0.72),1,true)
	vortex=_sprite(VORTEX,field+Vector2(0,-60),Vector2(1.05,0.67),2,true)
	for i in range(12):
		var s:=_sprite(SWORD,field,Vector2.ONE*0.20,4)
		parts.append(s)
	blade=_sprite(SWORD,field,Vector2.ONE*0.94,4)
	blade.rotation=PI
	trail=_sprite(VORTEX,field,Vector2(0.68,1.22),3,true)
	blade.hide()
	trail.hide()
	pose(0.0)
func retarget(from: Vector2,center: Vector2) -> void:
	caster=from
	field=center
func pose(p: float) -> void:
	if resolved:
		return
	progress=clampf(p,0.0,1.0)
	var q: float=progress
	ground.position=field
	ground.modulate.a=smoothstep(0.0,0.18,q)*0.92
	_frame(ground,q)
	vortex.position=field+Vector2(0,-60-45.0*q)
	_frame(vortex,q)
	vortex.modulate.a=smoothstep(0.05,0.28,q)*(1.0-smoothstep(0.60,0.94,q))*0.8
	for i in range(parts.size()):
		var s: Sprite2D=parts[i]
		var a: float=TAU*float(i)/float(parts.size())+q*3.1
		var gather: float=smoothstep(0.36,0.67,q)
		var r: float=lerpf(143.0+float(i%3)*13.0,10.0,gather)
		var altitude: float=lerpf(70.0+float(i%3)*28.0,218.0,gather)
		s.position=field+Vector2(cos(a)*r,sin(a)*r*0.44-altitude)
		# The tip points along the path toward the converging focus.
		s.rotation=(field+Vector2(0,-218)-s.position).angle()+PI*0.5
		s.scale=Vector2.ONE*lerpf(0.13,0.25,smoothstep(0.1,0.40,q))*(1.0-0.45*gather)
		s.modulate.a=smoothstep(0.04+float(i%4)*0.032,0.27,q)*(1.0-smoothstep(0.52,0.70,q))
		s.z_index=3 if sin(a)<0.0 else 4
	if q>=0.55:
		var fall: float=clampf((q-0.66)/0.34,0.0,1.0)
		var height: float=lerpf(275.0,0.0,fall*fall)
		blade.show()
		blade.position=field+Vector2(0,-TIP_OFFSET*blade.scale.y-height)
		blade.modulate.a=smoothstep(0.55,0.72,q)
		trail.show()
		trail.position=blade.position+Vector2(0,-65)
		trail.modulate.a=smoothstep(0.62,0.82,q)*0.65
		_frame(trail,q)
func strike(center: Vector2) -> void:
	if resolved:
		return
	field=center
	pose(1.0)
	resolved=true
	age=0.0
	for s in parts:
		s.queue_free()
	parts.clear()
	vortex.hide()
	trail.hide()
	# Keep tip at the actual ground contact; no post-hit falling tween.
	blade.position=field+Vector2(0,-TIP_OFFSET*blade.scale.y)
	impact=_sprite(IMPACT,field+Vector2(0,-14),Vector2(1.65,0.91),4,true)
	residue=_sprite(RESIDUE,field,Vector2(1.66,0.83),1,true)
	residue.modulate.a=0.0
	_frame(impact,0.0)
func _process(delta: float) -> void:
	if not resolved:
		return
	age+=delta
	var p: float=clampf(age/0.68,0.0,1.0)
	_frame(impact,p)
	impact.modulate.a=1.0-smoothstep(0.56,1.0,p)
	blade.modulate.a=1.0-smoothstep(0.08,0.43,age)
	ground.modulate.a=0.92*(1.0-smoothstep(0.08,0.75,age))
	var r: float=clampf((age-0.10)/1.05,0.0,1.0)
	_frame(residue,r)
	residue.modulate.a=smoothstep(0.10,0.22,age)*(1.0-smoothstep(0.75,1.15,age))
	if age>=1.2:
		queue_free()
