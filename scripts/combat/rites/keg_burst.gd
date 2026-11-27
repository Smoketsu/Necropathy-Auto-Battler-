## Keg Burst (Powder Wraith Rite; Necropathy PowderWraithBehavior "keg_burst":
## it marches into the densest pack, bursts, and reforms at the ring): it dashes
## to the foe within range_tiles with the most foes packed around it, its keg
## bursts there (every foe within r_tiles takes damage_mult x its damage), and
## it reforms at its own cell.
## rite_args: range_tiles (tiles), r_tiles (tiles), damage_mult.
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var r := float(args.get("r_tiles", 1.6)) * BoardData.TILE_PX  # Blast radius (px).
	var reach := float(args.get("range_tiles", 6.0)) * BoardData.TILE_PX  # Dash reach (px).
	var best: BattleUnit = null  # Heart of the pack.
	var best_n := 0  # Foes around it.
	for e: BattleUnit in sim.foes_near(u.side, u.pos, reach):
		var n := sim.foes_near(u.side, e.pos, r).size()
		if n > best_n:
			best_n = n
			best = e
	if best == null:
		return false
	var at := best.pos  # Burst point.
	var home := BattleSim.cell_pos(u.side, u.cell) if u.cell.x >= 0 else u.pos  # Where it reforms.
	if sim.record_events:
		sim.emit({"type": "dash", "src": u.id, "from": u.pos, "to": at})
		sim.emit({"type": "fx", "src": u.id, "id": "corpse_explosion", "pos": at, "size": r * 2.4})
		sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
	for e: BattleUnit in BossKit.in_circle(sim, u, at, r):
		CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 3.0)), true)
	u.pos = home.clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
	return true
