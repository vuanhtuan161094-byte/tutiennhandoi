extends RefCounted
## Spatial candidate; only isolated Native basic-hit service can defeat actors.
const World = preload("res://scripts/native/native_world_state.gd")
const RNG = preload("res://scripts/native/native_rng.gd")
const ARCHETYPES = ["wolf","serpent","golem","spirit","demon","dragon"]
const NAMES = ["Hắc Phong Lang","U Minh Xà","Thạch Khôi","Linh Hỏa Tinh","Huyết Sát Ma","Giao Long Tàn Huyết"]
const GRADES = ["common","enhanced","elite"]
const RESPAWN_TICKS = {"common":200,"enhanced":600,"elite":1200}
const MAX_ACTIVE: int = 32
var actors: Dictionary = {}
var defeated_until: Dictionary = {}
var active_keys: Array[Vector2i] = []

func sync(world) -> void:
	var keys: Array[Vector2i] = world.active_chunks(1)
	if keys == active_keys:
		return
	active_keys = keys
	var wanted: Dictionary = {}
	for key in keys:
		var rng = RNG.new(key.x * 73856093 ^ key.y * 19349663 ^ 20261129)
		var center := Vector2(key.x*32+16,key.y*32+16) + Vector2(0.5,0.5)
		if key == Vector2i(8,8):
			center = Vector2(256.5,276.5)
		var family: int = int(rng.next_uint32()%6)
		for slot in range(7):
			var id: String = "world.mountain_village.w1.%d.%d.%d" % [key.x,key.y,slot]
			var angle: float = float(slot)*TAU/6.0
			var home: Vector2 = center if slot == 6 else center + Vector2(cos(angle),sin(angle))*3.2
			var archetype: int = family
			var grade: String = "enhanced" if slot == 6 else "common"
			if home.distance_to(World.SAFE) < 14.0 or not world.tile_walkable(Vector2i(home.floor())):
				continue
			wanted[id] = {"id":id,"home":home,"position":home,"archetype":ARCHETYPES[archetype],"name":NAMES[archetype],"grade":grade,"behavior":slot%3,"state":"idle","alive":true}
	for id in actors.keys():
		if not wanted.has(id):
			actors.erase(id)
	var ordered: Array = wanted.keys()
	ordered.sort_custom(func(a,b): return Vector2(wanted[a].home).distance_squared_to(world.position) < Vector2(wanted[b].home).distance_squared_to(world.position))
	for id in ordered:
		if actors.has(id) or actors.size() >= MAX_ACTIVE:
			continue
		var actor: Dictionary = wanted[id]
		actor.alive = world.tick_count >= int(defeated_until.get(id,0))
		actors[id] = actor

func step(world) -> void:
	sync(world)
	for id in defeated_until.keys():
		if world.tick_count >= int(defeated_until[id]):
			defeated_until.erase(id)
	for id in actors:
		var actor: Dictionary = actors[id]
		if not actor.alive:
			if not defeated_until.has(id):
				actor.alive = true
				actor.position = actor.home
				actor.state = "idle"
				actor.erase("combat")
				actor.erase("provoked")
			continue
		var pos: Vector2 = actor.position
		var home: Vector2 = actor.home
		var near: float = pos.distance_to(world.position)
		var target: Vector2 = pos
		var radius: float = 4.0 if int(actor.behavior) == 1 else 8.0
		if int(actor.behavior) == 0 and not bool(actor.get("provoked",false)):
			actor.state = "passive"
		elif world.position.distance_to(World.SAFE) < 14.0 or pos.distance_to(home) > 10.0 or (actor.state == "return" and pos.distance_to(home) > 0.2):
			actor.state = "return"
			target = home
		elif near < radius or (bool(actor.get("provoked",false)) and near < 10.0):
			actor.state = "chase"
			if near > 1.5:
				target = world.position
		elif pos.distance_to(home) > 0.2:
			actor.state = "return"
			target = home
		else:
			actor.state = "idle"
		var next: Vector2 = pos.move_toward(target, 2.0 * World.TICK)
		if world.tile_walkable(Vector2i(next.floor())):
			actor.position = next

## Candidate-only defeat; no canonical reward or save effects.
func mark_defeated(id: String, tick: int) -> bool:
	if not actors.has(id) or not actors[id].alive:
		return false
	var actor: Dictionary = actors[id]
	actor.alive = false
	defeated_until[id] = tick + int(RESPAWN_TICKS[actor.grade])
	return true
