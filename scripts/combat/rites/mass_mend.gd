## Mass Mend (Grave Mender Rite): heals every wounded ally around the Mender.
## rite_args: heal (HP each), radius_tiles (tiles).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var hurt: Array[BattleUnit] = []  # Wounded allies in the radius.
	for a: BattleUnit in sim.allies_near(u.side, u.pos, float(args.get("radius_tiles", 1.0)) * BoardData.TILE_PX):
		if a.hp < a.max_hp:
			hurt.append(a)
	if hurt.is_empty():
		return false
	for a: BattleUnit in hurt:
		CombatResolver.heal(sim, u, a, float(args.get("heal", 0.0)))
	return true
