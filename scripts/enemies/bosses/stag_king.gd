## The Stag King (the Greenwood's boss; Necropathy BossStagKing, Gravewatch
## wild/stag_king):
##   The Hunt         — his horn (pose 1) calls riders and hounds (`hunt`, KitMoves.call_in).
##   The Rut          — phase 2 on: he lowers his antlers and charges through his
##                      target and on (BossKit.charge, the charge_* keys).
##   The Antler Crown — phase 3: thorns of antler burst all round him: a circle of
##                      crown_r_tiles, then damage and status "rooted" for
##                      crown_root_s on every undead inside.
## kit_args: hunt ([[kind, count], ...]), hunt_tele_s, hunt_gap_px; the charge_*
## keys; crown_r_tiles, crown_tele_s, crown_mult, crown_root_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"hunt":
			KitMoves.call_in(sim, u, a.get("hunt", []), float(a.get("hunt_tele_s", 1.0)), float(a.get("hunt_gap_px", 24.0)))
			return true
		"rut":
			return charge(sim, u, u.target)
		"crown":
			return KitMoves.slam(sim, u, float(a.get("crown_r_tiles", 3.0)), float(a.get("crown_tele_s", 1.2)),
					float(a.get("crown_mult", 1.0)), "rooted", float(a.get("crown_root_s", 2.0)), "wild_bury")
	return false
