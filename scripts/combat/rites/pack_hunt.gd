## Pack Hunt (Bone Hound Rite; Necropathy's shared prey): the hound marks its
## target as the pack's prey, bites it hard, and every hound of its side within
## radius_tiles turns on that prey in a frenzy.
## rite_args: radius_tiles (tiles), frenzy_s (s of "frenzy"), bite_mult (x damage).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var prey := u.target  # The pack's prey.
	if prey == null or not prey.alive or not UnitAI.in_reach(u, prey):
		return false
	CombatResolver.damage(sim, u, prey, u.damage * float(args.get("bite_mult", 1.0)))
	hunt(sim, u, prey, float(args.get("radius_tiles", 6.0)) * BoardData.TILE_PX, float(args.get("frenzy_s", 4.0)))
	return true


## Sends every Bone Hound of `u`'s side within `r` px of `u` after `prey`, in a
## frenzy for `seconds` (also used by The Wild Hunt and Baying of the Damned).
static func hunt(sim: BattleSim, u: BattleUnit, prey: BattleUnit, r: float, seconds: float) -> void:
	for a: BattleUnit in sim.allies_near(u.side, u.pos, r):
		if a.kind != "bone_hound":
			continue
		if prey != null and prey.alive:
			UnitAI.force_target(a, prey)
		CombatResolver.apply_status(sim, u, a, "frenzy", seconds)
