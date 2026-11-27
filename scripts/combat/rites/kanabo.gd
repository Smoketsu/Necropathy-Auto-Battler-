## Kanabō Smash (Bound Oni Rite; Necropathy OniBehavior "kanabo": the iron club
## comes down in front of it, every foe in the circle is struck and STUNNED):
## with a foe in reach, the oni raises the club: a violet circle of radius_tiles
## on that foe's spot for telegraph_s, then every foe inside takes damage_mult
## and a stun_s stun. rite_args: radius_tiles (tiles), telegraph_s (s),
## damage_mult, stun_s (s; halved on bosses).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var t := u.target  # The foe in front of it.
	if t == null or not t.alive or not UnitAI.in_reach(u, t):
		return false
	var r := float(args.get("radius_tiles", 1.4)) * BoardData.TILE_PX  # Radius (px).
	var at := t.pos  # Fixed point.
	var wait := float(args.get("telegraph_s", 0.5))  # Club raised (s).
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": u.id, "shape": "circle", "pos": at, "r": r, "ticks": BossKit.ticks(wait), "friendly": true})
	sim.later(wait, func() -> void:
		if not u.alive:
			return
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "golem_slam", "pos": at, "size": r * 2.0})
			sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
		for e: BattleUnit in BossKit.in_circle(sim, u, at, r):
			CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 1.0)), true)
			CombatResolver.apply_status(sim, u, e, "stun", float(args.get("stun_s", 0.0))))
	return true
