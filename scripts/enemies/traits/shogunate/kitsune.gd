## Kitsune (the Shogunate's fox spirit; Necropathy "conjures fox-fire illusions
## of herself that soak the shots"): every every_s seconds (first at first_s),
## while fewer than `max` of her illusions stand, she conjures `count` more
## beside her (kind `kind`, her wave growth), gap_px apart.
## trait_args: first_s, every_s (s), count, max, kind (enemy kind), gap_px (px),
## conjure_tele_s (s the conjuring marks show).
## u.vars: "next" (tick of the next conjuring), "made" (illusions conjured).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 3.0)))
	u.vars["made"] = 0


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick < int(u.vars["next"]) or CombatResolver.stopped(sim, u) or u.target == null:
		return
	var a := u.kit_args  # Her numbers.
	u.vars["next"] = sim.tick + BossKit.ticks(float(a.get("every_s", 9.0)))
	var kind := String(a.get("kind", "fox_fire"))  # Illusion kind.
	var standing := 0  # Illusions alive.
	for o: BattleUnit in sim.units:
		if o.alive and o.side == u.side and o.kind == kind:
			standing += 1
	var n := mini(int(a.get("count", 2)), int(a.get("max", 4)) - standing)  # To conjure now.
	if n <= 0:
		return
	var squad: Array = [[kind, n]]
	u.vars["made"] = int(u.vars["made"]) + KitMoves.call_in(sim, u, squad, float(a.get("conjure_tele_s", 0.5)), float(a.get("gap_px", 28.0)))
