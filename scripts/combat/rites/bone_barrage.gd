## Bone Barrage (Corpse Catapult Rite; Necropathy's led, arcing boulder with a
## landing telegraph): it picks the foe in reach with the most foes packed around
## it (staggered ones count double under Killing Field), marks the landing circle
## (its REAL radius) on the ground where that foe stands now, lobs a boulder, and
## after flight_s everything still inside takes damage_mult.
## rite_args: radius_tiles (tiles), damage_mult, flight_s (s).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var r := float(args.get("radius_tiles", 1.5)) * BoardData.TILE_PX  # Landing radius (px).
	var kf := Synergies.on(sim, "killing_field")  # Staggered foes count double.
	var best: BattleUnit = null  # Aim.
	var best_n := 0.0  # Its pack weight.
	for e: BattleUnit in sim.units:
		if not e.alive or e.side == u.side or not UnitAI.in_reach(u, e):
			continue
		var n := 0.0  # Weight of the pack around e.
		for o: BattleUnit in sim.foes_near(u.side, e.pos, r):
			n += 2.0 if kf and CombatResolver.has_status(sim, o, "stagger") else 1.0
		if n > best_n:
			best_n = n
			best = e
	if best == null:
		return false
	var at := best.pos  # Landing point (fixed: foes can step out).
	var flight := float(args.get("flight_s", 1.0))  # Seconds aloft.
	var dmg := u.damage * float(args.get("damage_mult", 1.0))  # Damage on landing.
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": u.id, "shape": "circle", "pos": at, "r": r, "ticks": BossKit.ticks(flight), "friendly": true})
		sim.emit({"type": "lob", "src": u.id, "from": u.pos, "to": at, "ticks": BossKit.ticks(flight), "sprite": String(u.row.get("shot", ""))})
	sim.later(flight, func() -> void:
		if sim.record_events:
			sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
		for e: BattleUnit in BossKit.in_circle(sim, u, at, r):
			CombatResolver.damage(sim, u, e, dmg, true))
	return true
