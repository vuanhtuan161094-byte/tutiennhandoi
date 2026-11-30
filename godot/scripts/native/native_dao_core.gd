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
		"artifact":
			var merged: bool = merge_until>tick and merged_from>=2
			if kind in ["deploy","split"]:
				tx.valid = artifact_sources<3 and not merged
			elif kind in ["recall","merge"]:
				tx.valid = artifact_sources>=2 and not merged
		"formation":
			if kind == "deploy":
				tx.valid = not deployed
			elif kind != "basic":
				tx.valid = deployed and nurture>=float({"small_activate":25,"full_activate":70,"convert":20}.get(kind,0))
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
			if skill.get("channel") != null:
				return
			if str(skill.get("spellDaoV1",{}).get("wheelForm","")) == WHEEL_FORMS[wheel]:
				wheel = (wheel+1)%3
				if wheel == 0:
					dien_ready = true
		"poison":
			if landed and kind == "basic":
				if poison_target != str(tx.target):
					poison_target = str(tx.target)
					poison_stage = 0
				poison_stage = mini(4,poison_stage+1)
		"artifact":
			if kind in ["deploy","split"]:
				artifact_sources = mini(3,artifact_sources+1)
			elif kind == "merge":
				merged_from = artifact_sources
				artifact_sources = 1
				merge_until = tick+120
			# Recall CN restoration and command multipliers not yet ported.
		"formation":
			if kind == "deploy":
				deployed = true
				nurture = 0
				integrity = 100
			# Stat-scaled nurture, repair and payoff not yet ported.
		"mind":
			if landed and target_alive and kind == "basic":
				var target: String = str(tx.target)
				mind_marks[target] = mini(5,int(mind_marks.get(target,0))+1)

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
		"formation": return "Chủ Trận %s" % ("đã bố" if deployed else "chưa bố")
		"mind": return "Thần Ấn %d/5" % int(mind_marks.get(target,0))
	return "Linh Kình"
