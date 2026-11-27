## Volley (Skeletal Archer Rite): one arrow at each of the best-scoring foes
## in reach, its target first. rite_args: arrows (count), damage_mult.
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var picks: Array[BattleUnit] = []  # Foes to shoot, best first.
	if u.target != null and u.target.alive and UnitAI.in_reach(u, u.target):
		picks.append(u.target)
	var n := int(args.get("arrows", 1))  # Arrows to loose.
	while picks.size() < n:
		var best: BattleUnit = null  # Best foe in reach not picked yet.
		var best_s := -INF  # Its score.
		for e: BattleUnit in sim.units:
			if e.alive and e.side != u.side and not picks.has(e) and UnitAI.in_reach(u, e):
				var s := UnitAI.score(sim, u, e)
				if s > best_s:
					best_s = s
					best = e
		if best == null:
			break
		picks.append(best)
	if picks.is_empty():
		return false
	for e: BattleUnit in picks:
		sim.fire(u, e, u.damage * float(args.get("damage_mult", 1.0)), 0.0)
	return true
