extends SceneTree
const V3=preload("res://scripts/native/native_v3_sword.gd")
const World=preload("res://scripts/native/native_world_state.gd")
const Combat=preload("res://scripts/native/native_basic_combat.gd")
const Spawn=preload("res://scripts/native/native_spawn_service.gd")
func _initialize() -> void:
	var w=World.new()
	w.position=Vector2(280,280)
	w.previous_position=w.position
	w.destination=w.position
	var actors: Dictionary={"a":{"alive":true,"position":w.position+Vector2(1,0)},"b":{"alive":true,"position":w.position+Vector2(3,0.1)},"c":{"alive":true,"position":w.position+Vector2(-1,0)}}
	var line: Dictionary=V3.skill(V3.PREFIX+"pierce",1)
	var hits: Array[String]=V3.targets("a",w.position,actors,line)
	if not hits.has("b") or hits.has("c") or V3.ids().size()!=6:
		print("FAIL spatial line ",hits)
		quit(1)
		return
	var field: Dictionary=V3.skill(V3.PREFIX+"array")
	var center: Vector2=actors["a"].position
	actors["a"].alive=false
	var field_hits: Array[String]=V3.field_targets(center,actors,field,"a")
	if field_hits.has("a") or not field_hits.has("b"):
		print("FAIL field after primary death ",field_hits)
		quit(1)
		return
	var c=Combat.new()
	var s=Spawn.new()
	s.actors["a"]={"id":"a","alive":true,"position":w.position+Vector2(1,0),"home":w.position+Vector2(1,0),"state":"passive","provoked":false}
	s.actors["a"].combat=Combat.make_actor(Combat.ENEMY_STATS)
	s.actors["a"].combat.hp=10000.0
	s.actors["a"].combat.stats.maxHp=10000.0
	c.core.select_main("sword")
	c.v3_enabled=true
	c.player.stats.heartChancePct=100.0
	c.preview_skill=V3.skill(V3.PREFIX+"pierce")
	c.preview_effects.assign(c.preview_skill.effects)
	c.request_attack("a",w,s)
	if not c.pending_id.is_empty():
		print("FAIL spend gate")
		quit(1)
		return
	c.preview_skill=V3.skill(V3.PREFIX+"basic")
	c.preview_effects.assign(c.preview_skill.effects)
	c.request_attack("a",w,s)
	w.tick_count=c.resolve_tick
	c.step(w,s)
	var basic_root: int=c.pending_action_root
	if c.v3_qi!=2 or c.impact_serial!=1 or int(c.impact_events.back().action_root)!=basic_root:
		print("FAIL gain/root ",c.v3_qi," impacts ",c.impact_serial," root ",basic_root)
		quit(1)
		return
	w.tick_count=c.ready_tick+1
	c.preview_skill=V3.skill(V3.PREFIX+"pierce")
	c.preview_effects.assign(c.preview_skill.effects)
	c.request_attack("a",w,s)
	if c.pending_id.is_empty() or c.v3_qi!=0:
		print("FAIL resource consumption")
		quit(1)
		return
	w.tick_count=c.resolve_tick
	c.step(w,s)
	c.v3_qi=2
	c.gauge=90
	c.player.spirit=100
	c.skill_cooldowns.clear()
	if not c._choose_v3_auto(w.tick_count) or int(c.preview_skill.v3.spend)!=0:
		print("FAIL auto reserve")
		quit(1)
		return
	c.v3_qi=5
	c.gauge=100
	if not c._choose_v3_auto(w.tick_count) or c.preview_skill.id!=V3.PREFIX+"ultimate":
		print("FAIL auto ultimate")
		quit(1)
		return
	w.tick_count=c.ready_tick+1
	c.request_attack("a",w,s)
	var ultimate_root: int=c.pending_action_root
	if c.pending_id!="a" or ultimate_root<=0:
		print("FAIL ultimate cast identity ",ultimate_root)
		quit(1)
		return
	w.tick_count=c.resolve_tick
	c.step(w,s)
	var matching_hit:=false
	for event in c.impact_events:
		if str(event.skill_id)==V3.PREFIX+"ultimate" and int(event.action_root)==ultimate_root:
			matching_hit=true
	if c.v3_ultimate_serial!=1 or c.v3_ultimate_root_id!=ultimate_root or not matching_hit:
		print("FAIL ultimate resolve/action/hit root ",c.v3_ultimate_root_id," ",ultimate_root," events ",c.impact_events)
		quit(1)
		return
	print("V3 sword resource gates, root-correlated cast/resolve/hit, spatial targets and natural runtime timing PASS")
	quit(0)
