## The Fallen Seraph General (Pandemonium's miniboss; Necropathy / Gravewatch
## inferno/seraph_general):
##   Judgment Cleave — a wide cone toward his target (cleave_r_tiles, half-angle
##                     cleave_half_deg) for cleave_tele_s, then x cleave_mult.
##   Wings of Ruin   — feathers flung onto `feathers` foes (the densest knot, his
##                     target, the deepest): lobbed blades onto circles of
##                     feather_r_tiles for feather_tele_s, then x feather_mult
##                     and a bleed.
## No phases. kit_args: cleave_r_tiles, cleave_half_deg, cleave_tele_s,
## cleave_mult; feathers, feather_r_tiles, feather_tele_s, feather_mult,
## bleed_mult (x damage per s), bleed_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"cleave":
			var t := u.target  # Aim.
			if t == null or not t.alive:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Toward his target.
			var r := float(a.get("cleave_r_tiles", 2.4)) * BoardData.TILE_PX  # Cone length (px).
			var half := deg_to_rad(float(a.get("cleave_half_deg", 55.0)))  # Half-angle (rad).
			var tele := float(a.get("cleave_tele_s", 0.9))  # Wind-up (s).
			windup(sim, u, tele, 1)
			cone(sim, u, dir, r, half, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "vael_cleave", "pos": u.pos + dir * r * 0.5, "size": r * 1.6, "angle": dir.angle()})
				for e: BattleUnit in in_cone(sim, u, dir, r, half):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("cleave_mult", 2.0)), true))
			return true
		"feathers":
			var r := float(a.get("feather_r_tiles", 1.2))  # Radius (tiles).
			var picks := KitMoves.picks(sim, u, int(a.get("feathers", 3)), r * BoardData.TILE_PX)  # Its marks.
			if not KitMoves.barrage(sim, u, picks, r, float(a.get("feather_tele_s", 1.2)), float(a.get("feather_mult", 1.4)),
					"", 0.0, "seraph_dive", "projectiles/seraph_feather"):
				return false
			for t: BattleUnit in picks:  # The blades' cuts bleed (on those still standing in the mark when it lands).
				var at := t.pos  # Fixed point.
				sim.later(float(a.get("feather_tele_s", 1.2)), func() -> void:
					if u.alive:
						for e: BattleUnit in in_circle(sim, u, at, r * BoardData.TILE_PX):
							CombatResolver.bleed(sim, u, e, u.damage * float(a.get("bleed_mult", 0.3)), float(a.get("bleed_s", 3.0))))
			return true
	return false
