extends RefCounted
## Isolated Native W1 progression ledger, not canonical V179 economy.
const World = preload("res://scripts/native/native_world_state.gd")
const RNG = preload("res://scripts/native/native_rng.gd")
const LIFE_TICKS: int = 2400
const MAX_LOOT: int = 128
var baseline: Dictionary = {}
var inventory: Dictionary = {}
var loot: Dictionary = {}
var receipts: int = 0
var realm: int = 1
var tu_vi: float = 0.0
var cultivation_ticks: int = 0
var cultivation_weight: float = 0.0
var reward_rng = RNG.new(90517)
var auto_pickup: bool = true

func _init(data: Dictionary = {}) -> void:
	baseline = data.duplicate(true)

func drop(actor: Dictionary, tick: int) -> void:
	if baseline.is_empty() or loot.size()>=MAX_LOOT:
		return
	var id: String = str(actor.id)+":"+str(tick)
	if loot.has(id):
		return
	var items: Dictionary = {"resource.spirit_stone":int(baseline.get("stones",0))}
	if reward_rng.chance(float(baseline.get("coreChance",0))):
		items[str(baseline.coreId)] = 1
	var pos: Vector2 = actor.position
	loot[id] = {"id":id,"x":pos.x,"y":pos.y,"expires":tick+LIFE_TICKS,"items":items}

func pickup(position: Vector2, tick: int) -> int:
	var picked: int = 0
	for id in loot.keys():
		var entry: Dictionary = loot[id]
		if tick>=int(entry.expires):
			loot.erase(id)
			continue
		if position.distance_to(Vector2(float(entry.x),float(entry.y)))>1.8:
			continue
		for item in entry.items:
			inventory[item] = int(inventory.get(item,0))+int(entry.items[item])
		loot.erase(id)
		receipts += 1
		picked += 1
	return picked

func step(world, hunting: bool) -> void:
	for id in loot.keys():
		if world.tick_count>=int(loot[id].expires):
			loot.erase(id)
	if auto_pickup:
		pickup(world.position,world.tick_count)
	var rows: Array = baseline.get("cultivation",[])
	if realm>=rows.size():
		return
	var safe: bool = world.position.distance_to(World.SAFE)<14.0
	if not safe and not hunting:
		return
	cultivation_ticks += 1
	cultivation_weight += 1.0 if safe else 0.75
	if cultivation_ticks>=300:
		cultivation_ticks -= 300
		var row: Dictionary = rows[realm]
		tu_vi = minf(float(row.requiredTuVi),tu_vi+float(row.baseTuViPer15s)*cultivation_weight/300.0)
		cultivation_weight = 0.0

func breakthrough() -> bool:
	var rows: Array = baseline.get("cultivation",[])
	# Only minor Qi stages; major gates remain locked to legacy authority.
	if realm<1 or realm>=9 or realm>=rows.size() or tu_vi<float(rows[realm].requiredTuVi):
		return false
	tu_vi -= float(rows[realm].requiredTuVi)
	realm += 1
	return true

func export_state() -> Dictionary:
	return {"inventory":inventory.duplicate(true),"loot":loot.duplicate(true),"receipts":receipts,"realm":realm,"tu_vi":tu_vi,"cultivation_ticks":cultivation_ticks,"cultivation_weight":cultivation_weight,"rng":reward_rng.state,"auto_pickup":auto_pickup}

func restore(data: Dictionary, tick: int) -> bool:
	var rows: Array = baseline.get("cultivation",[])
	var level: int = int(data.get("realm",-1))
	if level<1 or level>9 or level>=rows.size():
		return false
	var xp: float = float(data.get("tu_vi",-1))
	if not is_finite(xp) or xp<0 or xp>float(rows[level].requiredTuVi):
		return false
	var inv: Variant = data.get("inventory")
	var drops: Variant = data.get("loot")
	if not inv is Dictionary or not drops is Dictionary or drops.size()>MAX_LOOT:
		return false
	var allowed: Array = ["resource.spirit_stone",str(baseline.get("coreId",""))]
	for key in inv:
		if not allowed.has(key) or not (inv[key] is float or inv[key] is int) or float(inv[key])<0 or float(inv[key])>1e12 or floor(float(inv[key]))!=float(inv[key]):
			return false
	for id in drops:
		var entry: Variant = drops[id]
		if not entry is Dictionary or not entry.get("items") is Dictionary or str(entry.get("id"))!=str(id):
			return false
		var p := Vector2(float(entry.get("x",-1)),float(entry.get("y",-1)))
		if not is_finite(p.x) or not is_finite(p.y) or p.x<0 or p.y<0 or p.x>=512 or p.y>=512 or int(entry.get("expires",0))>tick+LIFE_TICKS:
			return false
		for item in entry.items:
			if not allowed.has(item) or int(entry.items[item])<0 or int(entry.items[item])>10000:
				return false
	var rng_state: int = int(data.get("rng",0))
	if rng_state<=0 or rng_state>0xffffffff or int(data.get("receipts",-1))<0 or int(data.get("cultivation_ticks",-1))<0 or int(data.get("cultivation_ticks",0))>=300:
		return false
	var weight: float = float(data.get("cultivation_weight",float(data.get("cultivation_ticks",0))*0.75))
	if not is_finite(weight) or weight<0.0 or weight>float(data.get("cultivation_ticks",0)):
		return false
	inventory.clear()
	for key in inv:
		inventory[key] = int(inv[key])
	loot.clear()
	for id in drops:
		var row: Dictionary = drops[id]
		var items: Dictionary = {}
		for item in row.items:
			items[item] = int(row.items[item])
		loot[id] = {"id":str(id),"x":float(row.x),"y":float(row.y),"expires":int(row.expires),"items":items}
	cultivation_weight = weight
	receipts = int(data.receipts)
	realm = level
	tu_vi = xp
	cultivation_ticks = int(data.cultivation_ticks)
	reward_rng = RNG.new(rng_state)
	auto_pickup = bool(data.get("auto_pickup",true))
	return true
