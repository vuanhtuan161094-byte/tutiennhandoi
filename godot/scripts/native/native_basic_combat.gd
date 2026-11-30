extends RefCounted
## A4 isolated basic-hit candidate. No Dao passives, shields, settlement or real save authority.
const BreakState = preload("res://scripts/native/native_break_state.gd")
const Schedule = preload("res://scripts/native/native_action_schedule.gd")
const DaoCore = preload("res://scripts/native/native_dao_core.gd")
const Rules = preload("res://scripts/native/native_combat_rules.gd")
const RNG = preload("res://scripts/native/native_rng.gd")
const World = preload("res://scripts/native/native_world_state.gd")
const V3 = preload("res://scripts/native/native_v3_sword.gd")
var v3_qi: int = 0
var v3_book: int = 0
var v3_enabled: bool = false
var v3_manual_id: String = ""
var v3_ultimate_serial: int = 0
var v3_ultimate_center: Vector2 = Vector2.ZERO
var v3_ultimate_tick: int = -100
var v3_ultimate_root_id: int = -1
# dist/content/skills.js: skill.basic_strike. Spatial range is a reversible candidate.
const SKILL_ID = "skill.basic_strike"
const COEFFICIENT = 1.05
const CAST_TICKS = 8 # ceil(0.38 / 0.05)
const COOLDOWN_TICKS = 27 # 1.35 / 0.05
const REACH = 2.0
# Synthetic, deliberately isolated fixture; not player progression or monster balance.
const HERO_STATS = {"attack":95.0,"defense":45.0,"maxHp":900.0,"mobility":50.0,"accuracy":55.0,"critChancePct":10.0,"critPowerPerLayer":0.5,"heartChancePct":0.0,"maxSpirit":100.0}
const ENEMY_STATS = {"attack":40.0,"defense":32.0,"maxHp":230.0,"mobility":35.0,"accuracy":35.0,"critChancePct":3.0,"critPowerPerLayer":0.5,"heartChancePct":0.0}
signal defeated(actor: Dictionary, tick: int)
var core = DaoCore.new()
var gauge: float = 0.0
var channel: Dictionary = {}
var channel_carry: Dictionary = {}
var root_landed: bool = false
var root_total: float = 0.0
var root_hits: int = 0
var root_targets: int = 0
var poison_packet_applied: bool = false
var poison_stage_applied: bool = false
var mastery_tiers: Dictionary = {}
var pending_mastery: Dictionary = {}
var dots: Array[Dictionary] = []
var shield_until: int = 0
var pending_tx: Dictionary = {}
var pending_action_root: int = -1
var rng = RNG.new(1293001)
var player: Dictionary = make_actor(HERO_STATS)
var target_id: String = ""
var pending_id: String = ""
var resolve_tick: int = -1
var ready_tick: int = 0
var kills: int = 0
var deaths: int = 0
var last_event: String = "Chọn quái hoặc nhấn Space"
var auto_attack: bool = false
var preview_skill: Dictionary = {}
var preview_effect: Dictionary = {}
var pending_skill: Dictionary = {}
var pending_effect: Dictionary = {}
var preview_effects: Array[Dictionary] = []
var pending_effects: Array[Dictionary] = []
var aoe_preview: bool = false
var pending_aoe: bool = false
var last_hit_tick: int = -100
var last_attack_tick: int = -100
var last_hit_ids: Array[String] = []
var impact_serial: int = 0
var impact_events: Array[Dictionary] = []
var manual_engage: bool = false
var skill_cooldowns: Dictionary = {}

static func make_actor(stats: Dictionary) -> Dictionary:
	return {"stats":stats.duplicate(true),"hp":Rules.combat_max_hp(stats),"dodge_pressure":0.0,"spirit":float(stats.get("maxSpirit",100)),"shield":0.0,"poise":100.0,"broken_until":0,"stable_until":0,"ready_tick":0,"resolve_tick":-1}

static func dodge_chance(mobility: float, accuracy: float, direct: float, pressure: float) -> float:
	# dist/core/stats.js: evadeChancePct + contestedDodgeChancePctV5.
	var centered: float = maxf(1.0,mobility)/maxf(1.0,accuracy)-1.0
	var raw: float = 15.0+50.0*centered/(1.0+absf(centered))
	var evade: float = clampf(raw-minf(35.0,maxf(0.0,pressure)*7.0),2.0,65.0)
	return Rules.combine_bounded_pct(evade,maxf(0.0,direct),75.0)

static func basic_hit(source: Dictionary, target: Dictionary, random) -> Dictionary:
	return direct_hit(source,target,random,{},{"coefficient":COEFFICIENT})

static func direct_hit(source: Dictionary,target: Dictionary,random,skill: Dictionary,effect: Dictionary) -> Dictionary:
	# Restricted neutral subset of CombatEngine.applyDamage / rollHit.
	var src: Dictionary = source.stats
	var dst: Dictionary = target.stats
	var heart: bool = bool(effect.get("canHeart",true)) and random.chance(clampf(float(src.get("heartChancePct",0)),0.0,100.0))
	if not heart and bool(effect.get("canDodge",true)) and not bool(effect.get("unavoidable",skill.get("unavoidable",false))):
		if random.chance(dodge_chance(float(dst.get("mobility",0)),float(src.get("accuracy",0)),float(dst.get("dodgeChancePct",0)),float(target.dodge_pressure))):
			target.dodge_pressure = float(target.dodge_pressure)+1.0
			return {"hit":false,"damage":0.0,"heart":false,"crit_layers":0}
		target.dodge_pressure = maxf(0.0,float(target.dodge_pressure)-0.65)
	var crit: Dictionary = Rules.crit_profile(src)
	var layers: int = 0
	if bool(effect.get("canCrit",not bool(effect.get("trueDamage",false)))):
		layers = int(crit.guaranteedLayers)+(1 if random.chance(float(crit.nextLayerChancePct)) else 0)
	var power: float = Rules.five_stat_skill_power(src,skill.get("fiveStatScalingV5"),float(skill.get("fiveStatBaselineCoefficientV5",1)))
	var raw: float = power*maxf(0.0,float(effect.get("coefficient",0)))
	raw += maxf(0.0,float(effect.get("flatDamage",0)))
	raw += minf(Rules.combat_max_hp(dst)*maxf(0.0,float(effect.get("targetMaxHpPct",0)))/100.0,power*maxf(0.0,float(effect.get("targetMaxHpAttackCapCoefficient",0))))
	var elemental: Dictionary = effect.get("elementalCoefficients",skill.get("elementalCoefficients",{}))
	for element in elemental:
		var affinity: Dictionary = src.get("elementalAffinities",{}).get(element,{})
		var part: float = Rules.raw_elemental_damage(float(src.attack),float(elemental[element]),affinity)
		if skill.get("primaryElement") == element and Rules.five_element_counter(element,str(dst.get("dominantElement",""))):
			part *= 1.2
		part *= Rules.element_resistance_multiplier(float(dst.get("elementalResistancesPct",{}).get(element,0)))
		raw += part
	raw *= 1.0+maxf(0.0,float(effect.get("nativeEffectBonusPct",0)))/100.0
	raw *= Rules.heart_crit_multiplier(heart,layers,maxf(100.0,float(src.get("heartDamagePct",125))),float(crit.damagePctPerLayer))
	var damage: float = raw
	if not bool(effect.get("trueDamage",false)):
		damage *= Rules.defense_factor(float(src.attack),float(dst.defense)*BreakState.defense_multiplier(target,int(effect.get("nativeTick",0))),float(src.get("armorPenPct",0)))
		damage *= 1.0-clampf(float(dst.get("damageReductionPct",0)),0.0,80.0)/100.0
	damage *= 1.0-clampf(float(effect.get("nativeIncomingReductionPct",0)),0.0,80.0)/100.0
	var before_shield: float = maxf(0.0,float(target.get("shield",0)))
	var absorbed: float = minf(before_shield,maxf(0.0,damage))
	target.shield = before_shield-absorbed
	var remaining: float = maxf(0.0,damage-absorbed)
	damage = minf(float(target.hp),remaining)
	target.hp = maxf(0.0,float(target.hp)-damage)
	return {"hit":true,"damage":damage,"heart":heart,"crit_layers":layers,"shield_damage":absorbed,"mitigated_ratio":clampf(1.0-remaining/maxf(raw,0.0000001),0.0,1.0)}

func ensure_enemy(actor: Dictionary) -> Dictionary:
	if not actor.has("combat"):
		actor.combat = make_actor(ENEMY_STATS)
	return actor.combat

func nearest(world, spawn, limit: float = 8.0) -> String:
	var best: String = ""
	var distance: float = limit
	for id in spawn.actors:
		var actor: Dictionary = spawn.actors[id]
		if not actor.alive:
			continue
		var p: Vector2 = actor.position
		var d: float = p.distance_to(world.position)
		if d < distance and p.distance_to(World.SAFE)>=14.0:
			best = id
			distance = d
	return best

static func spatial_targets(primary: String, origin: Vector2, actors: Dictionary, area: bool, cap: int = 4) -> Array[String]:
	var result: Array[String] = []
	if not actors.has(primary) or not bool(actors[primary].alive):
		return result
	var center: Vector2 = actors[primary].position
	if center.distance_to(origin)>REACH or center.distance_to(World.SAFE)<14.0:
		return result
	result.append(primary)
	if not area:
		return result
	var others: Array[String] = []
	for id in actors:
		if id == primary or not bool(actors[id].alive):
			continue
		var pos: Vector2 = actors[id].position
		if pos.distance_to(center)<=2.5 and pos.distance_to(World.SAFE)>=14.0:
			others.append(str(id))
	others.sort()
	for id in others:
		if result.size()>=maxi(1,cap):
			break
		result.append(id)
	return result

func request_attack(id: String, world, spawn) -> void:
	if not spawn.actors.has(id) or not spawn.actors[id].alive:
		return
	target_id = id
	var pos: Vector2 = spawn.actors[id].position
	var v3: bool=V3.is_v3(str(preview_skill.get("id","")))
	if v3 and (not pending_id.is_empty() or not channel.is_empty()):
		return
	var reach: float=float(preview_skill.get("v3",{}).get("reach",REACH)) if v3 else REACH
	if pos.distance_to(world.position)>reach:
		# Stop at melee distance rather than walking directly into the enemy sprite.
		var approach: Vector2 = pos+pos.direction_to(world.position)*(1.70 if auto_attack or not v3 else maxf(1.70,reach-0.30))
		world.set_destination(approach if world.tile_walkable(Vector2i(approach.floor())) else pos)
		return
	world.set_destination(world.position)
	var skill_id: String = str(preview_skill.get("id",SKILL_ID))
	if pending_id.is_empty() and channel.is_empty() and world.tick_count >= ready_tick and world.tick_count >= int(skill_cooldowns.get(skill_id,0)) and world.position.distance_to(World.SAFE)>=14.0:
		var gauge_cost: float = float(preview_skill.get("nativeGaugeCost",0))
		if gauge+1e-9<gauge_cost:
			last_event = "Chưa đủ Thanh Tuyệt Kỹ"
			return
		var tier: int = int(mastery_tiers.get(skill_id,0))
		var mastery: Dictionary = preview_skill.get("nativeMastery",{}).get(str(tier),{})
		var cost: float = float(preview_skill.get("nativeFixtureCost",0))*maxf(0.60,(1.0-float(mastery.get("practiceCost",0))/100.0)*(1.0-float(mastery.get("growthCost",0))/100.0))
		if float(player.spirit)<cost:
			last_event = "Không đủ Chân Nguyên"
			return
		var v3_spend: int=int(preview_skill.get("v3",{}).get("spend",0))
		if v3 and v3_qi<v3_spend:
			last_event="Chưa đủ Kiếm Ý"
			return
		pending_tx = core.prepare(preview_skill,id,world.tick_count)
		if not bool(pending_tx.valid):
			last_event = "Điều kiện tài nguyên Đạo chưa đủ"
			return
		pending_action_root = int(pending_tx.get("root",-1))
		if v3:
			v3_qi-=v3_spend
			if skill_id==v3_manual_id:
				v3_manual_id=""
		player.spirit = maxf(0.0,float(player.spirit)-cost)
		gauge = maxf(0.0,gauge-gauge_cost)
		root_landed = false
		root_total = 0.0
		root_hits = 0
		root_targets = 0
		poison_packet_applied = false
		poison_stage_applied = false
		pending_mastery = mastery
		pending_id = id
		pending_skill = preview_skill.duplicate(true)
		pending_effect = preview_effect.duplicate(true)
		pending_effects.assign(preview_effects.duplicate(true))
		pending_aoe = aoe_preview
		last_attack_tick = world.tick_count
		var cast: float = float(pending_skill.get("castTime",0.38))*maxf(0.4,1.0-float(pending_mastery.get("castReduction",0))/100.0)
		var recovery: float = float(pending_skill.get("recoveryTime",0.0))*maxf(0.4,1.0-float(pending_mastery.get("recoveryReduction",0))/100.0)
		resolve_tick = world.tick_count+maxi(1,ceili(cast/World.TICK))
		ready_tick = world.tick_count+maxi(1,ceili((cast+recovery)/World.TICK))
		var cd_reduction: float = Rules.combine_bounded_pct(float(pending_mastery.get("practiceCooldown",0)),float(pending_mastery.get("growthCooldown",0)),50.0)
		skill_cooldowns[skill_id] = world.tick_count+maxi(1,ceili(float(pending_skill.get("cooldown",1.35))*(1.0-cd_reduction/100.0)/World.TICK))
		last_event = str(pending_skill.get("name","Linh Kình"))+" · vận chiêu thử"

func step(world,spawn) -> void:
	var tick: int = world.tick_count
	var safe: bool = world.position.distance_to(World.SAFE)<14.0
	if tick>=shield_until:
		player.shield = 0.0
	_step_dots(world,spawn)
	if safe and tick%20==0:
		player.spirit = minf(100.0,float(player.spirit)+1.0)
		player.hp = minf(Rules.combat_max_hp(player.stats),float(player.hp)+Rules.combat_max_hp(player.stats)*0.01)
	if not safe and v3_enabled and core.dao=="sword" and tick%20==0:
		# V3-only provisional sustain, matching historical Sword benchmark baseline.
		player.spirit=minf(100.0,float(player.spirit)+2.0)
	if safe:
		v3_manual_id=""
		v3_qi=0
		if not channel.is_empty():
			interrupt_channel(tick)
		pending_id = ""
		target_id = ""
		manual_engage = false
		dots.clear()
	if not channel.is_empty():
		_advance_channel(world,spawn)
	elif not pending_id.is_empty() and tick>=resolve_tick:
		var id: String = pending_id
		pending_id = ""
		if not safe:
			var effects: Array[Dictionary] = pending_effects.duplicate(true)
			if effects.is_empty() and pending_skill.is_empty():
				effects.append({"coefficient":COEFFICIENT})
			if V3.is_v3(str(pending_skill.get("id",""))) and pending_skill.get("v3",{}).get("shape")=="dash" and spawn.actors.has(id) and bool(spawn.actors[id].alive):
				var target_pos: Vector2=spawn.actors[id].position
				if target_pos.distance_to(world.position)<=float(pending_skill.v3.reach):
					V3.dash(world,target_pos)
			var valid: bool = _resolve_packets(id,effects,world,spawn,pending_aoe)
			if valid and str(pending_skill.get("id",""))==V3.PREFIX+"ultimate" and spawn.actors.has(id):
				v3_ultimate_serial+=1
				v3_ultimate_center=spawn.actors[id].position
				v3_ultimate_tick=tick
				v3_ultimate_root_id=pending_action_root
			var plan: Dictionary = Schedule.channel_plan(pending_skill,tick,100.0,1.0,float(channel_carry.get(str(pending_skill.get("id","")),0)))
			if valid and not plan.is_empty() and spawn.actors.has(id) and spawn.actors[id].alive:
				channel = {"target":id,"plan":plan,"index":0}
				if V3.is_v3(str(pending_skill.get("id",""))) and pending_skill.v3.shape=="circle":
					channel["field_center"]=spawn.actors[id].position
					channel["field_origin"]=world.position
				channel_carry[str(pending_skill.id)] = plan.carry
				last_event = str(pending_skill.get("name",""))+" · Duy trì"
			elif valid and plan.is_empty():
				_finish_root(id,world,spawn,false)
			else:
				_recovery(tick)

	if (auto_attack or manual_engage) and not safe and channel.is_empty():
		if target_id.is_empty() or not spawn.actors.has(target_id) or not spawn.actors[target_id].alive:
			target_id = nearest(world,spawn,32.0) if auto_attack else ""
		if not target_id.is_empty():
			if v3_enabled and core.dao=="sword":
				if pending_id.is_empty() and tick>=ready_tick:
					if not v3_manual_id.is_empty():
						var manual: Dictionary=V3.skill(v3_manual_id,v3_book)
						if _v3_usable(manual,tick):
							preview_skill=manual
							preview_effects.assign(manual.effects)
							request_attack(target_id,world,spawn)
							if not pending_id.is_empty() and not auto_attack:
								manual_engage=false
						else:
							v3_manual_id=""
					elif auto_attack and _choose_v3_auto(tick):
						request_attack(target_id,world,spawn)
					elif not auto_attack:
						# Clicking a target remains a repeat-basic manual attack.
						var basic: Dictionary=V3.skill(V3.PREFIX+"basic",v3_book)
						preview_skill=basic
						preview_effects.assign(basic.effects)
						request_attack(target_id,world,spawn)
			else:
				request_attack(target_id,world,spawn)
	for id in spawn.actors:
		var actor: Dictionary = spawn.actors[id]
		if not actor.alive:
			continue
		var enemy: Dictionary = ensure_enemy(actor)
		BreakState.refresh(enemy,tick)
		var pos: Vector2 = actor.position
		if actor.state == "idle" and pos.distance_to(actor.home)<0.2 and not bool(actor.get("provoked",false)):
			enemy.hp = Rules.combat_max_hp(enemy.stats)
		if actor.state == "return" and pos.distance_to(actor.home)<0.2:
			actor["provoked"] = false
			enemy.hp = Rules.combat_max_hp(enemy.stats)
		var engaged: bool = not safe and actor.state != "return" and (actor.state == "chase" or bool(actor.get("provoked",false))) and pos.distance_to(world.position)<=REACH
		if not engaged:
			enemy.resolve_tick = -1
			continue
		if int(enemy.resolve_tick)>=0 and tick>=int(enemy.resolve_tick):
			enemy.resolve_tick = -1
			var reduction: float = 25.0 if core.dao=="body" and not channel.is_empty() and pending_skill.get("id")=="skill.dao.body.immovable" else 0.0
			var result: Dictionary = direct_hit(enemy,player,rng,{},{"coefficient":COEFFICIENT,"nativeIncomingReductionPct":reduction,"nativeTick":tick})
			if result.hit:
				core.mitigation(18.0,float(result.get("mitigated_ratio",0)))
			last_event = "Quái phản công: %.1f" % float(result.damage)
			if result.hit:
				last_hit_tick = tick
			if float(player.hp)<=0.0:
				deaths += 1
				player = make_actor(HERO_STATS)
				channel.clear()
				gauge = 0.0
				v3_qi = 0
				v3_manual_id=""
				dots.clear()
				world.position = World.SAFE
				world.previous_position = World.SAFE
				world.set_destination(World.SAFE)
				pending_id = ""
				target_id = ""
				last_event = "Trở về điểm an toàn · thử nghiệm"
				break
		elif int(enemy.resolve_tick)<0 and tick>=int(enemy.ready_tick):
			enemy.resolve_tick = tick+CAST_TICKS
			enemy.ready_tick = tick+COOLDOWN_TICKS

func _apply_extra(effect: Dictionary, skill: Dictionary, victim: String, tick: int, primary: bool) -> void:
	var kind: String = str(effect.get("type",""))
	var multiplier: float = 1.0+(float(pending_tx.get("bonus",0))+float(pending_mastery.get("effect",0)))/100.0
	match kind:
		"heal":
			if primary and effect.get("target","self")!="target":
				var value: float = (float(effect.get("flat",0))+Rules.combat_max_hp(player.stats)*float(effect.get("maxHpPct",0))/100.0+float(player.stats.attack)*float(effect.get("attackCoefficient",0)))*multiplier
				player.hp = minf(Rules.combat_max_hp(player.stats),float(player.hp)+maxf(0.0,value))
		"restoreSpirit":
			if primary:
				player.spirit = minf(100.0,float(player.spirit)+maxf(0.0,float(effect.get("flat",0))))
		"shield":
			if primary:
				player.shield = maxf(0.0,(float(effect.get("capacity",0))+Rules.combat_max_hp(player.stats)*float(effect.get("maxHpPct",0))/100.0+float(player.stats.attack)*float(effect.get("attackCoefficient",0)))*multiplier)
				shield_until = tick+maxi(1,ceili(float(effect.get("duration",0))/World.TICK))
		"damageOverTime":
			if dots.size()<128 and int(effect.get("ticks",0))>0 and float(effect.get("interval",0))>0:
				var interval: int = maxi(1,ceili(float(effect.interval)/World.TICK))
				dots.append({"target":victim,"next":tick+interval,"interval":interval,"remaining":int(effect.ticks),"coefficient":float(effect.get("coefficientPerTick",0))*multiplier,"skill":skill.duplicate(true),"actionRoot":pending_action_root})

func _step_dots(world,spawn) -> void:
	for i in range(dots.size()-1,-1,-1):
		var dot: Dictionary = dots[i]
		var id: String = str(dot.target)
		if not spawn.actors.has(id) or not spawn.actors[id].alive:
			dots.remove_at(i)
			continue
		if world.tick_count<int(dot.next):
			continue
		var actor: Dictionary = spawn.actors[id]
		var enemy: Dictionary = ensure_enemy(actor)
		var packet: Dictionary = {"coefficient":dot.coefficient,"canDodge":false,"canCrit":false,"canHeart":false,"nativeTick":world.tick_count}
		if bool(dot.get("poison",false)):
			packet.coefficient = 0.0
			packet["flatDamage"] = float(dot.coefficient)*(1.0+0.08*core.poison_stage_for(id))
		var outcome: Dictionary = direct_hit(player,enemy,rng,{},packet)
		if outcome.hit:
			_record_impact(actor.position,float(outcome.damage),world.tick_count,"skill.dao.poison.dot" if bool(dot.get("poison",false)) else "skill.dot",int(dot.get("actionRoot",-1)))
		dot.remaining = int(dot.remaining)-1
		dot.next = int(dot.next)+int(dot.interval)
		if float(enemy.hp)<=0.0 and spawn.mark_defeated(id,world.tick_count):
			kills += 1
			actor["death_tick"] = world.tick_count
			defeated.emit(actor,world.tick_count)
		if int(dot.remaining)<=0 or not actor.alive:
			dots.remove_at(i)

func _record_impact(pos: Vector2, damage: float, tick: int, skill_id: String="", action_root: int=-1) -> void:
	impact_serial += 1
	var root_id: int=action_root if action_root>=0 else pending_action_root
	impact_events.append({"serial":impact_serial,"position":pos,"damage":damage,"tick":tick,"skill_id":skill_id if not skill_id.is_empty() else str(pending_skill.get("id",SKILL_ID)),"action_root":root_id})
	if impact_events.size()>32:
		impact_events.pop_front()

func _v3_usable(s: Dictionary,tick: int) -> bool:
	return not s.is_empty() and tick>=int(skill_cooldowns.get(str(s.id),0)) and v3_qi>=int(s.v3.spend) and gauge>=float(s.nativeGaugeCost) and float(player.spirit)>=float(s.nativeFixtureCost)

func _choose_v3_auto(tick: int) -> bool:
	var ultimate: Dictionary=V3.skill(V3.PREFIX+"ultimate",v3_book)
	# Reserve fuel when the gauge is nearing full and the ultimate is coming off CD.
	var reserve: bool=gauge>=80.0 and float(player.spirit)>=float(ultimate.nativeFixtureCost) and int(skill_cooldowns.get(str(ultimate.id),0))<=tick+80
	var order: Array=["ultimate","fan","basic"] if reserve else ["ultimate","pierce","array","fan","basic"]
	for key in order:
		var s: Dictionary=V3.skill(V3.PREFIX+key,v3_book)
		if not _v3_usable(s,tick):
			continue
		preview_skill=s
		preview_effects.assign(s.effects)
		return true
	return false

func _resolve_packets(id: String, effects: Array[Dictionary], world,spawn,area: bool, field_center: Variant=null) -> bool:
	var v3: bool=V3.is_v3(str(pending_skill.get("id","")))
	var targets: Array[String] = V3.field_targets(field_center,spawn.actors,pending_skill,id) if field_center is Vector2 else (V3.targets(id,world.position,spawn.actors,pending_skill) if v3 else spatial_targets(id,world.position,spawn.actors,area))
	last_hit_ids.clear()
	if targets.is_empty():
		# Empty waves still consume their scheduled time; they grant no damage.
		return field_center is Vector2
	root_targets = maxi(root_targets,targets.size())
	for victim in targets:
		var actor: Dictionary = spawn.actors[victim]
		var enemy: Dictionary = ensure_enemy(actor)
		for effect in effects:
			if float(enemy.hp)<=0.0:
				break
			var kind: String = str(effect.get("type","damage"))
			var poison: bool = core.dao=="poison" and str(pending_skill.get("id","")).begins_with("skill.dao.poison.")
			if poison and kind=="addMark":
				if victim==id and not poison_stage_applied and pending_skill.get("channel")==null and (root_landed or pending_skill.get("runtimeV117",{}).get("form")=="deploy"):
					core.add_poison(id,int(effect.get("stacks",0)))
					poison_stage_applied = true
				continue
			var packet: Dictionary = effect.duplicate(true)
			var consume: bool = poison and kind=="consumeMarkDamage" and victim==id
			if consume:
				packet = core.poison_payoff(pending_tx,effect,str(pending_skill.get("id","")).ends_with(".transform"))
				if packet.is_empty():
					continue
			elif kind!="damage":
				if poison and kind=="damageOverTime":
					if victim==id and not poison_packet_applied and (root_landed or pending_skill.get("runtimeV117",{}).get("form")=="deploy"):
						poison_packet_applied = true
						var interval: int = maxi(1,ceili(float(effect.interval)/World.TICK))
						var power: float = Rules.five_stat_skill_power(player.stats,pending_skill.get("fiveStatScalingV5"),float(pending_skill.get("fiveStatBaselineCoefficientV5",1)))
						dots.append({"target":id,"next":world.tick_count+interval,"interval":interval,"remaining":mini(12,int(effect.ticks)),"coefficient":float(effect.coefficientPerTick)*power*(1.0+(float(pending_tx.get("bonus",0))+float(pending_mastery.get("effect",0)))/100.0),"poison":true,"actionRoot":pending_action_root})
				else:
					_apply_extra(effect,pending_skill,victim,world.tick_count,victim==id)
				continue
			packet["nativeEffectBonusPct"] = float(pending_tx.get("bonus",0))+float(pending_mastery.get("effect",0))
			packet["nativeTick"] = world.tick_count
			var outcome: Dictionary = direct_hit(player,enemy,rng,pending_skill,packet)
			if consume and outcome.hit:
				core.commit_poison(pending_tx,str(pending_skill.id).ends_with(".transform"))
			if outcome.hit:
				var break_amount: float = float(packet.get("breakDamagePct",0))*(1.0+float(pending_mastery.get("breakBonus",0))/100.0)
				if BreakState.apply(enemy,break_amount,world.tick_count):
					actor["break_tick"] = world.tick_count
				_record_impact(actor.position,float(outcome.damage),world.tick_count)
				root_total += float(outcome.damage)
				root_hits += 1
				if (victim==id or v3) and float(outcome.damage)>0.0:
					root_landed = true
				actor["hit_tick"] = world.tick_count
		if not effects.is_empty():
			actor["provoked"] = true
		last_hit_ids.append(victim)
		if float(enemy.hp)<=0.0 and spawn.mark_defeated(victim,world.tick_count):
			kills += 1
			defeated.emit(actor,world.tick_count)
			actor["death_tick"] = world.tick_count
			if target_id==victim:
				target_id = ""
	return true

func _recovery(tick: int) -> void:
	ready_tick = maxi(ready_tick,tick+maxi(1,ceili(float(pending_skill.get("recoveryTime",0))*maxf(0.4,1.0-float(pending_mastery.get("recoveryReduction",0))/100.0)/World.TICK)))

func _finish_root(id: String,world,spawn,completed_channel: bool) -> void:
	pending_tx["channel_completed"] = completed_channel
	var alive: bool = spawn.actors.has(id) and bool(spawn.actors[id].alive)
	if core.dao=="poison" and completed_channel and pending_skill.get("id")=="skill.dao.poison.insects" and root_landed and alive:
		core.add_poison(id,2)
	core.finish(pending_tx,pending_skill,root_landed,alive,world.tick_count)
	if V3.is_v3(str(pending_skill.get("id",""))) and root_landed:
		v3_qi=mini(V3.MAX_QI,v3_qi+int(pending_skill.v3.gain))
	if not alive and core.poison_target==id:
		core.poison_target = ""
		core.poison_stage = 0
	player.spirit = minf(100.0,float(player.spirit)+core.take_refund())
	if not V3.is_v3(str(pending_skill.get("id",""))) or root_landed:
		gauge = minf(100.0,gauge+float(pending_skill.get("nativeGaugeGain",0)))
	_recovery(world.tick_count)
	last_event = "%s · %d mục tiêu · %d hit · %.1f ST" % [pending_skill.get("name","Linh Kình"),root_targets,root_hits,root_total]

func interrupt_channel(tick: int) -> void:
	if channel.is_empty():
		return
	channel.clear()
	_recovery(tick)
	last_event = "Ngắt duy trì · giữ hiệu ứng đã phát"

func _advance_channel(world,spawn) -> void:
	var id: String = str(channel.target)
	var plan: Dictionary = channel.plan
	var field_center: Variant=channel.get("field_center",null)
	if field_center is Vector2:
		if world.position.distance_to(Vector2(channel.field_origin))>0.35:
			interrupt_channel(world.tick_count)
			return
	else:
		var valid_targets: Array[String]=V3.targets(id,world.position,spawn.actors,pending_skill) if V3.is_v3(str(pending_skill.get("id",""))) else spatial_targets(id,world.position,spawn.actors,false)
		if valid_targets.is_empty():
			interrupt_channel(world.tick_count)
			return
	while int(channel.index)<plan.ticks.size() and world.tick_count>=int(plan.ticks[int(channel.index)]):
		if float(player.spirit)+1e-9<float(plan.cost):
			interrupt_channel(world.tick_count)
			return
		player.spirit = maxf(0.0,float(player.spirit)-float(plan.cost))
		var effects: Array[Dictionary] = []
		effects.assign(pending_skill.get("nativeChannelEffects",[]))
		if not _resolve_packets(id,effects,world,spawn,pending_aoe,field_center):
			interrupt_channel(world.tick_count)
			return
		channel.index = int(channel.index)+1
		if not field_center is Vector2 and (not spawn.actors.has(id) or not spawn.actors[id].alive) and int(channel.index)<plan.ticks.size():
			interrupt_channel(world.tick_count)
			return
	if int(channel.index)>=plan.ticks.size() and world.tick_count>=int(plan.end):
		channel.clear()
		_finish_root(id,world,spawn,true)
