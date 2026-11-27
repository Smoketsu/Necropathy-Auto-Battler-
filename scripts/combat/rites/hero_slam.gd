## Hero's Slam (Fallen Hero Rite; Necropathy FallenHeroBehavior "hero_slam": a
## raised Super flies at the densest pack and slams into it): the Fallen Hero
## leaps onto the foe within range_tiles that most other foes stand around,
## then every foe within radius_tiles of the landing takes damage_mult and a
## short stun. rite_args: range_tiles (tiles), radius_tiles (tiles),
## damage_mult, stun_s (s; halved on bosses), chain (optional, count, default 0:
## the Black Paragon flies on to that many more packs, each a fresh pick from
## where it landed, never the same pack centre twice).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var done: Array[BattleUnit] = []  # Pack centres slammed so far.
	for i in 1 + int(args.get("chain", 0)):
		if not _slam(sim, u, args, done):
			break
	return not done.is_empty()


## One leap and slam onto the best pack whose centre is not in `done` (it is
## appended); false when there is none.
func _slam(sim: BattleSim, u: BattleUnit, args: Dictionary, done: Array[BattleUnit]) -> bool:
	var r := float(args.get("radius_tiles", 1.8)) * BoardData.TILE_PX  # Slam radius (px).
	var best: BattleUnit = null  # Pack centre.
	var best_n := 0  # Foes around it.
	for e: BattleUnit in sim.foes_near(u.side, u.pos, float(args.get("range_tiles", 8.0)) * BoardData.TILE_PX):
		var n := sim.foes_near(u.side, e.pos, r).size()
		if n > best_n and not done.has(e):
			best_n = n
			best = e
	if best == null:
		return false
	done.append(best)
	var from := u.pos  # Take-off.
	var dir := (best.pos - u.pos).normalized() if best.pos != u.pos else Vector2(float(u.facing), 0.0)  # Toward the pack.
	var at := best.pos  # The slam's centre.
	u.pos = (best.pos - dir * (best.radius + u.radius + 2.0)).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
	u.facing = 1 if dir.x >= 0.0 else -1
	UnitAI.force_target(u, best)
	if sim.record_events:
		sim.emit({"type": "dash", "src": u.id, "from": from, "to": u.pos})
		sim.emit({"type": "fx", "src": u.id, "id": "golem_slam", "pos": at, "size": r * 2.0})
		sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
	for e: BattleUnit in BossKit.in_circle(sim, u, at, r):
		CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 1.0)), true)
		CombatResolver.apply_status(sim, u, e, "stun", float(args.get("stun_s", 0.0)))
	return true
