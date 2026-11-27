## Lock-On (the Empire's Spotter; Necropathy LockOn.paint(): a 1.5 s painted
## line, then a heavy rail shot): every every_s (the first after first_s) it
## paints an undead (`pick`: "deepest" in its lines, else its target) with a
## thin line held for paint_s, standing still to aim; then a rail slug flies at
## it (BattleSim.fire(), mult x its damage). A shot, so Line of Fire stops it on
## the first undead in its line. paint() is shared with Kestrel's triple lock.
## trait_args: first_s, every_s, paint_s (s); mult; pick ("deepest" | "target").
## u.vars: "lock_next" (tick of the next paint).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["lock_next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 2.5)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick < int(u.vars["lock_next"]) or CombatResolver.stopped(sim, u):
		return
	var a := u.kit_args  # Its numbers.
	var t := BossKit.deepest(sim, u) if String(a.get("pick", "deepest")) == "deepest" else u.target  # The painted one.
	if t == null or not t.alive:
		return
	u.vars["lock_next"] = sim.tick + BossKit.ticks(float(a.get("every_s", 9.0)))
	BossKit.windup(sim, u, float(a.get("paint_s", 1.5)), 1)
	paint(sim, u, t, float(a.get("paint_s", 1.5)), u.damage * float(a.get("mult", 3.0)))


## Paints `t` from `u` (a thin line telegraph that follows neither: a fixed
## aim of `paint_s` s), then, if both live, fires a shot of `dmg` at it.
static func paint(sim: BattleSim, u: BattleUnit, t: BattleUnit, paint_s: float, dmg: float) -> void:
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": u.id, "shape": "line", "pos": u.pos, "to": t.pos, "r": 2.0, "ticks": BossKit.ticks(paint_s)})
	sim.later(paint_s, func() -> void:
		if u.alive and t.alive and t.side != u.side:
			sim.fire(u, t, dmg, 0.0))
