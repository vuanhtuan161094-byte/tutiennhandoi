extends RefCounted
## V3 original Sword vertical slice. Uses the existing combat and reward authority.
const World = preload("res://scripts/native/native_world_state.gd")
const PREFIX = "skill.v3.sword."
const ORDER = ["basic","pierce","fan","step","array","ultimate"]
const MAX_QI = 6
const BOOKS = ["Kiếm Tâm", "Kiếm Mạch"]
const PROFILES = {
	"basic":{"name":"Thanh Phong Kiếm","description":"Đánh một mục tiêu, trúng đòn tích Kiếm Ý.","shape":"single","reach":2.0,"cap":1,"coefficient":0.92,"cooldown":0.9,"cast":0.22,"cost":0,"gain":1,"spend":0,"gauge":7,"icon":"basic"},
	"pierce":{"name":"Xuyên Vân Kiếm","description":"Kiếm khí xuyên theo đường thẳng, tiêu 2 Kiếm Ý.","shape":"line","reach":5.2,"cap":4,"coefficient":1.75,"cooldown":4.0,"cast":0.35,"cost":5,"gain":0,"spend":2,"gauge":12,"icon":"flow_slash"},
	"fan":{"name":"Vạn Diệp Kiếm","description":"Kiếm quang hình quạt, tích thêm Kiếm Ý khi trúng.","shape":"cone","reach":3.8,"cap":4,"coefficient":1.15,"cooldown":5.0,"cast":0.42,"cost":7,"gain":1,"spend":0,"gauge":12,"icon":"chain"},
	"step":{"name":"Lưu Quang Thân Pháp","description":"Lướt về phía mục tiêu, dừng trước thân quái; đường đi phải thông.","shape":"dash","reach":5.5,"cap":1,"coefficient":0.85,"cooldown":7.0,"cast":0.20,"cost":6,"gain":1,"spend":0,"gauge":8,"icon":"counter"},
	"array":{"name":"Huyền Kiếm Trận","description":"Tiêu 2 Kiếm Ý; kiếm trận đánh 3 nhịp quanh mục tiêu.","shape":"circle","reach":4.0,"radius":2.2,"cap":5,"coefficient":0.60,"cooldown":8.5,"cast":0.40,"cost":8,"gain":0,"spend":2,"gauge":15,"icon":"sever","channel":true},
	"ultimate":{"name":"Thiên Kiếm Quy Nhất","description":"Cần 5 Kiếm Ý và đầy Thần Thông; bùng nổ kiếm trận quanh mục tiêu.","shape":"circle","reach":5.0,"radius":3.3,"cap":8,"coefficient":3.1,"cooldown":24.0,"cast":0.70,"cost":14,"gain":0,"spend":5,"gauge":0,"icon":"ultimate","ultimate":true}
}
static func ids() -> Array[String]:
	var out: Array[String] = []
	for key in ORDER:
		out.append(PREFIX+key)
	return out
static func is_v3(id: String) -> bool:
	return id.begins_with(PREFIX) and PROFILES.has(id.trim_prefix(PREFIX))
static func skill(id: String, book: int=0) -> Dictionary:
	if not is_v3(id):
		return {}
	var key: String=id.trim_prefix(PREFIX)
	var p: Dictionary=PROFILES[key].duplicate(true)
	# Two initial mind-manual branches: cadence vs trajectory. Not randomized loot yet.
	if book==0 and key=="basic":
		p.gain=2
		p.cooldown=1.12
	elif book==1 and key=="pierce":
		p.reach=6.2
		p.cap=5
		p.cooldown=4.8
	var damage: Dictionary={"type":"damage","coefficient":float(p.coefficient),"breakDamagePct":8.0 if key=="basic" else 16.0}
	var result: Dictionary={"id":id,"name":p.name,"description":p.description,"castTime":p.cast,"cooldown":p.cooldown,"recoveryTime":0.12,"nativeFixtureCost":p.cost,"nativeGaugeCost":100 if p.get("ultimate",false) else 0,"nativeGaugeGain":p.gauge,"runtimeV117":{"slotClass":"basic" if key=="basic" else ("ultimate" if key=="ultimate" else "active"),"form":"channel" if p.get("channel",false) else "cast"},"v3":p,"effects":[damage]}
	if p.get("channel",false):
		result.effects=[]
		result.channel={"duration":0.9,"baseHits":3,"effects":[damage]}
		result.nativeChannelEffects=[damage]
	return result
static func targets(primary: String,origin: Vector2,actors: Dictionary,skill_data: Dictionary) -> Array[String]:
	var out: Array[String]=[]
	if not actors.has(primary) or not bool(actors[primary].alive):
		return out
	var p: Dictionary=skill_data.get("v3",{})
	var center: Vector2=actors[primary].position
	var reach: float=2.0 if p.get("shape")=="dash" else float(p.get("reach",2.0))
	if center.distance_to(origin)>reach or center.distance_to(World.SAFE)<14.0:
		return out
	out.append(primary)
	var shape: String=str(p.get("shape","single"))
	if shape=="circle":
		return field_targets(center,actors,skill_data,primary)
	if shape in ["single","dash"]:
		return out
	var axis: Vector2=origin.direction_to(center)
	var keys: Array=actors.keys()
	keys.sort()
	for id in keys:
		if out.size()>=int(p.get("cap",1)):
			break
		if id==primary or not bool(actors[id].alive):
			continue
		var pos: Vector2=actors[id].position
		if pos.distance_to(World.SAFE)<14.0:
			continue
		var d: Vector2=pos-origin
		var eligible: bool=false
		match shape:
			"line":
				eligible=d.dot(axis)>0.0 and d.dot(axis)<=reach and absf(d.cross(axis))<=0.78
			"cone":
				eligible=d.length()<=reach and d.normalized().dot(axis)>=0.62
			"circle":
				eligible=pos.distance_to(center)<=float(p.get("radius",2.0))
		if eligible:
			out.append(str(id))
	return out
# A placed sword field is anchored to the cast location, not an enemy actor.
static func field_targets(center: Vector2,actors: Dictionary,skill_data: Dictionary,primary: String="") -> Array[String]:
	var out: Array[String]=[]
	var p: Dictionary=skill_data.get("v3",{})
	var radius: float=float(p.get("radius",2.0))
	var cap: int=int(p.get("cap",1))
	var candidates: Array[String]=[]
	for id in actors:
		var actor: Dictionary=actors[id]
		if not bool(actor.alive):
			continue
		var pos: Vector2=actor.position
		if pos.distance_to(World.SAFE)>=14.0 and pos.distance_to(center)<=radius:
			candidates.append(str(id))
	candidates.sort_custom(func(a: String,b: String) -> bool:
		var da: float=Vector2(actors[a].position).distance_squared_to(center)
		var db: float=Vector2(actors[b].position).distance_squared_to(center)
		return a<b if is_equal_approx(da,db) else da<db
	)
	if candidates.has(primary):
		out.append(primary)
	for id in candidates:
		if out.size()>=cap:
			break
		if id!=primary:
			out.append(id)
	return out
static func dash(world, target: Vector2) -> void:
	var start: Vector2=world.position
	var direction: Vector2=start.direction_to(target)
	var distance: float=minf(4.0,maxf(0.0,start.distance_to(target)-1.55))
	var end: Vector2=start
	var steps: int=ceili(distance/0.20)
	for i in range(1,steps+1):
		var next: Vector2=start+direction*minf(distance,float(i)*0.20)
		if not world.tile_walkable(Vector2i(next.floor())) or next.distance_to(World.SAFE)<14.0:
			break
		end=next
	world.position=end
	world.previous_position=end
	world.set_destination(end)
