## Boons: the run's picks of 1 from 3 (BoonData; DECISIONS K8). Static functions
## on a RunState: s.boons = owned ids, s.boon_picks = picks waiting, s.boon_offer
## = the ids on offer now. Each offer has its own RNG seeded from (run_seed,
## boons owned, wave), so it never touches the shop, battle or formation streams.
## Unit effects ride on the board entries (Descent.sim_board() calls
## apply_units()), fight effects on BattleSim.boon (Descent.begin()), run effects
## are asked with run_value(). No boon = neutral everywhere.
class_name Boons
extends RefCounted


## Adds `n` picks to `s` and rolls the first offer if none is waiting.
static func grant(s: RunState, n: int) -> void:
	s.boon_picks += n
	if s.boon_offer.is_empty():
		_roll(s)


## Called after every fight (Descent.finish()): a pick after each EVERY-th wave,
## and Restless Graves' free reroll.
static func after_wave(s: RunState, wave: int) -> void:
	if wave % BoonData.EVERY == 0:
		grant(s, 1)
	s.free_rolls += run_value(s, "rerolls")


## Rolls the waiting pick's offer; with every boon owned the picks are dropped.
static func _roll(s: RunState) -> void:
	s.boon_offer = []
	if s.boon_picks <= 0:
		return
	var pool: Array = []  # Boons not owned, in data order.
	for id: String in BoonData.BOONS:
		if not s.boons.has(id):
			pool.append(id)
	if pool.is_empty():
		s.boon_picks = 0
		return
	var rng := RandomNumberGenerator.new()  # This offer's own random source.
	rng.seed = [s.run_seed, s.boons.size(), s.wave, "boon"].hash()
	while s.boon_offer.size() < BoonData.CHOICES and not pool.is_empty():
		s.boon_offer.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))


## Takes boon `id` from the offer: pays its "now" part and rolls the next waiting
## pick. "" or the refusal reason.
static func pick(s: RunState, id: String) -> String:
	if s.over or s.boon_picks <= 0 or not s.boon_offer.has(id):
		return "Not on offer"
	var row: Dictionary = BoonData.BOONS[id]
	var now: Dictionary = row.get("now", {})  # Paid once.
	if now.has("recruit") and s.free_slot() < 0:
		return "Bench full"
	s.boons.append(id)
	s.boon_picks -= 1
	s.lives += int((row.get("run", {}) as Dictionary).get("lives", 0))
	s.gain(float(now.get("bone", 0)), false)
	for i in int(now.get("sigils", 0)):
		Sigils.grant(s, Sigils._pick(s, s.boons.size(), "boon%d" % i))
	if now.has("recruit"):
		_recruit(s)
	_roll(s)
	return ""


## Old Soldier: a 2-star of a random open tier-3 class (the lowest open tier below when none is) on the bench.
static func _recruit(s: RunState) -> void:
	for tier in [3, 2, 1]:
		var kinds: Array = UnitData.UNITS.keys().filter(func(k: String) -> bool:
			return Shop.tier_of(k) == tier and Shop.unlocked(s, k) and Shop.pool_left(s, k) >= ShopData.MERGE_COPIES)
		if kinds.is_empty():
			continue
		kinds.sort()
		var rng := RandomNumberGenerator.new()  # Its own random source.
		rng.seed = [s.run_seed, s.boons.size(), "recruit"].hash()
		s.add_unit(kinds[rng.randi_range(0, kinds.size() - 1)], 2, 0.0, s.free_slot())  # Paid 0: selling it gives nothing.
		Merge.resolve(s)
		return


## Sum of run effect `key` over the owned boons (BoonData "run").
static func run_value(s: RunState, key: String) -> int:
	var n := 0
	for id: String in s.boons:
		n += int((BoonData.BOONS[id].get("run", {}) as Dictionary).get(key, 0))
	return n


## The owned boons' fight effects {key: value} (BattleSim.boon; {} = none).
static func fight(s: RunState) -> Dictionary:
	var out := {}
	for id: String in s.boons:
		var f: Dictionary = BoonData.BOONS[id].get("fight", {})
		for k: String in f:
			out[k] = float(out.get(k, 0.0)) + float(f[k])
	return out


## Applies the owned boons' unit effects to board entries `board` (Descent.sim_board()).
static func apply_units(s: RunState, board: Array) -> void:
	var classes := {}  # Different classes fighting (per_class).
	for e: Dictionary in board:
		classes[e["kind"]] = true
	for id: String in s.boons:
		var row: Dictionary = BoonData.BOONS[id]
		if board.size() > int(row.get("max_units", 1000000)):
			continue
		for e: Dictionary in board:
			if not reaches(row, e):
				continue
			var st: Dictionary = row.get("stats", {})
			for k: String in st:
				LoadoutModifiers.add_stat(e, k, float(st[k]))
			var per: Dictionary = row.get("per_class", {})
			for k: String in per:
				LoadoutModifiers.add_stat(e, k, float(per[k]) * float(classes.size()))
			if row.has("ward"):
				e["ward_start"] = float(e.get("ward_start", 0.0)) + float(row["ward"])


## True when boon row `row` reaches board entry `e` (its "for" and "line").
static func reaches(row: Dictionary, e: Dictionary) -> bool:
	var scope: Dictionary = row.get("for", {})
	for k: String in scope:
		if String(UnitData.UNITS[e["kind"]].get(k, "")) != String(scope[k]):
			return false
	var line := String(row.get("line", ""))
	return line == "" or (line == "front") == ((e["cell"] as Vector2i).y == 0)
