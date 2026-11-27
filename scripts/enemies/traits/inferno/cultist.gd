## Cultist (the Inferno's Pit Cultist; Necropathy "opens new portals; priority
## target"): once per fight, chant_s seconds in, he tears a small portal open
## beside him: arrival marks for tele_s, then `squad` steps out (KitMoves.call_in(),
## at the wave's growth). Kill him first. trait_args: chant_s, tele_s (s),
## squad ([[kind, count], ...]), gap_px (px). u.vars: "rite_at" (tick of the chant).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["rite_at"] = sim.tick + BossKit.ticks(float(u.kit_args.get("chant_s", 6.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	if sim.tick != int(u.vars["rite_at"]) or CombatResolver.stopped(sim, u):
		return
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "abyssal_burst", "pos": u.pos, "size": 60.0})
	KitMoves.call_in(sim, u, u.kit_args.get("squad", []), float(u.kit_args.get("tele_s", 1.0)), float(u.kit_args.get("gap_px", 28.0)))
