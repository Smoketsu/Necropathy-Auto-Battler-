## Policy: the bot's between-fight helpers (RunBot's turn, the screen bot):
## sigils and the unit score, acting through the same run-layer calls a
## player uses (Sigils.equip), so no rule has a second path.
class_name Policy
extends RefCounted

## When the bot takes Cursed Ground: "never", "always", or "careful" (only with
## ShopData.BOT_CURSE_LIVES lives or more). Set by the autotest's --paths= flag.
static var path_mode: String = "careful"


## False = the bot never forges sigils (the autotest's --forge=off, to measure forging).
static var forge: bool = true


## Equips the inventory's sigils: an evolution sigil on a 3-star of its class
## with a free slot (kept in the inventory while a 2-star of that class is
## owned); any other is forged into the strongest board unit's basic sigil, or with
## none held goes on the strongest board unit with a free slot. Returns the sigils equipped or forged.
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
		var at := forge_unit(s, id) if forge and not keep else {}
		if not at.is_empty():
			if Sigils.forge(s, int(at["uid"]), id, Sigils.forge_with(at, id)) == "":
				n += 1
		elif not pick.is_empty() and Sigils.equip(s, int(pick["uid"]), id) == "":
			n += 1
	return n


## The strongest board unit with a basic sigil to forge `id` into ({} = none).
static func forge_unit(s: RunState, id: String) -> Dictionary:
	var pick: Dictionary = {}
	for u: Dictionary in s.board_units():
		if Sigils.forge_with(u, id) != "" and (pick.is_empty() or score(s, u) > score(s, pick)):
			pick = u
	return pick


## The boon on offer the bot takes: the one whose unit stats reach most of its
## board (share of the units reached x the stats' sum); any other kind of boon
## counts BOT_BOON_FLAT. Ties: the first offered.
static func boon(s: RunState) -> String:
	var board := Descent.sim_board(s)
	var best := ""  # Chosen id.
	var best_v := -1.0  # Its value.
	for id: String in s.boon_offer:
		var row: Dictionary = BoonData.BOONS[id]
		var v := ShopData.BOT_BOON_FLAT
		if row.has("stats"):
			var sum := 0.0
			for k: String in row["stats"]:
				sum += float(row["stats"][k])
			var hit := board.filter(func(e: Dictionary) -> bool: return Boons.reaches(row, e)).size()
			v = sum * float(hit) / maxf(1.0, float(board.size())) if board.size() <= int(row.get("max_units", 1000000)) and s.army_cap() <= int(row.get("max_units", 1000000)) else 0.0
		if v > best_v:
			best_v = v
			best = id
	return best


## The path the bot takes when one is offered (path_mode).
static func path(s: RunState) -> String:
	var go := path_mode == "always" or (path_mode == "careful" and s.lives >= ShopData.BOT_CURSE_LIVES)
	return "cursed" if go else "normal"


## Strength score of unit `u` for board selection (an evolved unit x BOT_EVO_SCORE).
static func score(s: RunState, u: Dictionary) -> float:
	return Descent.unit_mult(s, u) * float(ShopData.TIER_COST[Shop.tier_of(String(u["kind"]))]) * (ShopData.BOT_EVO_SCORE if String(u.get("evo", "")) != "" else 1.0)
