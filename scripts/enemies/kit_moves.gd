## KitMoves: the moves the Acts IV-V boss kits share, on top of BossKit's
## helpers: call_in() (a boss calls a squad: Big Sal's gang, Don Marrow's Bounty
## and Call, Harrow's Command, Paragon's heroes, Kage's shadows, the Shogun's
## regiments; Vael's Crusader's Command is the same idea, written before it),
## slam() (a telegraphed slam around the boss), barrage() (telegraphed circles,
## optionally lobbed, on chosen foes) and picks() (who those are). Stateless.
class_name KitMoves
extends RefCounted


## Calls `squad` ([[kind, count], ...]) beside `u`: one small circle per soldier
## for `tele` s (u in its cast pose), then sim.spawn() each, `gap` px apart,
## alternating above / below it, half a gap toward its own lines. The squad's
## multiplier is u's growth (u.damage / row damage). Returns the soldiers called.
static func call_in(sim: BattleSim, u: BattleUnit, squad: Array, tele: float, gap: float) -> int:
	var spots: Array = []  # [kind, pos] of each soldier.
	var i := 0  # Soldier index.
	var back := float(-u.facing) * gap * 0.5  # Half a gap toward its own lines (px).
	for g: Array in squad:
		for c in int(g[1]):
			var side := 1.0 if i % 2 == 0 else -1.0  # Alternate above / below.
			spots.append([String(g[0]), u.pos + Vector2(back, side * gap * float(i / 2 + 1))])
			i += 1
	BossKit.pose(sim, u, 1, tele)
	var mult := u.damage / float(u.row["damage"])  # The wave's growth.
	for s: Array in spots:
		BossKit.circle(sim, u, s[1], 12.0, tele, func() -> void:
			sim.spawn(u.side, String(s[0]), s[1], mult))
	return spots.size()


## A telegraphed slam around `u` (radius `r_tiles`, wind-up `tele` s): x`mult`
## damage and status `status` for `status_s` s on every foe inside; effect strip
## `fx_id`. False when no foe stands within reach of it.
static func slam(sim: BattleSim, u: BattleUnit, r_tiles: float, tele: float, mult: float, status: String, status_s: float, fx_id: String) -> bool:
	var r := r_tiles * BoardData.TILE_PX  # Radius (px).
	if BossKit.in_circle(sim, u, u.pos, r).is_empty():
		return false
	var at := u.pos  # Fixed point.
	BossKit.windup(sim, u, tele, 1)
	BossKit.circle(sim, u, at, r, tele, func() -> void:
		BossKit.pose(sim, u, 3, 0.5)
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": fx_id, "pos": at, "size": r * 2.0})
			sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
		for e: BattleUnit in BossKit.in_circle(sim, u, at, r):
			CombatResolver.damage(sim, u, e, u.damage * mult, true)
			if status_s > 0.0:
				CombatResolver.apply_status(sim, u, e, status, status_s))
	return true


## Telegraphed circles of radius `r_tiles` on each of `targets` (fixed points, a
## lobbed `sprite` flying onto each when not ""), wind-up `tele` s: x`mult` damage
## and `status` for `status_s` s inside; effect strip `fx_id`. False without targets.
static func barrage(sim: BattleSim, u: BattleUnit, targets: Array[BattleUnit], r_tiles: float, tele: float, mult: float,
		status: String, status_s: float, fx_id: String, sprite: String) -> bool:
	if targets.is_empty():
		return false
	var r := r_tiles * BoardData.TILE_PX  # Radius (px).
	BossKit.windup(sim, u, tele, 1)
	for t: BattleUnit in targets:
		var at := t.pos  # Fixed landing point.
		if sprite != "" and sim.record_events:
			sim.emit({"type": "lob", "src": u.id, "from": u.pos, "to": at, "ticks": BossKit.ticks(tele), "sprite": sprite})
		BossKit.circle(sim, u, at, r, tele, func() -> void:
			BossKit.pose(sim, u, 3, 0.4)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": fx_id, "pos": at, "size": r * 2.2})
				sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
			for e: BattleUnit in BossKit.in_circle(sim, u, at, r):
				CombatResolver.damage(sim, u, e, u.damage * mult, true)
				if status_s > 0.0:
					CombatResolver.apply_status(sim, u, e, status, status_s))
	return true


## Up to `n` distinct living foes from the usual picks (densest knot within `r`
## px, u's target, the deepest), in that order.
static func picks(sim: BattleSim, u: BattleUnit, n: int, r: float) -> Array[BattleUnit]:
	var out: Array[BattleUnit] = []
	for t: BattleUnit in [BossKit.densest(sim, u, r), u.target, BossKit.deepest(sim, u)]:
		if t != null and t.alive and not out.has(t) and out.size() < n:
			out.append(t)
	if out.size() < n:  # More than three: the rest, by id.
		for e: BattleUnit in sim.units:
			if out.size() >= n:
				break
			if e.alive and e.side != u.side and not out.has(e):
				out.append(e)
	return out
