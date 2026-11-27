## Fox Fire (the kitsune's illusion; Necropathy fox_fire "fades after a while"):
## it fades life_s seconds after it appears (the one kill path, no killer).
## trait_args: life_s (s). u.vars: "fade" (tick it fades).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["fade"] = sim.tick + BossKit.ticks(float(u.kit_args.get("life_s", 9.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick >= int(u.vars["fade"]):
		CombatResolver.kill(sim, u, null)
