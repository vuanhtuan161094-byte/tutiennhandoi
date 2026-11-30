extends SceneTree
const Catalog = preload("res://scripts/native/native_dao_catalog.gd")
const Schedule = preload("res://scripts/native/native_action_schedule.gd")
const Combat = preload("res://scripts/native/native_basic_combat.gd")
const World = preload("res://scripts/native/native_world_state.gd")
const Spawn = preload("res://scripts/native/native_spawn_service.gd")
func _initialize() -> void:
	var cat = Catalog.new()
	var failed: int = 0
	var n: int = 0
	for id in cat.data.get("skills",{}):
		var skill: Dictionary = cat.skill(id)
		if not skill.get("channel") is Dictionary:
			continue
		var plan: Dictionary = Schedule.channel_plan(skill,10)
		if plan.ticks.size()!=int(skill.channel.baseHits) or int(plan.ticks.back())!=int(plan.end):
			failed += 1
		var total: float = float(plan.cost)*plan.ticks.size()
		var expected: float = (float(skill.channel.get("spiritCostStandardPctPerSecond",0))+float(skill.channel.get("spiritCostFlatPerSecond",0)))*float(skill.channel.duration)
		if not is_equal_approx(total,expected):
			failed += 1
		n += 1
	# Actual channel action through candidate resolver (restore has no damage).
	var w = World.new()
	w.position = Vector2(280,280)
	w.previous_position = w.position
	w.destination = w.position
	var sp = Spawn.new()
	var id: String = "fixture.channel"
	sp.actors[id] = {"id":id,"position":w.position+Vector2(1,0),"home":w.position+Vector2(1,0),"alive":true,"state":"passive","grade":"common","provoked":false}
	var c = Combat.new()
	c.core.select_main("spell")
	var packet: Dictionary = cat.direct_packet("skill.dao.spell.restore")
	c.preview_skill = packet.skill
	c.preview_effects.assign(packet.effects)
	c.player.spirit = 20.0
	c.request_attack(id,w,sp)
	for i in range(75):
		w.tick_count += 1
		c.step(w,sp)
	if not c.channel.is_empty() or not is_equal_approx(float(c.player.spirit),60.0) or not is_equal_approx(c.gauge,float(packet.skill.nativeGaugeGain)):
		print("FAIL complete restore: ",c.player.spirit," gauge ",c.gauge)
		failed += 1
	var blocked = Combat.new()
	blocked.core.select_main("spell")
	blocked.preview_skill = cat.skill("skill.dao.spell.ultimate")
	blocked.request_attack(id,w,sp)
	if not blocked.pending_id.is_empty():
		failed += 1
	print("Channel plans=",n," failure=",failed)
	quit(0 if failed==0 else 1)
