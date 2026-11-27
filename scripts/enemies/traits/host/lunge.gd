## Lunge (the Celestial Host's Power; Necropathy / Gravewatch host/lunge: "a
## telegraphed lunge cuts the first two bodies"): every every_s seconds (first
## at first_s), with a target, the Power draws a white line len_tiles long toward
## it for tele_s (standing in its wind-up), then cuts the first `targets` undead
## along that line (nearest first) for mult x its damage.
## trait_args: first_s, every_s, tele_s (s); len_tiles (tiles), w_px (extra half
## width px), mult, targets (bodies cut, >= 1). u.vars: "next" (tick of the next lunge).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 3.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick < int(u.vars["next"]) or u.target == null or CombatResolver.stopped(sim, u):
		return
	var a := u.kit_args  # Its numbers.
	u.vars["next"] = sim.tick + BossKit.ticks(float(a.get("every_s", 5.5)))
	var dir := (u.target.pos - u.pos).normalized() if u.target.pos != u.pos else Vector2(float(u.facing), 0.0)  # Lunge direction.
	var from := u.pos  # Line start (fixed).
	var to := (from + dir * float(a.get("len_tiles", 3.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # Line end.
	var hw := u.radius * 0.5 + float(a.get("w_px", 8.0))  # Half width (px).
	var tele := float(a.get("tele_s", 0.6))  # Wind-up (s).
	BossKit.windup(sim, u, tele, 1)
	BossKit.line(sim, u, from, to, hw * 2.0, tele, func() -> void:
		var cut := BossKit.in_line(sim, u, from, to, hw)  # Bodies on the line, by id.
		cut.sort_custom(func(x: BattleUnit, y: BattleUnit) -> bool:
			var dx := x.pos.distance_squared_to(from)  # x's distance from the start (px^2).
			var dy := y.pos.distance_squared_to(from)  # y's.
			return dx < dy or (dx == dy and x.id < y.id))
		if sim.record_events:
			sim.emit({"type": "dash", "src": u.id, "from": from, "to": to})
		for i in mini(cut.size(), maxi(1, int(a.get("targets", 2)))):
			CombatResolver.damage(sim, u, cut[i], u.damage * float(a.get("mult", 1.0)), true))
