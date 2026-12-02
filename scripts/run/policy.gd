## Policy: the bot's between-fight helpers (RunBot's turn, the screen bot):
## sigils and the unit score, acting through the same run-layer calls a
## player uses (Sigils.equip), so no rule has a second path.
class_name Policy
extends RefCounted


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
