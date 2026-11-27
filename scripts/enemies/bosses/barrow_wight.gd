## The Barrow-Wight (the Barrow Fields' miniboss; Necropathy / Gravewatch
## norse/barrow_wight: a draugr chieftain whose howl stuns all round him):
##   Howl — a circle around him fills, then the howl: damage and a stun on every
##          undead inside.
##   Call — the barrow opens: the draugr of `call` rise beside him.
## No phases. kit_args: howl_r_tiles, howl_tele_s, howl_mult, howl_stun_s;
## call ([[kind, count], ...]), call_tele_s, call_gap_px; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"howl":
			return KitMoves.slam(sim, u, float(a.get("howl_r_tiles", 2.4)), float(a.get("howl_tele_s", 1.0)),
					float(a.get("howl_mult", 1.0)), "stun", float(a.get("howl_stun_s", 0.0)), "frost_nova")
		"call":
			KitMoves.call_in(sim, u, a.get("call", []), float(a.get("call_tele_s", 1.0)), float(a.get("call_gap_px", 30.0)))
			return true
	return false
