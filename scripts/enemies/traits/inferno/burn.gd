## Burn (the Inferno's hellhounds and imps; Necropathy "burning bites"): every
## basic blow sets its target alight, a bleed of burn_mult x its damage per
## second for burn_s (CombatResolver.bleed(), the one DoT path; bleeds run side
## by side). trait_args: burn_mult (x damage per second), burn_s (s).
extends EnemyTrait


func on_attack(sim: BattleSim, u: BattleUnit, t: BattleUnit) -> void:
	if t.alive:
		CombatResolver.bleed(sim, u, t, u.damage * float(u.kit_args.get("burn_mult", 0.3)), float(u.kit_args.get("burn_s", 2.0)))
