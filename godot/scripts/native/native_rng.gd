extends RefCounted
## Exact unsigned xorshift32 port of dist/core/rng.js.
const MASK: int = 0xffffffff
var state: int
func _init(seed_value: int = 0) -> void:
	state = seed_value & MASK
	if state == 0:
		state = 0x6d2b79f5
func next_uint32() -> int:
	var x: int = state
	x = (x ^ (x << 13)) & MASK
	x = (x ^ (x >> 17)) & MASK
	x = (x ^ (x << 5)) & MASK
	state = x
	return x
func next_float() -> float:
	return float(next_uint32()) / 4294967296.0
func chance(pct: float) -> bool:
	if pct <= 0.0:
		return false
	if pct >= 100.0:
		return true
	return next_float() * 100.0 < pct
