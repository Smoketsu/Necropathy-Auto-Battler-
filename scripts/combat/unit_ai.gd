## UnitAI: what one unit does each tick, for both armies (GDD §5.1; written
## fresh in the spirit of Necropathy's scripts/horde/summoned_unit.gd):
##   think()  targeting: Necropathy's scoring (closeness, the row's class
##            preferences, finishing the wounded, minus overkill already in
##            flight) with target commitment (COMMIT_TICKS, SWITCH_MARGIN).
##   steer()  movement: walk at the target until the gap is a fraction of the
##            reach, then stand (melee closes in, ranged keep their range).
##            Everyone always advances on a foe ("enemies always advance").
##   act()    the Rite when the meter is full, else the basic action when
##            the cooldown allows: heal the most wounded ally, ward the most
##            threatened one, or attack the target (melee hit, shot or blast).
## Body-blocking is BattleSim's separation pass (a fighting unit is anchored).
## Stateless: all state is on the units; only sim.rng is random.
class_name UnitAI
extends RefCounted


## Edge-to-edge gap (px) between units `a` and `b` (negative = overlapping).
static func gap(a: BattleUnit, b: BattleUnit) -> float:
	return a.pos.distance_to(b.pos) - a.radius - b.radius


## True when `b` is within `a`'s reach.
static func in_reach(a: BattleUnit, b: BattleUnit) -> bool:
	return gap(a, b) <= a.reach


## Targeting score of foe `e` for unit `u` (higher = better; Necropathy GDD §27):
## closeness + class preference + missing HP - overkill (damage in flight
## already covers its HP).
static func score(sim: BattleSim, u: BattleUnit, e: BattleUnit) -> float:
	var close := 1.0 - clampf(u.pos.distance_to(e.pos) / CombatData.TARGET_NORM_PX, 0.0, 1.0)  # 0..1.
	var pref := float((u.row.get("prefers", {}) as Dictionary).get(e.role, 0.0))  # 0..1.
	var finish := 1.0 - e.hp / e.max_hp  # 0..1.
	var doomed := 1.0 if e.hp + e.barrier - e.incoming <= 0.0 else 0.0  # Overkill reservation.
	return close * CombatData.W_DIST + pref * CombatData.W_ROLE + finish * CombatData.W_FINISH - doomed * CombatData.W_OVERKILL \
			+ Synergies.aim_bonus(sim, u, e)


## Points `u` at `t` now and commits it (Pack Hunt's prey, a dash's victim).
static func force_target(u: BattleUnit, t: BattleUnit) -> void:
	u.target = t
	u.target_hold = 0


## Picks or keeps `u`'s target. A committed unit (held < COMMIT_TICKS) keeps a
## live target; after that it switches only for a target scoring SWITCH_MARGIN better.
static func think(sim: BattleSim, u: BattleUnit) -> void:
	if u.target != null and not u.target.alive:
		u.target = null
	u.target_hold += 1
	if u.target != null and u.target_hold < CombatData.COMMIT_TICKS:
		return
	var best: BattleUnit = null  # Best-scoring foe (ties: lowest id).
	var best_s := -INF  # Its score.
	for e: BattleUnit in sim.units:
		if e.alive and e.side != u.side:
			var s := score(sim, u, e)
			if s > best_s:
				best_s = s
				best = e
	if best == null:
		return
	if u.target == null or (best != u.target and best_s > score(sim, u, u.target) + CombatData.SWITCH_MARGIN):
		u.target = best
	u.target_hold = 0  # Re-evaluated: committed for another COMMIT_TICKS.


## Moves `u` toward its target until the gap is APPROACH_* of its reach;
## sets `engaged` (in reach of its target this tick: anchored when bodies push).
static func steer(sim: BattleSim, u: BattleUnit) -> void:
	u.engaged = false
	var t := u.target  # Where it is going.
	if t == null or CombatResolver.stopped(sim, u):
		return
	var g := gap(u, t)  # Current gap (px).
	u.engaged = g <= u.reach
	var want := u.reach * (CombatData.APPROACH_MELEE if u.reach <= CombatData.MELEE_REACH_PX else CombatData.APPROACH_RANGED)  # Gap to stop at (px).
	if g <= want:
		u.facing = 1 if t.pos.x >= u.pos.x else -1
		return
	var step := minf(u.speed * CombatResolver.status_mult(sim, u, "move") * CombatData.DT, g - want)  # px this tick.
	var dir := (t.pos - u.pos).normalized()  # Toward the target.
	u.pos += dir * step
	if absf(dir.x) > 0.01:
		u.facing = 1 if dir.x > 0.0 else -1


## Casts `u`'s Rite when ready, else runs its basic action off cooldown:
## heal (row "heal"), ward (row "ward"), or attack its target in reach.
static func act(sim: BattleSim, u: BattleUnit) -> void:
	if u.cooldown > 0:
		u.cooldown -= 1
	if CombatResolver.stopped(sim, u):
		return
	if Rites.try_cast(sim, u):
		return
	if u.cooldown > 0:
		return
	var acted := false  # A basic action happened.
	if u.heal_amount > 0.0:
		var h := _heal_target(u, sim)  # Most wounded ally in reach.
		if h != null:
			CombatResolver.heal(sim, u, h, u.heal_amount)
			_face(u, h)
			acted = true
	if not acted and u.ward_amount > 0.0:
		var w := _ward_target(u, sim)  # Most threatened ally in reach.
		if w != null:
			CombatResolver.ward(sim, u, w, u.ward_amount)
			_face(u, w)
			acted = true
	if not acted and u.target != null and u.target.alive and in_reach(u, u.target):
		_attack(sim, u, u.target)
		acted = true
	if acted:
		var iv := maxf(u.interval * CombatResolver.status_mult(sim, u, "attack") * u.syn_rate, CombatData.MIN_INTERVAL_S)  # Interval now (s).
		u.cooldown = maxi(1, roundi(iv * float(CombatData.TICK_RATE)))
		u.act_tick = sim.tick
		Rites.charge(u, CombatData.RITE_ON_ATTACK)


## The basic attack of `u` on `t` by its row "attack" style.
static func _attack(sim: BattleSim, u: BattleUnit, t: BattleUnit) -> void:
	_face(u, t)
	match String(u.row.get("attack", "melee")):
		"shot":
			sim.fire(u, t, u.damage, 0.0)
		"blast":
			sim.fire(u, t, u.damage, float(u.row.get("splash", 1.0)) * BoardData.TILE_PX)
		_:
			if sim.record_events:
				sim.emit({"type": "melee", "src": u.id, "dst": t.id})
			CombatResolver.damage(sim, u, t, u.damage)
	if u.kit != null:
		u.kit.on_attack(sim, u, t)


## Turns `u` toward `t` (view facing only).
static func _face(u: BattleUnit, t: BattleUnit) -> void:
	if t.pos.x != u.pos.x:
		u.facing = 1 if t.pos.x > u.pos.x else -1


## The ally in `u`'s reach missing the largest HP fraction, if it misses at
## least HEAL_MIN_MISSING of a heal (null = nobody to heal).
static func _heal_target(u: BattleUnit, sim: BattleSim) -> BattleUnit:
	var best: BattleUnit = null  # Chosen ally.
	var best_s := 0.0  # Its missing HP fraction.
	for a: BattleUnit in sim.units:
		if not a.alive or a.side != u.side or not (a == u or in_reach(u, a)):
			continue
		if a.max_hp - a.hp < u.heal_amount * CombatData.HEAL_MIN_MISSING:
			continue
		var s := 1.0 - a.hp / a.max_hp
		if s > best_s:
			best_s = s
			best = a
	return best


## The threatened ally in `u`'s reach (hit within WARD_HIT_WINDOW, or a
## fighting frontline unit) whose barrier is under WARD_REFRESH of a ward,
## scored by missing barrier + missing HP + the frontline bonus (null = none).
static func _ward_target(u: BattleUnit, sim: BattleSim) -> BattleUnit:
	var best: BattleUnit = null  # Chosen ally.
	var best_s := -INF  # Its score.
	for a: BattleUnit in sim.units:
		if not a.alive or a.side != u.side or not (a == u or in_reach(u, a)):
			continue
		if a.barrier >= u.ward_amount * CombatData.WARD_REFRESH:
			continue
		var front := a.role == "frontline"  # Front-liners first.
		if sim.tick - a.hit_tick > CombatData.WARD_HIT_WINDOW and not (front and a.engaged):
			continue
		var s := (1.0 - a.barrier / u.ward_amount) + (1.0 - a.hp / a.max_hp) + (CombatData.WARD_W_FRONTLINE if front else 0.0)
		if s > best_s:
			best_s = s
			best = a
	return best
