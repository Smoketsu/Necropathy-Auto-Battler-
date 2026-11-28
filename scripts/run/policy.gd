## Policy: the between-fight player policies shared by RunBot (the bot's turn)
## and Automation (the Phylactery automation, GDD §9.3), so both act through
## the same run-layer calls a player uses (Sigils.equip, Shop.buy,
## RunState.level_class, RunState.place) and no rule has a second path.
class_name Policy
extends RefCounted


## Raises the cheapest board class level (ties: class id order) while it leaves
## at least `reserve` Bone in hand; returns the levels bought.
static func level_cheapest(s: RunState, reserve: float = 0.0) -> int:
	var ups := 0
	while true:
		var best := ""  # Cheapest board class to level.
		for u: Dictionary in s.board_units():
			var k := String(u["kind"])
			if best == "" or s.class_level_cost(k) < s.class_level_cost(best) or (s.class_level_cost(k) == s.class_level_cost(best) and k < best):
				best = k
		if best == "" or s.bone - s.class_level_cost(best) < reserve or not s.level_class(best):
			break
		ups += 1
	return ups


## Buys every shop offer of a class already on the board while it leaves at
## least `reserve` Bone in hand (Shop.buy merges); returns the units bought.
static func buy_board_copies(s: RunState, reserve: float = 0.0) -> int:
	var n := 0
	var on_board: Dictionary = {}  # Classes on the board.
	for u: Dictionary in s.board_units():
		on_board[String(u["kind"])] = true
	var bought := true
	while bought:
		bought = false
		for i in s.offers.size():
			var k := String(s.offers[i])
			if k != "" and on_board.has(k) and s.bone - Shop.price(s, k) >= reserve and Shop.buy(s, i):
				n += 1
				bought = true
				break
	return n


## Equips the inventory's sigils: an evolution sigil on a 3-star of its class
## with a free slot (kept in the inventory while a 2-star of that class is
## owned); any other on the strongest board unit with a free slot. Returns the sigils equipped.
static func equip_sigils(s: RunState) -> int:
	var n := 0
	for id: String in s.sigils.duplicate():
		var from := ""  # Class this sigil evolves ("" = none).
		for ev: String in EvolutionData.EVOLUTIONS:
			if String(EvolutionData.EVOLUTIONS[ev]["sigil"]) == id:
				from = String(EvolutionData.EVOLUTIONS[ev]["from"])
		var pick: Dictionary = {}
		var keep := false  # Wait for a 3-star of `from`.
		for u: Dictionary in s.units:
			if from != "" and String(u["kind"]) == from and String(u["evo"]) == "" and int(u["stars"]) >= 2:
				keep = true
				if int(u["stars"]) >= EvolutionData.STARS and (u["sigils"] as Array).size() < Sigils.slots(u):
					pick = u
					break
		if pick.is_empty() and not keep:
			var best := -1.0
			for u: Dictionary in s.board_units():
				if (u["sigils"] as Array).size() < Sigils.slots(u) and score(s, u) > best:
					best = score(s, u)
					pick = u
		if not pick.is_empty() and Sigils.equip(s, int(pick["uid"]), id) == "":
			n += 1
	return n


## Strength score of unit `u` for board selection (an evolved unit x BOT_EVO_SCORE).
static func score(s: RunState, u: Dictionary) -> float:
	return Descent.unit_mult(s, u) * float(ShopData.TIER_COST[Shop.tier_of(String(u["kind"]))]) * (ShopData.BOT_EVO_SCORE if String(u.get("evo", "")) != "" else 1.0)
