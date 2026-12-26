## Evolutions: a 3-star unit holding its paired evolution sigil evolves
## (GDD §3.3; EvolutionData). Called from Merge._on_star_up() and on equipping
## a sigil (Sigils.equip()), so it fires exactly when both are true. The
## evolution consumes the sigil (out of a forged one, whose other half stays held), sets the unit's "evo" (its `kind` stays the
## base class: kinships, Bonds, levels and the pool count it as that class),
## makes it take EvolutionData.CAP_COST Army Cap, and records the recipe as
## discovered (MetaState.evolutions; the UI hints a recipe only once known).
## A row with a `partner` also consumes a 3-star unit of that class (Mender +
## Warder + Dark Benediction -> the Profane Bishop). The sim builds an evolved
## unit from row(): the base row with the evolution's multipliers and
## overrides (cached).
class_name Evolutions
extends RefCounted

## Evolution id -> its merged UnitData-style row (built once).
static var _rows: Dictionary = {}


## The UnitData row the sim builds board entry `e` from: the base class row,
## or with e["evo"] that evolution's merged row.
static func row(e: Dictionary) -> Dictionary:
	var evo := String(e.get("evo", ""))
	if evo == "" or not EvolutionData.EVOLUTIONS.has(evo):
		return UnitData.UNITS[e["kind"]]
	if not _rows.has(evo):
		var ev: Dictionary = EvolutionData.EVOLUTIONS[evo]
		var r: Dictionary = (UnitData.UNITS[ev["from"]] as Dictionary).duplicate(true)
		for k: String in ev.get("mult", {}):
			if r.has(k):
				r[k] = float(r[k]) * float(ev["mult"][k])
		for k: String in ev.get("set", {}):
			r[k] = ev["set"][k]
		var ra: Dictionary = r.get("rite_args", {})
		ra.merge(ev.get("rite_args", {}), true)
		r["rite_args"] = ra
		r["name"] = ev["name"]
		r["sprite"] = ev["sprite"]
		_rows[evo] = r
	return _rows[evo]


## Icon stem (assets/sprites/icons/<stem>.png) of owned unit `u`: its evolution's id, else its class.
static func icon(u: Dictionary) -> String:
	var evo := String(u.get("evo", ""))
	return evo if evo != "" else String(u["kind"])


## Army Cap unit `u` takes on the board (2 when evolved, else 1).
static func cap_cost(u: Dictionary) -> int:
	return EvolutionData.CAP_COST if String(u.get("evo", "")) != "" else 1


## Evolution ids whose `from` is class `kind`.
static func of_class(kind: String) -> Array:
	var out: Array = []
	for id: String in EvolutionData.EVOLUTIONS:
		if String(EvolutionData.EVOLUTIONS[id]["from"]) == kind:
			out.append(id)
	return out


## True when evolution `id` was made at least once (meta save; false without one).
static func known(m: MetaState, id: String) -> bool:
	return m != null and m.evolutions.has(id)


## The recipe of evolution `id` for the UI: {"from", "partner" ("" = none),
## "sigil", "name"}. Show it only when known() (Necropathy: recipes are never hinted).
static func recipe(id: String) -> Dictionary:
	var ev: Dictionary = EvolutionData.EVOLUTIONS[id]
	return {"from": ev["from"], "partner": String(ev.get("partner", "")), "sigil": ev["sigil"], "name": ev["name"]}


## Evolves every unit of `s` that may evolve now (uid order); returns the
## evolution ids made.
static func check_all(s: RunState) -> Array:
	var out: Array = []
	for u: Dictionary in s.units.duplicate():
		if not s.units.has(u) or String(u.get("evo", "")) != "" or int(u["stars"]) < EvolutionData.STARS:
			continue
		for id: String in of_class(String(u["kind"])):
			var ev: Dictionary = EvolutionData.EVOLUTIONS[id]
			if _holding(u, String(ev["sigil"])) < 0:
				continue
			var partner := _partner(s, String(ev.get("partner", "")))  # {} = none needed or none found.
			if String(ev.get("partner", "")) != "" and partner.is_empty():
				continue
			_evolve(s, u, id, partner)
			out.append(id)
			break
	return out


## Index of the held sigil of `u` that is, or was forged from, sigil `id` (a basic one first; -1 = none).
static func _holding(u: Dictionary, id: String) -> int:
	var held: Array = u["sigils"]
	if held.has(id):
		return held.find(id)
	for i in held.size():
		if Sigils.parts(String(held[i])).has(id):
			return i
	return -1


## The 3-star, unevolved unit of class `kind` to consume (bench first, lowest uid); {} when none or kind "".
static func _partner(s: RunState, kind: String) -> Dictionary:
	if kind == "":
		return {}
	var pick: Dictionary = {}
	for u: Dictionary in s.units:
		if String(u["kind"]) == kind and int(u["stars"]) >= EvolutionData.STARS and String(u.get("evo", "")) == "":
			if pick.is_empty() or (int(u["slot"]) >= 0 and int(pick["slot"]) < 0):
				pick = u
	return pick


## Turns `u` into evolution `id` (consuming its sigil and `partner`, when given).
static func _evolve(s: RunState, u: Dictionary, id: String, partner: Dictionary) -> void:
	var held: Array = u["sigils"]
	var at := _holding(u, String(EvolutionData.EVOLUTIONS[id]["sigil"]))  # The slot whose sigil is consumed.
	var left := Sigils.parts(String(held[at]))  # What it was forged from.
	left.remove_at(left.find(String(EvolutionData.EVOLUTIONS[id]["sigil"])))
	held.remove_at(at)
	if not left.is_empty():
		held.insert(at, left[0])  # The other half of a forged sigil stays.
	u["evo"] = id
	if not partner.is_empty():
		Sigils.release(s, partner)
		u["paid"] = Economy.cap(float(u["paid"]) + float(partner["paid"]))
		s.units.erase(partner)
	s.evolved.append("%s@%d" % [id, s.fights + 1])
	var m := s.meta.state
	if m != null and not m.evolutions.has(id):
		m.evolutions.append(id)
