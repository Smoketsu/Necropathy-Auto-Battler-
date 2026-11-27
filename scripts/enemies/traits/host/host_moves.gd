## HostMoves: the moves the Celestial Host's kits share (Act X), on BossKit's
## telegraphs: lane() (a cut down a line through a foe: the Cherub of the Gate's
## thrown sword) and band() (a still shaft of light across the whole arena:
## Seraiel's Gate, the Throne's Gaze; drawn like the act rule's Hallowed Light
## through a "shaft" event). Stateless; damage and statuses only through
## CombatResolver, no randomness.
class_name HostMoves
extends RefCounted

## A lane from `u` through `t`, `len_tiles` long and `w` px wide, telegraphed
## `tele` s (u in its wind-up), then a white cut along it: x`mult` damage and
## `status` for `status_s` s (when > 0) on every foe in it. False without a target.
static func lane(sim: BattleSim, u: BattleUnit, t: BattleUnit, len_tiles: float, w: float, tele: float, mult: float,
		status: String, status_s: float) -> bool:
	if t == null or not t.alive:
		return false
	var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Lane direction.
	var from := u.pos  # Start (fixed).
	var to := (from + dir * len_tiles * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # End.
	BossKit.windup(sim, u, tele, 1)
	BossKit.line(sim, u, from, to, w, tele, func() -> void:
		BossKit.pose(sim, u, 3, 0.5)
		if sim.record_events:
			sim.emit({"type": "dash", "src": u.id, "from": from, "to": to})
		for e: BattleUnit in BossKit.in_line(sim, u, from, to, w * 0.5):
			CombatResolver.damage(sim, u, e, u.damage * mult, true)
			if status_s > 0.0:
				CombatResolver.apply_status(sim, u, e, status, status_s))
	return true


## A still shaft of light `w` px wide across the whole arena through `at`: axis 0
## = a band across the depth (constant x: one row of each grid), axis 1 = a band
## along the front (constant y: one column). Telegraphed `tele` s (u in its cast
## pose), then x`mult` damage and `status` for `status_s` s (when > 0) on every foe in it.
static func band(sim: BattleSim, u: BattleUnit, at: Vector2, axis: int, w: float, tele: float, mult: float,
		status: String, status_s: float) -> void:
	var r := BoardData.ARENA_RECT  # The arena.
	var a := Vector2(at.x, r.position.y) if axis == 0 else Vector2(r.position.x, at.y)  # Band start.
	var b := Vector2(at.x, r.end.y) if axis == 0 else Vector2(r.end.x, at.y)  # Band end.
	BossKit.pose(sim, u, 1, tele)
	BossKit.line(sim, u, a, b, w, tele, func() -> void:
		BossKit.pose(sim, u, 3, 0.5)
		if sim.record_events:
			var c := at.x if axis == 0 else at.y  # The band's coordinate on its axis (px).
			sim.emit({"type": "shaft", "src": u.id, "axis": axis, "from": c, "to": c, "w": w, "warn": 0, "ticks": 0})  # ticks 0: a still flash (BattleVfxData.SHAFT_FLASH_S)
		for e: BattleUnit in BossKit.in_line(sim, u, a, b, w * 0.5):
			CombatResolver.damage(sim, u, e, u.damage * mult, true)
			if status_s > 0.0:
				CombatResolver.apply_status(sim, u, e, status, status_s))
