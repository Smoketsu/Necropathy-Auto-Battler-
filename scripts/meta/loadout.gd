## Loadout: the pre-descent picks of the Part I systems on a MetaState (GDD
## §8.1, §8.3): the Commander, the ultimate and the relics (bought with Soul
## Ash, equipped in slots). Between descents only, like difficulty (the UI's
## pre-descent screen; a running descent reads them live through
## LoadoutModifiers). Each pick returns "" when done or the short refusal
## reason. Locks go through Unlocks.met().
class_name Loadout
extends RefCounted


## Lock text of Commander `id` for `m` ("" = open).
static func commander_locked(m: MetaState, id: String) -> String:
	var cond: Dictionary = CommanderData.COMMANDERS[id]["unlock"]
	return "" if Unlocks.met(m, id, cond) else Unlocks.reason(cond)


## Picks Commander `id` ("" = none) for the next descents.
static func pick_commander(m: MetaState, id: String) -> String:
	if id != "" and not CommanderData.COMMANDERS.has(id):
		return "Unknown"
	var why := "" if id == "" else commander_locked(m, id)
	if why == "":
		m.commander = id
	return why


## Lock text of ultimate `id` for `m` ("" = open).
static func ultimate_locked(m: MetaState, id: String) -> String:
	var cond: Dictionary = UltimateData.ULTIMATES[id]["unlock"]
	return "" if Unlocks.met(m, id, cond) else Unlocks.reason(cond)


## Picks ultimate `id` ("" = none) for the next descents.
static func pick_ultimate(m: MetaState, id: String) -> String:
	if id != "" and not UltimateData.ULTIMATES.has(id):
		return "Unknown"
	var why := "" if id == "" else ultimate_locked(m, id)
	if why == "":
		m.ultimate = id
	return why


## Soul Ash price of item `id` (a relic, or a Commander / ultimate with an {"ash": N} unlock; -1 = not for sale).
static func price(id: String) -> int:
	if RelicData.RELICS.has(id):
		return int(RelicData.RELICS[id]["cost"])
	for rows: Dictionary in [CommanderData.COMMANDERS, UltimateData.ULTIMATES]:
		if rows.has(id) and (rows[id]["unlock"] as Dictionary).has("ash"):
			return int(rows[id]["unlock"]["ash"])
	return -1


## Buys item `id` for good with Soul Ash (MetaState.owned).
static func buy(m: MetaState, id: String) -> String:
	var p := price(id)
	if p < 0:
		return "Not for sale"
	if m.owned.has(id):
		return "Owned"
	if m.soul_ash < p:
		return "Need %d Soul Ash" % p
	m.soul_ash -= p
	m.owned.append(id)
	return ""


## Equips owned relic `id` in the next free slot.
static func equip_relic(m: MetaState, id: String) -> String:
	if not RelicData.RELICS.has(id):
		return "Unknown"
	if not m.owned.has(id):
		return "Not owned"
	if m.relics.has(id):
		return ""
	if m.relics.size() >= MetaModifiers.of(m).relic_slots():
		return "Slots full"
	m.relics.append(id)
	return ""


## Takes relic `id` off (no-op when it is not equipped).
static func unequip_relic(m: MetaState, id: String) -> void:
	m.relics.erase(id)
