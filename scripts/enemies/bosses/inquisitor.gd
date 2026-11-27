## Covenant Inquisitor (the Desecrated Graveyard's miniboss): Condemn, a gold
## circle on the deepest undead, then holy fire: damage and a weaken.
## kit_args: condemn_r_tiles, condemn_tele_s, condemn_mult, condemn_weaken_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var t := deepest(sim, u)  # Its victim.
	if id != "condemn" or t == null:
		return false
	var a := u.kit_args  # Its numbers.
	var r := float(a.get("condemn_r_tiles", 1.5)) * BoardData.TILE_PX  # Radius (px).
	var at := t.pos  # Fixed point.
	var tele := float(a.get("condemn_tele_s", 1.2))  # Wind-up (s).
	windup(sim, u, tele, 1)
	circle(sim, u, at, r, tele, func() -> void:
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "holy_impact", "pos": at, "size": r * 2.2})
			sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
		for e: BattleUnit in in_circle(sim, u, at, r):
			CombatResolver.damage(sim, u, e, u.damage * float(a.get("condemn_mult", 1.0)), true)
			CombatResolver.apply_status(sim, u, e, "weaken", float(a.get("condemn_weaken_s", 3.0))))
	return true
