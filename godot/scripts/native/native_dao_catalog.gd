extends RefCounted
const PATH = "res://data/native_dao_catalog.json"
const IDS = ["sword","fist","body","spell","poison","formation","artifact","mind"]
const LABELS = ["Kiếm","Quyền","Thể","Pháp","Độc","Trận","Ngự Khí","Thần Niệm"]
const V3 = preload("res://scripts/native/native_v3_sword.gd")
var v3_enabled: bool = false
var v3_book: int = 0
var data: Dictionary = {}
func _init() -> void:
	if FileAccess.file_exists(PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		if parsed is Dictionary and parsed.get("schema") == 1:
			data = parsed
func skill(id: String) -> Dictionary:
	if v3_enabled and V3.is_v3(id):
		return V3.skill(id,v3_book)
	return data.get("skills",{}).get(id,{}).duplicate(true)
func basic(dao: String) -> Dictionary:
	if v3_enabled and dao=="sword":
		return skill(V3.PREFIX+"basic")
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
	if v3_enabled and dao=="sword":
		return V3.ids()
	var result: Array[String] = []
	for id in data.get("daos",{}).get(dao,{}).get("skillIds",[]):
		if not direct_packet(str(id)).is_empty():
			result.append(str(id))
	return result

func supported_effects(effects: Array) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for effect in effects:
		if effect.get("type") in ["damage","damageOverTime","restoreSpirit","shield"] or (effect.get("mark")=="Độc Tầng" and effect.get("type") in ["addMark","consumeMarkDamage"]) or (effect.get("type")=="heal" and effect.get("target","self")!="target"):
			out.append(effect.duplicate(true))
	return out

func direct_packet(id: String) -> Dictionary:
	var s: Dictionary = skill(id)
	if s.is_empty():
		return {}
	var authored: Array = s.get("effects",[])
	var effects: Array[Dictionary] = supported_effects(authored)
	var omitted: int = authored.size()-effects.size()
	var channel: Variant = s.get("channel")
	if channel is Dictionary:
		var channel_authored: Array = channel.get("effects",[])
		var channel_effects: Array[Dictionary] = supported_effects(channel_authored)
		omitted += channel_authored.size()-channel_effects.size()
		# Poison insects requires V2 first-hit application/epoch tracking; don't repeat DoT every tick.
		s["nativeChannelEffects"] = channel_effects
		return {"skill":s,"effects":effects,"omitted":omitted}
	if effects.is_empty():
		return {}
	return {"skill":s,"effects":effects,"omitted":omitted}
