## Bloodthirst (Blood Spawn Rite; Necropathy BloodSpawnBehavior "bloodthirst":
## it heals for a share of every blow): a savage bite on its target in reach for
## damage_mult x its damage, healing itself `drink` of what landed.
## rite_args: damage_mult, drink (share healed, 0..1).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var t := u.target  # Its prey.
	if t == null or not t.alive or not UnitAI.in_reach(u, t):
		return false
	if sim.record_events:
		sim.emit({"type": "melee", "src": u.id, "dst": t.id})
	var got := CombatResolver.damage(sim, u, t, u.damage * float(args.get("damage_mult", 2.0)))  # Damage that landed.
	CombatResolver.heal(sim, u, u, got * float(args.get("drink", 0.5)))
	return true
