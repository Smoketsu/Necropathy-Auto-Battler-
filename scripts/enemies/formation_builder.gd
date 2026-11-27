## FormationBuilder: one wave's enemy board from its campaign stage (GDD §7.1).
## Campaign.locate() gives the stage and the wave in it:
##   1-4   regular formations (FormationData.COUNTS, or the stage's "opening");
##   5     the stage's miniboss on CampaignData.LEAD_CELL plus escorts;
##   6-9   larger formations, the act's rule kinds weighted x RULE_WEIGHT_MULT;
##   10    the stage boss on LEAD_CELL plus an honour guard.
## The rest of the board fills a template's slots (FormationData.TEMPLATES) in
## order, each with a kind of the slot's role from the stage table (weighted,
## only kinds whose first wave in the stage has come; ROLE_FALLBACK when a role
## is empty). Every enemy gets Economy.enemy_scale(wave) as its "mult" (x the
## opening multiplier on the first stage's first lap). Deterministic: its own RNG
## seeded from (run_seed, wave), so the battle sim's RNG stream is untouched.
class_name FormationBuilder
extends RefCounted


## The enemy board (BattleSim entries {kind, cell, mult}) for wave `wave` (>= 1)
## in run `run_seed`. `act` "" = the campaign's order; an act id (CampaignData.ACTS)
## keeps the wave inside that act. `template` forces a template id ("" = pick one).
static func build(act: String, wave: int, run_seed: int, template: String = "") -> Array:
	var rng := RandomNumberGenerator.new()  # Formation-only random source.
	rng.seed = [run_seed, wave, "formation"].hash()
	var loc := Campaign.locate(wave, act)
	var st: Dictionary = CampaignData.STAGES[loc["stage"]]
	var wis := int(loc["wave_in_stage"])  # Wave in its stage (1..10).
	var first_lap := int(loc["lap"]) == 0  # The opening only softens the very first waves.
	var span: Array = (st.get("opening", {}) as Dictionary).get(wis, FormationData.COUNTS[wis]) if first_lap else FormationData.COUNTS[wis]  # [min, max] enemies.
	var count := rng.randi_range(int(span[0]), int(span[1]))  # Enemies besides the lead.
	var tid := template if template != "" else FormationData.ORDER[rng.randi() % FormationData.ORDER.size()]  # Template id.
	var slots: Array = FormationData.TEMPLATES[tid]
	var mult := Economy.enemy_scale(wave)  # E(w) / E_0.
	if first_lap:
		mult *= float((st.get("opening_mult", {}) as Dictionary).get(wis, 1.0))
	var out: Array = []
	var lead := String(st["miniboss"]) if wis == 5 else (String(st["boss"]) if wis == FormationData.WAVES_PER_STAGE else "")  # Miniboss / boss.
	if lead != "":
		out.append({"kind": lead, "cell": CampaignData.LEAD_CELL, "mult": mult})
	var boost: Array = []  # Rule kinds at full strength.
	if wis >= CampaignData.RULE_FULL_FROM and wis <= CampaignData.RULE_FULL_TO:
		boost = Campaign.act_row(String(loc["act"])).get("rule_kinds", [])
	var placed := 0  # Escorts / regulars placed.
	for slot: Array in slots:
		if placed >= count:
			break
		var cell := Vector2i(int(slot[0]), int(slot[1]))  # Slot cell.
		if lead != "" and cell == CampaignData.LEAD_CELL:
			continue
		var kind := _pick(st["table"], String(slot[2]), wis, rng, boost)  # Kind for this slot.
		if kind != "":
			out.append({"kind": kind, "cell": cell, "mult": mult})
			placed += 1
	return out


## A weighted pick of a kind of role `role` from `table` available by wave in
## stage `wis` ("any" = every role), falling back through ROLE_FALLBACK; kinds in
## `boost` weigh RULE_WEIGHT_MULT more; "" when the table has nothing at all.
static func _pick(table: Dictionary, role: String, wis: int, rng: RandomNumberGenerator, boost: Array) -> String:
	var tries: Array = [role] + (FormationData.ROLE_FALLBACK.get(role, []) as Array)  # Roles in order.
	if role == "any":
		tries = table.keys()
		tries.sort()
	var pool: Array = []  # [kind, weight] of eligible kinds.
	for r: String in tries:
		for entry: Array in table.get(r, []):
			if wis >= int(entry[2]):
				pool.append([String(entry[0]), float(entry[1]) * (CampaignData.RULE_WEIGHT_MULT if boost.has(entry[0]) else 1.0)])
		if not pool.is_empty() and role != "any":
			break
	if pool.is_empty():
		return ""
	var total := 0.0  # Sum of weights.
	for p: Array in pool:
		total += float(p[1])
	var roll := rng.randf() * total  # Weighted roll.
	for p: Array in pool:
		roll -= float(p[1])
		if roll <= 0.0:
			return String(p[0])
	return String(pool[pool.size() - 1][0])
