extends RefCounted
## Spatial candidate; only isolated Native basic-hit service can defeat actors.
const World = preload("res://scripts/native/native_world_state.gd")
const RNG = preload("res://scripts/native/native_rng.gd")
const ARCHETYPES = ["wolf","serpent","golem","spirit","demon","dragon"]
const NAMES = ["Hắc Phong Lang","U Minh Xà","Thạch Khôi","Linh Hỏa Tinh","Huyết Sát Ma","Giao Long Tàn Huyết"]
const GRADES = ["common","enhanced","elite"]
const RESPAWN_TICKS = {"common":200,"enhanced":600,"elite":1200}
const MAX_ACTIVE: int = 32
# Six close attack positions within the existing 2-tile melee reach.
const MELEE_SLOTS: int = 6
const MELEE_RADIUS: float = 1.78
const WAIT_SLOTS: int = 8
const WAIT_RADIUS: float = 2.65
const PERSONAL_SPACE: float = 1.28
const HERO_CLEARANCE: float = 1.12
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

# Stable reserved positions rather than every monster steering into the hero's feet.
func _claim_attack_position(actor: Dictionary, world, occupied: Dictionary) -> Vector2:
	var origin: Vector2 = world.position
	var pos: Vector2 = actor.position
	var previous: int = int(actor.get("approach_slot",-1))
	for ring in range(2):
		var count: int = MELEE_SLOTS if ring==0 else WAIT_SLOTS
		var radius: float = MELEE_RADIUS if ring==0 else WAIT_RADIUS
		var best: int = -1
		var best_score: float = INF
		var best_pos: Vector2 = origin
		for i in range(count):
			var slot: int = i if ring==0 else MELEE_SLOTS+i
			if occupied.has(slot):
				continue
			var angle: float = PI/12.0 + float(i)*TAU/float(count) + (PI/8.0 if ring==1 else 0.0)
			var point: Vector2 = origin + Vector2.from_angle(angle)*radius
			if point.distance_to(World.SAFE)<14.0 or not world.tile_walkable(Vector2i(point.floor())):
				continue
			var score: float = point.distance_squared_to(pos) - (2.2 if slot==previous else 0.0)
			if score<best_score:
				best_score=score
				best=slot
				best_pos=point
		if best>=0:
			occupied[best]=true
			actor["approach_slot"]=best
			return best_pos
	actor.erase("approach_slot")
	var outward: Vector2 = origin.direction_to(pos)
	if outward.is_zero_approx():
		outward=Vector2.RIGHT
	return origin+outward*3.25

func step(world) -> void:
	sync(world)
	for id in defeated_until.keys():
		if world.tick_count >= int(defeated_until[id]):
			defeated_until.erase(id)
	var occupied: Dictionary = {}
	var snapshot: Dictionary = {}
	for id in actors:
		if bool(actors[id].alive):
			snapshot[id]=Vector2(actors[id].position)
	for id in actors:
		var actor: Dictionary = actors[id]
		if not actor.alive:
			if not defeated_until.has(id):
				actor.alive = true
				actor.position = actor.home
				actor.state = "idle"
				actor.erase("combat")
				actor.erase("provoked")
				actor.erase("approach_slot")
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
			target = _claim_attack_position(actor,world,occupied)
		elif pos.distance_to(home) > 0.2:
			actor.state = "return"
			target = home
		else:
			actor.state = "idle"
		if actor.state!="chase":
			actor.erase("approach_slot")
		var speed: float = 2.0 * World.TICK
		var next: Vector2 = pos.move_toward(target,speed)
		if actor.state=="chase":
			# Soft local separation: keep moving even when paths cross; no teleport or hard wall.
			var push := Vector2.ZERO
			for other_id in snapshot:
				if other_id==id:
					continue
				var gap: Vector2 = pos-Vector2(snapshot[other_id])
				var distance: float = gap.length()
				if distance<PERSONAL_SPACE:
					var direction: Vector2 = gap/distance if distance>0.001 else world.position.direction_to(target)
					push+=direction*(1.0-distance/PERSONAL_SPACE)
			next=pos+((next-pos)+push.limit_length(1.0)*speed*0.45).limit_length(speed)
			# Route tangentially around the player instead of cutting across the character.
			if next.distance_to(world.position)<HERO_CLEARANCE:
				var outward: Vector2 = world.position.direction_to(pos)
				if outward.is_zero_approx():
					outward=world.position.direction_to(target)
				if outward.is_zero_approx():
					outward=Vector2.RIGHT
				if near<HERO_CLEARANCE:
					next=pos+outward*speed
				else:
					var tangent: Vector2 = outward.orthogonal()
					if tangent.dot(target-pos)<0.0:
						tangent=-tangent
					next=pos+(tangent+outward*0.2).normalized()*speed
		if actor.state!="chase" and near<HERO_CLEARANCE and world.position.distance_to(World.SAFE)>=14.0:
			var away: Vector2=world.position.direction_to(pos)
			if away.is_zero_approx():
				away=Vector2.RIGHT
			next=pos+away*speed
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
