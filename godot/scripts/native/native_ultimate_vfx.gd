extends Node2D
## Original sprite-composed benchmark. Rendering only; no hit or reward authority.
const ROOT="res://art/approved/vfx/ultimate_sword/"
const SWORD=preload(ROOT+"sword.svg")
const SEAL=preload(ROOT+"seal.svg")
const BURST=preload(ROOT+"burst.svg")
const WAVE=preload(ROOT+"wave.svg")
var parts: Array[Sprite2D]=[]
var seal: Sprite2D
var age: float=0.0
var duration: float=0.7
var phase: int=0
var caster: Vector2
var field: Vector2
var resolved: bool=false
func _sprite(texture: Texture2D,at: Vector2,scale_value: Vector2,layer: int,additive: bool=false) -> Sprite2D:
	var s:=Sprite2D.new()
	s.texture=texture
	s.position=at
	s.scale=scale_value
	s.z_index=layer
	if additive:
		var m:=CanvasItemMaterial.new()
		m.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD
		s.material=m
	add_child(s)
	return s
func begin(from: Vector2,center: Vector2,cast_seconds: float) -> void:
	caster=from
	field=center
	duration=maxf(0.12,cast_seconds)
	seal=_sprite(SEAL,field,Vector2(0.73,0.365),1)
	seal.modulate.a=0.0
	for i in range(12):
		var s:=_sprite(SWORD,field,Vector2.ONE*0.16,4)
		s.modulate.a=0.0
		parts.append(s)
func retarget(from: Vector2,center: Vector2) -> void:
	caster=from
	field=center
func strike(center: Vector2) -> void:
	if resolved:
		return
	resolved=true
	phase=1
	age=0.0
	field=center
	seal.position=field
	for s in parts:
		s.queue_free()
	parts.clear()
	var blade:=_sprite(SWORD,field+Vector2(0,-145),Vector2.ONE*0.82,4)
	blade.rotation=PI
	var fall:=create_tween().set_parallel(true)
	fall.tween_property(blade,"position",field+Vector2(0,-105),0.085)
	fall.tween_property(blade,"modulate:a",0.0,0.48).set_delay(0.12)
	fall.chain().tween_callback(blade.queue_free)
	var flash:=_sprite(BURST,field+Vector2(0,-12),Vector2.ONE*0.66,4,true)
	var t:=create_tween().set_parallel(true)
	t.tween_property(flash,"scale",Vector2.ONE*1.03,0.30)
	t.tween_property(flash,"modulate:a",0.0,0.44)
	t.chain().tween_callback(flash.queue_free)
	for i in range(2):
		var wave:=_sprite(WAVE,field,Vector2(0.15,0.075),1,true)
		var tw:=create_tween().set_parallel(true)
		tw.tween_property(wave,"scale",Vector2(1.02,0.51),0.60).set_delay(i*0.12)
		tw.tween_property(wave,"modulate:a",0.0,0.50).set_delay(i*0.12+0.12)
		tw.chain().tween_callback(wave.queue_free)
	for i in range(16):
		var a: float=TAU*float(i)/16.0
		var spark:=_sprite(SWORD,field+Vector2(0,-22),Vector2(0.036,0.065),4,true)
		var dest: Vector2=field+Vector2(cos(a)*165.0,sin(a)*82.0-34.0)
		spark.rotation=a+PI*0.5
		var tw:=create_tween().set_parallel(true)
		tw.tween_property(spark,"position",dest,0.48)
		tw.tween_property(spark,"modulate:a",0.0,0.48)
		tw.chain().tween_callback(spark.queue_free)
func _process(delta: float) -> void:
	age+=delta
	if resolved:
		seal.modulate.a=maxf(0.0,0.9-age/0.88)
		if age>=0.95:
			queue_free()
		return
	var p: float=clampf(age/duration,0.0,1.0)
	seal.position=field
	seal.modulate.a=minf(0.92,p*4.0)
	seal.rotation=p*0.35
	for i in range(parts.size()):
		var a: float=TAU*float(i)/float(parts.size())+p*1.8
		var radius: float=lerpf(160.0,42.0,smoothstep(0.20,1.0,p))
		var s: Sprite2D=parts[i]
		s.position=field+Vector2(cos(a)*radius,sin(a)*radius*0.42-lerpf(95.0,175.0,p))
		s.rotation=(field+Vector2(0,-50)-s.position).angle()+PI*0.5
		s.scale=Vector2.ONE*lerpf(0.11,0.25,p)
		s.modulate.a=minf(1.0,p*5.0)
	if age>duration+0.6:
		queue_free()
