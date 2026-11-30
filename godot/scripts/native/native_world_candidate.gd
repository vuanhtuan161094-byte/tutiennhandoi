extends Node2D
## W1 movement candidate: streamed debug chunks, existing animation, no fake combat.
const World = preload("res://scripts/native/native_world_state.gd")
const Save = preload("res://scripts/native/native_candidate_save.gd")
const Journey = preload("res://scripts/native/native_journey.gd")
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
var journey = Journey.new(catalog.data.get("baseline",{}))
var loot_views: Dictionary = {}
var journey_status: Label
var reused_hero: AnimatedSprite2D
var selected_dao: int = 0
var dao_selector: OptionButton
var skill_selector: OptionButton
var skill_ids: Array[String] = []
var facing: String = "front"
var last_anim_tick: int = -100
var monster_views: Dictionary = {}
var status: Label
var message: String = "W1 hành trình thử · kinh tế tách riêng"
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
		if reused_frames != null and reused_frames.has_animation(&"idle_front"):
			reused_hero = AnimatedSprite2D.new()
			reused_hero.sprite_frames = reused_frames
			reused_hero.centered = false
			var tex: Texture2D = reused_frames.get_frame_texture(&"idle_front",0)
			reused_hero.offset = Vector2(-tex.get_width()*0.5,-tex.get_height()*0.9375)
			reused_hero.scale = Vector2.ONE*(100.0/maxf(1.0,tex.get_height()))
			reused_hero.z_index = 2
			add_child(reused_hero)
			reused_hero.play(&"idle_front")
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
		dao_selector.set_item_disabled(i+1,catalog.direct_skill_ids(Catalog.IDS[i]).is_empty())
	dao_selector.item_selected.connect(_select_dao)
	controls.add_child(dao_selector)
	skill_selector = OptionButton.new()
	skill_selector.custom_minimum_size.x = 190
	skill_selector.item_selected.connect(_select_skill)
	controls.add_child(skill_selector)
	var aoe := CheckButton.new()
	aoe.text = "AoE thử (4)"
	aoe.toggled.connect(func(on: bool): combat.aoe_preview = on)
	controls.add_child(aoe)
	_select_dao(0)
	var load_button := Button.new()
	load_button.text = "Tải thử"
	load_button.pressed.connect(_load)
	controls.add_child(load_button)
	combat.defeated.connect(journey.drop)
	journey_status = Label.new()
	layout.add_child(journey_status)
	var journey_controls := HBoxContainer.new()
	layout.add_child(journey_controls)
	var pick := Button.new()
	pick.text = "Nhặt đồ (E)"
	pick.pressed.connect(func(): journey.pickup(world.position,world.tick_count))
	journey_controls.add_child(pick)
	var advance := Button.new()
	advance.text = "Tiến cấp nhỏ"
	advance.pressed.connect(func(): message = "Tiến cấp thử" if journey.breakthrough() else "Chưa đủ Tu Vi hoặc cần đột phá chính thức")
	journey_controls.add_child(advance)
	spawn.sync(world)
	_update_view(0.0)

func _restart_idle() -> void:
	if is_instance_valid(idle):
		idle.play(&"character_idle_01")

func _select_dao(index: int) -> void:
	selected_dao = index
	combat.core.select_main(Catalog.IDS[index-1] if index>0 else "")
	combat.preview_skill = {}
	combat.preview_effect = {}
	combat.preview_effects.clear()
	skill_ids.clear()
	skill_selector.clear()
	if index == 0:
		skill_selector.add_item("Linh Kình")
		return
	skill_ids = catalog.direct_skill_ids(Catalog.IDS[index-1])
	for id in skill_ids:
		var packet: Dictionary = catalog.direct_packet(id)
		skill_selector.add_item(str(packet.skill.name))
	if not skill_ids.is_empty():
		_select_skill(0)

func _select_skill(index: int) -> void:
	if index < 0 or index >= skill_ids.size():
		return
	var packet: Dictionary = catalog.direct_packet(skill_ids[index])
	combat.preview_skill = packet.skill
	combat.preview_effects.assign(packet.effects)
	combat.preview_effect = {}
	message = "Candidate · bỏ qua %d hiệu ứng chưa chuyển" % int(packet.omitted)

func _attack_nearest() -> void:
	var id: String = combat.nearest(world,spawn)
	if not id.is_empty():
		combat.request_attack(id,world,spawn)

func _save() -> void:
	var state: Dictionary = {"schema":2,"world":world.export_candidate(),"journey":journey.export_state(),"hp":combat.player.hp,"spirit":combat.player.spirit,"rng":combat.rng.state,"kills":combat.kills,"deaths":combat.deaths,"respawns":spawn.defeated_until.duplicate(true),"dao":selected_dao}
	var result: Error = Save.write_state(state)
	message = "Đã lưu hành trình Native" if result == OK else "Lỗi lưu: %s" % result

func _load() -> void:
	var data: Dictionary = Save.read_state()
	var restored = World.new()
	var progress = Journey.new(catalog.data.get("baseline",{}))
	if data.get("schema")!=2 or not data.get("world") is Dictionary or not data.get("journey") is Dictionary or not restored.restore_candidate(data.world) or not progress.restore(data.journey,restored.tick_count):
		message = "Không có save hành trình hợp lệ (save V1 không bị sửa)"
		return
	var hp: float = float(data.get("hp",-1))
	var spirit: float = float(data.get("spirit",-1))
	var rng_state: int = int(data.get("rng",0))
	if not is_finite(hp) or hp<=0 or hp>Combat.HERO_STATS.maxHp or not is_finite(spirit) or spirit<0 or spirit>100 or rng_state<=0 or rng_state>0xffffffff or not data.get("respawns") is Dictionary:
		message = "Save chiến đấu không hợp lệ"
		return
	world = restored
	journey = progress
	spawn = Spawn.new()
	for id in data.respawns:
		if int(data.respawns[id])>world.tick_count and int(data.respawns[id])<=world.tick_count+1200:
			spawn.defeated_until[id]=int(data.respawns[id])
	combat = Combat.new()
	combat.player.hp = hp
	combat.player.spirit = spirit
	combat.rng.state = rng_state
	combat.kills = maxi(0,int(data.get("kills",0)))
	combat.deaths = maxi(0,int(data.get("deaths",0)))
	combat.defeated.connect(journey.drop)
	selected_dao = clampi(int(data.get("dao",0)),0,Catalog.IDS.size())
	dao_selector.select(selected_dao)
	_select_dao(selected_dao)
	spawn.sync(world)
	message = "Đã tải túi đồ, Tu Vi, HP, Chân Nguyên; reset giao chiến đang chạy"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		journey.pickup(world.position,world.tick_count)
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_attack_nearest()
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var tile: Vector2 = unproject_tile(get_global_mouse_position())
			var best: String = ""
			var best_distance: float = 1.25
			for id in spawn.actors:
				var actor: Dictionary = spawn.actors[id]
				var pos: Vector2 = actor.position
				if actor.alive and pos.distance_to(tile)<best_distance:
					best = id
					best_distance = pos.distance_to(tile)
			if best.is_empty():
				world.set_destination(tile)
			else:
				combat.request_attack(best,world,spawn)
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
		journey.step(world,not combat.target_id.is_empty() or not combat.pending_id.is_empty())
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
		var motion: Vector2 = project_tile(world.position-world.previous_position)
		if not combat.pending_id.is_empty() and spawn.actors.has(combat.pending_id):
			motion = project_tile(Vector2(spawn.actors[combat.pending_id].position)-world.position)
		if motion.length_squared()>0.01:
			if absf(motion.x)>absf(motion.y):
				facing = "right" if motion.x>0.0 else "left"
			else:
				facing = "front" if motion.y>0.0 else "back"
		var action: String = "idle"
		if world.tick_count-combat.last_hit_tick<5:
			action = "hit"
		elif not combat.pending_id.is_empty() or world.tick_count-combat.last_attack_tick<8:
			action = "cast" if str(combat.pending_skill.get("runtimeV117",{}).get("form","")) in ["cast","channel","charge"] else "attack"
		elif world.position.distance_to(world.previous_position)>0.001:
			action = "walk"
		var clip := StringName(action+"_"+facing)
		if reused_hero.sprite_frames.has_animation(clip):
			var tex: Texture2D = reused_hero.sprite_frames.get_frame_texture(clip,0)
			reused_hero.offset = Vector2(-tex.get_width()*0.5,-tex.get_height()*0.9375)
			reused_hero.scale = Vector2.ONE*(100.0/maxf(1.0,tex.get_height()))
			if reused_hero.animation != clip or (action in ["attack","cast"] and last_anim_tick != combat.last_attack_tick):
				reused_hero.play(clip)
				last_anim_tick = combat.last_attack_tick

	var key := Vector2i((world.position / float(World.CHUNK_SIZE)).floor())
	if key != chunk_anchor:
		chunk_anchor = key
		_sync_chunks()
	_sync_monster_views()
	_sync_loot_views()
	journey_status.text = "Luyện Khí %d · Tu Vi %.1f · CN %.0f/100 · Linh Thạch %d · Yêu Đan %d · Nhặt %d" % [journey.realm,journey.tu_vi,float(combat.player.spirit),int(journey.inventory.get("resource.spirit_stone",0)),int(journey.inventory.get(str(journey.baseline.get("coreId","")),0)),journey.receipts]
	status.text = "THÔN SƠN CƯ · NATIVE W1\n%0.1f, %0.1f | %d chunk | %d quái | 20 Hz\nWASD / click · Space · cuộn để zoom\nHP %.0f/%.0f | Hạ %d | Tử vong %d\n%s\n%s" % [world.position.x, world.position.y, chunks.size(), spawn.actors.size(), float(combat.player.hp), Combat.HERO_STATS.maxHp, combat.kills, combat.deaths, combat.last_event, message+" · "+combat.core.summary(combat.target_id)]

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
			var monster_path: String = "res://art/native_reuse/monster/animations.tres"
			if ResourceLoader.exists(monster_path):
				var frames := load(monster_path) as SpriteFrames
				if frames != null and frames.has_animation(&"stand"):
					var animated := AnimatedSprite2D.new()
					animated.name = "CandidateMonster"
					animated.sprite_frames = frames
					animated.centered = false
					animated.offset = Vector2(-149,-164)
					animated.scale = Vector2.ONE*0.40
					root.add_child(animated)
					animated.play(&"stand")
			var texture: Texture2D = Resolver.texture_for_path(str(Resolver.enemy(actor.archetype).get("spritePath","")))
			if texture != null and not root.has_node("CandidateMonster"):
				var sprite := Sprite2D.new()
				sprite.texture = texture
				sprite.scale = Vector2.ONE * (70.0/maxf(1.0,texture.get_height()))
				sprite.offset = Vector2(0,-texture.get_height()*0.5)
				root.add_child(sprite)
			var label := Label.new()
			label.name = "ActorLabel"
			label.text = str(actor.name) if texture != null or root.has_node("CandidateMonster") else "◇ " + str(actor.name) + " [debug]"
			label.position = Vector2(-55,-92 if root.has_node("CandidateMonster") else (-76 if texture != null else -18))
			label.add_theme_font_size_override("font_size",12)
			root.add_child(label)
			var hpbar := ProgressBar.new()
			hpbar.name = "HP"
			hpbar.show_percentage = false
			hpbar.position = Vector2(-30,-62)
			hpbar.size = Vector2(60,5)
			root.add_child(hpbar)
			add_child(root)
			monster_views[id] = root
		var view: Node2D = monster_views[id]
		view.position = project_tile(actor.position)
		view.visible = bool(actor.alive) or world.tick_count-int(actor.get("death_tick",-100))<15
		var animation := view.get_node_or_null("CandidateMonster") as AnimatedSprite2D
		if animation != null:
			var clip: StringName = &"stand"
			if not actor.alive:
				clip = &"dead"
			elif world.tick_count-int(actor.get("hit_tick",-100))<5:
				clip = &"hit"
			elif int(combat.ensure_enemy(actor).resolve_tick)>=0:
				clip = &"attack1"
			elif actor.state in ["chase","return"]:
				clip = &"walk"
			if animation.animation!=clip:
				animation.play(clip)
		var actor_label := view.get_node_or_null("ActorLabel") as Label
		if actor_label != null:
			var stats: Dictionary = combat.ensure_enemy(actor)
			var prefix: String = "▶ " if id == combat.target_id else ""
			actor_label.text = "%s%s · %.0f HP" % [prefix, actor.name, float(stats.hp)]
			var hpbar := view.get_node_or_null("HP") as ProgressBar
			if hpbar != null:
				hpbar.max_value = Combat.Rules.combat_max_hp(stats.stats)
				hpbar.value = float(stats.hp)
			view.modulate = Color(1,0.55,0.45) if world.tick_count-int(actor.get("hit_tick",-100))<3 else Color.WHITE

func _sync_loot_views() -> void:
	for id in loot_views.keys():
		if not journey.loot.has(id):
			var old: Node = loot_views[id]
			old.queue_free()
			loot_views.erase(id)
	for id in journey.loot:
		if loot_views.has(id):
			continue
		var entry: Dictionary = journey.loot[id]
		var label := Label.new()
		label.text = "◆ Linh Thạch"
		label.modulate = Color("#f5dc84")
		label.z_index = 3
		label.position = project_tile(Vector2(float(entry.x),float(entry.y)))+Vector2(-25,-12)
		add_child(label)
		loot_views[id] = label
