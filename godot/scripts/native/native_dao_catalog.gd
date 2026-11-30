extends RefCounted
const PATH = "res://data/native_dao_catalog.json"
const IDS = ["sword","fist","body","spell","poison","formation","artifact","mind"]
const LABELS = ["Kiếm","Quyền","Thể","Pháp","Độc","Trận","Ngự Khí","Thần Niệm"]
var data: Dictionary = {}
func _init() -> void:
	if FileAccess.file_exists(PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if parsed is Dictionary and parsed.get("schema") == 1:
			data = parsed
func skill(id: String) -> Dictionary:
	return data.get("skills",{}).get(id,{}).duplicate(true)
func basic(dao: String) -> Dictionary:
	return skill(str(data.get("daos",{}).get(dao,{}).get("basicSkillId","")))
func direct_preview(dao: String) -> Dictionary:
	# A4.2 neutral damage packet ONLY. No passives, resource transactions, extra hits,
	# statuses, channels or other Dao effects are represented as implemented.
	var s: Dictionary = basic(dao)
	for effect in s.get("effects",[]):
		if effect.get("type") == "damage":
			return {"skill":s,"effect":effect}
	return {}

func direct_skill_ids(dao: String) -> Array[String]:
	var result: Array[String] = []
	for id in data.get("daos",{}).get(dao,{}).get("skillIds",[]):
		if not direct_packet(str(id)).is_empty():
			result.append(str(id))
	return result

func direct_packet(id: String) -> Dictionary:
	var s: Dictionary = skill(id)
	# Explicit direct-packet preview only. Mixed effects are not executed silently:
	# expose how many are omitted and never call this complete skill parity.
	var effects: Array[Dictionary] = []
	var omitted: int = 0
	for effect in s.get("effects",[]):
		if effect.get("type") in ["damage","damageOverTime","restoreSpirit","shield"] or (effect.get("type")=="heal" and effect.get("target","self")!="target"):
			effects.append(effect.duplicate(true))
		else:
			omitted += 1
	if s.get("channel") != null:
		omitted += 1
	if effects.is_empty() or s.get("channel") != null:
		return {}
	return {"skill":s,"effects":effects,"omitted":omitted}
