## Glory (the Republic's Hero; Necropathy PantheonRules "Glory: Heroes grow
## with every summon they kill"): each undead its basic blow fells adds a stack
## (up to max_stacks): +dmg_gain of its row-scaled damage and a heal of hp_gain
## of its max HP. trait_args: dmg_gain (0..1 per stack), hp_gain (0..1 per
## stack), max_stacks (count). u.vars: "glory" (stacks so far), "glory_base"
## (its damage before any stack).
extends EnemyTrait


func setup(_sim: BattleSim, u: BattleUnit) -> void:
	u.vars["glory"] = 0
	u.vars["glory_base"] = u.damage


func on_attack(sim: BattleSim, u: BattleUnit, t: BattleUnit) -> void:
	if t.alive or int(u.vars["glory"]) >= int(u.kit_args.get("max_stacks", 5)):
		return
	u.vars["glory"] = int(u.vars["glory"]) + 1
	u.damage = float(u.vars["glory_base"]) * (1.0 + float(u.kit_args.get("dmg_gain", 0.2)) * float(u.vars["glory"]))
	CombatResolver.heal(sim, u, u, u.max_hp * float(u.kit_args.get("hp_gain", 0.15)))
	if sim.record_events:
		sim.emit({"type": "rite", "src": u.id, "rite": "glory"})
