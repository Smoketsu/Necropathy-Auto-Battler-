## Nest (Ironjaw's Primeval Nest; Necropathy / Gravewatch primeval/nest: "the
## nest spawns Scuttlers until it is destroyed"): a still structure that hatches
## `brood` x `kind` beside it every every_s seconds (the first after first_s;
## KitMoves.call_in(), at its wave growth), while fewer than `max` of that kind
## stand. trait_args: first_s, every_s, tele_s (s), brood, max (count), kind
## (enemy kind), gap_px (px). u.vars: "hatch" (tick of the next hatching).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["hatch"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 2.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick < int(u.vars["hatch"]):
		return
	u.vars["hatch"] = sim.tick + BossKit.ticks(float(u.kit_args.get("every_s", 6.0)))
	var kind := String(u.kit_args.get("kind", "prim_scuttler"))  # What hatches.
	var n := 0  # Of that kind standing.
	for o: BattleUnit in sim.units:
		if o.alive and o.side == u.side and o.kind == kind:
			n += 1
	var want := mini(int(u.kit_args.get("brood", 2)), int(u.kit_args.get("max", 6)) - n)  # To hatch now.
	if want > 0:
		KitMoves.call_in(sim, u, [[kind, want]], float(u.kit_args.get("tele_s", 0.8)), float(u.kit_args.get("gap_px", 22.0)))
