## Shield Bash (Skeleton Warrior Rite): a heavy blow to its target in reach
## that stuns it. rite_args: damage_mult (x the unit's damage), stun_s (s).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var t := u.target  # Its current target.
	if t == null or not t.alive or not UnitAI.in_reach(u, t):
		return false
	CombatResolver.damage(sim, u, t, u.damage * float(args.get("damage_mult", 1.0)))
	CombatResolver.apply_status(sim, u, t, "stun", float(args.get("stun_s", 0.0)))
	return true
