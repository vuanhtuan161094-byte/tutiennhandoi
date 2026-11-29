extends RefCounted
## Native spatial candidate. No combat/reward authority until parity is proven.
const MAP_SIZE: int = 512
const CHUNK_SIZE: int = 32
const TICK: float = 0.05
const SAFE: Vector2 = Vector2(256.5, 256.5)
const MOVE_SPEED: float = 5.0 # reversible W1 candidate tuning
var position: Vector2 = SAFE
var previous_position: Vector2 = SAFE
var destination: Vector2 = SAFE
var tick_count: int = 0
var discovered_safe: bool = true

func tile_walkable(tile: Vector2i) -> bool:
	if tile.x < 0 or tile.y < 0 or tile.x >= MAP_SIZE or tile.y >= MAP_SIZE:
		return false
	# Debug terrain layout; roads and safe village always traversable.
	if absi(tile.x - 256) < 4 or absi(tile.y - 256) < 4:
		return true
	if tile.distance_to(Vector2i(256, 256)) < 14.0:
		return true
	return posmod(tile.x * 17 + tile.y * 31, 83) != 0

func set_destination(value: Vector2) -> void:
	if is_finite(value.x) and is_finite(value.y):
		destination = value.clamp(Vector2(0.5, 0.5), Vector2(511.5, 511.5))

func step(direction: Vector2 = Vector2.ZERO) -> void:
	tick_count += 1
	previous_position = position
	var motion: Vector2 = direction.limit_length() * MOVE_SPEED * TICK
	if direction.length_squared() == 0.0:
		motion = position.direction_to(destination) * minf(MOVE_SPEED * TICK, position.distance_to(destination))
	else:
		destination = position
	var candidate: Vector2 = position + motion
	if tile_walkable(Vector2i(candidate.floor())):
		position = candidate
	else:
		# Axis slide keeps keyboard movement responsive at terrain corners.
		var horizontal := Vector2(candidate.x, position.y)
		var vertical := Vector2(position.x, candidate.y)
		if tile_walkable(Vector2i(horizontal.floor())):
			position = horizontal
		elif tile_walkable(Vector2i(vertical.floor())):
			position = vertical
	if direction.length_squared() > 0.0:
		destination = position

func active_chunks(radius: int = 1) -> Array[Vector2i]:
	var origin: Vector2i = Vector2i((position / float(CHUNK_SIZE)).floor())
	var chunks: Array[Vector2i] = []
	for y in range(maxi(0, origin.y - radius), mini(16, origin.y + radius + 1)):
		for x in range(maxi(0, origin.x - radius), mini(16, origin.x + radius + 1)):
			chunks.append(Vector2i(x, y))
	return chunks

func export_candidate() -> Dictionary:
	return {"schema": 1, "map": "world.mountain_village.w1", "x": position.x, "y": position.y, "ticks": tick_count}

func restore_candidate(data: Dictionary) -> bool:
	if data.get("schema") != 1 or data.get("map") != "world.mountain_village.w1":
		return false
	var x: Variant = data.get("x")
	var y: Variant = data.get("y")
	if not (x is float or x is int) or not (y is float or y is int):
		return false
	var p := Vector2(float(x), float(y))
	if not is_finite(p.x) or not is_finite(p.y) or not tile_walkable(Vector2i(p.floor())):
		return false
	var ticks: Variant = data.get("ticks", 0)
	if not (ticks is int or ticks is float) or not is_finite(float(ticks)) or float(ticks) < 0.0 or float(ticks) > 9007199254740991.0:
		return false
	position = p
	previous_position = p
	destination = p
	tick_count = int(ticks)
	return true
