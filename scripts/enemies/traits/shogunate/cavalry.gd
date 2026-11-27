## Cavalry (the Shogunate's kiba-musha; Necropathy cavalry "a charge breaks free
## of the post and runs on"): every every_s seconds (first at first_s) it
## charges through its target: BossKit.charge() (line telegraph, then the run).
## trait_args: first_s, every_s (s); the charge_* keys of BossKit.charge().
## u.vars: "next" (tick of the next charge).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 3.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick < int(u.vars["next"]) or CombatResolver.stopped(sim, u):
		return
	if BossKit.charge(sim, u, u.target):
		u.vars["next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("every_s", 8.0)))
