extends SceneTree
const Core = preload("res://scripts/native/native_dao_core.gd")
const BreakState = preload("res://scripts/native/native_break_state.gd")
const Catalog = preload("res://scripts/native/native_dao_catalog.gd")
func _initialize() -> void:
	var failed: int = 0
	var actor: Dictionary = {"poise":100.0,"resolve_tick":40}
	if BreakState.apply(actor,60.0,10) or not BreakState.apply(actor,40.0,20) or actor.resolve_tick!=-1:
		failed += 1
	BreakState.refresh(actor,70)
	if not is_equal_approx(float(actor.poise),50.0) or not is_equal_approx(BreakState.defense_multiplier(actor,70),0.7) or BreakState.apply(actor,100,100):
		failed += 1
	BreakState.refresh(actor,120)
	if float(actor.poise)!=100.0 or BreakState.apply(actor,100,179) or not BreakState.apply(actor,100,180):
		failed += 1
	var c = Core.new()
	c.select_main("poison")
	c.add_poison("a",2)
	c.add_poison("a",2)
	var s: Dictionary = {"id":"skill.dao.poison.consume"}
	var tx: Dictionary = c.prepare(s,"a",0)
	var packet: Dictionary = c.poison_payoff(tx,{"baseCoefficient":1.05,"coefficientPerStack":0.9,"maxConsume":4},false)
	if not is_equal_approx(float(packet.coefficient),6.975) or c.poison_stage!=4:
		failed += 1
	c.commit_poison(tx,false)
	c.commit_poison(tx,false)
	if c.poison_stage!=1:
		failed += 1
	c.add_poison("b",2)
	if c.poison_stage_for("a")!=0 or c.poison_stage_for("b")!=2:
		failed += 1
	c.select_main("body")
	c.mitigation(25,1)
	if not is_equal_approx(c.counter_force,20.0):
		failed += 1
	c.counter_force=100.0
	var cash: Dictionary = c.prepare({"id":"skill.dao.body.counter"},"a",0)
	if cash.bonus!=40.0 or c.counter_force!=70.0:
		failed += 1
	var cat = Catalog.new()
	for id in cat.data.get("skills",{}):
		var skill: Dictionary = cat.skill(id)
		if skill.get("nativeMastery",{}).size()!=6:
			failed += 1
	print("Break/poison/body/mastery smoke failures=",failed)
	quit(0 if failed==0 else 1)
