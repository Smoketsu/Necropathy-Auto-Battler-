## Hook (the Grappler's grappling hook; Necropathy grappler): every every_s
## (the first after first_s) it throws its hook over the front at the undead
## deepest in their lines (the hook flies flight_s), then drags that unit to
## its feet: mult x its damage and a stun_s stun. pull() is shared with the
## Bog Mother's drag and the Chiropteran King's carry-off.
## trait_args: first_s, every_s, flight_s, stun_s (s); mult; sprite (the thrown
## flat sprite, SpriteData.FLAT_SIZES key).
## u.vars: "hook_next" (tick of the next throw).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["hook_next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 3.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick < int(u.vars["hook_next"]) or CombatResolver.stopped(sim, u):
		return
	var v := BossKit.deepest(sim, u)  # Its catch.
	if v == null:
		return
	var a := u.kit_args  # Its numbers.
	u.vars["hook_next"] = sim.tick + BossKit.ticks(float(a.get("every_s", 8.0)))
	pull(sim, u, v, float(a.get("flight_s", 0.6)), u.damage * float(a.get("mult", 1.0)), float(a.get("stun_s", 1.0)), String(a.get("sprite", "")))


## Throws `sprite` from `u` at `v` (flight `flight` s), then, if both live,
## drags `v` to `u`'s side, deals `dmg` and stuns it `stun_s` s.
static func pull(sim: BattleSim, u: BattleUnit, v: BattleUnit, flight: float, dmg: float, stun_s: float, sprite: String) -> void:
	if sim.record_events:
		sim.emit({"type": "lob", "src": u.id, "from": u.pos, "to": v.pos, "ticks": BossKit.ticks(flight), "sprite": sprite})
	sim.later(flight, func() -> void:
		if not u.alive or not v.alive:
			return
		var from := v.pos  # Where it was caught.
		var dir := (from - u.pos).normalized() if from != u.pos else Vector2(float(u.facing), 0.0)  # u -> v.
		v.pos = (u.pos + dir * (u.radius + v.radius + 2.0)).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
		if sim.record_events:
			sim.emit({"type": "dash", "src": u.id, "from": from, "to": v.pos})
		CombatResolver.damage(sim, u, v, dmg, true)
		CombatResolver.apply_status(sim, u, v, "stun", stun_s))
