## The Throne (the Wheel of Thrones' boss; Necropathy BossThrone, Gravewatch
## host/throne): a wheel within a wheel whose rims turn most of every hit.
##   Rims  — passive: while the Core is closed it takes rim_mult of every hit.
##   Core  — the wheels part (pose 1, the open wheels) for core_s: every hit
##           lands in full.
##   Roll  — it rolls through its target and on (BossKit.charge, the charge_* keys).
##   Gaze  — phase 2 on: still shafts of light across the depth (gazes [per
##           phase]) through the densest knot's and its target's rows (HostMoves.band
##           axis 0): damage and a weaken.
## kit_args: rim_mult (0..1), core_s; charge_* (BossKit.charge); gazes ([per
## phase]), gaze_w_px, gaze_tele_s, gaze_mult, gaze_weaken_s; BossKit's own.
## u.vars: "core_until" (tick the Core closes again).
extends BossKit


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super.setup(sim, u)
	u.vars["core_until"] = 0


func incoming(sim: BattleSim, u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	return amount if sim.tick < int(u.vars.get("core_until", 0)) else amount * float(u.kit_args.get("rim_mult", 1.0))


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"core":
			var s := float(a.get("core_s", 5.0))  # Seconds open.
			u.vars["core_until"] = sim.tick + ticks(s)
			pose(sim, u, 1, s)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "beam_hit", "pos": u.pos + Vector2(0, -24), "size": 64.0})
			return true
		"roll":
			return charge(sim, u, u.target)
		"gaze":
			var counts: Array = a.get("gazes", [1])
			var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Shafts this phase.
			var picks := KitMoves.picks(sim, u, n, BoardData.CELL_PX)  # Through whom.
			if picks.is_empty():
				return false
			for t: BattleUnit in picks:
				HostMoves.band(sim, u, t.pos, 0, float(a.get("gaze_w_px", 40.0)), float(a.get("gaze_tele_s", 1.2)),
						float(a.get("gaze_mult", 1.0)), "weaken", float(a.get("gaze_weaken_s", 0.0)))
			return true
	return false
