## Hrimgar the Draugr-King (the Barrow Fields' boss; Necropathy HrimgarData /
## Gravewatch norse/hrimgar: the Grave, the Barrow Lord, the Last Rising):
##   Cleave — the greatsword raised (a cone before him fills), then the heavy
##            chop: damage on every undead in the cone.
##   Mist   — barrow-mist settles on mist [per phase] undead (the densest knot,
##            his target, the deepest): circles, then the cold: damage and a chill.
##   Call   — from phase 2: the draugr of `call` claw out of the ground beside him.
##   Rising — at each phase (2, 3) he sinks into his barrow (rise_tele_s, unmoving,
##            the fx of the opening grave) and rises healed by rise_heal of his
##            max HP with the dead of `rise_squad` (Necropathy's three lives,
##            folded into one health bar: the arena has no barrow to break).
## kit_args: cleave_r_tiles, cleave_half_deg, cleave_tele_s, cleave_mult; mist
## ([per phase]), mist_r_tiles, mist_tele_s, mist_mult, mist_chill_s; call,
## call_tele_s, call_gap_px; rise_tele_s, rise_heal, rise_squad; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"cleave":
			var t := u.target  # Toward it.
			var r := float(a.get("cleave_r_tiles", 2.2)) * BoardData.TILE_PX  # Reach (px).
			if t == null or not t.alive or t.pos.distance_to(u.pos) > r + t.radius + u.radius:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Chop direction.
			var half := deg_to_rad(float(a.get("cleave_half_deg", 55.0)))  # Half-angle (rad).
			var tele := float(a.get("cleave_tele_s", 0.8))  # Wind-up (s).
			windup(sim, u, tele, 1)
			cone(sim, u, dir, r, half, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "vael_cleave", "pos": u.pos + dir * r * 0.5, "size": r * 1.6, "angle": dir.angle()})
				for e: BattleUnit in in_cone(sim, u, dir, r, half):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("cleave_mult", 1.0)), true))
			return true
		"mist":
			var counts: Array = a.get("mist", [2])
			var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Patches this phase.
			var r := float(a.get("mist_r_tiles", 1.6)) * BoardData.TILE_PX  # Radius (px).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, n, r), float(a.get("mist_r_tiles", 1.6)), float(a.get("mist_tele_s", 1.2)),
					float(a.get("mist_mult", 1.0)), "chill", float(a.get("mist_chill_s", 0.0)), "frost_nova", "")
		"call":
			KitMoves.call_in(sim, u, a.get("call", []), float(a.get("call_tele_s", 1.0)), float(a.get("call_gap_px", 30.0)))
			return true
	return false


## Phases 2 and 3: the Rising.
func on_phase(sim: BattleSim, u: BattleUnit, _phase: int) -> void:
	var a := u.kit_args  # His numbers.
	var tele := float(a.get("rise_tele_s", 1.6))  # In the barrow (s).
	windup(sim, u, tele, 1)
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "drowned_tendrils", "pos": u.pos, "size": u.radius * 5.0})
		sim.emit({"type": "rule", "src": u.id, "text": "Hrimgar rises from the barrow"})
	KitMoves.call_in(sim, u, a.get("rise_squad", []), tele, float(a.get("call_gap_px", 30.0)))
	sim.later(tele, func() -> void:
		if u.alive:
			CombatResolver.heal(sim, u, u, u.max_hp * float(a.get("rise_heal", 0.0))))
