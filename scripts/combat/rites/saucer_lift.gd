## Saucer Lift (Ghost Saucer Rite; Necropathy GhostSaucerBehavior "saucer_lift":
## a raised saucer that lifts small foes and drops them): the saucer turns its
## beam on up to `lifts` foes within range_tiles (never a boss or miniboss; the
## hardest-hitting first, ties by id): a beam line for telegraph_s, then each
## is lifted out of the fight for lift_s (CombatResolver.lift(), the one lift
## path) and dropped back where it stood: x drop_mult of the saucer's damage on
## it and half that to its own side within drop_r_tiles. The Black Mothership
## lifts two. rite_args: range_tiles, drop_r_tiles (tiles), telegraph_s, lift_s
## (s), lifts (count), drop_mult.
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var picks: Array[BattleUnit] = []  # Liftable foes, hardest-hitting first.
	for e: BattleUnit in sim.foes_near(u.side, u.pos, float(args.get("range_tiles", 5.0)) * BoardData.TILE_PX):
		if not String(e.row.get("rank", "")) in ["boss", "miniboss"] and not e.vars.has("charm_home"):
			picks.append(e)
	if picks.is_empty():
		return false
	picks.sort_custom(func(a: BattleUnit, b: BattleUnit) -> bool: return a.damage > b.damage or (a.damage == b.damage and a.id < b.id))
	var wait := float(args.get("telegraph_s", 0.6))  # Beam warning (s).
	var hang := float(args.get("lift_s", 1.5))  # Time aloft (s).
	for e: BattleUnit in picks.slice(0, int(args.get("lifts", 1))):
		if sim.record_events:
			sim.emit({"type": "telegraph", "src": u.id, "shape": "line", "pos": u.pos, "to": e.pos, "r": e.radius + 2.0, "ticks": BossKit.ticks(wait), "friendly": true})
		sim.later(wait, func() -> void:
			if not u.alive or not e.alive or e.side == u.side or not CombatResolver.lift(sim, u, e, hang):
				return
			sim.later(hang, func() -> void:  # Scheduled after the lift's own return: it runs once e is back.
				if not e.alive:
					return
				var dmg := u.damage * float(args.get("drop_mult", 2.0))  # The fall.
				var r := float(args.get("drop_r_tiles", 1.1)) * BoardData.TILE_PX  # Splash radius (px).
				if sim.record_events:
					sim.emit({"type": "impact", "src": u.id, "pos": e.pos, "splash": r, "rite": true})
				CombatResolver.damage(sim, u, e, dmg, true)
				for o: BattleUnit in sim.allies_near(e.side, e.pos, r):  # (e itself rejoins the spatial index next tick.)
					if o != e:
						CombatResolver.damage(sim, u, o, dmg * 0.5, true)))
	return true
