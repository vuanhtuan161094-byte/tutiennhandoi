extends RefCounted
## One deterministic root action, no extra proc roots for channel ticks.
const World = preload("res://scripts/native/native_world_state.gd")
static func channel_plan(skill: Dictionary, start_tick: int, standard: float = 100.0, speed: float = 1.0, carry: float = 0.0) -> Dictionary:
	var channel: Variant = skill.get("channel")
	if not channel is Dictionary:
		return {}
	var duration: float = float(channel.get("duration",0))
	var base_hits: float = float(channel.get("baseHits",0))
	if duration<=0.0 or base_hits<=0.0:
		return {}
	var raw: float = base_hits*clampf(speed,0.25,3.0)+carry
	var count: int = maxi(1,floori(raw))
	var total: float = (standard*maxf(0.0,float(channel.get("spiritCostStandardPctPerSecond",0)))/100.0+maxf(0.0,float(channel.get("spiritCostFlatPerSecond",0))))*duration
	var events: Array[int] = []
	for i in range(1,count+1):
		events.append(start_tick+maxi(1,ceili(duration*float(i)/float(count)/World.TICK-0.0000001)))
	return {"ticks":events,"cost":total/count,"carry":raw-count,"end":start_tick+maxi(1,ceili(duration/World.TICK-0.0000001))}
