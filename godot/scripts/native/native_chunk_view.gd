extends Node2D
## W1 debug terrain chunk. Cached draw commands, one node per loaded chunk.
const World = preload("res://scripts/native/native_world_state.gd")
var coord: Vector2i
var world: RefCounted
func configure(key: Vector2i, source: RefCounted) -> void:
	coord = key
	world = source
	queue_redraw()

func _draw() -> void:
	if world == null:
		return
	for y in range(coord.y * World.CHUNK_SIZE, (coord.y + 1) * World.CHUNK_SIZE):
		for x in range(coord.x * World.CHUNK_SIZE, (coord.x + 1) * World.CHUNK_SIZE):
			var c := Vector2((x-y)*32.0,(x+y)*16.0)
			var points := PackedVector2Array([c,c+Vector2(32,16),c+Vector2(0,32),c+Vector2(-32,16)])
			var tint := Color("#345945") if world.tile_walkable(Vector2i(x,y)) else Color("#26372f")
			if absi(x-256)<4 or absi(y-256)<4:
				tint = Color("#7a6a4e")
			draw_colored_polygon(points,tint)
			draw_polyline(PackedVector2Array([points[0],points[1],points[2],points[3],points[0]]),Color(0,0,0,0.10),1.0)
	if coord == Vector2i(8,8):
		draw_circle(Vector2(0,8210),12.0,Color("#f3d18c"))
