## Soul Nova (Undead Mage Rite): a burst of soulfire on its target that hits
## every foe around it. rite_args: radius_tiles (tiles), damage_mult.
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var t := u.target  # Its current target: the centre of the nova.
	if t == null or not t.alive or not UnitAI.in_reach(u, t):
		return false
	var r := float(args.get("radius_tiles", 1.0)) * BoardData.TILE_PX  # Radius (px).
	if sim.record_events:
		sim.emit({"type": "impact", "src": u.id, "pos": t.pos, "splash": r, "rite": true})
	for e: BattleUnit in sim.foes_near(u.side, t.pos, r):
		CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 1.0)), true)
	return true
