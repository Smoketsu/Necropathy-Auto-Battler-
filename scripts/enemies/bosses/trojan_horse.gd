## The Trojan Horse (the Scrap Wastes' miniboss; Necropathy TrojanKit):
##   Volley — its flank hatches open: volley_n rockets lobbed onto the usual
##            picks (telegraphed circles), x volley_mult and a short stun.
##   Stomp  — the drone tank rears and stamps round it (KitMoves.slam()).
## kit_args: volley_n, volley_r_tiles, volley_tele_s, volley_mult, volley_stun_s;
## stomp_r_tiles, stomp_tele_s, stomp_mult, stomp_stun_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"volley":
			var r := float(a.get("volley_r_tiles", 1.0))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(a.get("volley_n", 4)), r * BoardData.TILE_PX), r,
					float(a.get("volley_tele_s", 1.2)), float(a.get("volley_mult", 1.3)), "stun", float(a.get("volley_stun_s", 0.5)),
					"empire_blast", "projectiles/trojan_rocket")
		"stomp":
			return KitMoves.slam(sim, u, float(a.get("stomp_r_tiles", 2.2)), float(a.get("stomp_tele_s", 0.9)),
					float(a.get("stomp_mult", 1.8)), "stun", float(a.get("stomp_stun_s", 0.6)), "golem_slam")
	return false
