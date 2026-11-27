## The Gardener of Roots (the World-Tree's miniboss; Necropathy
## GardenerOfRootsKit, Gravewatch wild/gardener):
##   Roots — roots burst under roots_n of the usual picks (KitMoves.picks): circles
##           of roots_r_tiles, then damage and status "rooted" for roots_s inside.
##   Seeds — the seeds he plants sprout: `seeds` beside him (KitMoves.call_in).
## No phases. kit_args: roots_n, roots_r_tiles, roots_tele_s, roots_mult, roots_s;
## seeds ([[kind, count], ...]), seeds_tele_s, seeds_gap_px; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"roots":
			var r := float(a.get("roots_r_tiles", 1.5))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(a.get("roots_n", 2)), r * BoardData.TILE_PX), r,
					float(a.get("roots_tele_s", 1.2)), float(a.get("roots_mult", 1.0)), "rooted", float(a.get("roots_s", 2.0)), "wild_bury", "")
		"seeds":
			KitMoves.call_in(sim, u, a.get("seeds", []), float(a.get("seeds_tele_s", 1.0)), float(a.get("seeds_gap_px", 26.0)))
			return true
	return false
