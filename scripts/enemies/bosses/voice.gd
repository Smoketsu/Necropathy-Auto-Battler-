## The Voice (the Empyrean's boss, the end of Part II; Necropathy BossVoice,
## Gravewatch host/voice): it never moves (row speed 0).
##   Holy           — the Holy falls: circles (holy [per phase]) on the densest
##                    knot, its target and the deepest, then the blasts (KitMoves.barrage).
##   Be Not Afraid  — phase 2 on: the face wings lower (pose 1) over a great circle
##                    of fear_r_tiles; then every undead inside without a barrier
##                    is stunned fear_stun_s (a Warder's ward shields).
##   The Last Word  — phase 3: the run's sins return as Judges (`word` squad)
##                    beside it (KitMoves.call_in).
## kit_args: holy ([per phase]), holy_r_tiles, holy_tele_s, holy_mult;
## fear_r_tiles, fear_tele_s, fear_stun_s; word ([[kind, count], ...]),
## word_tele_s, word_gap_px; cast_pose_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"holy":
			var counts: Array = a.get("holy", [2])
			var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Circles this phase.
			var r := float(a.get("holy_r_tiles", 1.4)) * BoardData.TILE_PX  # Radius (px).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, n, r), float(a.get("holy_r_tiles", 1.4)), float(a.get("holy_tele_s", 1.4)),
					float(a.get("holy_mult", 1.0)), "", 0.0, "holy_impact", "")
		"fear":
			var r := float(a.get("fear_r_tiles", 9.0)) * BoardData.TILE_PX  # Radius (px).
			if in_circle(sim, u, u.pos, r).is_empty():
				return false
			var tele := float(a.get("fear_tele_s", 2.0))  # Wind-up (s).
			var at := u.pos  # Fixed centre.
			windup(sim, u, tele, 1)
			circle(sim, u, at, r, tele, func() -> void:
				pose(sim, u, 1, float(a.get("cast_pose_s", 0.7)))
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "holy_impact", "pos": at, "size": r * 0.8})
					sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
				for e: BattleUnit in in_circle(sim, u, at, r):
					if e.barrier <= 0.0:
						CombatResolver.apply_status(sim, u, e, "stun", float(a.get("fear_stun_s", 1.6))))
			return true
		"word":
			KitMoves.call_in(sim, u, a.get("word", []), float(a.get("word_tele_s", 1.2)), float(a.get("word_gap_px", 34.0)))
			return true
	return false
