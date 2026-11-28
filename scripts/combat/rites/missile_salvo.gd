## Missile Salvo (Iron Revenant Rite; Necropathy RevenantBehavior's salvo, the
## Deus Revenant's "missile salvos fall on the strongest foes"): it locks the
## `missiles` foes with the most HP within range_tiles, marks a landing circle
## (its REAL radius) on each, lobs a missile at each, and after flight_s
## everything still inside takes damage_mult x its damage.
## rite_args: missiles (count), range_tiles (tiles), radius_tiles (tiles),
## damage_mult, flight_s (s).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var reach := float(args.get("range_tiles", 6.0)) * BoardData.TILE_PX  # Lock range (px).
	var foes := sim.foes_near(u.side, u.pos, reach)  # Candidates, by id.
	foes.sort_custom(func(x: BattleUnit, y: BattleUnit) -> bool: return x.hp > y.hp or (x.hp == y.hp and x.id < y.id))
	var picks := foes.slice(0, int(args.get("missiles", 1)))  # The strongest first.
	if picks.is_empty():
		return false
	var r := float(args.get("radius_tiles", 1.0)) * BoardData.TILE_PX  # Landing radius (px).
	var flight := float(args.get("flight_s", 0.9))  # Seconds aloft.
	var dmg := u.damage * float(args.get("damage_mult", 2.0))  # Damage on landing.
	for t: BattleUnit in picks:
		var at := (t as BattleUnit).pos  # Fixed landing point.
		if sim.record_events:
			sim.emit({"type": "telegraph", "src": u.id, "shape": "circle", "pos": at, "r": r, "ticks": BossKit.ticks(flight), "friendly": true})
			sim.emit({"type": "lob", "src": u.id, "from": u.pos, "to": at, "ticks": BossKit.ticks(flight), "sprite": "projectiles/empire_missile"})
		sim.later(flight, func() -> void:
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "empire_blast", "pos": at, "size": r * 2.2})
				sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
			for e: BattleUnit in BossKit.in_circle(sim, u, at, r):
				CombatResolver.damage(sim, u, e, dmg, true))
	return true
