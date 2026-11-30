extends Node2D
## W1 movement candidate: streamed debug chunks, existing animation, no fake combat.
const World = preload("res://scripts/native/native_world_state.gd")
const Save = preload("res://scripts/native/native_candidate_save.gd")
const Catalog = preload("res://scripts/native/native_dao_catalog.gd")
const REUSE = "res://art/native_reuse/aschar48/animations.tres"
const Combat = preload("res://scripts/native/native_basic_combat.gd")
const Spawn = preload("res://scripts/native/native_spawn_service.gd")
const Resolver = preload("res://scripts/combat/combat_asset_resolver.gd")
const Chunk = preload("res://scripts/native/native_chunk_view.gd")
const IDLE = "res://art/approved/character/animation_v2/presets/character_idle_01.tres"
const HERO = "res://art/approved/character/animation_v2/stills/character_idle_01.webp"
var world = World.new()
var accumulator: float = 0.0
var camera: Camera2D
var hero: Sprite2D
var idle: AnimatedSprite2D
var chunks: Dictionary = {}
var spawn = Spawn.new()
var combat = Combat.new()
var catalog = Catalog.new()
var reused_hero: AnimatedSprite2D
var selected_dao: int = 0
var dao_selector: OptionButton
var monster_views: Dictionary = {}
var status: Label
var message: String = "W1 thử nghiệm · không thưởng thật"
var zoom_level: float = 1.0
var chunk_anchor := Vector2i(-999, -999)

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
	if ResourceLoader.exists(IDLE):
		var frames := load(IDLE) as SpriteFrames
		if frames != null and frames.has_animation(&"character_idle_01") and frames.get_frame_count(&"character_idle_01") > 0:
			var texture := frames.get_frame_texture(&"character_idle_01", 0)
			if texture != null:
				idle = AnimatedSprite2D.new()
				idle.sprite_frames = frames
				idle.centered = false
				idle.offset = Vector2(-texture.get_width() * 0.5, -texture.get_height())
				idle.scale = Vector2.ONE * (100.0 / maxf(1.0, texture.get_height()))
				idle.z_index = 2
				add_child(idle)
				hero.visible = false
				idle.animation_finished.connect(_restart_idle)
				idle.play(&"character_idle_01")
	if ResourceLoader.exists(REUSE):
		var reused_frames := load(REUSE) as SpriteFrames
		if reused_frames != null and reused_frames.has_animation(&"idle"):
			reused_hero = AnimatedSprite2D.new()
			reused_hero.sprite_frames = reused_frames
			reused_hero.centered = false
			var tex: Texture2D = reused_frames.get_frame_texture(&"idle",0)
			reused_hero.offset = Vector2(-tex.get_width()*0.5,-tex.get_height()*0.9375)
			reused_hero.scale = Vector2.ONE*(100.0/maxf(1.0,tex.get_height()))
			reused_hero.z_index = 2
			add_child(reused_hero)
			reused_hero.play(&"idle")
			hero.hide()
			if is_instance_valid(idle):
				idle.hide()
				idle.stop()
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
	var attack_button := Button.new()
	attack_button.text = "Linh Kình (Space)"
	attack_button.pressed.connect(_attack_nearest)
	controls.add_child(attack_button)
	var auto_button := CheckButton.new()
	auto_button.text = "Auto thử"
	auto_button.toggled.connect(func(on: bool): combat.auto_attack = on)
	controls.add_child(auto_button)
	dao_selector = OptionButton.new()
	dao_selector.add_item("Linh Kình · chuẩn đối chiếu")
	for i in range(Catalog.IDS.size()):
		dao_selector.add_item(Catalog.LABELS[i]+" · hit thử")
		dao_selector.set_item_disabled(i+1,catalog.direct_preview(Catalog.IDS[i]).is_empty())
	dao_selector.item_selected.connect(_select_dao)
	controls.add_child(dao_selector)
	var load_button := Button.new()
	load_button.text = "Tải thử"
	load_button.pressed.connect(_load)
	controls.add_child(load_button)
	spawn.sync(world)
	_update_view(0.0)

func _restart_idle() -> void:
	if is_instance_valid(idle):
		idle.play(&"character_idle_01")

func _select_dao(index: int) -> void:
	selected_dao = index
	combat.preview_skill = {}
	combat.preview_effect = {}
	if index > 0:
		var packet: Dictionary = catalog.direct_preview(Catalog.IDS[index-1])
		combat.preview_skill = packet.get("skill",{})
		combat.preview_effect = packet.get("effect",{})
	message = "Chỉ thử hit trực tiếp; chưa nội tại 8 Đạo"

func _attack_nearest() -> void:
	var id: String = combat.nearest(world,spawn)
	if not id.is_empty():
		combat.request_attack(id,world,spawn)

func _save() -> void:
	var result: Error = Save.write_state(world.export_candidate())
	message = "Đã lưu candidate" if result == OK else "Lỗi lưu: %s" % result

func _load() -> void:
	if world.restore_candidate(Save.read_state()):
		spawn = Spawn.new()
		combat = Combat.new()
		_select_dao(selected_dao)
		spawn.sync(world)
		message = "Đã tải vị trí; chiến đấu thử được reset"
	else:
		message = "Không có save candidate hợp lệ"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_attack_nearest()
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			world.set_destination(unproject_tile(get_global_mouse_position()))
		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_level = minf(1.5, zoom_level + 0.1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_level = maxf(0.7, zoom_level - 0.1)
	elif event is InputEventScreenTouch and event.pressed:
		world.set_destination(unproject_tile(get_global_transform_with_canvas().affine_inverse() * event.position))

func _process(delta: float) -> void:
	accumulator += minf(delta, 0.25)
	var input := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	while accumulator >= World.TICK:
		world.step(input)
		spawn.step(world)
		combat.step(world,spawn)
		accumulator -= World.TICK
	_update_view(accumulator / World.TICK)

func _update_view(alpha: float) -> void:
	var p: Vector2 = world.previous_position.lerp(world.position, alpha)
	hero.position = project_tile(p)
	camera.position = hero.position
	camera.zoom = Vector2.ONE * zoom_level
	if is_instance_valid(idle):
		idle.position = hero.position
	if is_instance_valid(reused_hero):
		reused_hero.position = hero.position
		var clip: StringName = &"idle"
		if not combat.pending_id.is_empty():
			clip = &"attack"
		elif world.position.distance_to(world.previous_position)>0.001:
			clip = &"walk"
		if reused_hero.animation != clip:
			reused_hero.play(clip)
	var key := Vector2i((world.position / float(World.CHUNK_SIZE)).floor())
	if key != chunk_anchor:
		chunk_anchor = key
		_sync_chunks()
	_sync_monster_views()
	status.text = "THÔN SƠN CƯ · NATIVE W1\n%0.1f, %0.1f | %d chunk | %d quái | 20 Hz\nWASD / click · Space · cuộn để zoom\nHP %.0f/%.0f | Hạ %d | Tử vong %d\n%s\n%s" % [world.position.x, world.position.y, chunks.size(), spawn.actors.size(), float(combat.player.hp), Combat.HERO_STATS.maxHp, combat.kills, combat.deaths, combat.last_event, message]

func _sync_chunks() -> void:
	var wanted: Array[Vector2i] = world.active_chunks(1)
	for key in chunks.keys():
		if not wanted.has(key):
			var old: Node = chunks[key]
			remove_child(old)
			old.queue_free()
			chunks.erase(key)
	for key in wanted:
		if chunks.has(key):
			continue
		var chunk = Chunk.new()
		chunk.z_index = -1
		chunk.configure(key, world)
		add_child(chunk)
		chunks[key] = chunk

func _sync_monster_views() -> void:
	for id in monster_views.keys():
		if not spawn.actors.has(id):
			var old: Node = monster_views[id]
			remove_child(old)
			old.queue_free()
			monster_views.erase(id)
	for id in spawn.actors:
		var actor: Dictionary = spawn.actors[id]
		if not monster_views.has(id):
			var root := Node2D.new()
			root.z_index = 2
			var texture: Texture2D = Resolver.texture_for_path(str(Resolver.enemy(actor.archetype).get("spritePath","")))
			if texture != null:
				var sprite := Sprite2D.new()
				sprite.texture = texture
				sprite.scale = Vector2.ONE * (70.0/maxf(1.0,texture.get_height()))
				sprite.offset = Vector2(0,-texture.get_height()*0.5)
				root.add_child(sprite)
			var label := Label.new()
			label.name = "ActorLabel"
			label.text = str(actor.name) if texture != null else "◇ " + str(actor.name) + " [debug]"
			label.position = Vector2(-55,-76 if texture != null else -18)
			label.add_theme_font_size_override("font_size",12)
			root.add_child(label)
			add_child(root)
			monster_views[id] = root
		var view: Node2D = monster_views[id]
		view.position = project_tile(actor.position)
		view.visible = bool(actor.alive)
		var actor_label := view.get_node_or_null("ActorLabel") as Label
		if actor_label != null:
			var stats: Dictionary = combat.ensure_enemy(actor)
			var prefix: String = "▶ " if id == combat.target_id else ""
			actor_label.text = "%s%s · %.0f HP" % [prefix, actor.name, float(stats.hp)]
