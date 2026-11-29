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

## Additional directly ported pure functions. Numeric gameplay inputs only.
static func five_stat_skill_power(stats: Dictionary, scaling: Variant, baseline: float = 1.0) -> float:
	var attack: float = maxf(0.0, finite_number(stats.get("attack"),0.0))
	if scaling == null:
		return attack
	var has_snapshot: bool = stats.get("primaryStatsV5") is Dictionary
	var primary: Dictionary = stats.get("primaryStatsV5") if has_snapshot else {"power":attack,"body":stats.get("physique",0),"agility":stats.get("mobility",0),"spirit":stats.get("maxSpirit",0),"sense":stats.get("accuracy",0)}
	var weighted: float = 0.0
	for key in ["power","body","agility","spirit","sense"]:
		weighted += maxf(0.0,finite_number(primary.get(key),0.0)) * maxf(0.0,finite_number(scaling.get(key),0.0))
	var primary_power: float = maxf(0.0,finite_number(primary.get("power"),0.0))
	var ratio: float = attack / primary_power if has_snapshot and primary_power > 1e-9 else 1.0
	return weighted / maxf(0.0001,baseline if baseline != 0.0 else 1.0) * maxf(0.0,ratio)

static func cooldown_profile(skill: Dictionary, reduction: float, increase: float, overcap: bool) -> Dictionary:
	var cap: float = 99.9 if overcap else 50.0
	var input_reduction: float = maxf(0.0,reduction)
	var skill_reduction: float = maxf(0.0,finite_number(skill.get("cooldownReductionPct"),0.0))
	var raw: float = input_reduction + skill_reduction
	var applied: float = combine_bounded_pct(combine_bounded_pct(0.0,input_reduction,cap),skill_reduction,cap)
	var base: float = maxf(0.0,finite_number(skill.get("cooldown"),0.0)) * (1.0 + maxf(-0.95,increase/100.0))
	return {"rawReductionPct":raw,"appliedReductionPct":applied,"overflowPct":maxf(0.0,raw-applied),"overflowSkillDamagePct":0.0,"actualCooldown":maxf(maxf(0.0,finite_number(skill.get("minimumCooldown"),0.0)),base*(1.0-applied/100.0))}

static func control_contest(control: float, resolve: float, pressure: float = 0.0) -> float:
	var c: float = maxf(0.0,control)
	var effective: float = maxf(0.0,resolve)*(1.0+maxf(0.0,pressure)*0.35)
	return 0.35 + 1.30 * c/maxf(1.0,c+effective)

static func effective_control_duration(seconds: float, reduction: float) -> float:
	return maxf(0.0,seconds)*(1.0-bounded(reduction,0.0,200.0/3.0)/100.0)

static func crit_profile(stats: Dictionary, flat: float = 0.0) -> Dictionary:
	var raw: float = maxf(0.0,finite_number(stats.get("critChancePct"),0.0)+flat)
	var damage: float = maxf(100.0,finite_number(stats.get("critDamagePct"),100.0+maxf(0.0,finite_number(stats.get("critPowerPerLayer"),0.0))*100.0))
	return {"rawPct":raw,"guaranteedLayers":floori(raw/100.0),"nextLayerChancePct":fmod(raw,100.0),"damagePctPerLayer":damage}

static func raw_elemental_damage(attack: float, coefficient: float, affinity: Dictionary) -> float:
	return maxf(0.0,attack)*maxf(0.0,coefficient)*(bounded(float(affinity.get("pct",0)),0.0,100.0)/100.0)*maxf(0.0,float(affinity.get("evolutionMultiplier",1)))

static func five_element_counter(attacker: String, defender: String) -> bool:
	return {"Metal":"Wood","Wood":"Earth","Earth":"Water","Water":"Fire","Fire":"Metal"}.get(attacker,"") == defender and not defender.is_empty()
