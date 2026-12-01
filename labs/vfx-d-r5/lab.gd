extends Node2D

const LIGHT = preload("res://texture_light.gdshader")
const SLASH = preload("res://slash_uv.gdshader")
const CENTER = Vector2(735, 392)
const CASTER = Vector2(385, 425)
const PERIOD = 3.2
var elapsed := 0.0
var background := Color(0.026, 0.038, 0.047)
var layers := {}
var mode := "dark"

func _ready() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg == "bright":
			mode = "bright"
			background = Color(0.46, 0.46, 0.42)
		elif arg == "mid":
			mode = "mid"
			background = Color(0.14, 0.19, 0.18)
	queue_redraw()
	make_layer("charge", "tx_aura04_256.png", Color(0.20,0.74,0.60), 1)
	make_layer("core", "tx_glow01_128.png", Color(0.85,1.0,0.92), 2)
	make_layer("trail", "tx_directional_aura02_256.png", Color(0.42,0.94,0.75), 3)
	make_layer("slash_outer", "tx_slash01_256.png", Color(0.15,0.58,0.42), 4, true)
	make_layer("slash_core", "tx_slash01_256.png", Color(0.83,1.0,0.90), 5, true)
	make_layer("impact", "tx_glow01_128.png", Color(1.0,0.93,0.65), 6)
	make_layer("ring", "tx_shockring02_256.png", Color(0.34,0.84,0.68), 7)
	make_layer("secondary", "tx_shockring04_256.png", Color(0.75,0.92,0.66), 8)
	make_layer("smoke", "tx_smoke01_256.png", Color(0.21,0.34,0.31), 0)
	for i in range(18):
		make_layer("spark_%d" % i, "tx_star01_256.png", Color(0.90,0.93,0.66), 9)
	render_at(0.0)

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720), background)

func make_layer(key: String, file: String, tint: Color, order: int, curved: bool = false) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://textures/" + file) as Texture2D
	assert(sprite.texture != null, file)
	var mat := ShaderMaterial.new()
	mat.shader = SLASH if curved else LIGHT
	mat.set_shader_parameter("tint",tint)
	sprite.material = mat
	sprite.z_index = order
	sprite.visible = false
	add_child(sprite)
	layers[key] = sprite

func place(key: String, pos: Vector2, size: Vector2, angle: float, energy: float) -> void:
	var sprite: Sprite2D = layers[key]
	sprite.visible = energy > 0.002
	if not sprite.visible:
		return
	sprite.position = pos
	sprite.scale = size / sprite.texture.get_size()
	sprite.rotation = angle
	(sprite.material as ShaderMaterial).set_shader_parameter("power",energy)

func envelope(t: float, start: float, peak: float, stop: float) -> float:
	if t < start or t >= stop:
		return 0.0
	if t < peak:
		return smoothstep(start,peak,t)
	return 1.0-smoothstep(peak,stop,t)

func render_at(t: float) -> void:
	var charge := envelope(t,0.08,0.78,1.21)
	place("charge",CASTER+Vector2(0,-65),Vector2(120+95*charge,180+105*charge),0.0,charge*0.62)
	place("core",CASTER+Vector2(0,-72),Vector2(95,95),0.0,charge*0.52)
	var flight := clampf((t-0.98)/0.37,0.0,1.0)
	var point := CASTER.lerp(CENTER,flight)
	place("trail",point,Vector2(280,90),-0.15,envelope(t,0.98,1.14,1.43)*0.75)
	var sweep_t := clampf((t-1.08)/0.44,0.0,1.0)
	var strike := envelope(t,1.08,1.30,1.75)
	for key in ["slash_outer","slash_core"]:
		var outer: bool = key == "slash_outer"
		var size := Vector2(680,385) if outer else Vector2(640,355)
		place(key,CENTER+Vector2(-65,-70),size,-0.17,strike*(0.46 if outer else 0.98))
		var s: Sprite2D = layers[key]
		var mat := s.material as ShaderMaterial
		mat.set_shader_parameter("progress",sweep_t)
		mat.set_shader_parameter("radial_width",0.28 if outer else 0.12)
	var shock := clampf((t-1.38)/0.90,0.0,1.0)
	place("impact",CENTER,Vector2(190,125),0.0,envelope(t,1.35,1.42,1.68)*0.87)
	place("ring",CENTER+Vector2(0,44),Vector2(95+540*shock,40+185*shock),0.0,envelope(t,1.38,1.50,2.23)*0.72)
	place("secondary",CENTER+Vector2(0,40),Vector2(60+380*shock,30+145*shock),0.11,envelope(t,1.43,1.62,2.15)*0.31)
	place("smoke",CENTER,Vector2(180+170*shock,135+80*shock),0.2,envelope(t,1.45,1.82,2.85)*0.23)
	for i in range(18):
		var angle := float(i)*2.399963
		var delay := float(i%5)*0.025
		var age := clampf((t-1.40-delay)/0.66,0.0,1.0)
		var distance := (80.0+float(i%7)*24.0)*age
		var pos := CENTER+Vector2(cos(angle)*distance,sin(angle)*distance*0.58-65.0*age)
		var extent := 16.0+float(i%3)*7.0
		place("spark_%d"%i,pos,Vector2(extent*(1.0-age*0.6),extent*(1.0-age*0.6)),angle,envelope(t,1.40+delay,1.47+delay,2.06+delay)*0.8)

func _process(delta: float) -> void:
	elapsed += delta
	render_at(fmod(elapsed,PERIOD))
