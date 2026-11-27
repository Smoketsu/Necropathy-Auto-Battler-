## Super (the Last Line's heroes; Necropathy city/super "one power each"; the
## Shogunate's kunoichi borrows "smoke"): every every_s seconds (first at
## first_s) the unit uses its one power, if it has a target and is not stopped:
##   "dash"  — Blitz: a short line telegraph toward the undead deepest in their
##             lines, then a sprint dash_tiles along it, striking every body it
##             passes for dash_mult x its damage (BossKit.dash).
##   "smoke" — Nightjar / kunoichi: a smoke bomb on its target's spot: a circle of
##             smoke_r_tiles telegraphed smoke_tele_s, then every undead inside is
##             weakened (blinded) for smoke_weaken_s.
## trait_args: power ("dash" | "smoke"), first_s, every_s (s); dash: dash_tiles,
## dash_s (s of the run), dash_tele_s (s, default 0.4), dash_w_px (extra half
## width px), dash_mult; smoke: smoke_r_tiles, smoke_tele_s (s), smoke_weaken_s (s).
## u.vars: "next" (tick of the next power).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 3.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick < int(u.vars["next"]) or u.target == null or CombatResolver.stopped(sim, u):
		return
	var a := u.kit_args  # Its numbers.
	u.vars["next"] = sim.tick + BossKit.ticks(float(a.get("every_s", 6.0)))
	match String(a.get("power", "")):
		"dash":
			var t := BossKit.deepest(sim, u)  # The back line.
			if t == null:
				return
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Sprint direction.
			var to := (u.pos + dir * float(a.get("dash_tiles", 5.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # End point.
			var tele := float(a.get("dash_tele_s", 0.4))  # Wind-up (s).
			BossKit.windup(sim, u, tele, 1)
			BossKit.line(sim, u, u.pos, to, (u.radius + float(a.get("dash_w_px", 6.0))) * 2.0, tele, func() -> void:
				BossKit.dash(sim, u, to, float(a.get("dash_s", 0.35)), float(a.get("dash_w_px", 6.0)), u.damage * float(a.get("dash_mult", 1.0))))
		"smoke":
			var at := u.target.pos  # Fixed point.
			var r := float(a.get("smoke_r_tiles", 2.0)) * BoardData.TILE_PX  # Radius (px).
			BossKit.circle(sim, u, at, r, float(a.get("smoke_tele_s", 0.8)), func() -> void:
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "spore_cloud", "pos": at, "size": r * 2.0})
				for e: BattleUnit in BossKit.in_circle(sim, u, at, r):
					CombatResolver.apply_status(sim, u, e, "weaken", float(a.get("smoke_weaken_s", 3.0))))
