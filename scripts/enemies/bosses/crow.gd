## Captain Ezekiel Crow, the Gull King (the Smuggler's Cutter's boss;
## Necropathy BossCrow):
##   Broadside — his sloop's cannons rake the deck: broadside_count lines across
##               the whole arena (top to bottom) through undead (densest, target,
##               deepest), then the shot lands: damage and a stun. 2 / 3 / 3 by phase.
##   The Leap  — he crouches, a circle marks where he lands (on the deepest
##               undead), then he leaps there: damage and a short stun.
##   Fire Ship — (phase 3, "below 40%" in Necropathy) a burning hulk drifts
##               through the undead lines: a wide line from his side through the
##               densest knot, then fire: damage and a burn (bleed).
## kit_args: broadside_count ([per phase]), broadside_w_px, broadside_tele_s,
## broadside_mult, broadside_stun_s; leap_r_tiles, leap_tele_s, leap_mult,
## leap_stun_s; fire_w_px, fire_tele_s, fire_mult, fire_burn_mult (burn dps =
## damage x this), fire_burn_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	match id:
		"broadside":
			return _broadside(sim, u)
		"leap":
			return _leap(sim, u)
		"fire_ship":
			return _fire_ship(sim, u)
	return false


func _broadside(sim: BattleSim, u: BattleUnit) -> bool:
	var a := u.kit_args  # Its numbers.
	var counts: Array = a.get("broadside_count", [2])  # Lines per phase.
	var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Lines now.
	var w := float(a.get("broadside_w_px", 24.0))  # Line width (px).
	var targets := BossStrikes.picks(sim, u, n, "spread", w * 2.0)
	if targets.is_empty():
		return false
	var tele := float(a.get("broadside_tele_s", 1.5))  # Wind-up (s).
	var box := BoardData.ARENA_RECT  # Playable area.
	windup(sim, u, tele, 1)
	for t: BattleUnit in targets:
		var top := Vector2(t.pos.x, box.position.y)  # Line ends (fixed).
		var bottom := Vector2(t.pos.x, box.end.y)
		var at := t.pos  # Where the ball strikes hardest (the look).
		line(sim, u, top, bottom, w, tele, func() -> void:
			pose(sim, u, 3, 0.5)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "corpse_explosion", "pos": at, "size": w * 3.0})
			for e: BattleUnit in in_line(sim, u, top, bottom, w * 0.5):
				CombatResolver.damage(sim, u, e, u.damage * float(a.get("broadside_mult", 1.0)), true)
				CombatResolver.apply_status(sim, u, e, "stun", float(a.get("broadside_stun_s", 0.0))))
	return true


func _leap(sim: BattleSim, u: BattleUnit) -> bool:
	var t := deepest(sim, u)  # He lands on it.
	if t == null:
		return false
	var a := u.kit_args  # Its numbers.
	var r := float(a.get("leap_r_tiles", 1.6)) * BoardData.TILE_PX  # Landing radius (px).
	var at := t.pos  # Landing point (fixed).
	var tele := float(a.get("leap_tele_s", 1.0))  # Crouch (s).
	windup(sim, u, tele + CombatData.DT, 1)
	circle(sim, u, at, r, tele, func() -> void:
		if sim.record_events:
			sim.emit({"type": "dash", "src": u.id, "from": u.pos, "to": at})
			sim.emit({"type": "fx", "src": u.id, "id": "golem_slam", "pos": at, "size": r * 2.2})
			sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
		u.pos = at
		pose(sim, u, 3, 0.5)
		for e: BattleUnit in in_circle(sim, u, at, r):
			CombatResolver.damage(sim, u, e, u.damage * float(a.get("leap_mult", 1.0)), true)
			CombatResolver.apply_status(sim, u, e, "stun", float(a.get("leap_stun_s", 0.0))))
	return true


func _fire_ship(sim: BattleSim, u: BattleUnit) -> bool:
	var a := u.kit_args  # Its numbers.
	var w := float(a.get("fire_w_px", 36.0))  # Hulk width (px).
	var t := densest(sim, u, w)  # It drifts through this knot.
	if t == null:
		return false
	var box := BoardData.ARENA_RECT  # Playable area.
	var own_x := box.end.x if u.side == BattleUnit.ENEMY else box.position.x  # His side's edge.
	var far_x := box.position.x if u.side == BattleUnit.ENEMY else box.end.x  # The far edge.
	var from := Vector2(own_x, t.pos.y)  # Line ends (fixed).
	var to := Vector2(far_x, t.pos.y)
	var tele := float(a.get("fire_tele_s", 1.5))  # Wind-up (s).
	windup(sim, u, tele, 1)
	line(sim, u, from, to, w, tele, func() -> void:
		pose(sim, u, 3, 0.5)
		if sim.record_events:
			sim.emit({"type": "dash", "src": u.id, "from": from, "to": to})
			sim.emit({"type": "fx", "src": u.id, "id": "corpse_explosion", "pos": t.pos if t.alive else (from + to) * 0.5, "size": w * 3.0})
		for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
			CombatResolver.damage(sim, u, e, u.damage * float(a.get("fire_mult", 1.0)), true)
			CombatResolver.bleed(sim, u, e, u.damage * float(a.get("fire_burn_mult", 0.3)), float(a.get("fire_burn_s", 4.0))))
	return true
