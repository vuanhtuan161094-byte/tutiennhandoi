extends SceneTree
const World = preload("res://scripts/native/native_world_state.gd")
var scene
var folder: String
var captured: Dictionary={}
func _initialize() -> void:
	call_deferred("_run")
func _shot(name: String) -> void:
	scene._update_view(1.0)
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image.get_size()!=Vector2i(1280,720) or image.save_png(folder+"/"+name+".png")!=OK:
		push_error("Capture failed "+name)
	else:
		captured[name]=true
func _step() -> void:
	scene.world.step()
	scene.spawn.step(scene.world)
	scene.combat.step(scene.world,scene.spawn)
	scene.journey.step(scene.world,not scene.combat.target_id.is_empty())
	scene._update_view(1.0)
func _run() -> void:
	folder=OS.get_environment("NATIVE_M01_CAPTURE")
	if folder.is_empty():
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(folder)
	scene=(load("res://scenes/native/world_candidate.tscn") as PackedScene).instantiate()
	root.add_child(scene)
	scene.set_process(false)
	await _shot("01-world")
	scene.zoom_level=1.25
	await _shot("02-village")
	scene.world.set_destination(World.SAFE+Vector2(0,6))
	for i in range(15):
		_step()
	await _shot("03-walking")
	var id: String=""
	var distance: float=999999.0
	for key in scene.spawn.actors:
		var actor: Dictionary=scene.spawn.actors[key]
		var p: Vector2=actor.position
		if p.distance_to(World.SAFE)>=18.0 and p.distance_to(World.SAFE)<distance:
			id=key
			distance=p.distance_to(World.SAFE)
	if id.is_empty():
		push_error("No actual spawn")
		quit(1)
		return
	var target: Vector2=scene.spawn.actors[id].position
	var start: Vector2=target+Vector2(1.5,0)
	if not scene.world.tile_walkable(Vector2i(start.floor())):
		start=target
	# Capture staging position only; never modify HP, damage, loot or reward counters.
	scene.world.position=start
	scene.world.previous_position=start
	scene.world.destination=start
	scene.spawn.sync(scene.world)
	scene.zoom_level=1.25
	scene.journey.auto_pickup=false
	scene.hud.cast_slot(1)
	await _shot("04-skill")
	scene.combat.auto_attack=true
	var last_impact: int=0
	for i in range(400):
		_step()
		if scene.combat.impact_serial>last_impact and not captured.has("05-impact"):
			await _shot("05-impact")
		last_impact=scene.combat.impact_serial
		if i==20:
			await _shot("06-auto")
		if not scene.journey.loot.is_empty():
			await _shot("07-loot")
			break
		await process_frame
	scene.journey.auto_pickup=true
	for i in range(120):
		_step()
		if scene.journey.receipts>0:
			await _shot("08-pickup")
			break
		await process_frame
	print("M01 captures=",captured.keys()," kills=",scene.combat.kills," impacts=",scene.combat.impact_serial," pickups=",scene.journey.receipts)
	quit(0 if captured.size()==8 and scene.combat.impact_serial>0 and scene.journey.receipts>0 else 1)
