## Emitter (the Harvester's Reap Emitter; Necropathy ReapEmitterKit /
## Gravewatch concord/saucer on a structure: "it lifts the posts round it"): a
## still pylon that turns its tractor beam on the undead deepest in their lines
## every every_s seconds (the first after first_s): the beam shows for tele_s
## (Abduction.beam()), then the unit is lifted out of the fight for lift_s
## (CombatResolver.lift(), the one lift path). While any emitter stands the
## Harvester takes only a share of every hit (his kit reads it). trait_args:
## first_s, every_s, tele_s, lift_s (s); hover_px, swoop_px (px), saucer (the
## flat sprite of the beam's source). u.vars: "beam_next" (tick of the next beam).
extends EnemyTrait

## Abduction's shared picks and beam look.
const Abduction: GDScript = preload("res://scripts/enemies/rules/abduction.gd")


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["beam_next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("first_s", 2.5)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick < int(u.vars["beam_next"]):
		return
	u.vars["beam_next"] = sim.tick + BossKit.ticks(float(u.kit_args.get("every_s", 7.0)))
	var picks: Array[BattleUnit] = Abduction.back_row(sim, 1)
	if picks.is_empty():
		return
	var v := picks[0]  # Its victim.
	var tele := float(u.kit_args.get("tele_s", 1.4))  # Beam warning (s).
	Abduction.beam(sim, v, tele, u.kit_args)
	sim.later(tele, func() -> void:
		if u.alive and v.alive and v.side != u.side:
			CombatResolver.lift(sim, u, v, float(u.kit_args.get("lift_s", 5.0))))
