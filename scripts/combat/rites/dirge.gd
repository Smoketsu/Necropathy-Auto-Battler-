## Dirge (Banshee Rite; Necropathy's telegraphed wail): a ring of warning around
## the Banshee for telegraph_s, then the wail: every foe within radius_tiles of
## where she then floats takes damage_mult and is weakened. Under Baying of the
## Damned every Bone Hound goes into a frenzy.
## rite_args: radius_tiles (tiles), telegraph_s (s), damage_mult, weaken_s (s),
## weaken_power (0..1).
extends Rite

## Pack Hunt's helper (the hounds' frenzy).
const PackHunt: GDScript = preload("res://scripts/combat/rites/pack_hunt.gd")


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var r := float(args.get("radius_tiles", 3.0)) * BoardData.TILE_PX  # Radius (px).
	if BossKit.in_circle(sim, u, u.pos, r).is_empty():
		return false
	var wait := float(args.get("telegraph_s", 0.5))  # Wind-up (s).
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": u.id, "shape": "circle", "pos": u.pos, "r": r, "ticks": BossKit.ticks(wait), "friendly": true})
	sim.later(wait, func() -> void:
		if not u.alive:
			return
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "shadow_blast", "pos": u.pos, "size": r * 2.0})
			sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
		for e: BattleUnit in BossKit.in_circle(sim, u, u.pos, r):
			CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 1.0)), true)
			CombatResolver.apply_status(sim, u, e, "weaken", float(args.get("weaken_s", 4.0)), float(args.get("weaken_power", 1.0)))
		if Synergies.on(sim, "baying_of_the_damned"):
			var hound: Dictionary = UnitData.UNITS["bone_hound"]["rite_args"]  # The pack's own numbers.
			PackHunt.hunt(sim, u, null, BoardData.ARENA_RECT.size.length(), float(hound.get("frenzy_s", 4.0))))
	return true
