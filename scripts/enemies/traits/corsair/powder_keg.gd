## Powder Keg (the Powder Runner; Gravewatch / Necropathy powder_runner): once a
## foe is in reach the fuse is lit (the blast circle shows at its real size for
## fuse_s, the runner stops), then the keg bursts: every foe inside takes mult x
## its damage, every other enemy inside ally_mult of that, and the runner dies.
## Shot down before that, the keg bursts where it falls.
## trait_args: fuse_s (s), r_tiles (tiles), mult, ally_mult (0..1).
## u.vars: "lit" (tick it bursts, 0 = not lit), "blown" (true once burst).
extends EnemyTrait


func setup(_sim: BattleSim, u: BattleUnit) -> void:
	u.vars["lit"] = 0
	u.vars["blown"] = false


func step(sim: BattleSim, u: BattleUnit) -> void:
	var lit := int(u.vars["lit"])  # Burst tick (0 = not lit).
	if lit == 0:
		if u.target != null and u.target.alive and UnitAI.in_reach(u, u.target):
			var fuse := float(u.kit_args.get("fuse_s", 0.9))  # s.
			u.vars["lit"] = sim.tick + BossKit.ticks(fuse)
			CombatResolver.apply_status(sim, u, u, "windup", fuse)
			if sim.record_events:
				sim.emit({"type": "telegraph", "src": u.id, "shape": "circle", "pos": u.pos, "r": _r(u), "ticks": BossKit.ticks(fuse)})
	elif sim.tick >= lit:
		burst(sim, u)
		CombatResolver.kill(sim, u, null)


func on_death(sim: BattleSim, u: BattleUnit) -> void:
	burst(sim, u)


## The blast (once).
func burst(sim: BattleSim, u: BattleUnit) -> void:
	if bool(u.vars["blown"]):
		return
	u.vars["blown"] = true
	var r := _r(u)  # Blast radius (px).
	var dmg := u.damage * float(u.kit_args.get("mult", 3.0))  # To foes.
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "corpse_explosion", "pos": u.pos, "size": r * 2.4})
		sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
	for e: BattleUnit in BossKit.in_circle(sim, u, u.pos, r):
		CombatResolver.damage(sim, u, e, dmg, true)
	for o: BattleUnit in sim.allies_near(u.side, u.pos, r):
		if o != u:
			CombatResolver.damage(sim, u, o, dmg * float(u.kit_args.get("ally_mult", 0.5)), true)


## Blast radius of `u` (px).
static func _r(u: BattleUnit) -> float:
	return float(u.kit_args.get("r_tiles", 1.8)) * BoardData.TILE_PX
