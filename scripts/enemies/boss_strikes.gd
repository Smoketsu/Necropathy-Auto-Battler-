## BossStrikes: shared helpers of the Act II-III kits (built on BossKit's
## telegraphs): pick a few undead and drop telegraphed circles on them, call a
## squad beside the boss, rally its allies. Stateless; damage and statuses only
## through CombatResolver, randomness never (picks are by HP / depth / id).
class_name BossStrikes
extends RefCounted


## Up to `n` living foes of `u`: "weakest" (lowest HP first) or "spread" (the
## densest knot, its target, the deepest, then the weakest), each at most once.
static func picks(sim: BattleSim, u: BattleUnit, n: int, mode: String, r: float) -> Array[BattleUnit]:
	var foes: Array[BattleUnit] = []  # Living foes.
	for e: BattleUnit in sim.units:
		if e.alive and e.side != u.side:
			foes.append(e)
	foes.sort_custom(func(x: BattleUnit, y: BattleUnit) -> bool: return x.hp < y.hp or (x.hp == y.hp and x.id < y.id))
	var order: Array = foes.duplicate()  # Candidates in preference order.
	if mode == "spread":
		order = [BossKit.densest(sim, u, r), u.target, BossKit.deepest(sim, u)] + foes
	var out: Array[BattleUnit] = []
	for t: Variant in order:
		var b := t as BattleUnit
		if b != null and b.alive and not out.has(b) and out.size() < n:
			out.append(b)
	return out


## Telegraphs a circle of radius `r` px on each of `targets` (where they stand
## now) for `tele` s, the boss in its wind-up pose; then everyone inside takes
## `dmg` and, when `status` != "", that status for `status_s` s. `fx` = the
## effect strip shown on landing. False when there is no target.
static func circles(sim: BattleSim, u: BattleUnit, targets: Array[BattleUnit], r: float, tele: float, dmg: float,
		status: String = "", status_s: float = 0.0, fx: String = "holy_impact") -> bool:
	if targets.is_empty():
		return false
	BossKit.windup(sim, u, tele, 1)
	for t: BattleUnit in targets:
		var at := t.pos  # Fixed point.
		BossKit.circle(sim, u, at, r, tele, func() -> void:
			BossKit.pose(sim, u, 3, 0.4)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": fx, "pos": at, "size": r * 2.2})
				sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
			for e: BattleUnit in BossKit.in_circle(sim, u, at, r):
				CombatResolver.damage(sim, u, e, dmg, true)
				if status != "":
					CombatResolver.apply_status(sim, u, e, status, status_s))
	return true


## Calls `squad` ([[kind, count], ...]) beside `u` after `tele` s (arrival marks
## shown), at the wave's growth (u's damage / its row's damage). `gap` px apart.
static func call_squad(sim: BattleSim, u: BattleUnit, squad: Array, tele: float, gap: float) -> void:
	var mult := u.damage / float(u.row["damage"])  # The wave's growth (before any phase buff).
	if u.vars.has("dmg_buff"):
		mult /= float(u.vars["dmg_buff"])
	var i := 0  # Soldier index.
	BossKit.pose(sim, u, 1, tele)
	for g: Array in squad:
		for c in int(g[1]):
			var side := 1.0 if i % 2 == 0 else -1.0  # Above / below the boss.
			var at := u.pos + Vector2(gap * 0.6, side * gap * float(i / 2 + 1))  # Arrival point.
			var kind := String(g[0])  # Its kind.
			BossKit.circle(sim, u, at, 12.0, tele, func() -> void:
				sim.spawn(u.side, kind, at, mult))
			i += 1


## Gives every ally of `u` within `r` px (itself included) status `id` for `seconds` s.
static func rally(sim: BattleSim, u: BattleUnit, r: float, id: String, seconds: float) -> void:
	for o: BattleUnit in sim.allies_near(u.side, u.pos, r):
		CombatResolver.apply_status(sim, u, o, id, seconds)
	if sim.record_events:
		sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
