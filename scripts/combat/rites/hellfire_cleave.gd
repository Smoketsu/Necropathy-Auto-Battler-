## Hellfire Cleave (Archfiend Rite; Necropathy ArchfiendBehavior "hellfire": the
## long cleaver sweeps a whole rank aside): with its target in reach, the
## Archfiend raises the cleaver: an arc toward the target (radius r_tiles,
## arc_deg each side; 180 = a full circle, the Prince of Hell) telegraphed for
## telegraph_s, then every foe inside takes damage_mult; with weaken_s > 0 they
## also cower (status "weaken", the Prince's dread). rite_args: r_tiles (tiles),
## arc_deg (degrees each side), telegraph_s (s), damage_mult, weaken_s (s, 0 = none).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var t := u.target  # The foe in front of it.
	if t == null or not t.alive or not UnitAI.in_reach(u, t):
		return false
	var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Sweep direction.
	var r := float(args.get("r_tiles", 1.8)) * BoardData.TILE_PX  # Arc radius (px).
	var half := deg_to_rad(float(args.get("arc_deg", 70.0)))  # Half-angle (rad).
	var wait := float(args.get("telegraph_s", 0.4))  # Cleaver raised (s).
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": u.id, "shape": "cone", "pos": u.pos, "to": u.pos + dir * r, "r": r, "half": half,
				"ticks": BossKit.ticks(wait), "friendly": true})
	sim.later(wait, func() -> void:
		if not u.alive:
			return
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "vael_cleave", "pos": u.pos + dir * r * 0.5, "size": r * 1.6, "angle": dir.angle()})
		for e: BattleUnit in BossKit.in_cone(sim, u, dir, r, half):
			CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 1.8)), true)
			if float(args.get("weaken_s", 0.0)) > 0.0:
				CombatResolver.apply_status(sim, u, e, "weaken", float(args["weaken_s"])))
	return true
