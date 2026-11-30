extends SceneTree
const Combat = preload("res://scripts/native/native_basic_combat.gd")
const RNG = preload("res://scripts/native/native_rng.gd")
func _initialize() -> void:
	var fixture: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://native_basic_hit_fixture.json"))
	if not fixture is Dictionary:
		push_error("Generate actual JS basic-hit fixture first")
		quit(1)
		return
	var errors: int = 0
	for c in fixture.cases:
		var rng = RNG.new(int(c.seed))
		var a: Dictionary = Combat.make_actor(Combat.HERO_STATS)
		var b: Dictionary = Combat.make_actor(Combat.ENEMY_STATS)
		for expected in c.outcomes:
			var got: Dictionary = Combat.basic_hit(a,b,rng)
			if got.hit != expected.hit or not is_equal_approx(float(got.damage),float(expected.damage)) or not is_equal_approx(float(b.hp),float(expected.hp)) or not is_equal_approx(float(b.dodge_pressure),float(expected.pressure)):
				errors += 1
				push_error("Basic hit parity mismatch seed " + str(c.seed))
	print("Native basic-hit oracle mismatch count: ",errors)
	quit(0 if errors == 0 else 1)
