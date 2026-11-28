## Abduction (Act XIII, the Concord of Stars; GDD §5.2 "saucers lift your
## back-row units out of the fight for 6 s"; DECISIONS A13-1): every every_s
## seconds (the first after first_s) a saucer swoops over the undead deepest in
## their lines (the back row; `lifts` of them, `lifts_full` in waves 6-9, the rule
## at full strength): it flies in over the unit and its tractor beam shows for
## tele_s (a line at the unit's width from the saucer down to where it stands);
## then, if the unit still stands, it is lifted out of the fight for lift_s and
## comes back where it stood (CombatResolver.lift(), the one lift path: never a
## side's last unit on the ground, never a charmed one). Risen that crumble
## (expires) are not taken. A "rule" event names it.
## rule_args: first_s, every_s, tele_s, lift_s (s); lifts, lifts_full (count);
## saucer (the saucer's sprite), hover_px (px the saucer hovers above the unit),
## swoop_px (px it flies in from, up and behind the undead lines).
extends ActRule

## Tick of the next abduction.
var _next: int = 0
## Units taken per abduction this fight.
var _n: int = 1
## Undead lifted this fight (the autotest's line).
var lifted: int = 0
## Beams shown this fight (the autotest's line).
var beams: int = 0


func setup(_sim: BattleSim) -> void:
	_n = int(args.get("lifts_full", 2)) if full_strength() else int(args.get("lifts", 1))
	_next = BossKit.ticks(float(args.get("first_s", 5.0)))


func step(sim: BattleSim) -> void:
	if sim.tick != _next:
		return
	_next = sim.tick + BossKit.ticks(float(args.get("every_s", 11.0)))
	var tele := float(args.get("tele_s", 1.5))  # Beam warning (s).
	var first := true  # Announce once.
	for v: BattleUnit in back_row(sim, _n):
		beams += 1
		beam(sim, v, tele, args)
		if first and sim.record_events:
			sim.emit({"type": "rule", "src": -1, "text": "Abduction"})
		first = false
		sim.later(tele, func() -> void:
			if v.alive and v.side == BattleUnit.UNDEAD and CombatResolver.lift(sim, null, v, float(args.get("lift_s", 6.0))):
				lifted += 1)


## Up to `n` living undead deepest in their lines (furthest from the centre
## line; ties by id), skipping charmed, already lifted and crumbling ones.
static func back_row(sim: BattleSim, n: int) -> Array[BattleUnit]:
	var out: Array[BattleUnit] = []
	for u: BattleUnit in sim.units:
		if u.alive and u.side == BattleUnit.UNDEAD and u.expires == 0 and not u.vars.has("charm_home"):
			out.append(u)
	out.sort_custom(func(a: BattleUnit, b: BattleUnit) -> bool: return a.pos.x < b.pos.x or (a.pos.x == b.pos.x and a.id < b.id))
	return out.slice(0, n)


## The look of a saucer's tractor beam on `v` for `tele` s (view events only):
## the saucer flies in and the beam shows at the unit's width. `a` holds
## saucer, hover_px, swoop_px (the rule's or a kit's numbers).
static func beam(sim: BattleSim, v: BattleUnit, tele: float, a: Dictionary) -> void:
	if not sim.record_events:
		return
	var hover := v.pos + Vector2(0.0, -float(a.get("hover_px", 70.0)))  # Where the saucer hangs.
	var swoop := float(a.get("swoop_px", 150.0))  # Fly-in distance (px).
	var key := String(a.get("saucer", "concord/saucer"))  # The saucer's sprite.
	sim.emit({"type": "run", "src": -1, "from": hover + Vector2(-swoop, -swoop * 0.6), "to": hover, "ticks": BossKit.ticks(tele * 0.5), "sprite": key, "one": true})
	sim.emit({"type": "run", "src": -1, "from": hover, "to": hover, "ticks": BossKit.ticks(tele), "sprite": key, "one": true})  # It hangs while the beam shows.
	sim.emit({"type": "telegraph", "src": -1, "shape": "line", "pos": hover, "to": v.pos, "r": v.radius + 4.0, "ticks": BossKit.ticks(tele)})


func report() -> Dictionary:
	return {"abduction_beams": beams, "abducted": lifted}
