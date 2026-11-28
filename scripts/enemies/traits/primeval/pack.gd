## Pack (the Age of Titans' Razorclaw; Necropathy "Pack Instinct" / Gravewatch
## primeval/pack_leap: raptors hunt as one): every few ticks it counts the other
## living units of its own kind within r_tiles; its damage is its own times
## (1 + per_mate x mates), mates capped at max_mates. trait_args: r_tiles
## (tiles), per_mate (0..1 a mate), max_mates (count), every_ticks (ticks
## between counts, 1..40). u.vars: "pack_base" (its damage alone), "pack" (mates now).
extends EnemyTrait


func setup(_sim: BattleSim, u: BattleUnit) -> void:
	u.vars["pack_base"] = u.damage
	u.vars["pack"] = 0


func step(sim: BattleSim, u: BattleUnit) -> void:
	if (sim.tick + u.id) % maxi(1, int(u.kit_args.get("every_ticks", 10))) != 0:
		return
	var n := 0  # Packmates near.
	for o: BattleUnit in sim.allies_near(u.side, u.pos, float(u.kit_args.get("r_tiles", 2.5)) * BoardData.TILE_PX):
		if o != u and o.kind == u.kind:
			n += 1
	n = mini(n, int(u.kit_args.get("max_mates", 3)))
	u.vars["pack"] = n
	u.damage = float(u.vars["pack_base"]) * (1.0 + float(u.kit_args.get("per_mate", 0.15)) * float(n))
