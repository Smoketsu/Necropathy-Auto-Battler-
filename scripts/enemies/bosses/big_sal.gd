## Big Sal (Skid Row's miniboss; Necropathy big_sal, Gravewatch city/big_sal):
##   Call   — rally marks beside him, then his gang joins (KitSquad).
##   Sledge — a circle around him (its real radius), then the sledgehammer comes
##            down: damage and a stun on everything inside.
## No phases. kit_args: call_squad ([[kind, n], ...]), call_tele_s, call_gap_px;
## sledge_r_tiles, sledge_tele_s, sledge_mult, sledge_stun_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"call":
			return KitMoves.call_in(sim, u, a.get("call_squad", []), float(a.get("call_tele_s", 0.8)), float(a.get("call_gap_px", 28.0))) > 0
		"sledge":
			return KitMoves.slam(sim, u, float(a.get("sledge_r_tiles", 1.8)), float(a.get("sledge_tele_s", 1.0)),
					float(a.get("sledge_mult", 1.0)), "stun", float(a.get("sledge_stun_s", 0.0)), "golem_slam")
	return false

