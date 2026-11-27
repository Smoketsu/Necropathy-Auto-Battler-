## Stomp (Corpse Abomination Rite; Necropathy's stomp): a ground slam that hits
## every foe within radius_tiles of the Abomination and staggers them (the mark
## Flesh Rampart and Killing Field read). rite_args: radius_tiles (tiles),
## damage_mult, stagger_s (s; halved on bosses).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var r := float(args.get("radius_tiles", 2.0)) * BoardData.TILE_PX  # Radius (px).
	var foes := BossKit.in_circle(sim, u, u.pos, r)  # Bodies under the slam.
	if foes.is_empty():
		return false
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "golem_slam", "pos": u.pos, "size": r * 2.0})
		sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
	for e: BattleUnit in foes:
		CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 1.0)), true)
		CombatResolver.apply_status(sim, u, e, "stagger", float(args.get("stagger_s", 2.0)))
	return true
