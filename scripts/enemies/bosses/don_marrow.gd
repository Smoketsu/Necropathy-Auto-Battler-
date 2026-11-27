## Don Marrow, the Kingpin (Skid Row's boss; Necropathy / Gravewatch city/don_marrow):
##   Sweep      — his gold minigun: a lane from him through his target,
##                telegraphed, then a burst along it (strike pose).
##   Bounty     — rally marks beside him, then a gang squad answers the bounty.
##   The Call   — (entering phase 2, once) police and SWAT join (KitMoves.call_in).
##   Last Stand — (entering phase 3) he fights from behind his limo's cover:
##                status "cover" (less damage taken) for the rest of the fight.
## kit_args: sweep_len_tiles, sweep_w_px, sweep_tele_s, sweep_mult; bounty_squad,
## call_squad ([[kind, n], ...]), squad_tele_s, squad_gap_px; cover_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"sweep":
			var t := u.target  # Toward it.
			if t == null or not t.alive:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Lane direction.
			var to := (u.pos + dir * float(a.get("sweep_len_tiles", 8.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # Lane end.
			var w := float(a.get("sweep_w_px", 36.0))  # Lane width (px).
			var tele := float(a.get("sweep_tele_s", 1.0))  # Wind-up (s).
			var from := u.pos  # Lane start.
			windup(sim, u, tele, 3)
			line(sim, u, from, to, w, tele, func() -> void:
				pose(sim, u, 3, 0.6)
				if sim.record_events:
					sim.emit({"type": "dash", "src": u.id, "from": from, "to": to})
					sim.emit({"type": "fx", "src": u.id, "id": "beam_hit", "pos": to, "size": w * 1.6})
				for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("sweep_mult", 1.0)), true))
			return true
		"bounty":
			return KitMoves.call_in(sim, u, a.get("bounty_squad", []), float(a.get("squad_tele_s", 0.9)), float(a.get("squad_gap_px", 28.0))) > 0
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	var a := u.kit_args  # Its numbers.
	var casts: Dictionary = u.vars["casts"]
	if phase == 2:
		KitMoves.call_in(sim, u, a.get("call_squad", []), float(a.get("squad_tele_s", 0.9)), float(a.get("squad_gap_px", 28.0)))
		casts["the_call"] = int(casts.get("the_call", 0)) + 1
	elif phase == 3:
		CombatResolver.apply_status(sim, u, u, "cover", float(a.get("cover_s", 60.0)))
		casts["last_stand"] = int(casts.get("last_stand", 0)) + 1
