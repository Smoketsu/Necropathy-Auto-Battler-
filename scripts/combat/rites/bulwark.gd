## Bulwark (Crypt Warder Rite): raises a bone barrier on every ally around
## the Warder whose barrier is weaker. rite_args: barrier (HP), radius_tiles (tiles).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var amount := float(args.get("barrier", 0.0))  # Barrier HP each.
	var any := false  # Someone gained a barrier.
	for a: BattleUnit in sim.allies_near(u.side, u.pos, float(args.get("radius_tiles", 1.0)) * BoardData.TILE_PX):
		if CombatResolver.ward(sim, u, a, amount) > 0.0:
			any = true
	return any
