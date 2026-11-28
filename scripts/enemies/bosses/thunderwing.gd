## Thunderwing, the Sky King (the Last Day's miniboss; Necropathy /
## Gravewatch primeval/gust on a giant pterosaur):
##   Gust — a downdraught on the densest undead knot: a wide circle of
##          gust_r_tiles for gust_tele_s, then x gust_mult and a stun.
##   Dive — it dives through its target: BossKit.charge() (charge_* kit_args).
## No phases. kit_args: gust_r_tiles, gust_tele_s, gust_mult, gust_stun_s;
## BossKit.charge()'s charge_*; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"gust":
			var r := float(a.get("gust_r_tiles", 2.2))  # Radius (tiles).
			var t := densest(sim, u, r * BoardData.TILE_PX)  # Aim.
			if t == null:
				return false
			var targets: Array[BattleUnit] = [t]
			return KitMoves.barrage(sim, u, targets, r, float(a.get("gust_tele_s", 1.2)), float(a.get("gust_mult", 1.3)),
					"stun", float(a.get("gust_stun_s", 1.0)), "frost_nova", "")
		"dive":
			return charge(sim, u, u.target)
	return false
