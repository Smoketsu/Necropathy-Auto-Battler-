## Phalanx Thrust (Myrmidon Shade Rite; Necropathy MyrmidonBehavior "shieldwall":
## the wall locks shields and the spear runs through the foe behind): with its
## target in reach, the Myrmidon thrusts: the target takes damage_mult, and up to
## pierce_n foes standing within pierce_tiles behind it on the same line take
## pierce_frac of that (and a chill of grip_s when grip_s > 0: the grip of
## Tartarus). Then the wall locks: it and every allied frontline unit within
## wall_tiles raise their shields (status "shieldwall") for wall_s.
## rite_args: damage_mult, pierce_n (count), pierce_tiles (tiles), pierce_frac
## (0..1), grip_s (s, 0 = none), wall_tiles (tiles), wall_s (s).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var t := u.target  # The foe on its spear.
	if t == null or not t.alive or not UnitAI.in_reach(u, t):
		return false
	var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Thrust direction.
	var end := t.pos + dir * float(args.get("pierce_tiles", 1.2)) * BoardData.TILE_PX  # Where the spear stops (px).
	var dmg := u.damage * float(args.get("damage_mult", 1.8))  # The thrust.
	if sim.record_events:
		sim.emit({"type": "draw", "src": u.id, "from": u.pos, "to": end})
	var left := int(args.get("pierce_n", 1))  # Foes behind it still to run through.
	for e: BattleUnit in BossKit.in_line(sim, u, t.pos, end, 6.0):
		if e == t or left <= 0:
			continue
		left -= 1
		CombatResolver.damage(sim, u, e, dmg * float(args.get("pierce_frac", 0.6)))
		if float(args.get("grip_s", 0.0)) > 0.0:
			CombatResolver.apply_status(sim, u, e, "chill", float(args["grip_s"]))
	CombatResolver.damage(sim, u, t, dmg)
	if float(args.get("grip_s", 0.0)) > 0.0:
		CombatResolver.apply_status(sim, u, t, "chill", float(args["grip_s"]))
	for o: BattleUnit in sim.allies_near(u.side, u.pos, float(args.get("wall_tiles", 2.0)) * BoardData.TILE_PX):
		if o == u or o.role == "frontline":
			CombatResolver.apply_status(sim, u, o, "shieldwall", float(args.get("wall_s", 2.5)))
	return true
