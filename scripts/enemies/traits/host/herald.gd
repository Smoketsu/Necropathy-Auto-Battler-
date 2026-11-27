## Herald (the Celestial Host's choir; Necropathy / Gravewatch host/herald: "a
## trumpet blast calls a squad of lights"): every every_s seconds (first at
## first_s), at most `calls` times a fight, it sounds the trumpet: `squad` is
## called beside it after tele_s (KitMoves.call_in, at the wave's growth).
## trait_args: first_s, every_s, tele_s (s); calls (blasts a fight, >= 0), squad
## ([[kind, count], ...]), gap_px (px between the called).
## u.vars: "next" (tick of the next blast), "calls" (blasts sounded so far).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 3.0)))
	u.vars["calls"] = 0


func step(sim: BattleSim, u: BattleUnit) -> void:
	var a := u.kit_args  # Its numbers.
	if sim.tick < int(u.vars["next"]) or int(u.vars["calls"]) >= int(a.get("calls", 1)) or CombatResolver.stopped(sim, u):
		return
	u.vars["next"] = sim.tick + BossKit.ticks(float(a.get("every_s", 9.0)))
	u.vars["calls"] = int(u.vars["calls"]) + 1
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "holy_impact", "pos": u.pos, "size": 48.0})
	KitMoves.call_in(sim, u, a.get("squad", []), float(a.get("tele_s", 0.8)), float(a.get("gap_px", 22.0)))
