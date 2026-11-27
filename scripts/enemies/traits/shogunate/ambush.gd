## Ambush (the Shogunate's ninja; Necropathy's "From the Shadows"): once per
## fight, at_s seconds in, the ninja vanishes and reappears behind the undead
## deepest in their lines (behind_px past it, on the far side from the enemy),
## and turns on it. trait_args: at_s (s), behind_px (px).
## u.vars: "done" (bool, the ambush happened).
extends EnemyTrait


func setup(_sim: BattleSim, u: BattleUnit) -> void:
	u.vars["done"] = false


func step(sim: BattleSim, u: BattleUnit) -> void:
	if bool(u.vars["done"]) or sim.tick < BossKit.ticks(float(u.kit_args.get("at_s", 2.5))) or CombatResolver.stopped(sim, u):
		return
	var t := BossKit.deepest(sim, u)  # The back line.
	if t == null:
		return
	u.vars["done"] = true
	var from := u.pos  # Where it vanished.
	var to := (t.pos + Vector2(float(u.facing) * (t.radius + u.radius + float(u.kit_args.get("behind_px", 20.0))), 0.0)).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # Behind the victim.
	u.pos = to
	u.prev_pos = to
	u.facing = -u.facing
	UnitAI.force_target(u, t)
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "spore_cloud", "pos": from, "size": 36.0})
		sim.emit({"type": "fx", "src": u.id, "id": "spore_cloud", "pos": to, "size": 36.0})
