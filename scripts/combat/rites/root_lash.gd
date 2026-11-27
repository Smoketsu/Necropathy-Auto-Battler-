## Root Lash (Ossuary Oak Rite; Necropathy OssuaryOakBehavior "root_lash": a
## slow tree of bone that roots in place and lashes everything around it with
## thorns): with at least `trigger` foes within r_tiles, it roots itself (a
## barrier of barrier_frac of its max HP: it holds the line) and lashes every
## foe within r_tiles for damage_mult x its damage. With root_s > 0 (the
## World-Root Warden) every foe the lash strikes is held by its roots (status
## "rooted" for root_s).
## rite_args: r_tiles (tiles), trigger (foes, >= 1), damage_mult, barrier_frac
## (0..1), root_s (s; 0 = none).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var r := float(args.get("r_tiles", 2.0)) * BoardData.TILE_PX  # Lash radius (px).
	var foes := BossKit.in_circle(sim, u, u.pos, r)  # In reach of the thorns.
	if foes.size() < int(args.get("trigger", 1)):
		return false
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "wild_bury", "pos": u.pos, "size": r * 2.0})
		sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
	var root := float(args.get("root_s", 0.0))  # Root on each struck foe (s).
	for e: BattleUnit in foes:
		CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 1.4)), true)
		if root > 0.0:
			CombatResolver.apply_status(sim, u, e, "rooted", root)
	CombatResolver.ward(sim, u, u, u.max_hp * float(args.get("barrier_frac", 0.0)))
	return true
