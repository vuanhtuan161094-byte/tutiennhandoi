extends Node2D
## Continuous world-space ground and depth-sorted existing environment sprites.
const World = preload("res://scripts/native/native_world_state.gd")
const BASE = "res://art/native_reuse/world/"
var coord: Vector2i
var world
var vegetation: Array[Texture2D] = []
var scatter: Texture2D
func configure(key: Vector2i,source) -> void:
	coord=key
	world=source
	var shader_mat := ShaderMaterial.new()
	shader_mat.shader=preload("res://scripts/native/native_ground.gdshader")
	material=shader_mat
	for id in ["570036","570037","570038","570041","570042","570043","570171","570172","570181","570185"]:
		var tex: Texture2D=_texture("env01_assets/vegetation/"+id+".png")
		if tex!=null:
			vegetation.append(tex)
	scatter=_texture("env01_assets/roads/stone_scatter.png")
	# Decorations are children with independent material, rendered above ground.
	for y in range(key.y*32,(key.y+1)*32):
		for x in range(key.x*32,(key.x+1)*32):
			var d := Vector2(x,y)-World.SAFE
			var h: int=posmod((x*73856093)^(y*19349663),997)
			var tile := Vector2(x+0.5,y+0.5)
			var camp := Vector2(key.x*32+16.5,key.y*32+16.5)
			if key==Vector2i(8,8):
				camp=Vector2(256.5,276.5)
			var road: bool=absf(d.x)<3.0 or absf(d.y)<3.0
			var p := Vector2((x-y)*32.0,(x+y)*16.0+16)
			if road:
				continue
			if d.length()<7.0 or tile.distance_to(camp)<5.0:
				continue
			var grove: float=sin(float(x)*0.41)*cos(float(y)*0.33)
			var density: int=62 if grove>0.1 else 25
			if not vegetation.is_empty() and h<density:
				var t: Texture2D=vegetation[posmod(h+x+y,vegetation.size())]
				var width: float=64.0+float(h%13)*7.0
				# Match narrow bamboo by height, not by width; keep sprites at a believable scale.
				width=minf(width,140.0*float(t.get_width())/maxf(1.0,float(t.get_height())))
				_decor(t,p,width)
	if key==Vector2i(8,8):
		_building("main_hall/510052_clean.png",Vector2(252,251),205.0)
		_building("residence/510076_clean.png",Vector2(255,250),150.0)
		_building("guidance/510111_clean.png",Vector2(252,258),104.0)
		# Deliberate village-edge planting, outside the main crossing.
		for tile in [Vector2(250,248),Vector2(258,249),Vector2(249,258),Vector2(260,263)]:
			if not vegetation.is_empty():
				var t: Texture2D=vegetation[0]
				_decor(t,Vector2((tile.x-tile.y)*32,(tile.x+tile.y)*16),132.0)
	queue_redraw()
func _texture(path: String) -> Texture2D:
	return load(BASE+path) as Texture2D if ResourceLoader.exists(BASE+path) else null
func _decor(tex: Texture2D,p: Vector2,width: float) -> void:
	var sprite := Sprite2D.new()
	sprite.texture=tex
	sprite.centered=false
	sprite.offset=Vector2(-tex.get_width()*0.5,-tex.get_height())
	sprite.scale=Vector2.ONE*(width/maxf(1.0,tex.get_width()))
	sprite.position=p
	sprite.z_as_relative=false
	sprite.z_index=0
	add_child(sprite)
func _building(path: String,tile: Vector2,width: float) -> void:
	var t: Texture2D=_texture("pv01_assets/"+path)
	if t!=null:
		_decor(t,Vector2((tile.x-tile.y)*32,(tile.x+tile.y)*16),width)
func _draw() -> void:
	if world==null:
		return
	var x: float=coord.x*32.0
	var y: float=coord.y*32.0
	var points := PackedVector2Array([Vector2((x-y)*32,(x+y)*16),Vector2((x+32-y)*32,(x+32+y)*16),Vector2((x-y)*32,(x+y+64)*16),Vector2((x-y-32)*32,(x+y+32)*16)])
	draw_colored_polygon(points,Color.WHITE)
