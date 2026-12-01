extends Node2D
const CAST := 0.70
const TOTAL := 1.90
const CASTER := Vector2(640,328)
const FIELD := Vector2(530,356)
const SWORD = preload("res://sprites/sword.png")
const SEAL = preload("res://sprites/seal.png")
const BG = preload("res://sprites/game.png")
const CHARGE = preload("res://sprites/charge.png")
const SLASH = preload("res://sprites/slash.png")
const HIT = preload("res://sprites/hit.png")
const TILE := 256
var small: Array[Sprite2D] = []
var hero: Sprite2D
var seal: Sprite2D
var charge: Sprite2D
var slash: Sprite2D
var hit: Sprite2D
var clock := 0.0
var rate := 1.0
var back: Sprite2D

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a == "slow":
			rate = 0.4
	back = Sprite2D.new()
	back.texture = BG
	back.centered = false
	back.scale = Vector2(1280,720)/BG.get_size()
	back.z_index = -20
	add_child(back)
	seal = sprite(SEAL,0)
	seal.scale = Vector2(190,84)/SEAL.get_size()
	seal.position = FIELD
	charge = atlas_sprite(CHARGE,1)
	slash = atlas_sprite(SLASH,4)
	hit = atlas_sprite(HIT,5)
	for i in range(5):
		small.append(sprite(SWORD,2+i%2))
	hero = sprite(SWORD,3)
	render_at(0.0)

func sprite(tex: Texture2D,z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.z_index = z
	add_child(s)
	return s

func atlas_sprite(tex: Texture2D,z: int) -> Sprite2D:
	var s := sprite(tex,z)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	s.material = mat
	s.region_enabled = true
	s.region_filter_clip_enabled = true
	s.region_rect = Rect2(0,0,TILE,TILE)
	return s

func flip(s: Sprite2D,age: float,play_speed: float,at: Vector2,extent: Vector2,tint: Color) -> void:
	var i := int(floor(age*24.0*play_speed))
	s.visible = age >= 0.0 and i < 36
	if not s.visible:
		return
	s.region_rect = Rect2((i%6)*TILE,(i/6)*TILE,TILE,TILE)
	s.position = at
	s.scale = extent/float(TILE)
	s.modulate = tint

func blade(s: Sprite2D,at: Vector2,height: float,rotation_value: float,alpha: float) -> void:
	s.visible = alpha > 0.005
	s.position = at
	s.scale = Vector2.ONE*height/float(SWORD.get_height())
	s.rotation = rotation_value
	s.modulate = Color(1,1,1,alpha)

func render_at(t: float) -> void:
	var p := clampf(t/CAST,0.0,1.0)
	var create := smoothstep(0.03,0.24,p)
	var gather := smoothstep(0.35,0.69,p)
	var tiny := create*(1.0-smoothstep(0.58,0.75,p))
	var high := FIELD+Vector2(0,-137)
	for i in range(small.size()):
		var a := TAU*float(i)/float(small.size())+p*2.9
		var from := CASTER+Vector2(cos(a)*56,sin(a)*24-28)
		var dest := high+Vector2(cos(a)*28,sin(a)*15)
		blade(small[i],from.lerp(dest,gather),40.0,-0.65+cos(a)*0.90,tiny)
	var form := smoothstep(0.58,0.78,p)
	var fall := pow(clampf((p-0.78)/0.22,0.0,1.0),2.0)
	var fade := 1.0-smoothstep(0.10,0.55,t-CAST)
	var h := 150.0
	blade(hero,FIELD+Vector2(0,-h*0.5-82*(1.0-fall)),h,0.0,form*fade)
	seal.modulate = Color(0.38,0.74,0.59,0.58*smoothstep(0.18,0.62,p)*(1.0-smoothstep(0.08,0.85,t-CAST)))
	seal.rotation = t*0.22
	flip(charge,t,3.0,CASTER+Vector2(0,-28),Vector2(130,130),Color(0.55,0.93,0.78,0.8))
	flip(slash,t-0.27,3.0,FIELD+Vector2(35,-70),Vector2(185,185),Color(0.68,0.98,0.84,0.78))
	flip(hit,t-CAST,1.2,FIELD+Vector2(0,-34),Vector2(230,230),Color(1,0.94,0.77,0.9))

func _process(delta: float) -> void:
	clock += delta*rate
	render_at(fmod(clock,TOTAL))
