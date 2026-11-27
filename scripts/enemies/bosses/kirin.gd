## The Kirin (the Road to the Sun's miniboss; Necropathy / Gravewatch shogunate/kirin):
##   Dazzle   — a circle of holy light around it, then a flash: damage, a short
##              stun and a weaken (dazzled) on every undead inside.
##   Blessing — its kin within bless_r_tiles take less damage (status "sun_ward")
##              for bless_s.
## No phases. kit_args: dazzle_r_tiles, dazzle_tele_s, dazzle_mult,
## dazzle_weaken_s, dazzle_stun_s; bless_r_tiles, bless_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"dazzle":
			if not KitMoves.slam(sim, u, float(a.get("dazzle_r_tiles", 2.4)), float(a.get("dazzle_tele_s", 1.0)),
					float(a.get("dazzle_mult", 1.0)), "stun", float(a.get("dazzle_stun_s", 0.0)), "holy_impact"):
				return false
			var at := u.pos  # The flash centre (fixed).
			var r := float(a.get("dazzle_r_tiles", 2.4)) * BoardData.TILE_PX  # Radius (px).
			sim.later(float(a.get("dazzle_tele_s", 1.0)), func() -> void:
				if u.alive:
					for e: BattleUnit in in_circle(sim, u, at, r):
						CombatResolver.apply_status(sim, u, e, "weaken", float(a.get("dazzle_weaken_s", 3.0))))
			return true
		"blessing":
			var r := float(a.get("bless_r_tiles", 3.5)) * BoardData.TILE_PX  # Reach (px).
			pose(sim, u, 1, 0.6)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "holy_impact", "pos": u.pos, "size": r * 1.2})
			for o: BattleUnit in sim.allies_near(u.side, u.pos, r):
				CombatResolver.apply_status(sim, u, o, "sun_ward", float(a.get("bless_s", 5.0)))
			return true
	return false
