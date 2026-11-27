## The Lion Warden (the Temple of the Lioness' miniboss; Necropathy / Gravewatch
## dynasty/lion_warden: a stone lion-headed warrior with a slab shield):
##   Slam — a circle around him fills, then the slab comes down: damage and a
##          stun on every undead inside.
##   Roar — his roar drives the column on: every ally within roar_r_tiles
##          (himself included) is rallied (faster steps and blows) for roar_s.
## No phases. kit_args: slam_r_tiles, slam_tele_s, slam_mult, slam_stun_s;
## roar_r_tiles, roar_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"slam":
			return KitMoves.slam(sim, u, float(a.get("slam_r_tiles", 2.4)), float(a.get("slam_tele_s", 1.2)),
					float(a.get("slam_mult", 1.0)), "stun", float(a.get("slam_stun_s", 0.0)), "golem_slam")
		"roar":
			pose(sim, u, 1, 0.6)
			BossStrikes.rally(sim, u, float(a.get("roar_r_tiles", 5.0)) * BoardData.TILE_PX, "rally", float(a.get("roar_s", 4.0)))
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "shadow_blast", "pos": u.pos, "size": u.radius * 5.0})
			return true
	return false
