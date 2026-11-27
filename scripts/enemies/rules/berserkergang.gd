## Berserkergang (Act VI, the Hall of the Slain; DECISIONS A6-1, Necropathy's
## NorseRules Berserkergang): an enemy at or below `at` of its max HP (`at_full`
## in waves 6-9, the rule at full strength) flies into a rage: status "berserk"
## (CombatData: more damage, faster steps and blows, a blood-red tint), refreshed
## every refresh_ticks for rage_s while it stays that wounded. Rows with
## "berserk_always" (the Berserker) rage from the first step. The damage itself
## goes through the status (CombatResolver.status_mult()), so the rule adds no
## resolver factor. Emits "rule" {src, text} when the first enemy of a fight rages.
## rule_args: at, at_full (HP share 0..1), refresh_ticks (ticks), rage_s (s).
## Counter: "berserk" (enemies that raged this fight).
extends ActRule

## Unit ids that have raged this fight (each counted once).
var raged: Dictionary = {}


func step(sim: BattleSim) -> void:
	if sim.tick % maxi(1, int(args.get("refresh_ticks", 5))) != 0:
		return
	var at := float(args.get("at_full" if full_strength() else "at", 0.5))  # HP share of the rage.
	for u: BattleUnit in sim.units:
		if not u.alive or u.side != BattleUnit.ENEMY:
			continue
		if not bool(u.row.get("berserk_always", false)) and u.hp > u.max_hp * at:
			continue
		CombatResolver.apply_status(sim, null, u, "berserk", float(args.get("rage_s", 0.4)))
		if not raged.has(u.id):
			raged[u.id] = true
			if raged.size() == 1 and sim.record_events:
				sim.emit({"type": "rule", "src": u.id, "text": "Berserkergang!"})


func report() -> Dictionary:
	return {"berserk": raged.size()}
