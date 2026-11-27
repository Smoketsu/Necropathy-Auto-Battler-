## Ghoul (Necropathy ghoul: "stops to eat a fresh corpse and heals doing it"):
## a basic blow that kills its victim feeds it, healing feed_frac of its max HP.
## trait_args: feed_frac (share of max HP healed per kill, 0..1).
extends EnemyTrait


func on_attack(sim: BattleSim, u: BattleUnit, t: BattleUnit) -> void:
	if not t.alive and u.alive:
		CombatResolver.heal(sim, u, u, u.max_hp * float(u.kit_args.get("feed_frac", 0.3)))
