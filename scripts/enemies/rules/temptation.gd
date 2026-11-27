## Temptation (Act IX, the Inferno; DECISIONS A9-1, picked from Necropathy's
## InfernoRules for GDD §5.2's open row): hell wants the souls the necromancer
## raised. Every every_s seconds (the first after first_s) the strongest undead
## (highest damage, ties by id) are blown a kiss by the enemy standing nearest to
## each: a line telegraphed for tele_s, then (if both still stand) the undead is
## charmed for charm_s and fights for hell (CombatResolver.charm(), the one charm
## path). `charms` victims a kiss (`charms_full` in waves 6-9, the rule at full
## strength); a unit already charmed is skipped. A "rule" event names it.
## rule_args: first_s, every_s, tele_s, charm_s (s); charms, charms_full (count).
extends ActRule

## Tick of the next kiss.
var _next: int = 0
## Victims per kiss this fight.
var _n: int = 1
## Undead charmed this fight (the autotest's line).
var charmed: int = 0


func setup(_sim: BattleSim) -> void:
	_n = int(args.get("charms_full", 2)) if full_strength() else int(args.get("charms", 1))
	_next = BossKit.ticks(float(args.get("first_s", 5.0)))


func step(sim: BattleSim) -> void:
	if sim.tick != _next:
		return
	_next = sim.tick + BossKit.ticks(float(args.get("every_s", 10.0)))
	var victims: Array[BattleUnit] = []  # Living, uncharmed undead.
	for u: BattleUnit in sim.units:
		if u.alive and u.side == BattleUnit.UNDEAD and not CombatResolver.has_status(sim, u, "charmed"):
			victims.append(u)
	victims.sort_custom(func(a: BattleUnit, b: BattleUnit) -> bool: return a.damage > b.damage or (a.damage == b.damage and a.id < b.id))
	var tele := float(args.get("tele_s", 1.0))  # Warning (s).
	var first := true  # Announce once.
	for v: BattleUnit in victims.slice(0, _n):
		var t := _tempter(sim, v)  # Who blows the kiss.
		if t == null:
			continue
		if sim.record_events:
			if first:
				sim.emit({"type": "rule", "src": t.id, "text": "Temptation"})
			sim.emit({"type": "telegraph", "src": t.id, "shape": "line", "pos": t.pos, "to": v.pos, "r": 4.0, "ticks": BossKit.ticks(tele)})
		first = false
		sim.later(tele, func() -> void:
			if t.alive and v.alive and t.side != v.side and CombatResolver.charm(sim, t, v, float(args.get("charm_s", 4.0))):
				charmed += 1
				if sim.record_events:
					sim.emit({"type": "fx", "src": t.id, "id": "shadow_blast", "pos": v.pos, "size": v.radius * 4.0}))


## The living enemy nearest to `v` (ties by id); null when none.
static func _tempter(sim: BattleSim, v: BattleUnit) -> BattleUnit:
	var best: BattleUnit = null
	var best_d := INF
	for e: BattleUnit in sim.units:
		if e.alive and e.side == BattleUnit.ENEMY:
			var d := e.pos.distance_to(v.pos)
			if d < best_d:
				best_d = d
				best = e
	return best


func report() -> Dictionary:
	return {"tempted": charmed}
