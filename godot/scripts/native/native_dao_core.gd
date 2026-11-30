extends RefCounted
## A4.4 restricted tier-0 main-Dao transactions, ported from battle-dao-v2-contract/runtime-base.
## No secondary passives, mastery, follow-up damage, channels or ultimate authority.
var dao: String = ""
var sword_qi: int = 0
var fist_force: int = 0
var counter_force: float = 0.0
var wheel: int = 0
var dien_ready: bool = false
var poison_stage: int = 0
var poison_target: String = ""
var artifact_sources: int = 1
var merged_from: int = 0
var merge_until: int = 0
var deployed: bool = false
var nurture: float = 0.0
var integrity: float = 0.0
var mind_marks: Dictionary = {}
var mind_basic_counter: int = 0
var spirit_refund: float = 0.0
var committed_root: int = -1
var root_seq: int = 0
const WHEEL_FORMS = ["Tốc Pháp","Thi Triển","Dẫn Pháp"]

func select_main(value: String) -> void:
	if dao == value:
		return
	dao = value
	sword_qi = 0
	fist_force = 0
	counter_force = 0
	wheel = 0
	dien_ready = false
	poison_stage = 0
	poison_target = ""
	artifact_sources = 1
	merged_from = 0
	merge_until = 0
	deployed = false
	nurture = 0
	integrity = 0
	mind_marks.clear()
	mind_basic_counter = 0
	spirit_refund = 0.0

func prepare(skill: Dictionary, target: String, tick: int) -> Dictionary:
	root_seq += 1
	var id: String = str(skill.get("id",""))
	var kind: String = id.get_slice(".",3)
	var tx: Dictionary = {"root":root_seq,"dao":dao,"kind":kind,"target":target,"valid":true,"bonus":0.0,"spent":0}
	if not id.begins_with("skill.dao."+dao+"."):
		tx.dao = ""
		return tx
	match dao:
		"sword":
			tx.bonus = sword_qi*4.0
			var spend: int = 0
			match kind:
				"flow_slash": spend = 2 if sword_qi>=5 else 0
				"break_mark": spend = mini(3,sword_qi-2) if sword_qi>=3 else 0
				"counter": spend = 1 if sword_qi>=5 else 0
				"sever": spend = 2
				"finisher": spend = mini(3,sword_qi)
				"ultimate": spend = mini(5,sword_qi)
			tx.spent = mini(sword_qi,spend)
			sword_qi -= int(tx.spent)
		"fist":
			tx.bonus = fist_force*3.0
			var spend: int = 0
			match kind:
				"heavy": spend = 3 if fist_force>=5 else 2
				"pressure": spend = 3 if fist_force>=5 else 0
				"finisher","ultimate": spend = fist_force
			tx.spent = mini(fist_force,spend)
			fist_force -= int(tx.spent)
		"body":
			var rule: Dictionary = {"counter":[30,20],"break":[20,20],"recover":[40,20],"finisher":[100,30]}
			if rule.has(kind) and counter_force>=float(rule[kind][1]):
				tx.bonus = 40.0 if counter_force>=100.0 else 0.0
				tx.spent = minf(counter_force,float(rule[kind][0]))
				counter_force -= float(tx.spent)
		"poison":
			tx["poison_before"] = poison_stage_for(target)
			tx["poison_committed"] = false
		"spell":
			if dien_ready and bool(skill.get("spellDaoV1",{}).get("dienPhapEligible",false)):
				tx.bonus = 35.0
				tx["dien_snapshot"] = true
		"artifact":
			var merged: bool = merge_until>tick and merged_from>=2
			if kind in ["deploy","split"]:
				tx.valid = artifact_sources<3 and not merged
			elif kind in ["recall","merge"]:
				tx.valid = artifact_sources>=2 and not merged
			if tx.valid and kind in ["basic","guard","strike","sync","suppress","ultimate"]:
				var count: int = merged_from if kind=="ultimate" and merged else artifact_sources
				tx.bonus = (count-1)*12.0+((merged_from-1)*100.0 if merged else 0.0)
		"formation":
			if kind == "deploy":
				tx.valid = not deployed
			elif kind != "basic":
				tx.valid = deployed and nurture>=float({"small_activate":25,"full_activate":70,"convert":20}.get(kind,0))
			if tx.valid and kind=="full_activate" and nurture==100.0:
				tx.bonus = 60.0
			if tx.valid and kind=="ultimate":
				tx.bonus = nurture*0.6
	return tx

func finish(tx: Dictionary, skill: Dictionary, landed: bool, target_alive: bool, tick: int) -> void:
	if not bool(tx.get("valid",false)) or int(tx.get("root",-1))<=committed_root or tx.get("dao")!=dao:
		return
	committed_root = int(tx.root)
	var kind: String = str(tx.kind)
	match dao:
		"sword":
			var gain: int = 0
			if kind in ["basic","counter"] and landed:
				gain = 1
			elif kind in ["flow_slash","break_mark","chain"] and int(tx.spent)==0:
				gain = 1
			elif kind == "nurture":
				gain = 2
			sword_qi = mini(5,sword_qi+gain)
		"fist":
			var gain: int = 0
			if landed and kind in ["basic","triple","shock","chain_heavy"]:
				gain = 1
			elif kind == "nurture":
				gain = 2
			elif landed and kind == "pressure" and int(tx.spent)==0:
				gain = 1
			fist_force = mini(5,fist_force+gain)
		"spell":
			# Channel completion must be implemented before it can advance the wheel.
			if skill.get("channel") != null and not bool(tx.get("channel_completed",false)):
				return
			if bool(tx.get("dien_snapshot",false)) and dien_ready:
				dien_ready = false
			if str(skill.get("spellDaoV1",{}).get("wheelForm","")) == WHEEL_FORMS[wheel]:
				wheel = (wheel+1)%3
				if wheel == 0:
					dien_ready = true
		"poison":
			pass # Explicit addMark/consume/channel handlers own stage transactions.
		"artifact":
			if skill.get("channel") != null:
				return
			if kind in ["basic","strike","sync","suppress","ultimate"] and not target_alive:
				return
			if kind in ["deploy","split"]:
				artifact_sources = mini(3,artifact_sources+1)
			elif kind == "recall":
				artifact_sources -= 1
				spirit_refund += 25.0*_local_power(skill)
			elif kind == "merge":
				merged_from = artifact_sources
				artifact_sources = 1
				merge_until = tick+120
		"formation":
			if skill.get("channel") != null:
				return
			if kind in ["small_activate","full_activate","ultimate","basic"] and not target_alive and not landed:
				return
			var old_nurture: float = nurture
			var old_integrity: float = integrity
			if kind == "deploy":
				deployed = true
				nurture = 0
				integrity = 100
			if deployed:
				var gain: float = minf(60.0,float({"basic":8,"nourish":30,"seal":20}.get(kind,0))*_local_power(skill))
				var spend: float = float({"convert":20,"small_activate":25,"full_activate":70}.get(kind,0))
				var wear: float = float({"small_activate":8,"full_activate":20,"ultimate":12}.get(kind,0))
				if kind=="full_activate" and old_nurture==100.0:
					wear += 10.0
				var repair: float = 20.0*_local_power(skill) if kind in ["fortify","convert"] else 0.0
				nurture = maxf(0.0,minf(100.0,nurture+gain)-spend)
				integrity = clampf(integrity+repair-wear,0.0,100.0)
				if kind=="break":
					spirit_refund += minf(35.0,(old_nurture+old_integrity)*0.12)
					deployed = false
					nurture = 0
					integrity = 0
				if integrity<=0:
					deployed = false
					nurture = 0
		"mind":
			# V2 basic advances the counter, not legacy V1 Thần Ấn.
			if kind == "basic":
				mind_basic_counter += 1

static func _local_power(skill: Dictionary) -> float:
	# Legacy transaction with no primaryStatsV5 snapshot: every primary defaults to 100.
	var total: float = 0.0
	for weight in skill.get("fiveStatScalingV5",{}).values():
		total += float(weight)
	return clampf(total/maxf(0.0001,float(skill.get("fiveStatBaselineCoefficientV5",1))),0.5,1.75)

func take_refund() -> float:
	var amount: float = spirit_refund
	spirit_refund = 0.0
	return amount

func mitigation(event_budget: float, ratio: float) -> void:
	if dao == "body":
		counter_force = minf(100.0,counter_force+event_budget*clampf(ratio,0,1)*0.8)

func summary(target: String) -> String:
	match dao:
		"sword": return "Kiếm Khí %d/5" % sword_qi
		"fist": return "Quyền Thế %d/5" % fist_force
		"body": return "Phản Thế %.1f/100" % counter_force
		"spell": return "Pháp luân %d/3 · %s" % [wheel,WHEEL_FORMS[wheel]]
		"poison": return "Độc Chủng %d/4" % poison_stage
		"artifact": return "Khí Linh %d/3" % artifact_sources
		"formation": return "Chủ Trận %s · Dưỡng %.0f · Bền %.0f" % ["đã bố" if deployed else "chưa bố",nurture,integrity]
		"mind": return "Thần Niệm · đòn cơ bản %d (chưa Niệm Ảnh)" % mind_basic_counter
	return "Linh Kình"

func poison_stage_for(target: String) -> int:
	return poison_stage if poison_target==target else 0

func add_poison(target: String, amount: int) -> void:
	if poison_target!=target:
		poison_target = target
		poison_stage = 0
	poison_stage = mini(4,poison_stage+clampi(amount,0,3))

func poison_payoff(tx: Dictionary,effect: Dictionary,transform: bool) -> Dictionary:
	if bool(tx.get("poison_committed",false)) or int(tx.get("poison_before",0))!=poison_stage_for(str(tx.target)):
		return {}
	var before: int = int(tx.get("poison_before",0))
	var consumed: int = mini(before,mini(4,int(effect.get("maxConsume",0))))
	tx["poison_consume"] = consumed
	var full: bool = not transform and before==4
	return {"coefficient":(float(effect.get("baseCoefficient",0))+consumed*float(effect.get("coefficientPerStack",0)))*(1.5 if full else 1.0),"breakDamagePct":mini(8,before*2)}

func commit_poison(tx: Dictionary,transform: bool) -> void:
	if bool(tx.get("poison_committed",false)) or poison_target!=str(tx.target) or poison_stage!=int(tx.get("poison_before",0)):
		return
	var consumed: int = int(tx.get("poison_consume",0))
	if consumed<=0:
		return
	tx["poison_committed"] = true
	poison_stage = maxi(1 if not transform and poison_stage==4 else 0,poison_stage-consumed)
