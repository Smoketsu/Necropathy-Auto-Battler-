## Mark Strike (a caster's telegraphed area blow: the Voodoo Navigator's sea
## strike, the Crimson Witch's hex circle, the Chiropteran's shriek): every
## every_s (the first after first_s) it marks a circle of r_tiles on a foe
## (`pick`: "densest" knot, "deepest" in its lines, or its "target"), shown at
## its real size for tele_s; then everyone still inside takes mult x its damage
## and, if given, the status for status_s. It keeps fighting while the mark fills.
## trait_args: first_s, every_s, tele_s (s); pick; r_tiles (tiles); mult;
## status (CombatData.STATUSES id, "" = none), status_s (s); fx (effects strip id).
## u.vars: "mark_next" (tick of the next mark).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["mark_next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 3.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick < int(u.vars["mark_next"]) or CombatResolver.stopped(sim, u):
		return
	var a := u.kit_args  # Its numbers.
	var r := float(a.get("r_tiles", 1.5)) * BoardData.TILE_PX  # Circle radius (px).
	var t: BattleUnit = u.target  # Marked foe.
	match String(a.get("pick", "densest")):
		"densest":
			t = BossKit.densest(sim, u, r)
		"deepest":
			t = BossKit.deepest(sim, u)
	if t == null or not t.alive:
		return
	u.vars["mark_next"] = sim.tick + BossKit.ticks(float(a.get("every_s", 8.0)))
	var at := t.pos  # Fixed point.
	var dmg := u.damage * float(a.get("mult", 1.0))  # Blow.
	BossKit.circle(sim, u, at, r, float(a.get("tele_s", 1.2)), func() -> void:
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": String(a.get("fx", "holy_impact")), "pos": at, "size": r * 2.2})
			sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
		for e: BattleUnit in BossKit.in_circle(sim, u, at, r):
			CombatResolver.damage(sim, u, e, dmg, true)
			if String(a.get("status", "")) != "":
				CombatResolver.apply_status(sim, u, e, String(a["status"]), float(a.get("status_s", 1.0))))
