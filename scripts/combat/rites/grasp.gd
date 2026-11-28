## Grasp (Spawn of the Deep Rite; Necropathy DeepSpawnBehavior "seize foes and
## hold them fast"): its tentacles seize up to `grasp_n` foes within
## reach_tiles (its target first, then the nearest; never a boss for the hold):
## each is held (stunned) for hold_s and squeezed, a bleed totalling
## damage_mult x its damage over the hold. With sweep_tiles > 0 (the Leviathan)
## the tentacles also sweep the ground round it: x sweep_mult and a stagger on
## every foe within sweep_tiles.
## rite_args: grasp_n (count), reach_tiles (tiles), hold_s (s), damage_mult;
## sweep_tiles (tiles, 0 = none), sweep_mult, stagger_s (s).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var reach := float(args.get("reach_tiles", 1.6)) * BoardData.TILE_PX  # Tentacle reach (px, edge to edge).
	var picks: Array[BattleUnit] = []  # Seized foes.
	if u.target != null and u.target.alive and u.pos.distance_to(u.target.pos) <= reach + u.radius + u.target.radius:
		picks.append(u.target)
	var near := sim.foes_near(u.side, u.pos, reach + u.radius + CombatData.BODY_QUERY_PX * 0.5)  # Candidates, by id.
	near.sort_custom(func(x: BattleUnit, y: BattleUnit) -> bool:
		return x.pos.distance_to(u.pos) < y.pos.distance_to(u.pos) or (x.pos.distance_to(u.pos) == y.pos.distance_to(u.pos) and x.id < y.id))
	for e: BattleUnit in near:
		if picks.size() >= int(args.get("grasp_n", 1)):
			break
		if not picks.has(e) and e.pos.distance_to(u.pos) <= reach + u.radius + e.radius:
			picks.append(e)
	if picks.is_empty():
		return false
	var hold := float(args.get("hold_s", 2.0))  # Hold (s).
	for e: BattleUnit in picks:
		if sim.record_events:
			sim.emit({"type": "dash", "src": u.id, "from": u.pos, "to": e.pos})
			sim.emit({"type": "fx", "src": u.id, "id": "drowned_tendrils", "pos": e.pos, "size": e.radius * 4.0})
		CombatResolver.apply_status(sim, u, e, "stun", hold)
		CombatResolver.bleed(sim, u, e, u.damage * float(args.get("damage_mult", 1.5)) / hold, hold)
	var sweep := float(args.get("sweep_tiles", 0.0)) * BoardData.TILE_PX  # Sweep radius (px).
	if sweep > 0.0:
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "tide_splash", "pos": u.pos, "size": sweep * 2.0})
			sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": sweep, "rite": true})
		for e: BattleUnit in BossKit.in_circle(sim, u, u.pos, sweep):
			CombatResolver.damage(sim, u, e, u.damage * float(args.get("sweep_mult", 2.0)), true)
			CombatResolver.apply_status(sim, u, e, "stagger", float(args.get("stagger_s", 1.5)))
	return true
