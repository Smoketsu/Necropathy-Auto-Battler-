## Deep Freeze (Frost Wraith Rite; Necropathy's chill -> freeze): a burst of
## frost on its target. Every foe within radius_tiles takes damage_mult; a foe
## already chilled (its bolts chill on every hit) or frozen freezes solid, the
## rest are chilled. rite_args: radius_tiles (tiles), damage_mult, chill_s (s),
## freeze_s (s; halved on bosses).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var t := u.target  # Centre of the burst.
	if t == null or not t.alive or not UnitAI.in_reach(u, t):
		return false
	var r := float(args.get("radius_tiles", 2.0)) * BoardData.TILE_PX  # Radius (px).
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "frost_nova", "pos": t.pos, "size": r * 2.0})
		sim.emit({"type": "impact", "src": u.id, "pos": t.pos, "splash": r, "rite": true})
	for e: BattleUnit in BossKit.in_circle(sim, u, t.pos, r):
		var cold := CombatResolver.has_status(sim, e, "chill") or CombatResolver.has_status(sim, e, "freeze")  # Freezes now.
		CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 1.0)), true)
		if cold:
			CombatResolver.apply_status(sim, u, e, "freeze", float(args.get("freeze_s", 2.0)))
		else:
			CombatResolver.apply_status(sim, u, e, "chill", float(args.get("chill_s", 3.0)))
	return true
