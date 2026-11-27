## Grapple (the Shogunate's kappa; Necropathy "grapples a summon briefly"):
## every `every`-th basic blow grabs the body it struck: a stun of hold_s.
## trait_args: every (blows, >= 1), hold_s (s).
## u.vars: "blows" (blows struck so far).
extends EnemyTrait


func setup(_sim: BattleSim, u: BattleUnit) -> void:
	u.vars["blows"] = 0


func on_attack(sim: BattleSim, u: BattleUnit, t: BattleUnit) -> void:
	u.vars["blows"] = int(u.vars["blows"]) + 1
	if int(u.vars["blows"]) % maxi(1, int(u.kit_args.get("every", 3))) == 0 and t.alive:
		CombatResolver.apply_status(sim, u, t, "stun", float(u.kit_args.get("hold_s", 1.0)))
