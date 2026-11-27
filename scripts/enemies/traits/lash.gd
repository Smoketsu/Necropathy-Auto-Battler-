## Lash (Sister of the Scourge; Necropathy BattleSisterKit "strikes the first two
## bodies in its line"): after each basic blow, the nearest other foe within
## reach_px behind the struck one (further along the lash) takes second_mult of it.
## trait_args: reach_px (px past the struck body), second_mult (0..1).
extends EnemyTrait


func on_attack(sim: BattleSim, u: BattleUnit, t: BattleUnit) -> void:
	var dir := (t.pos - u.pos).normalized()  # Lash direction.
	var best: BattleUnit = null  # Second body.
	var best_d := INF  # Its distance (px).
	for o: BattleUnit in sim.foes_near(u.side, t.pos, float(u.kit_args.get("reach_px", 40.0)) + t.radius):
		if o == t or (o.pos - t.pos).dot(dir) < 0.0:
			continue
		var d := o.pos.distance_to(t.pos)
		if d < best_d:
			best_d = d
			best = o
	if best != null:
		if sim.record_events:
			sim.emit({"type": "melee", "src": u.id, "dst": best.id})
		CombatResolver.damage(sim, u, best, u.damage * float(u.kit_args.get("second_mult", 1.0)))
