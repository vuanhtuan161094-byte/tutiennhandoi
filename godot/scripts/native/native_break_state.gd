extends RefCounted
## Neutral V141/V129 poise port. Broken is defense vulnerability, not hard stun.
const BROKEN_TICKS = 100
const STABLE_TICKS = 60
static func refresh(actor: Dictionary,tick: int) -> void:
	var until: int = int(actor.get("broken_until",0))
	if until>0:
		actor["poise"] = clampf(float(tick-(until-BROKEN_TICKS))/BROKEN_TICKS*100.0,0.0,100.0)
		if tick>=until:
			actor["broken_until"] = 0
static func apply(actor: Dictionary,amount: float,tick: int) -> bool:
	refresh(actor,tick)
	if amount<=0.0 or tick<int(actor.get("stable_until",0)):
		return false
	actor["poise"] = maxf(0.0,float(actor.get("poise",100.0))-amount)
	if float(actor.poise)>0.0:
		return false
	actor["broken_until"] = tick+BROKEN_TICKS
	actor["stable_until"] = tick+BROKEN_TICKS+STABLE_TICKS
	actor["resolve_tick"] = -1
	actor["ready_tick"] = tick+2
	return true
static func defense_multiplier(actor: Dictionary,tick: int) -> float:
	return 0.7 if tick<int(actor.get("broken_until",0)) else 1.0
