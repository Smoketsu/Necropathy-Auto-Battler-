## Paragon, the Last Hero (Liberty Heights' boss; Necropathy / Gravewatch city/paragon):
##   Heat Vision — a beam lane from him to the undead deepest in their lines,
##                 telegraphed while his eyes burn, then it scorches the lane.
##   Punch       — a small circle on his target, then one huge blow and a stun.
##   Hope        — (entering phase 2) the heroes answer (KitMoves.call_in), and
##                 from then on he takes hope_mult of every hit while any Super
##                 (hope_kinds) stands.
##   No Restraint — (phase 3) Dive: a crater circle on the deepest undead, then
##                 he lands there (moved), damage and a stun around him.
## kit_args: heat_len_tiles, heat_w_px, heat_tele_s, heat_mult; punch_tele_s,
## punch_mult, punch_stun_s; hope_heroes ([[kind, n], ...]), squad_tele_s,
## squad_gap_px, hope_mult, hope_kinds; dive_r_tiles, dive_tele_s, dive_mult,
## dive_stun_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"heat_vision":
			var t := deepest(sim, u)  # The back line.
			if t == null:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Beam direction.
			var to := (u.pos + dir * float(a.get("heat_len_tiles", 10.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # Beam end.
			var w := float(a.get("heat_w_px", 28.0))  # Beam width (px).
			var tele := float(a.get("heat_tele_s", 1.0))  # Wind-up (s).
			var from := u.pos  # Beam start.
			windup(sim, u, tele, 1)
			line(sim, u, from, to, w, tele, func() -> void:
				if sim.record_events:
					sim.emit({"type": "dash", "src": u.id, "from": from, "to": to})
					sim.emit({"type": "fx", "src": u.id, "id": "beam_hit", "pos": to, "size": w * 2.0})
				for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("heat_mult", 1.0)), true))
			return true
		"punch":
			var t := u.target  # The body in front of him.
			if t == null or not t.alive or not UnitAI.in_reach(u, t):
				return false
			var picks: Array[BattleUnit] = [t]
			return KitMoves.barrage(sim, u, picks, (t.radius + 8.0) / BoardData.TILE_PX, float(a.get("punch_tele_s", 0.6)),
					float(a.get("punch_mult", 1.0)), "stun", float(a.get("punch_stun_s", 0.0)), "holy_impact", "")
		"dive":
			return _dive(sim, u)
	return false


## No Restraint: the dive from orbit onto the back line.
func _dive(sim: BattleSim, u: BattleUnit) -> bool:
	var a := u.kit_args  # Its numbers.
	var t := deepest(sim, u)  # Landing on it.
	if t == null:
		return false
	var at := t.pos  # Fixed landing point.
	var r := float(a.get("dive_r_tiles", 1.8)) * BoardData.TILE_PX  # Crater radius (px).
	var tele := float(a.get("dive_tele_s", 1.2))  # Wind-up (s).
	windup(sim, u, tele, 1)
	circle(sim, u, at, r, tele, func() -> void:
		if sim.record_events:
			sim.emit({"type": "dash", "src": u.id, "from": u.pos, "to": at})
		u.pos = at
		u.prev_pos = at
		pose(sim, u, 3, 0.5)
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "golem_slam", "pos": at, "size": r * 2.2})
			sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
		for e: BattleUnit in in_circle(sim, u, at, r):
			CombatResolver.damage(sim, u, e, u.damage * float(a.get("dive_mult", 1.0)), true)
			CombatResolver.apply_status(sim, u, e, "stun", float(a.get("dive_stun_s", 0.0))))
	return true


## Hope: a Super standing guards him (from phase 2).
func incoming(sim: BattleSim, u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	if int(u.vars.get("phase", 1)) < 2:
		return amount
	var kinds: Array = u.kit_args.get("hope_kinds", [])
	for o: BattleUnit in sim.units:
		if o.alive and o.side == u.side and kinds.has(o.kind):
			return amount * float(u.kit_args.get("hope_mult", 1.0))
	return amount


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase != 2:
		return
	var a := u.kit_args  # Its numbers.
	KitMoves.call_in(sim, u, a.get("hope_heroes", []), float(a.get("squad_tele_s", 1.0)), float(a.get("squad_gap_px", 34.0)))
	var casts: Dictionary = u.vars["casts"]
	casts["hope"] = int(casts.get("hope", 0)) + 1
