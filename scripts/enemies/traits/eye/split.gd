## Split (the Archive's Gibbering Mass; Necropathy "splits when killed"): when it
## dies, `n` lesser masses of `kind` heave out of the body, `gap_px` apart across
## the front, at its growth (its damage / its row's damage).
## trait_args: kind (EnemyData kind), n (count), gap_px (px).
extends EnemyTrait


func on_death(sim: BattleSim, u: BattleUnit) -> void:
	var n := int(u.kit_args.get("n", 2))  # Splits.
	var gap := float(u.kit_args.get("gap_px", 16.0))  # Spacing (px).
	var mult := u.damage / maxf(0.001, float(u.row["damage"]))  # Its growth.
	for i in n:
		sim.spawn(BattleUnit.ENEMY, String(u.kit_args.get("kind", "")), u.pos + Vector2(0.0, (float(i) - float(n - 1) * 0.5) * gap), mult)
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "spore_cloud", "pos": u.pos, "size": u.radius * 4.0})
