## The Cherub of the Gate (the Silver Stair's miniboss; Necropathy / Gravewatch
## host/cherub_of_the_gate):
##   Sweep     — its flaming sword turns a full circle: a circle around it, then
##               damage and a stun on every undead inside (KitMoves.slam).
##   Gate Line — the sword thrown down the stair: a lane through its target to
##               line_len_tiles, then a white cut along it.
## No phases. kit_args: sweep_r_tiles, sweep_tele_s, sweep_mult, sweep_stun_s;
## line_len_tiles, line_w_px, line_tele_s, line_mult; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"sweep":
			return KitMoves.slam(sim, u, float(a.get("sweep_r_tiles", 2.4)), float(a.get("sweep_tele_s", 1.0)),
					float(a.get("sweep_mult", 1.0)), "stun", float(a.get("sweep_stun_s", 0.0)), "sentinel_sweep")
		"gate_line":
			return HostMoves.lane(sim, u, u.target, float(a.get("line_len_tiles", 8.0)), float(a.get("line_w_px", 26.0)),
					float(a.get("line_tele_s", 1.0)), float(a.get("line_mult", 1.0)), "", 0.0)
	return false
