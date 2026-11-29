extends RefCounted
## W0 ports of pure rules only. Not a full combat executor.
static func finite_number(value: Variant, fallback: float) -> float:
	if not (value is int or value is float):
		return fallback
	var n: float = float(value)
	return n if is_finite(n) else fallback

static func bounded(value: float, low: float, high: float) -> float:
	return clampf(value if is_finite(value) else low, low, high)

static func combine_bounded_pct(current: float, added: float, cap: float = 100.0) -> float:
	var ceiling: float = maxf(0.0, cap if is_finite(cap) else 100.0)
	if ceiling <= 0.0:
		return 0.0
	var c: float = bounded(current, 0.0, ceiling)
	var a: float = added if is_finite(added) else 0.0
	if a <= 0.0:
		return bounded(c + a, 0.0, ceiling)
	return ceiling - (ceiling - c) * (1.0 - bounded(a, 0.0, ceiling) / ceiling)

static func combat_max_hp(stats: Dictionary) -> float:
	var authored: float = maxf(0.0, finite_number(stats.get("maxHp"), 0.0))
	var physique: Variant = stats.get("physique")
	var has_physique: bool = (physique is int or physique is float) and is_finite(float(physique))
	var base: float = authored
	if stats.get("maxHpAuthorityV168") != "materialized" and has_physique:
		base = maxf(0.0, float(physique)) * 20.0
	return maxf(1.0, base * maxf(0.01, finite_number(stats.get("combatHpMultiplierV124"), 1.0)))

static func defense_factor(attack: float, defense: float, armor_pen_pct: float = 0.0) -> float:
	var a: float = maxf(0.0001, attack)
	var effective: float = maxf(0.0, defense * (1.0 - bounded(armor_pen_pct, 0.0, 100.0) / 100.0))
	return a / (a + effective)

static func adjusted_action_time(seconds: float, speed: float) -> float:
	return maxf(0.0, seconds) / bounded(speed, 0.25, 3.0)

static func element_resistance_multiplier(raw: float) -> float:
	var r: float = bounded(raw, -50.0, 75.0)
	return 1.0 - r / 100.0 if r >= 0.0 else 1.0 + (-r / 100.0) * 0.5

static func heart_crit_multiplier(heart: bool, layers: float, heart_damage: float, crit_damage: float) -> float:
	var bonus: float = maxf(0.0, heart_damage - 100.0) if heart else 0.0
	bonus += maxf(0.0, layers) * maxf(0.0, crit_damage - 100.0)
	return 1.0 + bonus / 100.0
