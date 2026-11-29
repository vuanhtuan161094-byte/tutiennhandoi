extends SceneTree
const RNG = preload("res://scripts/native/native_rng.gd")
const Rules = preload("res://scripts/native/native_combat_rules.gd")
const World = preload("res://scripts/native/native_world_state.gd")
const Save = preload("res://scripts/native/native_candidate_save.gd")
var failures: int = 0
func check(value: bool, label: String) -> void:
	if not value:
		failures += 1
		push_error(label)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var fixture: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://native_parity_fixture.json"))
	if not fixture is Dictionary:
		push_error("Generate JS oracle fixtures first")
		quit(1)
		return
	for c in fixture.cases:
		var a: Array = c.args
		var actual: float = 0.0
		match c.rule:
			"rng":
				var rng = RNG.new(int(a[0]))
				for expected in c.expected:
					check(rng.next_uint32() == int(expected), "RNG mismatch")
				continue
			"combine": actual = Rules.combine_bounded_pct(a[0], a[1], a[2])
			"defense": actual = Rules.defense_factor(a[0], a[1], a[2])
			"time": actual = Rules.adjusted_action_time(a[0], a[1])
			"resistance": actual = Rules.element_resistance_multiplier(a[0])
			"heartcrit": actual = Rules.heart_crit_multiplier(a[0], a[1], a[2], a[3])
			"hp": actual = Rules.combat_max_hp(a[0])
			_: check(false, "Unknown oracle rule")
		check(is_equal_approx(actual, float(c.expected)), "Rule mismatch: " + str(c.rule))
	var w = World.new()
	for i in range(20):
		w.step(Vector2(1, 0))
	check(is_equal_approx(w.position.x, World.SAFE.x + 5.0), "20Hz movement")
	check(w.active_chunks().size() == 9, "chunk bounds")
	check(not w.tile_walkable(Vector2i(-1, 0)), "map boundary")
	var path: String = "user://tnd_native_smoke_" + str(Time.get_ticks_usec()) + ".json"
	check(Save.write_state(w.export_candidate(), path) == OK, "save write")
	var restored = World.new()
	check(restored.restore_candidate(Save.read_state(path)), "save restore")
	check(restored.position.is_equal_approx(w.position), "save position")
	check(not restored.restore_candidate({"schema": 99}), "schema rejection")
	check(Save.inspect_legacy_envelope({"clientSaveVersion":1,"client":"tutien-web","savedAtUnixMs":1,"game":{"id":"fixture"}}).has("legacy"), "legacy envelope")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("Native foundation smoke failures: ", failures)
	quit(0 if failures == 0 else 1)
