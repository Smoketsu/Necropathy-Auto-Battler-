## Trials: the Oath trials (GDD §9.5; TrialData). A trial is a fixed board,
## seed and wave span with a few modifiers; it is won when every wave is won.
## Deterministic: the same trial always gives the same result and checksum
## (the meta-check plays each twice). Stepped (sim(id, i) for the view) or
## headless (play(id)); claim() records the win and pays the reward once.
## A trial never reads the MetaState: Ossuary, Phylacteries and relics do not
## apply, so every player meets the same fight.
class_name Trials
extends RefCounted


## The list for the UI: one row per TrialData.ORDER id: {"id", "name", "desc", "waves", "reward", "won": bool}.
static func rows(m: MetaState) -> Array:
	var out: Array = []
	for id: String in TrialData.ORDER:
		var t: Dictionary = TrialData.TRIALS[id]
		out.append({"id": id, "name": t["name"], "desc": t["desc"], "waves": int(t["waves"]), "reward": t["reward"],
				"won": m != null and m.trials_won.has(id)})
	return out


## The BattleSim of trial `id`'s wave number `i` (0-based, < its "waves"), ready to step.
static func sim(id: String, i: int) -> BattleSim:
	var t: Dictionary = TrialData.TRIALS[id]
	var w := int(t["wave_from"]) + i  # This wave.
	var board: Array = []
	for e: Dictionary in BoardData.TEST_BOARDS[String(t["board"])]:
		var c := e.duplicate()
		c["mult"] = float(e.get("mult", 1.0)) * float(t["board_mult"])
		c["hp_mult"] = float(e.get("hp_mult", 1.0)) * float(t["undead_hp"])
		c["dmg_mult"] = float(e.get("dmg_mult", 1.0)) * float(t["undead_dmg"])
		board.append(c)
	var act := String(t["act"])
	var foes := FormationBuilder.build(act.get_slice("+", 0), w, int(t["seed"]))
	for e: Dictionary in foes:
		e["mult"] = float(e["mult"]) * float(t["enemy_mult"])
	return BattleSim.new(board, foes, int(t["seed"]), w, act)


## Plays trial `id` headless: {"id", "won": every wave won, "waves_won", "waves", "checksum"}.
static func play(id: String) -> Dictionary:
	var t: Dictionary = TrialData.TRIALS[id]
	var won := 0
	var sums := PackedStringArray()
	for i in int(t["waves"]):
		var s := sim(id, i)
		s.run()
		sums.append(str(s.checksum()))
		if s.winner == BattleUnit.UNDEAD:
			won += 1
	return {"id": id, "won": won == int(t["waves"]), "waves_won": won, "waves": int(t["waves"]), "checksum": "|".join(sums).hash()}


## Records result `res` of trial `id` in `m`: a first win pays the reward
## (a relic owned for good, or a cosmetic flag). Returns the reward text ("" = nothing new).
static func claim(m: MetaState, id: String, res: Dictionary) -> String:
	if not bool(res.get("won", false)) or m.trials_won.has(id):
		return ""
	m.trials_won.append(id)
	var r: Dictionary = TrialData.TRIALS[id]["reward"]
	if r.has("relic"):
		if not m.owned.has(String(r["relic"])):
			m.owned.append(String(r["relic"]))
		return "Relic: " + String(RelicData.RELICS[String(r["relic"])]["name"])
	if not m.cosmetics.has(String(r["flag"])):
		m.cosmetics.append(String(r["flag"]))
	return "Cosmetic: " + String(r["flag"])
