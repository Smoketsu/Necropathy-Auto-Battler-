## BossKit: the small base class of every stage boss and miniboss kit (GDD §7.2),
## scripts/enemies/bosses/<id>.gd named by the row's "kit". A kit is an EnemyTrait
## (one shared instance, per-unit state in u.vars) that adds:
##   * phases at the HP fractions of kit_args "phases" (e.g. [0.66, 0.33]): a
##     "phase" event and on_phase(sim, u, phase) (phase 1 = the start, 2, 3, ...);
##   * specials: every kit_args "cooldown_s" (x "phase_cooldown" [per phase] when
##     given) it picks the next ready special of kit_args "attacks"
##     ([[id, first phase], ...], taken in turn) and calls start(sim, u, id);
##   * telegraph helpers that emit the warning the player sees, freeze the boss
##     in its wind-up pose, and resolve the blow later through sim.later():
##     circle(), line(), cone(), plus dash() (a charge along a line, moved tick by
##     tick) and pose();
##   * its strike pose (BossPoseData pose 3) on every basic blow (on_attack).
## The sim never reads poses (visual only). A new boss is one kit file and one
## EnemyData row; its numbers live in that row's kit_args.
##
## u.vars keys written here: "phase" (int, 1..), "next" (tick the next special
## may start), "turn" (index into the attacks list), "casts" ({special id: count}).
class_name BossKit
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["phase"] = 1
	u.vars["next"] = sim.tick + ticks(float(u.kit_args.get("first_s", 3.0)))
	u.vars["turn"] = 0
	u.vars["casts"] = {}


func step(sim: BattleSim, u: BattleUnit) -> void:
	var phases: Array = u.kit_args.get("phases", [])  # HP fractions of phases 2, 3, ...
	var ph := int(u.vars["phase"])  # Phase now.
	while ph - 1 < phases.size() and u.hp / u.max_hp <= float(phases[ph - 1]):
		ph += 1
		u.vars["phase"] = ph
		if sim.record_events:
			sim.emit({"type": "phase", "src": u.id, "phase": ph})
		on_phase(sim, u, ph)
	if sim.tick < int(u.vars["next"]) or CombatResolver.stopped(sim, u) or u.target == null:
		return
	var list: Array = u.kit_args.get("attacks", [])  # [[id, first phase], ...].
	for i in list.size():
		var k := (int(u.vars["turn"]) + i) % list.size()  # Candidate, in turn order.
		var entry: Array = list[k]
		if ph < int(entry[1]) or not start(sim, u, String(entry[0])):
			continue
		var casts: Dictionary = u.vars["casts"]
		casts[String(entry[0])] = int(casts.get(String(entry[0]), 0)) + 1
		u.vars["turn"] = k + 1
		var cd := float(u.kit_args.get("cooldown_s", 6.0))  # Seconds to the next special.
		var per: Array = u.kit_args.get("phase_cooldown", [])  # Multiplier per phase.
		if ph - 1 < per.size():
			cd *= float(per[ph - 1])
		u.vars["next"] = sim.tick + ticks(cd)
		return


## The strike pose on every basic blow (GDD §7.2).
func on_attack(sim: BattleSim, u: BattleUnit, _t: BattleUnit) -> void:
	pose(sim, u, 3, float(u.kit_args.get("strike_pose_s", 0.35)))


## Override: begin special `id`; return false when it cannot be used now.
func start(_sim: BattleSim, _u: BattleUnit, _id: String) -> bool:
	return false


## Override: phase `phase` (2, 3, ...) just began.
func on_phase(_sim: BattleSim, _u: BattleUnit, _phase: int) -> void:
	pass


# --- Helpers ---------------------------------------------------------------------------

## Seconds -> ticks (at least 1).
static func ticks(seconds: float) -> int:
	return maxi(1, roundi(seconds * float(CombatData.TICK_RATE)))


## Shows pose `p` for `seconds` (visual only).
static func pose(sim: BattleSim, u: BattleUnit, p: int, seconds: float) -> void:
	u.pose = p
	u.pose_until = sim.tick + ticks(seconds)


## Freezes `u` in its wind-up (pose `p`) for `seconds`: no walking, no blows.
static func windup(sim: BattleSim, u: BattleUnit, seconds: float, p: int = 1) -> void:
	CombatResolver.apply_status(sim, u, u, "windup", seconds)
	pose(sim, u, p, seconds)


## Telegraphs a circle of radius `r` px at `pos` for `seconds`, then (if `u` still
## lives) calls `fn.call()`. Emits the warning event.
static func circle(sim: BattleSim, u: BattleUnit, pos: Vector2, r: float, seconds: float, fn: Callable) -> void:
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": u.id, "shape": "circle", "pos": pos, "r": r, "ticks": ticks(seconds)})
	sim.later(seconds, func() -> void:
		if u.alive:
			fn.call())


## Telegraphs a line `width` px wide from `from` to `to` for `seconds`, then calls `fn` (if `u` lives).
static func line(sim: BattleSim, u: BattleUnit, from: Vector2, to: Vector2, width: float, seconds: float, fn: Callable) -> void:
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": u.id, "shape": "line", "pos": from, "to": to, "r": width * 0.5, "ticks": ticks(seconds)})
	sim.later(seconds, func() -> void:
		if u.alive:
			fn.call())


## Telegraphs a cone from `u` toward `dir` (radius `r` px, half-angle `half` rad)
## for `seconds`, then calls `fn` (if `u` lives).
static func cone(sim: BattleSim, u: BattleUnit, dir: Vector2, r: float, half: float, seconds: float, fn: Callable) -> void:
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": u.id, "shape": "cone", "pos": u.pos, "to": u.pos + dir * r, "r": r, "half": half, "ticks": ticks(seconds)})
	sim.later(seconds, func() -> void:
		if u.alive:
			fn.call())


## Living foes of `u` inside the circle (`pos`, `r` px; bodies touching count), by id.
static func in_circle(sim: BattleSim, u: BattleUnit, pos: Vector2, r: float) -> Array[BattleUnit]:
	var out: Array[BattleUnit] = []
	for e: BattleUnit in sim.foes_near(u.side, pos, r + CombatData.BODY_QUERY_PX * 0.5):
		if e.pos.distance_to(pos) <= r + e.radius:
			out.append(e)
	return out


## Living foes of `u` within `half_w` px (plus their radius) of the segment from `a` to `b`, by id.
static func in_line(sim: BattleSim, u: BattleUnit, a: Vector2, b: Vector2, half_w: float) -> Array[BattleUnit]:
	var out: Array[BattleUnit] = []
	for e: BattleUnit in sim.units:
		if e.alive and e.side != u.side and Geometry2D.get_closest_point_to_segment(e.pos, a, b).distance_to(e.pos) <= half_w + e.radius:
			out.append(e)
	return out


## Living foes of `u` inside the cone from u.pos toward `dir` (radius `r`, half-angle `half` rad), by id.
static func in_cone(sim: BattleSim, u: BattleUnit, dir: Vector2, r: float, half: float) -> Array[BattleUnit]:
	var out: Array[BattleUnit] = []
	for e: BattleUnit in sim.foes_near(u.side, u.pos, r + CombatData.BODY_QUERY_PX * 0.5):
		var rel := e.pos - u.pos  # From the boss.
		if rel.length() <= u.radius + e.radius or (rel.length() <= r + e.radius and absf(dir.angle_to(rel)) <= half):
			out.append(e)
	return out


## The living foe of `u` that most other foes stand near (within `r` px), ties by id; null when none.
static func densest(sim: BattleSim, u: BattleUnit, r: float) -> BattleUnit:
	var best: BattleUnit = null  # Chosen foe.
	var best_n := -1  # Foes around it.
	for e: BattleUnit in sim.units:
		if e.alive and e.side != u.side:
			var n := sim.foes_near(u.side, e.pos, r).size()
			if n > best_n:
				best_n = n
				best = e
	return best


## The living foe of `u` deepest in its own lines (furthest from the centre line), ties by id; null when none.
static func deepest(sim: BattleSim, u: BattleUnit) -> BattleUnit:
	var best: BattleUnit = null  # Chosen foe.
	var best_d := -INF  # Its depth (px).
	for e: BattleUnit in sim.units:
		if e.alive and e.side != u.side:
			var d := (BoardData.ARENA_CENTRE.x - e.pos.x) * (1.0 if u.side == BattleUnit.ENEMY else -1.0)
			if d > best_d:
				best_d = d
				best = e
	return best


## Charges `u` from where it stands to `to` over `seconds` (moved each tick by
## sim.later steps, the wind-up status holding it), striking every foe it passes
## within its radius + `half_w` px once for `dmg` (and `stun_s` s of stun when > 0).
static func dash(sim: BattleSim, u: BattleUnit, to: Vector2, seconds: float, half_w: float, dmg: float, stun_s: float = 0.0) -> void:
	var n := ticks(seconds)  # Ticks of the charge.
	var from := u.pos  # Start point.
	var hit := {}  # Unit id -> true once struck.
	windup(sim, u, seconds + CombatData.DT, 2)
	if sim.record_events:
		sim.emit({"type": "dash", "src": u.id, "from": from, "to": to})
	for i in range(1, n + 1):
		var f := float(i) / float(n)  # Fraction of the way.
		sim.later(float(i) * CombatData.DT, func() -> void:
			if not u.alive:
				return
			var a := u.pos  # Segment start this tick.
			u.pos = from.lerp(to, f).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
			for e: BattleUnit in in_line(sim, u, a, u.pos, u.radius + half_w):
				if not hit.has(e.id):
					hit[e.id] = true
					CombatResolver.damage(sim, u, e, dmg, true)
					if stun_s > 0.0:
						CombatResolver.apply_status(sim, u, e, "stun", stun_s))


## The shared charge (Alaric's Divine Charge, the Templar Commander's charge):
## a line telegraph from `u` through `t`, charge_len_tiles long, held for
## charge_tele_s in the wind-up pose, then dash() along it. kit_args:
## charge_tele_s, charge_s (s of the run), charge_len_tiles, charge_w_px (extra
## half width), charge_mult (x damage), charge_stun_s. False without a target.
static func charge(sim: BattleSim, u: BattleUnit, t: BattleUnit) -> bool:
	if t == null or not t.alive:
		return false
	var a := u.kit_args  # Its numbers.
	var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Charge direction.
	var to := (u.pos + dir * float(a.get("charge_len_tiles", 8.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # End point.
	var tele := float(a.get("charge_tele_s", 1.0))  # Wind-up (s).
	windup(sim, u, tele, 1)
	line(sim, u, u.pos, to, (u.radius + float(a.get("charge_w_px", 8.0))) * 2.0, tele, func() -> void:
		dash(sim, u, to, float(a.get("charge_s", 0.5)), float(a.get("charge_w_px", 8.0)),
				u.damage * float(a.get("charge_mult", 1.0)), float(a.get("charge_stun_s", 0.0))))
	return true
