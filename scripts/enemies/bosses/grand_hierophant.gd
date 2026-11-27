## The Grand Hierophant (Ul-Thalos's miniboss; Gravewatch eye_grand_hierophant,
## Necropathy's Hierophant raised to a miniboss; he claims far: row "claimer"):
##   Ascension — he channels and Spawns of the Deep climb out of the sea beside
##               him (KitMoves.call_in(): asc_squad); never more than asc_max alive.
##   Gaze      — the Eye looks through him: gaze_n circles on the usual picks,
##               x gaze_mult and weaken (KitMoves.barrage()).
## kit_args: asc_tele_s, asc_squad ([[kind, count], ...]), asc_gap_px, asc_max;
## gaze_r_tiles, gaze_tele_s, gaze_mult, gaze_n, gaze_weaken_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"ascension":
			var squad: Array = a.get("asc_squad", [])
			var kind := String((squad[0] as Array)[0]) if not squad.is_empty() else ""  # The called kind.
			var alive := 0  # Called ones still standing.
			for o: BattleUnit in sim.units:
				if o.alive and o.side == u.side and o.kind == kind:
					alive += 1
			if alive >= int(a.get("asc_max", 4)):
				return false
			windup(sim, u, float(a.get("asc_tele_s", 1.5)), 1)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "abyssal_burst", "pos": u.pos, "size": u.radius * 4.0})
			return KitMoves.call_in(sim, u, squad, float(a.get("asc_tele_s", 1.5)), float(a.get("asc_gap_px", 36.0))) > 0
		"gaze":
			var r := float(a.get("gaze_r_tiles", 1.6))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(a.get("gaze_n", 2)), r * BoardData.TILE_PX), r,
					float(a.get("gaze_tele_s", 1.2)), float(a.get("gaze_mult", 1.4)), "weaken", float(a.get("gaze_weaken_s", 3.0)), "abyssal_burst", "")
	return false
