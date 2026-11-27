## Allure (Succubus Rite; Necropathy BoundSuccubusBehavior "allure": a kiss
## that turns a foe to fight beside the dead): the Succubus blows a kiss at the
## strongest foe within range_tiles that can be charmed (never a boss or
## miniboss; highest damage, ties by id): a pink line for telegraph_s, then it
## is charmed for charm_s (CombatResolver.charm(), the one charm path), and up
## to charm_targets - 1 more foes within spread_tiles of it too (the Lilim
## Matriarch). rite_args: range_tiles (tiles), telegraph_s, charm_s (s),
## charm_targets (count), spread_tiles (tiles).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var picks := _charmable(sim, u, u.pos, float(args.get("range_tiles", 4.5)) * BoardData.TILE_PX)  # Strongest first.
	if picks.is_empty():
		return false
	var first: BattleUnit = picks[0]
	var group: Array[BattleUnit] = [first]  # Who the kiss turns.
	for e: BattleUnit in _charmable(sim, u, first.pos, float(args.get("spread_tiles", 2.0)) * BoardData.TILE_PX):
		if group.size() >= int(args.get("charm_targets", 1)):
			break
		if e != first:
			group.append(e)
	var wait := float(args.get("telegraph_s", 0.5))  # The kiss in the air (s).
	for e: BattleUnit in group:
		if sim.record_events:
			sim.emit({"type": "telegraph", "src": u.id, "shape": "line", "pos": u.pos, "to": e.pos, "r": 4.0, "ticks": BossKit.ticks(wait), "friendly": true})
		sim.later(wait, func() -> void:
			if u.alive and e.alive and e.side != u.side and CombatResolver.charm(sim, u, e, float(args.get("charm_s", 3.0))) and sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "shadow_blast", "pos": e.pos, "size": e.radius * 4.0}))
	return true


## Living foes of `u` within `r` px of `at` that a charm can turn, strongest
## (highest damage) first, ties by id.
static func _charmable(sim: BattleSim, u: BattleUnit, at: Vector2, r: float) -> Array[BattleUnit]:
	var out: Array[BattleUnit] = []
	for e: BattleUnit in sim.foes_near(u.side, at, r):
		if not String(e.row.get("rank", "")) in ["boss", "miniboss"] and not CombatResolver.has_status(sim, e, "charmed"):
			out.append(e)
	out.sort_custom(func(a: BattleUnit, b: BattleUnit) -> bool: return a.damage > b.damage or (a.damage == b.damage and a.id < b.id))
	return out
