## General Harrow, the Hammer (Fort Kessler's boss; Necropathy / Gravewatch city/harrow):
##   Command (carpet) — from his command car (pose 2) he calls a bombing line:
##                carpet_marks circles in a row from his target to the undead
##                deepest in their lines, landing carpet_step_s apart.
##   The Hammer — (entering phase 2) power armour (status "power_armour" for the
##                rest of the fight) and a rifle squad (KitMoves.call_in); from
##                phase 2 his hammer Slam: a circle around him, damage and a stun.
##   Broken Arrow — (phase 3) a long countdown, then a huge strike on the densest
##                knot of undead.
## kit_args: carpet_marks, carpet_r_tiles, carpet_tele_s, carpet_step_s,
## carpet_mult; command_squad, squad_tele_s, squad_gap_px; armour_s; slam_r_tiles,
## slam_tele_s, slam_mult, slam_stun_s; arrow_r_tiles, arrow_tele_s, arrow_mult;
## BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"carpet":
			return _carpet(sim, u)
		"slam":
			return KitMoves.slam(sim, u, float(a.get("slam_r_tiles", 2.0)), float(a.get("slam_tele_s", 0.9)),
					float(a.get("slam_mult", 1.0)), "stun", float(a.get("slam_stun_s", 0.0)), "golem_slam")
		"broken_arrow":
			var r := float(a.get("arrow_r_tiles", 3.0)) * BoardData.TILE_PX  # Strike radius (px).
			var t := densest(sim, u, r)  # Aim.
			if t == null:
				return false
			var picks: Array[BattleUnit] = [t]
			if not KitMoves.barrage(sim, u, picks, float(a.get("arrow_r_tiles", 3.0)), float(a.get("arrow_tele_s", 2.5)),
					float(a.get("arrow_mult", 1.0)), "", 0.0, "empire_blast", "projectiles/iron_shell"):
				return false
			pose(sim, u, 2, float(a.get("arrow_tele_s", 2.5)))
			return true
	return false


## Command: the carpet-bombing line.
func _carpet(sim: BattleSim, u: BattleUnit) -> bool:
	var a := u.kit_args  # Its numbers.
	var t := u.target  # Line start.
	var far := deepest(sim, u)  # Line end.
	if t == null or not t.alive or far == null:
		return false
	var n := maxi(1, int(a.get("carpet_marks", 4)))  # Marks.
	var r := float(a.get("carpet_r_tiles", 1.3)) * BoardData.TILE_PX  # Mark radius (px).
	var tele := float(a.get("carpet_tele_s", 1.3))  # First mark's flight (s).
	var step := float(a.get("carpet_step_s", 0.2))  # Gap between two marks (s).
	var from := t.pos  # Fixed line.
	var dir := (far.pos - from).normalized() if far.pos != from else Vector2(float(-u.facing), 0.0)  # Toward the back line.
	pose(sim, u, 2, tele + step * float(n))
	for i in n:
		var at := (from + dir * r * 1.6 * float(i)).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # Mark centre.
		circle(sim, u, at, r, tele + step * float(i), func() -> void:
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "empire_blast", "pos": at, "size": r * 2.0})
				sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r})
			for e: BattleUnit in in_circle(sim, u, at, r):
				CombatResolver.damage(sim, u, e, u.damage * float(a.get("carpet_mult", 1.0)), true))
	return true


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase != 2:
		return
	var a := u.kit_args  # Its numbers.
	CombatResolver.apply_status(sim, u, u, "power_armour", float(a.get("armour_s", 60.0)))
	KitMoves.call_in(sim, u, a.get("command_squad", []), float(a.get("squad_tele_s", 1.0)), float(a.get("squad_gap_px", 30.0)))
	var casts: Dictionary = u.vars["casts"]
	casts["the_hammer"] = int(casts.get("the_hammer", 0)) + 1
