## The Fire-Giant of the South (Vigrid's miniboss; Necropathy / Gravewatch
## norse/fire_giant as muspel_giant):
##   Stomp — a circle around him fills, then the stomp: damage and a stun on
##           every undead inside.
##   Fire  — Muspel's fire lobbed onto `fire` undead (the densest knot, his
##           target, the deepest): circles, then the blasts, and the ground
##           burns under whoever stood there (a bleed of fire_burn_dps x his
##           damage per second for fire_burn_s).
## No phases. kit_args: stomp_r_tiles, stomp_tele_s, stomp_mult, stomp_stun_s;
## fire (count), fire_r_tiles, fire_tele_s, fire_mult, fire_burn_dps, fire_burn_s;
## BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"stomp":
			return KitMoves.slam(sim, u, float(a.get("stomp_r_tiles", 2.4)), float(a.get("stomp_tele_s", 1.0)),
					float(a.get("stomp_mult", 1.0)), "stun", float(a.get("stomp_stun_s", 0.0)), "golem_slam")
		"fire":
			var r := float(a.get("fire_r_tiles", 1.4)) * BoardData.TILE_PX  # Radius (px).
			var tele := float(a.get("fire_tele_s", 1.3))  # Wind-up (s).
			var targets := KitMoves.picks(sim, u, int(a.get("fire", 2)), r)  # Where the fire falls.
			if not KitMoves.barrage(sim, u, targets, float(a.get("fire_r_tiles", 1.4)), tele, float(a.get("fire_mult", 1.0)),
					"", 0.0, "corpse_explosion", "projectiles/mortar_shell"):
				return false
			var spots: Array = []  # Fixed landing points.
			for t: BattleUnit in targets:
				spots.append(t.pos)
			sim.later(tele, func() -> void:
				if not u.alive:
					return
				for at: Vector2 in spots:
					for e: BattleUnit in in_circle(sim, u, at, r):
						CombatResolver.bleed(sim, u, e, u.damage * float(a.get("fire_burn_dps", 0.25)), float(a.get("fire_burn_s", 3.0))))
			return true
	return false
