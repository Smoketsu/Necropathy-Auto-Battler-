## Aura (Banner Bearer's rally, Sun Paladin's sun ward): every `every_ticks` it
## applies a buff status to each ally within radius_tiles (itself included), lasting
## a little longer than the gap so it holds while they stay near.
## trait_args: status (CombatData.STATUSES id), radius_tiles (tiles),
## every_ticks (ticks between refreshes, 1..40), seconds (buff time each refresh).
extends EnemyTrait


func step(sim: BattleSim, u: BattleUnit) -> void:
	var a := u.kit_args  # Its numbers.
	if (sim.tick + u.id) % maxi(1, int(a.get("every_ticks", 5))) != 0:
		return
	for o: BattleUnit in sim.allies_near(u.side, u.pos, float(a.get("radius_tiles", 2.0)) * BoardData.TILE_PX):
		CombatResolver.apply_status(sim, u, o, String(a.get("status", "")), float(a.get("seconds", 0.5)))
