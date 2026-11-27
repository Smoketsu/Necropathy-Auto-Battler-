## Amaterasu, the Sun Goddess (the Road to the Sun's boss; Necropathy / Gravewatch
## shogunate/amaterasu): her place in the sky is her phase.
##   Mirror Beam — dawn (phase 1 on): the mirror raised (pose 1), a lane through
##                 her target to the arena's far side, then the sun's beam.
##   Suns        — noon (phase 2 on): suns [per phase] fall on the densest knot,
##                 her target and the deepest: circles, then the blasts.
##   Eclipse     — sunset (phase 3): a great circle around her darkens, then the
##                 eclipse bursts: damage and a weaken on every undead inside.
## kit_args: beam_len_tiles, beam_w_px, beam_tele_s, beam_mult; suns ([per phase]),
## sun_r_tiles, sun_tele_s, sun_mult; eclipse_r_tiles, eclipse_tele_s,
## eclipse_mult, eclipse_weaken_s; cast_pose_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"mirror_beam":
			var t := u.target  # Through it.
			if t == null or not t.alive:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Beam direction.
			var from := u.pos  # Beam start.
			var to := (from + dir * float(a.get("beam_len_tiles", 10.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # Beam end.
			var w := float(a.get("beam_w_px", 34.0))  # Width (px).
			var tele := float(a.get("beam_tele_s", 1.2))  # Wind-up (s).
			windup(sim, u, tele, 1)
			line(sim, u, from, to, w, tele, func() -> void:
				pose(sim, u, 1, float(a.get("cast_pose_s", 0.6)))
				if sim.record_events:
					sim.emit({"type": "dash", "src": u.id, "from": from, "to": to})
					sim.emit({"type": "fx", "src": u.id, "id": "beam_hit", "pos": to, "size": w * 2.0})
				for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("beam_mult", 1.0)), true))
			return true
		"suns":
			var counts: Array = a.get("suns", [2])
			var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Suns this phase.
			var r := float(a.get("sun_r_tiles", 1.3)) * BoardData.TILE_PX  # Radius (px).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, n, r), float(a.get("sun_r_tiles", 1.3)), float(a.get("sun_tele_s", 1.6)),
					float(a.get("sun_mult", 1.0)), "", 0.0, "holy_impact", "")
		"eclipse":
			if not KitMoves.slam(sim, u, float(a.get("eclipse_r_tiles", 3.4)), float(a.get("eclipse_tele_s", 1.8)),
					float(a.get("eclipse_mult", 1.0)), "weaken", float(a.get("eclipse_weaken_s", 0.0)), "eclipse"):
				return false
			return true
	return false
