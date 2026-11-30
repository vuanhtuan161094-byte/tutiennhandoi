extends Node2D
## W1 movement candidate: streamed debug chunks, existing animation, no fake combat.
const HUD = preload("res://scripts/native/native_world_hud.gd")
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
var hud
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
var hp_meter: ProgressBar
var spirit_meter: ProgressBar
var cultivation_meter: ProgressBar
var auto_control: CheckButton
var aoe_control: CheckButton
var impact_frames: SpriteFrames
var seen_impact: int = 0
var seen_cast: int = -100
const ULTIMATE_FX=preload("res://scripts/native/native_ultimate_vfx.gd")
var ultimate_fx: Node2D
var seen_ultimate: int=0
var last_web_tick: int = -1
const SLASH = preload("res://scripts/combat/sword_slash_vfx.gd")
const BURST = preload("res://third_party/godot_vfx_library_curated/energy_burst.tscn")
var effect_textures: Dictionary = {}
var last_receipts: int = 0
var autosave_tick: int = 0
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
var zoom_level: float = 1.25
const HERO_HEIGHT: float = 80.0
var chunk_anchor := Vector2i(-999, -999)

func project_tile(p: Vector2) -> Vector2:
	return Vector2((p.x - p.y) * 32.0, (p.x + p.y) * 16.0)

func unproject_tile(p: Vector2) -> Vector2:
	return Vector2(p.x / 64.0 + p.y / 32.0, p.y / 32.0 - p.x / 64.0)

func _ready() -> void:
	catalog.v3_enabled=true
	combat.v3_enabled=true
	if not OS.has_feature("web"):
		get_window().size = Vector2i(1280, 720)
	get_window().content_scale_size = Vector2i(1280, 720)
	# Feet-based depth sorting among monsters; hero stays on the higher actor layer.
	y_sort_enabled = true
	camera = Camera2D.new()
	camera.enabled = true
	add_child(camera)
	hero = Sprite2D.new()
	if ResourceLoader.exists(HERO):
		hero.texture = load(HERO) as Texture2D
		if hero.texture != null:
			var s: float = HERO_HEIGHT / maxf(1.0, hero.texture.get_height())
			hero.scale = Vector2(s, s)
			hero.offset = Vector2(0.0, -hero.texture.get_height() * 0.5)
	hero.z_index = 3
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
				idle.scale = Vector2.ONE * (HERO_HEIGHT / maxf(1.0, texture.get_height()))
				idle.z_index = 3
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
			reused_hero.scale = Vector2.ONE*(HERO_HEIGHT/maxf(1.0,tex.get_height()))
			reused_hero.z_index = 3
			add_child(reused_hero)
			reused_hero.play(&"idle_front")
			hero.hide()
			if is_instance_valid(idle):
				idle.hide()
				idle.stop()
	var layer := CanvasLayer.new()
	add_child(layer)
	# Option controls belong to the dedicated loadout overlay, not a debug panel.
	var controls := Control.new()
	layer.add_child(controls)
	controls.hide()
	auto_control = CheckButton.new()
	controls.add_child(auto_control)
	dao_selector = OptionButton.new()
	dao_selector.add_item("Linh Kình")
	for i in range(Catalog.IDS.size()):
		dao_selector.add_item(Catalog.LABELS[i]+" Đạo")
		dao_selector.set_item_disabled(i+1,catalog.direct_skill_ids(Catalog.IDS[i]).is_empty())
	dao_selector.item_selected.connect(_select_dao)
	controls.add_child(dao_selector)
	skill_selector = OptionButton.new()
	skill_selector.item_selected.connect(_select_skill)
	controls.add_child(skill_selector)
	aoe_control = CheckButton.new()
	aoe_control.text = "AoE thử nghiệm (4 mục tiêu)"
	aoe_control.toggled.connect(func(on: bool): combat.aoe_preview = on)
	controls.add_child(aoe_control)
	combat.defeated.connect(journey.drop)
	hud = HUD.new()
	layer.add_child(hud)
	hud.configure(self)
	dao_selector.select(1)
	_select_dao(1)
	_build_impact_frames()
	spawn.sync(world)
	_update_view(0.0)

func _restart_idle() -> void:
	if is_instance_valid(idle):
		idle.play(&"character_idle_01")

func _select_dao(index: int) -> void:
	if not combat.channel.is_empty():
		combat.interrupt_channel(world.tick_count)
	combat.pending_id = ""
	if selected_dao!=index:
		combat.v3_qi=0
	selected_dao = index
	combat.core.select_main(Catalog.IDS[index-1] if index>0 else "")
	combat.preview_skill = {}
	combat.preview_effect = {}
	combat.preview_effects.clear()
	skill_ids.clear()
	skill_selector.clear()
	if index == 0:
		skill_selector.add_item("Linh Kình")
		if is_instance_valid(hud):
			hud.rebuild_slots()
		return
	skill_ids = catalog.direct_skill_ids(Catalog.IDS[index-1])
	for id in skill_ids:
		var packet: Dictionary = catalog.direct_packet(id)
		skill_selector.add_item(str(packet.skill.name))
	if not skill_ids.is_empty():
		_select_skill(0)
	if is_instance_valid(hud):
		hud.rebuild_slots()

func _select_skill(index: int) -> void:
	if index < 0 or index >= skill_ids.size():
		return
	var packet: Dictionary = catalog.direct_packet(skill_ids[index])
	combat.preview_skill = packet.skill
	combat.preview_effects.assign(packet.effects)
	combat.preview_effect = {}
	message = "Candidate · bỏ qua %d hiệu ứng chưa chuyển" % int(packet.omitted)

func _attack_nearest() -> void:
	var id: String = combat.nearest(world,spawn,32.0)
	if not id.is_empty():
		combat.manual_engage = true
		combat.request_attack(id,world,spawn)

func _save() -> void:
	if world.position.distance_to(World.SAFE)>=14.0 or not combat.pending_id.is_empty() or not combat.dots.is_empty() or not combat.channel.is_empty():
		message = "Về làng để lưu an toàn (candidate)"
		return
	var state: Dictionary = {"schema":2,"world":world.export_candidate(),"journey":journey.export_state(),"hp":combat.player.hp,"spirit":combat.player.spirit,"rng":combat.rng.state,"kills":combat.kills,"deaths":combat.deaths,"respawns":spawn.defeated_until.duplicate(true),"dao":selected_dao,"skill_id":str(combat.preview_skill.get("id",Combat.SKILL_ID)),"cooldowns":combat.skill_cooldowns.duplicate(true),"ready_tick":combat.ready_tick,"gauge":combat.gauge}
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
	combat.v3_enabled=catalog.v3_enabled
	combat.v3_book=catalog.v3_book
	seen_impact = 0
	seen_cast = -100
	seen_ultimate = combat.v3_ultimate_serial
	if is_instance_valid(ultimate_fx):
		ultimate_fx.queue_free()
	ultimate_fx=null
	last_web_tick = -1
	auto_control.set_pressed_no_signal(false)
	aoe_control.set_pressed_no_signal(false)
	combat.player.hp = hp
	combat.player.spirit = spirit
	combat.gauge = clampf(float(data.get("gauge",0)),0.0,100.0)
	combat.rng.state = rng_state
	combat.kills = maxi(0,int(data.get("kills",0)))
	combat.deaths = maxi(0,int(data.get("deaths",0)))
	combat.defeated.connect(journey.drop)
	selected_dao = clampi(int(data.get("dao",0)),0,Catalog.IDS.size())
	dao_selector.select(selected_dao)
	_select_dao(selected_dao)
	var saved_skill: int = skill_ids.find(str(data.get("skill_id","")))
	if saved_skill>=0:
		skill_selector.select(saved_skill)
		_select_skill(saved_skill)
	var cooldowns: Variant = data.get("cooldowns",{})
	if cooldowns is Dictionary:
		for key in cooldowns:
			if int(cooldowns[key])>=world.tick_count and int(cooldowns[key])<=world.tick_count+120000:
				combat.skill_cooldowns[key]=int(cooldowns[key])
	combat.ready_tick = clampi(int(data.get("ready_tick",world.tick_count)),world.tick_count,world.tick_count+120000)
	spawn.sync(world)
	message = "Đã tải túi đồ, Tu Vi, HP, Chân Nguyên; reset giao chiến đang chạy"

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var keys: Array = [KEY_Q,KEY_1,KEY_2,KEY_3,KEY_4,KEY_R]
		var index: int = keys.find(event.keycode)
		if index>=0:
			hud.cast_slot(index)
			return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		journey.pickup(world.position,world.tick_count)
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		hud.cast_slot(0)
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
				combat.manual_engage = false
				combat.target_id = ""
				world.set_destination(tile)
			else:
				combat.manual_engage = true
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
		if input.length_squared()>0.0:
			combat.manual_engage = false
			combat.target_id = ""
			combat.interrupt_channel(world.tick_count)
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
		elif not combat.pending_id.is_empty() or not combat.channel.is_empty() or world.tick_count-combat.last_attack_tick<8:
			action = "cast" if str(combat.pending_skill.get("runtimeV117",{}).get("form","")) in ["cast","channel","charge"] else "attack"
		elif world.position.distance_to(world.previous_position)>0.001:
			action = "walk"
		var clip := StringName(action+"_"+facing)
		if reused_hero.sprite_frames.has_animation(clip):
			var tex: Texture2D = reused_hero.sprite_frames.get_frame_texture(clip,0)
			reused_hero.offset = Vector2(-tex.get_width()*0.5,-tex.get_height()*0.9375)
			reused_hero.scale = Vector2.ONE*(HERO_HEIGHT/maxf(1.0,tex.get_height()))
			if reused_hero.animation != clip or (action in ["attack","cast"] and last_anim_tick != combat.last_attack_tick):
				reused_hero.play(clip)
				last_anim_tick = combat.last_attack_tick

	var key := Vector2i((world.position / float(World.CHUNK_SIZE)).floor())
	if key != chunk_anchor:
		chunk_anchor = key
		_sync_chunks()
	_sync_monster_views()
	_sync_loot_views()
	_sync_cast_vfx()
	_sync_ultimate_vfx()
	_sync_impacts()
	if journey.receipts>last_receipts:
		message="Đã nhận chiến lợi phẩm · "+str(journey.receipts)+" lượt nhặt"
	last_receipts=journey.receipts
	if is_instance_valid(hud):
		hud.refresh()
	# Read-only browser evidence; no simulation authority or debug commands.
	var casting_ultimate: bool=not combat.pending_id.is_empty() and str(combat.pending_skill.get("id",""))==Combat.V3.PREFIX+"ultimate"
	if OS.has_feature("web") and (casting_ultimate or last_web_tick<0 or world.tick_count-last_web_tick>=4):
		last_web_tick=world.tick_count
		var ultimate_progress: float=-1.0
		if casting_ultimate:
			ultimate_progress=clampf(float(world.tick_count-combat.last_attack_tick)/maxf(1.0,float(combat.resolve_tick-combat.last_attack_tick)),0.0,1.0)
		var ultimate_hit_count: int=0
		for impact in combat.impact_events:
			if str(impact.get("skill_id",""))==Combat.V3.PREFIX+"ultimate" and int(impact.get("action_root",-2))==combat.v3_ultimate_root_id:
				ultimate_hit_count+=1
		var vfx_valid:=is_instance_valid(ultimate_fx)
		var cloud_screen: Vector2=ultimate_fx.cloud.get_global_transform_with_canvas().origin if vfx_valid and is_instance_valid(ultimate_fx.cloud) else Vector2.ZERO
		var seal_screen: Vector2=ultimate_fx.seal.get_global_transform_with_canvas().origin if vfx_valid and is_instance_valid(ultimate_fx.seal) else Vector2.ZERO
		var sword_screen: Vector2=ultimate_fx.hero_sword.get_global_transform_with_canvas().origin if vfx_valid and is_instance_valid(ultimate_fx.hero_sword) else Vector2.ZERO
		var state: Dictionary={"tick":world.tick_count,"x":world.position.x,"y":world.position.y,"kills":combat.kills,"impacts":combat.impact_serial,"receipts":journey.receipts,"auto":combat.auto_attack,"actors":spawn.actors.size(),"safe":world.position.distance_to(World.SAFE)<14.0,"ultimate":combat.v3_ultimate_serial,"ultimateTick":combat.v3_ultimate_tick,"ultimateRoot":combat.pending_action_root if casting_ultimate else combat.v3_ultimate_root_id,"ultimateProgress":ultimate_progress,"ultimateHitCount":ultimate_hit_count,"ultimateCastStartTick":combat.last_attack_tick if casting_ultimate else -1,"ultimateResolveTick":combat.resolve_tick if casting_ultimate else -1,"tickSeconds":World.TICK,"castingUltimate":casting_ultimate,"ultimateFxValid":vfx_valid,"ultimateFxRoot":ultimate_fx.action_root if vfx_valid else -1,"ultimateFxResolved":ultimate_fx.resolved if vfx_valid else false,"ultimateFxProgress":ultimate_fx.cast_progress if vfx_valid else -1.0,"ultimateFxSealAlpha":ultimate_fx.seal.modulate.a if vfx_valid and is_instance_valid(ultimate_fx.seal) else -1.0,"ultimateFxCloudAlpha":ultimate_fx.cloud.modulate.a if vfx_valid and is_instance_valid(ultimate_fx.cloud) else -1.0,"ultimateFxSwordAlpha":ultimate_fx.hero_sword.modulate.a if vfx_valid and is_instance_valid(ultimate_fx.hero_sword) else -1.0,"ultimateFxSwordY":ultimate_fx.hero_sword.position.y if vfx_valid and is_instance_valid(ultimate_fx.hero_sword) else -1.0,"ultimateFxCloudScreenX":cloud_screen.x,"ultimateFxCloudScreenY":cloud_screen.y,"ultimateFxSealScreenX":seal_screen.x,"ultimateFxSealScreenY":seal_screen.y,"ultimateFxSwordScreenX":sword_screen.x,"ultimateFxSwordScreenY":sword_screen.y}
		JavaScriptBridge.eval("window.__tndM01="+JSON.stringify(state)+";",true)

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
			var monster_path: String = "res://art/native_reuse/monster/animations.tres"
			if texture == null and ResourceLoader.exists(monster_path):
				var frames := load(monster_path) as SpriteFrames
				if frames != null and frames.has_animation(&"stand"):
					var animated := AnimatedSprite2D.new()
					animated.name = "CandidateMonster"
					animated.sprite_frames = frames
					animated.centered = false
					animated.offset = Vector2(-149,-164)
					animated.scale = Vector2.ONE*0.36
					root.add_child(animated)
					animated.play(&"stand")
			if texture != null and not root.has_node("CandidateMonster"):
				var sprite := Sprite2D.new()
				sprite.name = "SpeciesSprite"
				sprite.texture = texture
				sprite.scale = Vector2.ONE * (70.0/maxf(1.0,texture.get_height()))
				sprite.offset = Vector2(0,-texture.get_height()*0.5)
				root.add_child(sprite)
			var label := Label.new()
			label.name = "ActorLabel"
			label.text = str(actor.name) if texture != null or root.has_node("CandidateMonster") else "◇ " + str(actor.name) + " [debug]"
			label.position = Vector2(-60,-76 if root.has_node("CandidateMonster") else (-82 if texture != null else -22))
			label.size.x=120
			label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			label.add_theme_font_size_override("font_size",11)
			label.add_theme_color_override("font_outline_color",Color("#121b19"))
			label.add_theme_constant_override("outline_size",4)
			root.add_child(label)
			var hpbar := ProgressBar.new()
			hpbar.name = "HP"
			hpbar.show_percentage = false
			hpbar.position = Vector2(-23,-59 if root.has_node("CandidateMonster") else (-65 if texture != null else -10))
			hpbar.size = Vector2(46,4)
			var hp_fill := StyleBoxFlat.new()
			hp_fill.bg_color=Color("#b34235")
			hp_fill.set_corner_radius_all(2)
			var hp_bg := StyleBoxFlat.new()
			hp_bg.bg_color=Color("#24201ed9")
			hp_bg.set_corner_radius_all(2)
			hpbar.add_theme_stylebox_override("fill",hp_fill)
			hpbar.add_theme_stylebox_override("background",hp_bg)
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
			actor_label.text = prefix+str(actor.name)
			var hero_body := Rect2(Vector2(-32,-HERO_HEIGHT),Vector2(64,HERO_HEIGHT+4.0))
			var label_rect := Rect2(view.position-hero.position+actor_label.position,Vector2(120,20))
			var label_clear: bool = not hero_body.intersects(label_rect)
			actor_label.visible = bool(actor.alive) and label_clear and (id==combat.target_id or Vector2(actor.position).distance_to(world.position)<7.0)
			var hpbar := view.get_node_or_null("HP") as ProgressBar
			if hpbar != null:
				hpbar.max_value = Combat.Rules.combat_max_hp(stats.stats)
				hpbar.value = float(stats.hp)
				var hp_rect := Rect2(view.position-hero.position+hpbar.position,hpbar.size)
				hpbar.visible=bool(actor.alive) and not hero_body.intersects(hp_rect) and (actor_label.visible or float(stats.hp)<hpbar.max_value)
			view.modulate = Color(1,0.55,0.45) if world.tick_count-int(actor.get("hit_tick",-100))<3 else Color.WHITE
			var body: CanvasItem = animation if animation!=null else view.get_node_or_null("SpeciesSprite") as CanvasItem
			if body!=null:
				var feet: Vector2=view.position-hero.position
				var body_rect := Rect2(feet+Vector2(-36,-62),Vector2(72,62))
				var overlap: Rect2=hero_body.intersection(body_rect)
				var obstructs: bool=feet.y>0.0 and overlap.get_area()>620.0
				body.modulate.a=0.58 if obstructs else 1.0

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
		label.text = "✦  Linh Thạch"
		label.add_theme_color_override("font_outline_color",Color("#201a0d"))
		label.add_theme_constant_override("outline_size",5)
		label.modulate = Color("#f5dc84")
		label.z_index = 3
		label.position = project_tile(Vector2(float(entry.x),float(entry.y)))+Vector2(-25,-12)
		add_child(label)
		loot_views[id] = label

func _meter(parent: VBoxContainer, label_text: String, tint: Color) -> ProgressBar:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size.x = 100
	row.add_child(label)
	var meter := ProgressBar.new()
	meter.custom_minimum_size = Vector2(200,12)
	meter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meter.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = tint
	fill.set_corner_radius_all(4)
	meter.add_theme_stylebox_override("fill",fill)
	row.add_child(meter)
	return meter

func _go_hunt() -> void:
	world.set_destination(Vector2(256.5,276.5))
	combat.auto_attack = true
	auto_control.set_pressed_no_signal(true)
	message = "Đang ra bãi săn"

func _set_auto(on: bool) -> void:
	combat.auto_attack = on
	if on and world.position.distance_to(World.SAFE)<14.0:
		_go_hunt()

func _return_home() -> void:
	combat.auto_attack = false
	combat.manual_engage = false
	combat.target_id = ""
	combat.pending_id = ""
	combat.interrupt_channel(world.tick_count)
	auto_control.set_pressed_no_signal(false)
	world.set_destination(World.SAFE)
	message = "Trở về khu an toàn"

func _build_impact_frames() -> void:
	impact_frames = SpriteFrames.new()
	impact_frames.add_animation(&"impact")
	impact_frames.set_animation_speed(&"impact",20.0)
	impact_frames.set_animation_loop(&"impact",false)
	for i in range(8):
		var path: String = "res://art/native_reuse/vfx/qi_impact_%02d.svg" % i
		if ResourceLoader.exists(path):
			impact_frames.add_frame(&"impact",load(path) as Texture2D)

func _fx_texture(name: String) -> Texture2D:
	if effect_textures.has(name):
		return effect_textures[name]
	var path: String="res://art/native_reuse/vfx_clean/"+name+".png"
	var result: Texture2D=load(path) as Texture2D if ResourceLoader.exists(path) else null
	effect_textures[name]=result
	return result

func _fx_sprite(name: String, from: Vector2, to: Vector2, width: float, duration: float, tint: Color=Color.WHITE) -> void:
	var tex: Texture2D=_fx_texture(name)
	if tex==null:
		return
	var effect := Sprite2D.new()
	effect.texture=tex
	effect.position=from
	effect.scale=Vector2.ONE*(width/maxf(1.0,float(tex.get_width())))
	effect.z_index=4
	effect.modulate=tint
	add_child(effect)
	var tween := create_tween().set_parallel(true)
	tween.tween_property(effect,"position",to,duration)
	tween.tween_property(effect,"scale",effect.scale*1.16,duration)
	tween.tween_property(effect,"modulate:a",0.0,duration).set_delay(duration*0.30)
	tween.chain().tween_callback(effect.queue_free)

func _sync_cast_vfx() -> void:
	if combat.last_attack_tick<=seen_cast or combat.pending_id.is_empty() or not spawn.actors.has(combat.pending_id):
		return
	seen_cast=combat.last_attack_tick
	var skill_id: String=str(combat.pending_skill.get("id",Combat.SKILL_ID))
	var family: String=skill_id.get_slice(".",2)
	var from: Vector2=hero.position+Vector2(0,-28)
	var to: Vector2=project_tile(spawn.actors[combat.pending_id].position)+Vector2(0,-28)
	if Combat.V3.is_v3(skill_id):
		var key: String=skill_id.trim_prefix(Combat.V3.PREFIX)
		if key=="ultimate":
			ultimate_fx=ULTIMATE_FX.new()
			ultimate_fx.z_index=0
			ultimate_fx.z_as_relative=false
			add_child(ultimate_fx)
			ultimate_fx.begin(combat.pending_action_root,from,to+Vector2(0,28),combat.last_attack_tick,combat.resolve_tick)
			return
		var slash_id: String=str({"basic":SLASH.SKILL_BASIC,"pierce":SLASH.SKILL_SEVER,"fan":SLASH.SKILL_CHAIN,"step":SLASH.SKILL_FLOW,"array":SLASH.SKILL_CHAIN,"ultimate":SLASH.SKILL_FINISHER}.get(key,SLASH.SKILL_BASIC))
		var sword_fx=SLASH.new()
		add_child(sword_fx)
		sword_fx.play(slash_id,from,to)
		sword_fx.z_index=4
	elif SLASH.supports_skill(skill_id) or skill_id==Combat.SKILL_ID:
		var slash=SLASH.new()
		add_child(slash)
		slash.play(SLASH.SKILL_BASIC if skill_id==Combat.SKILL_ID else skill_id,from,to)
		slash.z_index=4
	elif family in ["spell","poison"]:
		_fx_sprite(family+"-cast",from,from,78.0,0.24)
		_fx_sprite(family+"-travel",from,to,56.0,clampf(float(combat.pending_skill.get("castTime",0.38)),0.18,0.55))

func _sync_ultimate_vfx() -> void:
	if combat.v3_ultimate_serial>seen_ultimate:
		seen_ultimate=combat.v3_ultimate_serial
		var center: Vector2=project_tile(combat.v3_ultimate_center)
		if is_instance_valid(ultimate_fx) and ultimate_fx.action_root==combat.v3_ultimate_root_id:
			ultimate_fx.resolve(combat.v3_ultimate_root_id,center)
		elif not is_instance_valid(ultimate_fx):
			ultimate_fx=ULTIMATE_FX.new()
			ultimate_fx.z_index=0
			ultimate_fx.z_as_relative=false
			add_child(ultimate_fx)
			ultimate_fx.begin(combat.v3_ultimate_root_id,hero.position+Vector2(0,-28),center,combat.last_attack_tick,combat.resolve_tick)
			ultimate_fx.resolve(combat.v3_ultimate_root_id,center)
	elif is_instance_valid(ultimate_fx) and not ultimate_fx.resolved:
		if str(combat.pending_skill.get("id",""))!=Combat.V3.PREFIX+"ultimate" or combat.pending_id.is_empty() or not spawn.actors.has(combat.pending_id) or combat.pending_action_root!=ultimate_fx.action_root:
			ultimate_fx.cancel(ultimate_fx.action_root)
			ultimate_fx=null
		else:
			var render_tick: float=float(world.tick_count)+clampf(accumulator/World.TICK,0.0,1.0)
			ultimate_fx.update_cast(ultimate_fx.action_root,render_tick,hero.position+Vector2(0,-28),project_tile(spawn.actors[combat.pending_id].position)+Vector2(0,28))

func _sync_impacts() -> void:
	for event in combat.impact_events:
		if int(event.serial)<=seen_impact:
			continue
		seen_impact = int(event.serial)
		if world.tick_count-int(event.tick)>8:
			continue
		var pos: Vector2 = project_tile(event.position)
		var is_ultimate: bool=str(event.get("skill_id",""))==Combat.V3.PREFIX+"ultimate"
		if is_ultimate and is_instance_valid(ultimate_fx):
			ultimate_fx.hit(int(event.get("action_root",-1)),pos,float(event.damage))
		if not is_ultimate and impact_frames.get_frame_count(&"impact")==8:
			var effect := AnimatedSprite2D.new()
			effect.sprite_frames = impact_frames
			effect.z_index = 4
			effect.position = pos+Vector2(0,-34)
			var tex: Texture2D = impact_frames.get_frame_texture(&"impact",0)
			effect.scale = Vector2.ONE*(145.0/maxf(1.0,tex.get_width()))
			add_child(effect)
			effect.animation_finished.connect(effect.queue_free)
			effect.play(&"impact")
		var family: String=str(event.get("skill_id","")).get_slice(".",2)
		if family in ["spell","poison"]:
			_fx_sprite(family+"-impact",pos+Vector2(0,-30),pos+Vector2(0,-34),112.0,0.36)
		# Licensed, pre-existing particle scene supplements sprite impact.
		if family!="dot" and not is_ultimate:
			var burst := BURST.instantiate() as CPUParticles2D
			if burst!=null:
				burst.position=pos+Vector2(0,-25)
				burst.z_index=4
				burst.amount=14
				burst.scale=Vector2.ONE*0.55
				add_child(burst)
				burst.restart()
				burst.emitting=true
				get_tree().create_timer(1.0).timeout.connect(burst.queue_free)
		var number := Label.new()
		number.text = "%.0f" % float(event.damage)
		number.position = pos+Vector2(-10,-75)
		number.modulate = Color("#ffe7a4")
		number.add_theme_font_size_override("font_size",20)
		number.add_theme_constant_override("outline_size",5)
		number.add_theme_color_override("font_outline_color",Color("#25190b"))
		number.z_index = 5
		add_child(number)
		var tween := create_tween().set_parallel(true)
		tween.tween_property(number,"position",number.position+Vector2(0,-30),0.65)
		tween.tween_property(number,"modulate:a",0.0,0.65)
		tween.chain().tween_callback(number.queue_free)
