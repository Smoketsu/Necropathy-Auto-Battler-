## Cherub (the Celestial Host's guardian; Necropathy / Gravewatch host/cherub:
## "a flaming sword that sweeps all around it"): every every_s seconds (first at
## first_s), with an undead within reach, it raises the sword: a circle of
## r_tiles around it is telegraphed tele_s, then every undead inside takes mult x
## its damage and a stun_s stun (KitMoves.slam).
## trait_args: first_s, every_s, tele_s (s); r_tiles (tiles), mult, stun_s (s).
## u.vars: "next" (tick the next sweep may start).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 3.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick < int(u.vars["next"]) or CombatResolver.stopped(sim, u):
		return
	var a := u.kit_args  # Its numbers.
	if KitMoves.slam(sim, u, float(a.get("r_tiles", 1.8)), float(a.get("tele_s", 1.0)), float(a.get("mult", 1.0)),
			"stun", float(a.get("stun_s", 0.0)), "sentinel_sweep"):
		u.vars["next"] = sim.tick + BossKit.ticks(float(a.get("every_s", 7.0)))
