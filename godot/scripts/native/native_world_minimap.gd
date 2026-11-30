extends Control
var scene
func _draw() -> void:
	if scene==null:
		return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#213b35"))
	var center: Vector2=size*0.5
	var scale_factor: float=2.0
	var origin: Vector2=scene.world.position
	var safe: Vector2=center+(scene.World.SAFE-origin)*scale_factor
	draw_circle(safe,14.0*scale_factor,Color("#b3c88a55"))
	draw_circle(safe,3,Color("#dfce8a"))
	for actor in scene.spawn.actors.values():
		var p: Vector2=center+(Vector2(actor.position)-origin)*scale_factor
		if actor.alive and Rect2(Vector2.ZERO,size).has_point(p):
			draw_circle(p,2.5,Color("#d88472"))
	draw_circle(center,5,Color("#e9e8dc"))
	draw_circle(center,2,Color("#4db7c6"))
	draw_rect(Rect2(Vector2.ZERO,size),Color("#988b63"),false,1.0)
