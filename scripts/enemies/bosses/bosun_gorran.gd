## Bosun Gorran (the Smuggler's Cutter's miniboss; Necropathy BosunGorranKit):
##   Chain Sweep — his chain whirls (a circle of sweep_r_tiles around him at its
##                 real size), then lashes everything in it: damage and a stun.
##   Bellow      — his crew within bellow_r_tiles is rallied (faster steps and
##                 blows) for bellow_s.
## kit_args: sweep_r_tiles, sweep_tele_s, sweep_mult, sweep_stun_s; bellow_r_tiles,
## bellow_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"sweep":
			var r := float(a.get("sweep_r_tiles", 2.0)) * BoardData.TILE_PX  # Whirl radius (px).
			if in_circle(sim, u, u.pos, r).is_empty():
				return false
			var tele := float(a.get("sweep_tele_s", 1.0))  # Wind-up (s).
			windup(sim, u, tele, 1)
			circle(sim, u, u.pos, r, tele, func() -> void:
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "sentinel_sweep", "pos": u.pos, "size": r * 2.0})
					sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
				for e: BattleUnit in in_circle(sim, u, u.pos, r):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("sweep_mult", 1.0)), true)
					CombatResolver.apply_status(sim, u, e, "stun", float(a.get("sweep_stun_s", 0.0))))
			return true
		"bellow":
			pose(sim, u, 1, 0.6)
			BossStrikes.rally(sim, u, float(a.get("bellow_r_tiles", 4.0)) * BoardData.TILE_PX, "rally", float(a.get("bellow_s", 4.0)))
			return true
	return false
