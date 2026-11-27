## Dash Strike (Grave Rogue Rite; Necropathy's dash strike and bleed): the Rogue
## dashes to the best-scoring foe within range_tiles (its back-line preference,
## Cold Blood / Death from Above aims), strikes it for damage_mult and leaves it
## bleeding. rite_args: range_tiles (tiles), damage_mult, bleed_dps (HP/s, x the
## unit's damage multiplier), bleed_s (s).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var best: BattleUnit = null  # Victim.
	var best_s := -INF  # Its score.
	for e: BattleUnit in sim.foes_near(u.side, u.pos, float(args.get("range_tiles", 6.0)) * BoardData.TILE_PX):
		var s := UnitAI.score(sim, u, e)
		if s > best_s:
			best_s = s
			best = e
	if best == null:
		return false
	var from := u.pos  # Dash start.
	var dir := (best.pos - u.pos).normalized() if best.pos != u.pos else Vector2(float(u.facing), 0.0)  # Toward it.
	u.pos = (best.pos - dir * (best.radius + u.radius + 2.0)).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
	u.facing = 1 if dir.x >= 0.0 else -1
	UnitAI.force_target(u, best)
	if sim.record_events:
		sim.emit({"type": "dash", "src": u.id, "from": from, "to": u.pos})
		sim.emit({"type": "melee", "src": u.id, "dst": best.id})
	CombatResolver.damage(sim, u, best, u.damage * float(args.get("damage_mult", 1.0)))
	CombatResolver.bleed(sim, u, best, float(args.get("bleed_dps", 0.0)) * u.damage / float(u.row["damage"]), float(args.get("bleed_s", 0.0)))
	return true
