## Lunge (the Swashbuckler's rapier lunge; Gravewatch corsair/lunge): every
## every_s (the first after first_s), when its target is within reach_tiles, it
## draws back (a line telegraph at its real width) and runs through the line,
## striking every foe it passes: BossKit.charge() with the charge_* keys.
## trait_args: first_s, every_s (s), reach_tiles (tiles); BossKit.charge()'s
## charge_tele_s, charge_s, charge_len_tiles, charge_w_px, charge_mult, charge_stun_s.
## u.vars: "lunge_next" (tick of the next lunge).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["lunge_next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 3.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	var t := u.target  # Its prey.
	if sim.tick < int(u.vars["lunge_next"]) or t == null or not t.alive or CombatResolver.stopped(sim, u):
		return
	if u.pos.distance_to(t.pos) > float(u.kit_args.get("reach_tiles", 4.0)) * BoardData.TILE_PX:
		return
	if BossKit.charge(sim, u, t):
		u.vars["lunge_next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("every_s", 6.5)))
