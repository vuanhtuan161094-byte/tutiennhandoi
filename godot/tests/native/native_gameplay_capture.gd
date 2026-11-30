extends SceneTree
## Capture real scene and normal spawn/attack path; no stat edits or manufactured kills.
const World = preload("res://scripts/native/native_world_state.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var packed := load("res://scenes/native/world_candidate.tscn") as PackedScene
	var scene = packed.instantiate()
	root.add_child(scene)
	scene.set_process(false)
	var folder: String = OS.get_environment("NATIVE_GAMEPLAY_FRAMES")
	if folder.is_empty():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(folder)
	# Start near a generated spawn for the capture, without editing stats/HP.
	var id: String = ""
	var distance: float = 999999.0
	for key in scene.spawn.actors:
		var actor: Dictionary = scene.spawn.actors[key]
		var pos: Vector2 = actor.position
		if pos.distance_to(World.SAFE)<18.0:
			continue
		var d: float = pos.distance_to(World.SAFE)
		if d<distance:
			distance = d
			id = key
	if id.is_empty():
		push_error("No real generated hunt target")
		quit(1)
		return
	var target: Vector2 = scene.spawn.actors[id].position
	var start: Vector2 = target+Vector2(1.5,0)
	if not scene.world.tile_walkable(Vector2i(start.floor())):
		start = target
	scene.world.position = start
	scene.world.previous_position = start
	scene.world.destination = start
	scene.spawn.sync(scene.world)
	scene._select_dao(0)
	scene.combat.auto_attack = true
	scene.zoom_level = 1.4
	var max_delta: float = 0.0
	for frame in range(160):
		scene.world.step()
		scene.spawn.step(scene.world)
		scene.combat.step(scene.world,scene.spawn)
		scene.journey.step(scene.world,not scene.combat.target_id.is_empty())
		scene._update_view(1.0)
		await process_frame
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		if image.save_png(folder+"/%04d.png" % frame)!=OK:
			quit(1)
			return
		max_delta = maxf(max_delta,root.get_process_delta_time())
	print("Runtime capture ticks=",scene.world.tick_count," kills=",scene.combat.kills," impact events=",scene.combat.impact_serial," pickups=",scene.journey.receipts," max rendered delta=",max_delta)
	if scene.combat.impact_serial<=0:
		push_error("No actual damage events in capture")
		quit(1)
		return
	quit(0)
