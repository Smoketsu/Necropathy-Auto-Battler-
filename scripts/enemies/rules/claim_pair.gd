## ClaimPair: two acts' rules in one fight (the Last Claim, GDD §7.4; DECISIONS
## L6). ActRule.for_fight() builds it for an act key "a+b": each part is the
## act's own rule, made exactly as for its own fights (ActRule.for_fight(sim, id);
## an act without a rule, Act I, adds nothing), and every hook runs the parts in
## order: board() chains (each may hold enemies back), hit() multiplies, the
## others (setup, step, on_dealt, on_kill) call both: a new ActRule hook must be
## forwarded here too. report() merges the counters.
extends ActRule

## The parts' rules in order (only acts that have one; 0-2 entries).
var parts: Array[ActRule] = []


## The pair rule for act key `key` ("a+b") in `sim` (null when neither act has a rule).
static func make(sim: BattleSim, key: String) -> ActRule:
	var pr: ActRule = (load("res://scripts/enemies/rules/claim_pair.gd") as GDScript).new()
	pr.act = key
	for id: String in key.split("+", false):
		var r := ActRule.for_fight(sim, id)
		if r != null:
			pr.parts.append(r)
	return pr if not pr.parts.is_empty() else null


func board(sim: BattleSim, enemy_board: Array) -> Array:
	var b := enemy_board
	for r: ActRule in parts:
		b = r.board(sim, b)
	return b


func setup(sim: BattleSim) -> void:
	for r: ActRule in parts:
		r.setup(sim)


func step(sim: BattleSim) -> void:
	for r: ActRule in parts:
		r.step(sim)


func hit(sim: BattleSim, src: BattleUnit, dst: BattleUnit, amount: float) -> float:
	var a := amount
	for r: ActRule in parts:
		a = r.hit(sim, src, dst, a)
	return a


func on_dealt(sim: BattleSim, src: BattleUnit, dst: BattleUnit, amount: float, dot: bool) -> void:
	for r: ActRule in parts:
		r.on_dealt(sim, src, dst, amount, dot)


func on_kill(sim: BattleSim, src: BattleUnit, dst: BattleUnit, area: bool) -> void:
	for r: ActRule in parts:
		r.on_kill(sim, src, dst, area)


func report() -> Dictionary:
	var out := stats.duplicate()
	for r: ActRule in parts:
		var rep := r.report()
		for k: String in rep:
			out[k] = float(out.get(k, 0.0)) + float(rep[k])
	return out
