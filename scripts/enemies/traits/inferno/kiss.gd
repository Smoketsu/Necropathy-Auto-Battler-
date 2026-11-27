## Kiss (the Inferno's succubi and the younger twin; Necropathy "a kiss at a
## blocker: it turns on its own"): every every_s seconds (the first after
## first_s) she blows a kiss at her target: a line telegraphed for tele_s, then
## (if both still stand) it is charmed for charm_s (CombatResolver.charm(), the
## one charm path). trait_args: first_s, every_s, tele_s, charm_s (s).
## u.vars: "kiss_next" (tick of the next kiss).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["kiss_next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 3.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick < int(u.vars["kiss_next"]) or CombatResolver.stopped(sim, u):
		return
	kiss(sim, u, u.target, float(u.kit_args.get("tele_s", 0.8)), float(u.kit_args.get("charm_s", 3.0)))
	u.vars["kiss_next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("every_s", 9.0)))


## `u` blows a kiss at `t`: a line for `tele` s, then `t` is charmed for
## `charm_s` s if both still stand on opposite sides. Shared with the twins.
## False without a target.
static func kiss(sim: BattleSim, u: BattleUnit, t: BattleUnit, tele: float, charm_s: float) -> bool:
	if t == null or not t.alive:
		return false
	BossKit.pose(sim, u, 1, tele)
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": u.id, "shape": "line", "pos": u.pos, "to": t.pos, "r": 4.0, "ticks": BossKit.ticks(tele)})
	sim.later(tele, func() -> void:
		if u.alive and t.alive and u.side != t.side and CombatResolver.charm(sim, u, t, charm_s) and sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "shadow_blast", "pos": t.pos, "size": t.radius * 4.0}))
	return true
