## Sir Alaric, the Gravebreaker (the Desecrated Graveyard's boss; Necropathy
## boss_alaric.gd): between blows of his hammer he alternates
##   Hammerfall    — a gold circle (its real radius) on the densest knot of undead,
##                   then the hammer lands: damage and a stun. Phase 2 drops two
##                   circles, phase 3 three (the next on his target, then the deepest).
##   Divine Charge — a line through his lines toward the deepest undead, then he
##                   charges along it, striking and stunning everything he passes.
## Phases at kit_args "phases" (66% / 33%) also shorten his cooldown.
## kit_args: hammer_r_tiles, hammer_tele_s, hammer_mult, hammer_stun_s,
## hammer_count ([per phase]); the charge_* keys of BossKit.charge(); BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	match id:
		"hammerfall":
			return _hammerfall(sim, u)
		"charge":
			return charge(sim, u, deepest(sim, u))
	return false


## Hammerfall: one circle per phase entry of hammer_count.
func _hammerfall(sim: BattleSim, u: BattleUnit) -> bool:
	var a := u.kit_args  # Its numbers.
	var r := float(a.get("hammer_r_tiles", 1.5)) * BoardData.TILE_PX  # Circle radius (px).
	var counts: Array = a.get("hammer_count", [1])  # Circles per phase.
	var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Circles now.
	var picks: Array[BattleUnit] = []  # Where they land.
	for t: BattleUnit in [densest(sim, u, r), u.target, deepest(sim, u)]:
		if t != null and t.alive and not picks.has(t) and picks.size() < n:
			picks.append(t)
	if picks.is_empty():
		return false
	var tele := float(a.get("hammer_tele_s", 1.2))  # Wind-up (s).
	windup(sim, u, tele, 1)
	for t: BattleUnit in picks:
		var at := t.pos  # Fixed landing point.
		circle(sim, u, at, r, tele, func() -> void:
			pose(sim, u, 3, 0.5)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "holy_impact", "pos": at, "size": r * 2.2})
				sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
			for e: BattleUnit in in_circle(sim, u, at, r):
				CombatResolver.damage(sim, u, e, u.damage * float(a.get("hammer_mult", 1.0)), true)
				CombatResolver.apply_status(sim, u, e, "stun", float(a.get("hammer_stun_s", 0.0))))
	return true
