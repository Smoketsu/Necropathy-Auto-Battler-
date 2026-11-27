## Shop: the descent's unit shop (GDD §3.1, §6.3). Static functions on a
## RunState. Offers come from the shared copy pools (a class's pool is its
## tier's ShopData.POOL_SIZE minus the copies this descent owns, so it can
## never go negative), tiers by the Necromancer Level's odds, only unlocked
## classes. Each roll uses its own RNG seeded from (run_seed, roll count), so
## the shop never touches the battle or formation streams and a saved state
## rolls the same offers.
class_name Shop
extends RefCounted


## Copies of `kind` left in its shared pool.
static func pool_left(s: RunState, kind: String) -> int:
	return ShopData.POOL_SIZE[tier_of(kind)] - s.copies_owned(kind)


## Shop tier (1..5) of class `kind`.
static func tier_of(kind: String) -> int:
	return clampi(int(UnitData.UNITS[kind].get("tier", 1)), 1, 5)


## True when class `kind` may be offered: row key "unlock" absent = open;
## {"wave": N} = open once best_wave >= N; any other unlock type stays closed
## until the meta save can grant it (DECISIONS R7).
static func unlocked(s: RunState, kind: String) -> bool:
	var u: Dictionary = UnitData.UNITS[kind].get("unlock", {})
	if u.is_empty():
		return true
	if u.has("wave") and u.size() == 1:
		return s.best_wave >= int(u["wave"])
	return false


## Bone price of one copy of `kind` in the current act.
static func price(s: RunState, kind: String) -> int:
	return Economy.act_price(float(ShopData.TIER_COST[tier_of(kind)]), s.act())


## Bone a reroll costs now (0 with a free roll in hand).
static func reroll_cost(s: RunState) -> int:
	return 0 if s.free_rolls > 0 else Economy.act_price(float(ShopData.REROLL_COST), s.act())


## Tier odds [t1..t5] (percent) at the current Necromancer Level.
static func odds(s: RunState) -> Array:
	return ShopData.TIER_ODDS[clampi(s.necro_level, 1, ShopData.NECRO_LEVEL_MAX) - 1]


## Fills the offers with a new roll (no cost; reroll() is the paid one).
static func roll(s: RunState) -> void:
	var rng := RandomNumberGenerator.new()  # This roll's own random source.
	rng.seed = [s.run_seed, s.rolls, "shop"].hash()
	s.rolls += 1
	var by_tier: Array = [[], [], [], [], [], []]  # Tier -> unlocked class ids, sorted.
	var kinds: Array = UnitData.UNITS.keys()
	kinds.sort()
	for k: String in kinds:
		if unlocked(s, k):
			by_tier[tier_of(k)].append(k)
	var taken: Dictionary = {}  # Class -> copies already offered this roll.
	var od := odds(s)
	s.offers.clear()
	for i in ShopData.OFFERS:
		var r := rng.randi_range(1, 100)  # Tier roll (percent).
		var tier := 1
		while tier < 5 and r > int(od[tier - 1]):
			r -= int(od[tier - 1])
			tier += 1
		s.offers.append(_pick(s, by_tier, tier, taken, rng))


## A class of tier `tier` weighted by copies left (minus those offered in
## this roll); an empty tier falls back to the tiers below, then above; "" when nothing is left.
static func _pick(s: RunState, by_tier: Array, tier: int, taken: Dictionary, rng: RandomNumberGenerator) -> String:
	var order: Array = []  # Tiers to try.
	for t in range(tier, 0, -1):
		order.append(t)
	for t in range(tier + 1, 6):
		order.append(t)
	for t: int in order:
		var total := 0  # Copies available in this tier.
		for k: String in by_tier[t]:
			total += maxi(0, pool_left(s, k) - int(taken.get(k, 0)))
		if total <= 0:
			continue
		var roll_n := rng.randi_range(1, total)  # Weighted pick.
		for k: String in by_tier[t]:
			roll_n -= maxi(0, pool_left(s, k) - int(taken.get(k, 0)))
			if roll_n <= 0:
				taken[k] = int(taken.get(k, 0)) + 1
				return k
	return ""


## Paid reroll (a free roll is used first). Clears the lock. False when unaffordable.
static func reroll(s: RunState) -> bool:
	if s.free_rolls > 0:
		s.free_rolls -= 1
	elif not s.spend(reroll_cost(s)):
		return false
	s.locked = false
	roll(s)
	return true


## Locks / unlocks the current offers.
static func toggle_lock(s: RunState) -> void:
	s.locked = not s.locked


## Called by Descent after every fight: a new free roll unless locked.
static func after_wave(s: RunState) -> void:
	if not s.locked:
		roll(s)


## Buys offer `index` onto the bench, then merges. Refused (false) for an
## empty offer, a full bench, an empty pool or too little Bone.
static func buy(s: RunState, index: int) -> bool:
	if index < 0 or index >= s.offers.size():
		return false
	var kind := String(s.offers[index])
	if kind == "" or pool_left(s, kind) <= 0:
		return false
	var slot := s.free_slot()  # Bench slot it lands in.
	var p := price(s, kind)
	if slot < 0 or not s.spend(p):
		return false
	s.add_unit(kind, 1, p, slot)
	s.offers[index] = ""
	Merge.resolve(s)
	return true


## Bone selling unit `uid` would refund (70% of what it cost, rounded down; levels not refunded).
static func sell_value(s: RunState, uid: int) -> int:
	var u := s.unit(uid)
	return 0 if u.is_empty() else floori(float(u["paid"]) * ShopData.SELL_REFUND + 0.000001)


## Sells unit `uid` (its copies go back to the pool); returns the Bone refunded (0 = no such unit).
static func sell(s: RunState, uid: int) -> int:
	var u := s.unit(uid)
	if u.is_empty():
		return 0
	var v := sell_value(s, uid)
	s.units.erase(u)
	s.bone += v
	return v
