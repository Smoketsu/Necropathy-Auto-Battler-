## Marshal Vael, the Crimson Bulwark (the Crimson March's boss; Necropathy
## boss_vael.gd):
##   Radiant Cleave     — a gold sector toward his target, then a flaming sweep
##                        through everything inside it.
##   Shieldwall         — (from phase 2) he raises his shield: half damage taken,
##                        a slower walk, his guard pose.
##   Crusader's Command — (entering phase 3, once) rally marks beside him, then a
##                        squad of footmen and shieldbearers joins the fight.
## kit_args: cleave_r_tiles, cleave_half_deg, cleave_tele_s, cleave_mult; wall_s;
## command_squad ([[kind, count], ...]), command_tele_s, command_gap_px; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"radiant_cleave":
			var t := u.target  # Toward it.
			if t == null or not t.alive:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Sweep direction.
			var r := float(a.get("cleave_r_tiles", 3.0)) * BoardData.TILE_PX  # Reach (px).
			var half := deg_to_rad(float(a.get("cleave_half_deg", 50.0)))  # Half-angle (rad).
			var tele := float(a.get("cleave_tele_s", 1.0))  # Wind-up (s).
			windup(sim, u, tele, 1)
			cone(sim, u, dir, r, half, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "vael_cleave", "pos": u.pos + dir * r * 0.5, "size": r * 1.6, "angle": dir.angle()})
				for e: BattleUnit in in_cone(sim, u, dir, r, half):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("cleave_mult", 1.0)), true))
			return true
		"shieldwall":
			var s := float(a.get("wall_s", 4.0))  # Seconds raised.
			CombatResolver.apply_status(sim, u, u, "shieldwall", s)
			pose(sim, u, 2, s)
			return true
	return false


## Phase 3: Crusader's Command, once.
func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase != 3:
		return
	var a := u.kit_args  # Its numbers.
	var gap := float(a.get("command_gap_px", 30.0))  # Spacing of the squad (px).
	var spots: Array = []  # [kind, pos] of each soldier.
	var i := 0  # Soldier index.
	for g: Array in a.get("command_squad", []):
		for c in int(g[1]):
			var side := 1.0 if i % 2 == 0 else -1.0  # Alternate above / below him.
			spots.append([String(g[0]), u.pos + Vector2(gap * 0.5, side * gap * float(i / 2 + 1))])
			i += 1
	var tele := float(a.get("command_tele_s", 1.0))  # Seconds before they arrive.
	pose(sim, u, 1, tele)
	var mult := u.damage / float(u.row["damage"])  # The wave's growth.
	for s: Array in spots:
		circle(sim, u, s[1], 12.0, tele, func() -> void:
			sim.spawn(u.side, String(s[0]), s[1], mult))
	var casts: Dictionary = u.vars["casts"]
	casts["crusaders_command"] = int(casts.get("crusaders_command", 0)) + 1
