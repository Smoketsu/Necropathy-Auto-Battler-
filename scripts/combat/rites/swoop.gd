## Swoop (Crypt Gargoyle Rite; Necropathy's airborne swoop): the Gargoyle flies
## over the front line onto the foe deepest in the enemy lines, crashing down on
## every foe within radius_tiles: damage, a short stun and the "swooped" mark
## (Death from Above, The Wild Hunt). Under The Wild Hunt the pack takes its
## victim as prey. rite_args: radius_tiles (tiles), damage_mult, stun_s (s),
## swooped_s (s of the mark).
extends Rite

## Pack Hunt's helper (the hounds' frenzy).
const PackHunt: GDScript = preload("res://scripts/combat/rites/pack_hunt.gd")


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var prey := BossKit.deepest(sim, u)  # Landing beside it.
	if prey == null:
		return false
	var from := u.pos  # Take-off.
	var dir := (prey.pos - u.pos).normalized() if prey.pos != u.pos else Vector2(float(u.facing), 0.0)  # Flight direction.
	u.pos = (prey.pos - dir * (prey.radius + u.radius)).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
	u.facing = 1 if dir.x >= 0.0 else -1
	UnitAI.force_target(u, prey)
	var r := float(args.get("radius_tiles", 1.5)) * BoardData.TILE_PX  # Crash radius (px).
	if sim.record_events:
		sim.emit({"type": "dash", "src": u.id, "from": from, "to": u.pos})
		sim.emit({"type": "fx", "src": u.id, "id": "seraph_dive", "pos": u.pos, "size": r * 2.4})
		sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
	for e: BattleUnit in BossKit.in_circle(sim, u, u.pos, r):
		CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 1.0)), true)
		CombatResolver.apply_status(sim, u, e, "stun", float(args.get("stun_s", 0.5)))
		CombatResolver.apply_status(sim, u, e, "swooped", float(args.get("swooped_s", 4.0)))
	if Synergies.on(sim, "the_wild_hunt"):
		var hound: Dictionary = UnitData.UNITS["bone_hound"]["rite_args"]  # The pack's own numbers.
		PackHunt.hunt(sim, u, prey, BoardData.ARENA_RECT.size.length(), float(hound.get("frenzy_s", 4.0)))  # The whole arena.
	return true
