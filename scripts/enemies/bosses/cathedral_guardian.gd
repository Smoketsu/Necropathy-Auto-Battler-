## Cathedral Guardian (the Sanctum of Judgment's miniboss; Necropathy
## guardian_kit.gd): it alternates
##   Slam  — a circle around itself, then a stone slam: damage and a stun;
##   Beam  — a line toward the deepest undead, then a sweeping beam along it.
## kit_args: slam_r_tiles, slam_tele_s, slam_mult, slam_stun_s; beam_len_tiles,
## beam_w_px (full width), beam_tele_s, beam_mult; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"slam":
			var r := float(a.get("slam_r_tiles", 2.0)) * BoardData.TILE_PX  # Radius (px).
			if in_circle(sim, u, u.pos, r).is_empty():
				return false
			var tele := float(a.get("slam_tele_s", 1.0))  # Wind-up (s).
			windup(sim, u, tele, 1)
			circle(sim, u, u.pos, r, tele, func() -> void:
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "golem_slam", "pos": u.pos, "size": r * 2.0})
					sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
				for e: BattleUnit in in_circle(sim, u, u.pos, r):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("slam_mult", 1.0)), true)
					CombatResolver.apply_status(sim, u, e, "stun", float(a.get("slam_stun_s", 0.0))))
			return true
		"beam":
			var t := deepest(sim, u)  # Aim.
			if t == null:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Beam direction.
			var to := u.pos + dir * float(a.get("beam_len_tiles", 10.0)) * BoardData.TILE_PX  # Beam end.
			var from := u.pos  # Beam start.
			var w := float(a.get("beam_w_px", 14.0))  # Full width (px).
			var tele := float(a.get("beam_tele_s", 1.2))  # Wind-up (s).
			windup(sim, u, tele, 1)
			line(sim, u, from, to, w, tele, func() -> void:
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "sentinel_sweep", "pos": from.lerp(to, 0.5), "size": w * 4.0, "angle": dir.angle()})
				for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("beam_mult", 1.0)), true))
			return true
	return false
