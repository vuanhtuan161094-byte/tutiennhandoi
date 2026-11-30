extends SceneTree
const Combat = preload("res://scripts/native/native_basic_combat.gd")
const Catalog = preload("res://scripts/native/native_dao_catalog.gd")
func _initialize() -> void:
	var failures: int = 0
	var cat = Catalog.new()
	if cat.data.get("skills",{}).size()!=80:
		failures += 1
	var count: int = 0
	for dao in Catalog.IDS:
		var ids: Array[String] = cat.direct_skill_ids(dao)
		count += ids.size()
		if ids.is_empty():
			failures += 1
	var actors: Dictionary = {}
	for i in range(6):
		actors[str(i)] = {"position":Vector2(280.0+i*0.2,280),"alive":true}
	actors["dead"] = {"position":Vector2(280,280),"alive":false}
	var targets: Array[String] = Combat.spatial_targets("0",Vector2(280,280),actors,true,4)
	if targets != ["0","1","2","3"]:
		failures += 1
	if Combat.spatial_targets("0",Vector2(280,280),actors,false).size()!=1:
		failures += 1
	if not Combat.spatial_targets("0",Vector2(300,300),actors,true).is_empty():
		failures += 1
	var frames := load("res://art/native_reuse/aschar48/animations.tres") as SpriteFrames
	if frames == null:
		failures += 1
	else:
		for dir in ["front","back","left","right"]:
			for action in ["idle","walk","attack","cast","hit","downed"]:
				var clip := StringName(action+"_"+dir)
				if not frames.has_animation(clip) or frames.get_frame_count(clip)!=4:
					failures += 1
	print("Direct-packet skill count: ",count,"; expansion failures: ",failures)
	quit(0 if failures == 0 else 1)
