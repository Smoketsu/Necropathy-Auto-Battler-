## The Luminous Archon (the Ark's miniboss; Necropathy LuminousArchonKit /
## Gravewatch concord/archon, a being of living light):
##   Sweep — a beam of light toward the undead deepest in their lines: a line
##           sweep_len_tiles long, sweep_w_px wide, telegraphed sweep_tele_s,
##           then x sweep_mult and weakened (blinded) sweep_weaken_s.
##   Lumen — it wards its allies within lumen_r_tiles: "sun_ward" for lumen_s.
## No phases. kit_args: sweep_len_tiles, sweep_w_px, sweep_tele_s, sweep_mult,
## sweep_weaken_s; lumen_r_tiles, lumen_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"sweep":
			var t := deepest(sim, u)  # The back line.
			if t == null:
				return false
			var from := u.pos  # Fixed start.
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Aim.
			var to := (from + dir * float(a.get("sweep_len_tiles", 10.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
			var w := float(a.get("sweep_w_px", 30.0))  # Width (px).
			var tele := float(a.get("sweep_tele_s", 1.2))  # Wind-up (s).
			windup(sim, u, tele, 1)
			line(sim, u, from, to, w, tele, func() -> void:
				if sim.record_events:
					sim.emit({"type": "dash", "src": u.id, "from": from, "to": to})
					sim.emit({"type": "fx", "src": u.id, "id": "holy_impact", "pos": to, "size": 56.0})
				for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("sweep_mult", 1.8)), true)
					CombatResolver.apply_status(sim, u, e, "weaken", float(a.get("sweep_weaken_s", 2.5))))
			return true
		"lumen":
			BossStrikes.rally(sim, u, float(a.get("lumen_r_tiles", 3.0)) * BoardData.TILE_PX, "sun_ward", float(a.get("lumen_s", 5.0)))
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "holy_impact", "pos": u.pos, "size": u.radius * 4.0})
			return true
	return false
