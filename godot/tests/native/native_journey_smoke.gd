extends SceneTree
const World = preload("res://scripts/native/native_world_state.gd")
const Catalog = preload("res://scripts/native/native_dao_catalog.gd")
const Journey = preload("res://scripts/native/native_journey.gd")
const Combat = preload("res://scripts/native/native_basic_combat.gd")
const Spawn = preload("res://scripts/native/native_spawn_service.gd")
const Save = preload("res://scripts/native/native_candidate_save.gd")
func _initialize() -> void:
	var cat = Catalog.new()
	var w = World.new()
	w.position = Vector2(280,280)
	w.previous_position = w.position
	w.destination = w.position
	var j = Journey.new(cat.data.get("baseline",{}))
	var c = Combat.new()
	var spawn = Spawn.new()
	spawn.sync(w)
	c.defeated.connect(j.drop)
	var id: String = "fixture.monster"
	spawn.actors[id] = {"id":id,"position":w.position+Vector2(1,0),"home":w.position+Vector2(1,0),"alive":true,"state":"passive","grade":"common","provoked":false}
	var enemy: Dictionary = c.ensure_enemy(spawn.actors[id])
	enemy.hp = 1.0
	enemy.stats.mobility = 1.0
	c.player.stats.heartChancePct = 100.0
	c.request_attack(id,w,spawn)
	w.tick_count = c.resolve_tick
	c.step(w,spawn)
	var failed: int = 0
	if c.kills!=1 or j.loot.size()!=1:
		print("FAIL defeat/drop: ",c.kills," / ",j.loot.size()," event ",c.last_event)
		failed+=1
	var first: int = j.pickup(w.position,w.tick_count)
	var second: int = j.pickup(w.position,w.tick_count)
	if first!=1 or second!=0:
		print("FAIL pickup once: ",first," / ",second)
		failed+=1
	if int(j.inventory.get("resource.spirit_stone",0))!=int(j.baseline.stones):
		print("FAIL inventory: ",j.inventory)
		failed+=1
	for n in range(300):
		w.tick_count += 1
		j.step(w,true)
	if not is_equal_approx(j.tu_vi,float(j.baseline.cultivation[1].baseTuViPer15s)*0.75):
		print("FAIL cultivation: ",j.tu_vi," expected ",float(j.baseline.cultivation[1].baseTuViPer15s)*0.75)
		failed+=1
	var path: String = "user://native_journey_smoke.json"
	if Save.write_state({"schema":2,"journey":j.export_state()},path)!=OK:
		failed+=1
	var loaded = Journey.new(j.baseline)
	if not loaded.restore(Save.read_state(path).get("journey",{}),w.tick_count):
		print("FAIL restore validation")
		failed+=1
	elif loaded.export_state()!=j.export_state():
		print("FAIL roundtrip: ",loaded.export_state()," expected ",j.export_state())
		failed+=1
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("Journey defeat/drop/pickup/cultivation/save failures: ",failed)
	quit(0 if failed==0 else 1)
