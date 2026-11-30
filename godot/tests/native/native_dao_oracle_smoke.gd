extends SceneTree
const Core = preload("res://scripts/native/native_dao_core.gd")
const Catalog = preload("res://scripts/native/native_dao_catalog.gd")
func _initialize() -> void:
	var fixture: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://native_dao_transaction_fixture.json"))
	if not fixture is Dictionary:
		quit(1)
		return
	var cat = Catalog.new()
	var failed: int = 0
	var compared: int = 0
	for item in fixture.cases:
		var c = Core.new()
		c.select_main(item.dao)
		var spirit: float = 50.0
		for row in item.rows:
			var skill: Dictionary = cat.skill(row.id)
			var tx: Dictionary = c.prepare(skill,"target",int(row.tick))
			if bool(tx.valid)!=bool(row.valid) or not is_equal_approx(float(tx.bonus),float(row.bonus)):
				print("FAIL prepare ",row.id," ",tx," expected ",row)
				failed += 1
			if tx.valid and not row.channel:
				c.finish(tx,skill,true,true,int(row.tick))
			var refund: float = minf(100.0-spirit,c.take_refund())
			spirit += refund
			var state: Dictionary = row.state
			var ok: bool = is_equal_approx(refund,float(row.refund))
			if item.dao=="formation":
				ok = ok and c.deployed==state.deployed and is_equal_approx(c.nurture,float(state.nurture)) and is_equal_approx(c.integrity,float(state.integrity))
			else:
				ok = ok and c.artifact_sources==int(state.sources) and c.merged_from==int(state.mergedFrom) and c.merge_until==roundi(float(state.mergeUntil)*20.0)
			if not ok:
				print("FAIL commit ",row.id," expected ",state)
				failed += 1
			compared += 1
	print("Legacy transaction oracle comparisons=",compared," failures=",failed)
	quit(0 if failed==0 else 1)
