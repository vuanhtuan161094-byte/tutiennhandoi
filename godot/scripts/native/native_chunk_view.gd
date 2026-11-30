extends Node2D
## Chunk-local cached art, source A internal visual candidate. Keep collision authority independent.
const World = preload("res://scripts/native/native_world_state.gd")
const BASE = "res://art/native_reuse/world/"
var coord: Vector2i
var world
var road: Texture2D
var stone: Texture2D
var variant: Texture2D
var vegetation: Array[Texture2D] = []
func configure(key: Vector2i, source) -> void:
	coord = key
	world = source
	road = _texture("env01_assets/roads/stone_axis_a.png")
	stone = _texture("env01_assets/terrain/stone_courtyard.png")
	variant = _texture("env01_assets/terrain/stone_variant.png")
	for id in ["570036","570037","570042","570073"]:
		var tex: Texture2D = _texture("env01_assets/vegetation/"+id+".png")
		if tex != null:
			vegetation.append(tex)
	queue_redraw()
func _texture(path: String) -> Texture2D:
	return load(BASE+path) as Texture2D if ResourceLoader.exists(BASE+path) else null
func _draw() -> void:
	if world == null:
		return
	for y in range(coord.y*World.CHUNK_SIZE,(coord.y+1)*World.CHUNK_SIZE):
		for x in range(coord.x*World.CHUNK_SIZE,(coord.x+1)*World.CHUNK_SIZE):
			var c := Vector2((x-y)*32.0,(x+y)*16.0)
			var p := PackedVector2Array([c,c+Vector2(32,16),c+Vector2(0,32),c+Vector2(-32,16)])
			var walkable: bool = world.tile_walkable(Vector2i(x,y))
			var shade: float = float(posmod(x*13+y*23+x*y,9))/100.0
			var tint := Color("#42624a").lightened(shade) if walkable else Color("#304638").lightened(shade)
			var is_road: bool = absi(x-256)<4 or absi(y-256)<4
			var courtyard: bool = Vector2(x,y).distance_to(World.SAFE)<5.0
			if is_road or courtyard:
				tint = Color("#726b56")
			draw_colored_polygon(p,tint)
			var tile: Texture2D = stone if courtyard else (road if is_road else null)
			if tile != null:
				draw_texture_rect(tile,Rect2(c-Vector2(32,0),Vector2(64,32)),false)
			elif variant != null and posmod(x*13+y*17,23)==0:
				draw_texture_rect(variant,Rect2(c-Vector2(32,0),Vector2(64,32)),false,Color(0.6,0.75,0.6,0.8))
			if not vegetation.is_empty() and not is_road and not courtyard and posmod(x*17+y*31,31)==0:
				var tex: Texture2D = vegetation[posmod(x+y,vegetation.size())]
				var width: float = 92.0
				var height: float = width*tex.get_height()/maxf(1.0,tex.get_width())
				draw_texture_rect(tex,Rect2(c+Vector2(-width/2,16-height),Vector2(width,height)),false)
	if coord == Vector2i(8,8):
		var hall: Texture2D = _texture("pv01_assets/main_hall/510052.png")
		if hall != null:
			draw_texture_rect(hall,Rect2(Vector2(100,8120),Vector2(200,200.0*hall.get_height()/maxf(1.0,hall.get_width()))),false)
