## Seraph Dive (Fallen Seraph Rite; Necropathy SeraphBehavior "dive": she dives
## onto the densest pack in reach and leaves a ring of cutting feathers): she
## dives beside the foe within range_tiles with the most foes around it; every
## foe within r_tiles takes damage_mult x her damage and bleeds (bleed_mult x
## her damage per second for bleed_s).
## rite_args: range_tiles, r_tiles (tiles), damage_mult, bleed_mult, bleed_s (s).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var r := float(args.get("r_tiles", 2.0)) * BoardData.TILE_PX  # Feather ring radius (px).
	var best: BattleUnit = null  # Heart of the pack.
	var best_n := 0  # Foes around it.
	for e: BattleUnit in sim.foes_near(u.side, u.pos, float(args.get("range_tiles", 8.0)) * BoardData.TILE_PX):
		var n := sim.foes_near(u.side, e.pos, r).size()
		if n > best_n:
			best_n = n
			best = e
	if best == null:
		return false
	var from := u.pos  # Take-off.
	var dir := (best.pos - u.pos).normalized() if best.pos != u.pos else Vector2(float(u.facing), 0.0)  # Dive direction.
	u.pos = (best.pos - dir * (best.radius + u.radius)).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
	if sim.record_events:
		sim.emit({"type": "dash", "src": u.id, "from": from, "to": u.pos})
		sim.emit({"type": "fx", "src": u.id, "id": "seraph_dive", "pos": u.pos, "size": r * 2.4})
		sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
	for e: BattleUnit in BossKit.in_circle(sim, u, u.pos, r):
		CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 2.0)), true)
		CombatResolver.bleed(sim, u, e, u.damage * float(args.get("bleed_mult", 0.4)), float(args.get("bleed_s", 4.0)))
	return true
