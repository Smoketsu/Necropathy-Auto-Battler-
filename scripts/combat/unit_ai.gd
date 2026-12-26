## UnitAI: what one unit does each tick, for both armies (GDD §5.1; written
## fresh in the spirit of Necropathy's scripts/horde/summoned_unit.gd):
##   think()  targeting: Necropathy's scoring (closeness, the row's class
##            preferences, finishing the wounded, minus overkill already in
##            flight), a foe in reach first, the role's aggro and the counter
##            table, with target commitment (COMMIT_TICKS, SWITCH_MARGIN).
##   steer()  movement: walk at the target until the gap is a fraction of the
##            reach, then stand (melee closes in, ranged keep their range).
##            Everyone always advances on a foe ("enemies always advance").
##   act()    the Rite when the meter is full, else the basic action when
##            the cooldown allows: heal the most wounded ally, ward the most
##            threatened one, or attack the target: a wind-up first (the unit
##            stands still), then the melee hit, shot or blast. A stun or a lost
##            target breaks the wind-up and no blow lands (DECISIONS K1).
##   leap()   once, early: a melee skirmisher placed behind the front row vaults
##            to the enemy back line (DECISIONS K4).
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
			+ (CombatData.W_REACH if in_reach(u, e) else 0.0) + CombatData.W_COUNTER * float(CombatResolver.counter(u, e)) \
			+ float(RoleData.ROLES[e.role]["aggro"]) + Synergies.aim_bonus(sim, u, e)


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
	if u.windup_until > 0:  # Planted for the blow.
		u.engaged = true
		return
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
	Rites.charge(u, float(RoleData.ROLES[u.role]["rite_s"]) * CombatData.DT)
	if CombatResolver.stopped(sim, u):
		cancel_windup(sim, u)  # The blow is lost; its cooldown is not given back.
		return
	if u.windup_until > 0:
		if u.swing == null or not u.swing.alive or u.swing.side == u.side:
			cancel_windup(sim, u)
			u.cooldown = 0  # Its victim is gone: it may swing at another at once.
		elif sim.tick < u.windup_until:
			return
		else:
			_land(sim, u)
			return
	if Rites.try_cast(sim, u):
		return
	if u.cooldown > 0:
		return
	var iv := maxf(u.interval * CombatResolver.status_mult(sim, u, "attack") * u.syn_rate, CombatData.MIN_INTERVAL_S)  # Interval now (s).
	var acted := false  # A heal or ward happened.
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
	if acted:
		u.cooldown = maxi(1, roundi(iv * float(CombatData.TICK_RATE)))
		_acted(sim, u)
	elif u.target != null and u.target.alive and in_reach(u, u.target):
		_wind_up(sim, u, u.target, iv)


## A basic action of `u` just took effect: its tick (for the view) and Rite charge.
static func _acted(sim: BattleSim, u: BattleUnit) -> void:
	u.act_tick = sim.tick
	Rites.charge(u, float(RoleData.ROLES[u.role]["rite_hit"]))


## `u` starts its basic attack on `t` at interval `iv` (s): it plants its feet
## and the blow lands WINDUP_FRAC of the interval later (_land()). The cooldown
## runs from here, so the wind-up never slows the attack rate.
static func _wind_up(sim: BattleSim, u: BattleUnit, t: BattleUnit, iv: float) -> void:
	if u.focus_id != t.id:  # Focus: blows in a row on one target come faster (ranged).
		u.focus_id = t.id
		u.focus = 0
	iv = maxf(iv / (1.0 + float(RoleData.ROLES[u.role]["focus"]) * float(u.focus)), CombatData.MIN_INTERVAL_S)
	var n := clampi(roundi(iv * CombatData.WINDUP_FRAC * float(CombatData.TICK_RATE)), CombatData.WINDUP_MIN_TICKS, CombatData.WINDUP_MAX_TICKS)  # Ticks to contact.
	u.cooldown = maxi(n + 1, roundi(iv * float(CombatData.TICK_RATE)))
	u.windup_until = sim.tick + n
	u.swing = t
	_face(u, t)
	if sim.record_events:
		sim.emit({"type": "windup", "src": u.id, "dst": t.id, "ticks": n, "style": String(u.row.get("attack", "melee"))})


## The wind-up of `u` is over: its blow lands on the foe it was aimed at.
static func _land(sim: BattleSim, u: BattleUnit) -> void:
	var t := u.swing  # Its victim.
	u.windup_until = 0
	u.swing = null
	u.focus = mini(u.focus + 1, RoleData.FOCUS_MAX)
	_attack(sim, u, t)
	_acted(sim, u)


## Breaks `u`'s wind-up, if any: no blow lands.
static func cancel_windup(sim: BattleSim, u: BattleUnit) -> void:
	if u.windup_until <= 0:
		return
	u.windup_until = 0
	u.swing = null
	if sim.record_events:
		sim.emit({"type": "windup_cancel", "src": u.id})


## At RoleData.LEAP_TICK (BattleSim.step()): every melee skirmisher placed behind
## the front row vaults over the lines to the deepest foe near its own lane and
## fights there. Enemy fodder, minibosses and bosses never leap; a unit spawned
## mid-fight (no cell) does not either.
static func leap(sim: BattleSim, u: BattleUnit) -> void:
	if u.role != "skirmisher" or u.cell.y < 1 or String(u.row.get("attack", "melee")) != "melee" \
			or String(u.row.get("rank", "elite")) != "elite" or CombatResolver.stopped(sim, u):
		return
	var prey: BattleUnit = null  # Where it lands.
	var best := -INF  # Its score: depth less the way off the lane (px).
	for e: BattleUnit in sim.units:
		if e.alive and e.side != u.side:
			var s := absf(e.pos.x - u.pos.x) - RoleData.LEAP_LANE_WEIGHT * absf(e.pos.y - u.pos.y)
			if s > best:
				best = s
				prey = e
	if prey == null:
		return
	var from := u.pos  # Take-off.
	var past := 1.0 if prey.pos.x >= u.pos.x else -1.0  # It lands behind its prey.
	var to := (prey.pos + Vector2(past * (prey.radius + u.radius), 0.0)).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # Landing spot.
	var n := BossKit.ticks(RoleData.LEAP_S)  # Ticks in the air.
	cancel_windup(sim, u)
	force_target(u, prey)
	CombatResolver.apply_status(sim, u, u, "windup", RoleData.LEAP_S + CombatData.DT)
	if sim.record_events:
		sim.emit({"type": "leap", "src": u.id, "from": from, "to": to, "ticks": n})
	for i in range(1, n + 1):
		sim.later(float(i) * CombatData.DT, func() -> void:
			if u.alive:
				u.pos = from.lerp(to, float(i) / float(n))
				if i == n and u.side == BattleUnit.UNDEAD and sim.boon.has("leap_stun"):  # Meteoric Dead (boon).
					for e: BattleUnit in BossKit.in_circle(sim, u, to, RoleData.BURST_TILES * BoardData.TILE_PX):
						CombatResolver.apply_status(sim, u, e, "stun", float(sim.boon["leap_stun"])))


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
