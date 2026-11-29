extends Node2D
## Explicit W1 movement candidate: debug terrain, reused approved still, no fake combat.
const World = preload("res://scripts/native/native_world_state.gd")
const Save = preload("res://scripts/native/native_candidate_save.gd")
const HERO = "res://art/approved/character/animation_v2/stills/character_idle_01.webp"
var world = World.new()
var accumulator: float = 0.0
var camera: Camera2D
var hero: Sprite2D
var status: Label
var message: String = "W1 candidate — chưa có chiến đấu"
var zoom_level: float = 1.0
var terrain_anchor := Vector2i(-999, -999)

func project_tile(p: Vector2) -> Vector2:
	return Vector2((p.x - p.y) * 32.0, (p.x + p.y) * 16.0)

func unproject_tile(p: Vector2) -> Vector2:
	return Vector2(p.x / 64.0 + p.y / 32.0, p.y / 32.0 - p.x / 64.0)

func _ready() -> void:
	get_window().size = Vector2i(1280, 720)
	get_window().content_scale_size = Vector2i(1280, 720)
	camera = Camera2D.new()
	camera.enabled = true
	add_child(camera)
	hero = Sprite2D.new()
	if ResourceLoader.exists(HERO):
		hero.texture = load(HERO) as Texture2D
		if hero.texture != null:
			var s: float = 100.0 / maxf(1.0, hero.texture.get_height())
			hero.scale = Vector2(s, s)
			hero.offset = Vector2(0.0, -hero.texture.get_height() * 0.5)
	hero.z_index = 2
	add_child(hero)
	var layer := CanvasLayer.new()
	add_child(layer)
	var bar := PanelContainer.new()
	bar.position = Vector2(16, 16)
	layer.add_child(bar)
	var layout := VBoxContainer.new()
	bar.add_child(layout)
	status = Label.new()
	layout.add_child(status)
	var controls := HBoxContainer.new()
	layout.add_child(controls)
	var save_button := Button.new()
	save_button.text = "Lưu thử"
	save_button.pressed.connect(_save)
	controls.add_child(save_button)
	var load_button := Button.new()
	load_button.text = "Tải thử"
	load_button.pressed.connect(_load)
	controls.add_child(load_button)
	_update_view(0.0)

func _save() -> void:
	var result: Error = Save.write_state(world.export_candidate())
	message = "Đã lưu candidate" if result == OK else "Lỗi lưu: %s" % result

func _load() -> void:
	message = "Đã tải candidate" if world.restore_candidate(Save.read_state()) else "Không có save candidate hợp lệ"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			world.set_destination(unproject_tile(get_global_mouse_position()))
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_level = minf(1.5, zoom_level + 0.1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_level = maxf(0.7, zoom_level - 0.1)
	elif event is InputEventScreenTouch and event.pressed:
		world.set_destination(unproject_tile(get_global_mouse_position()))

func _process(delta: float) -> void:
	accumulator += minf(delta, 0.25)
	var input := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	while accumulator >= World.TICK:
		world.step(input)
		accumulator -= World.TICK
	_update_view(accumulator / World.TICK)

func _update_view(alpha: float) -> void:
	var p: Vector2 = world.previous_position.lerp(world.position, alpha)
	hero.position = project_tile(p)
	camera.position = hero.position
	camera.zoom = Vector2.ONE * zoom_level
	var tile := Vector2i(world.position.floor())
	if tile != terrain_anchor:
		terrain_anchor = tile
		queue_redraw()
	status.text = "THÔN SƠN CƯ · NATIVE W1\n%0.1f, %0.1f | %d chunk active | 20 Hz\nWASD / click · cuộn để zoom\n%s" % [world.position.x, world.position.y, world.active_chunks().size(), message]

func _draw() -> void:
	# Explicit debug surface, bounded to the visible neighborhood.
	var origin := Vector2i(world.position.floor())
	for y in range(maxi(0, origin.y - 42), mini(World.MAP_SIZE, origin.y + 43)):
		for x in range(maxi(0, origin.x - 42), mini(World.MAP_SIZE, origin.x + 43)):
			var t := Vector2i(x, y)
			var c := project_tile(Vector2(t))
			var points := PackedVector2Array([c, c + Vector2(32, 16), c + Vector2(0, 32), c + Vector2(-32, 16)])
			var color := Color("#345945") if world.tile_walkable(t) else Color("#26372f")
			if absi(x - 256) < 4 or absi(y - 256) < 4:
				color = Color("#7a6a4e")
			draw_colored_polygon(points, color)
			draw_polyline(PackedVector2Array([points[0], points[1], points[2], points[3], points[0]]), Color(0, 0, 0, 0.10), 1.0)
	draw_circle(project_tile(World.SAFE), 12.0, Color("#f3d18c"))
