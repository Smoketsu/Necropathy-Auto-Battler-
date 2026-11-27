## The Sand Colossus (the Necropolis' miniboss; Necropathy / Gravewatch
## dynasty/slam: a huge sandstone king):
##   Slam      — a circle around him fills, then the ground slam: damage and a
##               stun on every undead inside.
##   Sandstorm — sand whirls onto `storm` undead (the densest knot, his target,
##               the deepest): circles, then the storm: damage and a weaken (blinded).
## No phases. kit_args: slam_r_tiles, slam_tele_s, slam_mult, slam_stun_s; storm
## (count), storm_r_tiles, storm_tele_s, storm_mult, storm_weaken_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"slam":
			return KitMoves.slam(sim, u, float(a.get("slam_r_tiles", 2.4)), float(a.get("slam_tele_s", 1.2)),
					float(a.get("slam_mult", 1.0)), "stun", float(a.get("slam_stun_s", 0.0)), "golem_slam")
		"sandstorm":
			var r := float(a.get("storm_r_tiles", 1.6)) * BoardData.TILE_PX  # Radius (px).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(a.get("storm", 2)), r), float(a.get("storm_r_tiles", 1.6)),
					float(a.get("storm_tele_s", 1.2)), float(a.get("storm_mult", 1.0)), "weaken", float(a.get("storm_weaken_s", 0.0)), "spore_cloud", "")
	return false
