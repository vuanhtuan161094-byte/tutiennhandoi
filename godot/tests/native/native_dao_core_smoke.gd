extends SceneTree
const Core = preload("res://scripts/native/native_dao_core.gd")
func _initialize() -> void:
	var c = Core.new()
	var failures: int = 0
	c.select_main("sword")
	var s: Dictionary = {"id":"skill.dao.sword.basic"}
	for i in range(7):
		var tx: Dictionary = c.prepare(s,"a",i)
		c.finish(tx,s,true,true,i)
		c.finish(tx,s,true,true,i)
	if c.sword_qi!=5:
		failures+=1
	var flow: Dictionary = {"id":"skill.dao.sword.flow_slash"}
	var tx: Dictionary = c.prepare(flow,"a",10)
	if tx.spent!=2 or tx.bonus!=20.0:
		failures+=1
	c.finish(tx,flow,true,true,11)
	if c.sword_qi!=3:
		failures+=1
	c.select_main("fist")
	var fist: Dictionary = {"id":"skill.dao.fist.basic"}
	c.finish(c.prepare(fist,"a",12),fist,true,true,12)
	if c.fist_force!=1:
		failures+=1
	c.select_main("poison")
	var poison: Dictionary = {"id":"skill.dao.poison.basic"}
	for i in range(5):
		c.finish(c.prepare(poison,"a",20+i),poison,true,true,20+i)
	c.finish(c.prepare(poison,"b",26),poison,true,true,26)
	if c.poison_stage!=1 or c.poison_target!="b":
		failures+=1
	c.select_main("artifact")
	var deploy: Dictionary = {"id":"skill.dao.artifact.deploy"}
	for i in range(3):
		c.finish(c.prepare(deploy,"a",30+i),deploy,true,true,30+i)
	if c.artifact_sources!=3:
		failures+=1
	c.select_main("body")
	c.mitigation(100,0.5)
	if not is_equal_approx(c.counter_force,40.0):
		failures+=1
	print("Native Dao restricted transaction failures: ",failures)
	quit(0 if failures==0 else 1)
