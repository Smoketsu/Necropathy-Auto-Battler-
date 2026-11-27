## Shield Front (Covenant Shieldbearer; Necropathy MarchEnemyData "takes less damage
## from the front"): a hit whose attacker stands on the shield's side (in front of
## it, toward the undead grid) is cut to front_mult; flankers, a Gargoyle that
## swooped behind it and attacker-less damage (bleeds) get through in full.
## trait_args: front_mult (share of a frontal hit that gets through, 0..1).
extends EnemyTrait


func incoming(_sim: BattleSim, u: BattleUnit, src: BattleUnit, amount: float) -> float:
	if src == null:
		return amount
	var ahead := (src.pos.x - u.pos.x) * float(-1 if u.side == BattleUnit.ENEMY else 1)  # > 0: the attacker is in front.
	return amount * float(u.kit_args.get("front_mult", 1.0)) if ahead > 0.0 else amount
