## Frost Cleave (Draugr Thane Rite; Necropathy DraugrThaneBehavior "frost_axe":
## the frost-axe sweeps a sector before it, chilling everything in it): with a
## foe within r_tiles, the thane raises the axe: a violet cone toward that foe
## (half-angle half_deg, radius r_tiles) for telegraph_s, then every foe inside
## takes damage_mult x its damage and a chill (chill_s); with freeze_s > 0 (the
## Barrow King, Cold Iron) they are frozen solid as well.
## rite_args: r_tiles (tiles), half_deg (deg), telegraph_s (s), damage_mult,
## chill_s (s), freeze_s (s; 0 = none; halved on bosses).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var t := u.target  # The foe before it.
	var r := float(args.get("r_tiles", 1.6)) * BoardData.TILE_PX  # Sector radius (px).
	if t == null or not t.alive or t.pos.distance_to(u.pos) > r + t.radius + u.radius:
		return false
	var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Sweep direction.
	var half := deg_to_rad(float(args.get("half_deg", 60.0)))  # Half-angle (rad).
	var wait := float(args.get("telegraph_s", 0.45))  # Axe raised (s).
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": u.id, "shape": "cone", "pos": u.pos, "to": u.pos + dir * r, "r": r, "half": half,
				"ticks": BossKit.ticks(wait), "friendly": true})
	sim.later(wait, func() -> void:
		if not u.alive:
			return
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "frost_nova", "pos": u.pos + dir * r * 0.5, "size": r * 1.6})
		for e: BattleUnit in BossKit.in_cone(sim, u, dir, r, half):
			CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 1.0)), true)
			CombatResolver.apply_status(sim, u, e, "chill", float(args.get("chill_s", 2.0)))
			if float(args.get("freeze_s", 0.0)) > 0.0:
				CombatResolver.apply_status(sim, u, e, "freeze", float(args["freeze_s"])))
	return true
