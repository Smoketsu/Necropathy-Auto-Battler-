## FormationBuilder: turns an act's enemy table into one wave's enemy board
## (GDD §7.1). Picks the wave's enemy count (FormationData.COUNTS by wave in
## stage) and a template (FormationData.TEMPLATES), then fills the template's
## first N slots, each with a kind of the slot's role from EnemyData.ACTS[act]
## (weighted, only kinds whose first wave has come; FormationData.ROLE_FALLBACK
## when a role is empty). Every enemy gets the wave's growth multiplier
## Economy.enemy_scale(wave) as its "mult". Deterministic: its own RNG seeded
## from (run_seed, wave), so the same run and wave give the same formation
## (and the battle sim's RNG stream is untouched).
class_name FormationBuilder
extends RefCounted


## The enemy board (BattleSim entries {kind, cell, mult}) for wave `wave`
## (>= 1) of act `act` (an EnemyData.ACTS key) in run `run_seed`. `template`
## forces a template id ("" = pick one).
static func build(act: String, wave: int, run_seed: int, template: String = "") -> Array:
	var rng := RandomNumberGenerator.new()  # Formation-only random source.
	rng.seed = [run_seed, wave, "formation"].hash()
	var wis := (maxi(wave, 1) - 1) % FormationData.WAVES_PER_STAGE + 1  # Wave in its stage (1..10).
	var span: Array = FormationData.COUNTS[wis]  # [min, max] enemies.
	var count := rng.randi_range(int(span[0]), int(span[1]))  # Enemies this wave.
	var tid := template if template != "" else FormationData.ORDER[rng.randi() % FormationData.ORDER.size()]  # Template id.
	var slots: Array = FormationData.TEMPLATES[tid]
	var table: Dictionary = EnemyData.ACTS[act]
	var mult := Economy.enemy_scale(wave)  # E(w) / E_0.
	var out: Array = []
	for i in mini(count, slots.size()):
		var slot: Array = slots[i]  # [col, row, role].
		var kind := _pick(table, String(slot[2]), wave, rng)  # Kind for this slot.
		if kind != "":
			out.append({"kind": kind, "cell": Vector2i(int(slot[0]), int(slot[1])), "mult": mult})
	return out


## A weighted pick of a kind of role `role` from `table` available by wave
## `wave` ("any" = every role), falling back through ROLE_FALLBACK; "" when
## the table has nothing at all.
static func _pick(table: Dictionary, role: String, wave: int, rng: RandomNumberGenerator) -> String:
	var tries: Array = [role] + (FormationData.ROLE_FALLBACK.get(role, []) as Array)  # Roles in order.
	if role == "any":
		tries = table.keys()
		tries.sort()
	var pool: Array = []  # [kind, weight] of eligible kinds.
	for r: String in tries:
		for entry: Array in table.get(r, []):
			if wave >= int(entry[2]):
				pool.append([String(entry[0]), float(entry[1])])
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
