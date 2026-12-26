## LoadoutModifiers: the ONE path the Part I picks take into a run (GDD
## §8.1, §8.3): the Commander's aura, the equipped relics and the chosen
## ultimate, all read live from the MetaState (picked between runs, like
## difficulty). It sits next to MetaModifiers (`s.meta.loadout`), and the run
## layer asks it, never MetaState directly:
##   Descent.sim_board()  hp_mult(front), dmg_mult(), rite_gain(), apply_aura(entry)
##   Descent.begin()      Auras.configure() reads aura(), ultimate(), ult_power(), relic()
##   Descent.finish()     bone_mult(), relic("reroll_every")
##   RunState.army_cap()  army_cap_bonus()        RunState.new_run()  relic("tier1_start")
##   Sigils               relic("boss_sigils"), relic("shop_sigil_every")
## `state` null (the default) = no Commander, no relic, no ultimate: neutral.
## Picking, buying and lock reasons are in Loadout (the UI's calls).
class_name LoadoutModifiers
extends RefCounted

## The meta save it reads (null = neutral).
var state: MetaState = null


## A reader of `m` (null = neutral).
static func of(m: MetaState) -> LoadoutModifiers:
	var lo := LoadoutModifiers.new()
	lo.state = m
	return lo


## Commander id of the run ("" = none).
func commander() -> String:
	return "" if state == null else state.commander


## Ultimate id of the run ("" = none).
func ultimate() -> String:
	return "" if state == null else state.ultimate


## The Commander's aura {key: value} ({} = none).
func aura() -> Dictionary:
	var c := commander()
	return {} if c == "" else (CommanderData.COMMANDERS[c]["aura"] as Dictionary)


## Value of aura key `key` (0 when the Commander has another aura).
func aura_value(key: String) -> float:
	return float(aura().get(key, 0.0))


## Equipped relic ids in force (owned, known, at most the relic slots).
func relics() -> Array:
	if state == null:
		return []
	var out: Array = []
	var slots := MetaModifiers.of(state).relic_slots()
	for id in state.relics:
		if out.size() < slots and RelicData.RELICS.has(id) and state.owned.has(id) and not out.has(id):
			out.append(id)
	return out


## Sum of relic effect `key` over the relics in force (0 without).
func relic(key: String) -> float:
	var t := 0.0
	for id: String in relics():
		t += float(RelicData.RELICS[id]["effects"].get(key, 0.0))
	return t


## Unit HP multiplier (relics' HP costs; front-row units also the Barrow Warden's Stonebone). x0+.
func hp_mult(front: bool) -> float:
	return maxf(0.1, 1.0 + relic("hp") + (aura_value("front_hp") if front else 0.0))


## Board entry key each unit-stat aura changes, and how: [entry key, default, "mult" | "add" | "haste"].
const STAT_AURAS: Dictionary = {
	"hp": ["hp_mult", 1.0, "mult"], "damage": ["dmg_mult", 1.0, "mult"], "rite": ["rite_gain", 1.0, "mult"],
	"haste": ["rate_mult", 1.0, "haste"], "crit": ["crit_add", 0.0, "add"], "armour": ["armour_add", 0.0, "add"],
}


## The Commander's unit-stat aura (CommanderData "hp" / "damage" / "haste" /
## "crit" / "armour" / "rite") applied to board entry `e` when its class
## matches the row's "for" (kinship or role of the base class). The one reader
## of those keys, called by Descent.sim_board(). No Commander or another aura: untouched.
func apply_aura(e: Dictionary) -> void:
	var c := commander()
	if c == "":
		return
	var row: Dictionary = CommanderData.COMMANDERS[c]
	var a: Dictionary = row["aura"]
	var key := String(a.keys()[0])  # The aura's one key.
	if not STAT_AURAS.has(key):
		return
	var unit: Dictionary = UnitData.UNITS[String(e["kind"])]
	var scope: Dictionary = row.get("for", {})  # {} = every unit.
	for k: String in scope:
		if String(unit.get(k, "")) != String(scope[k]):
			return
	add_stat(e, key, float(a[key]))


## Changes stat `key` (a STAT_AURAS key) of board entry `e` by `v` (auras, boons).
static func add_stat(e: Dictionary, key: String, v: float) -> void:
	var how: Array = STAT_AURAS[key]
	var cur := float(e.get(String(how[0]), float(how[1])))
	match String(how[2]):
		"mult": e[how[0]] = cur * (1.0 + v)
		"add": e[how[0]] = cur + v
		"haste": e[how[0]] = cur * (1.0 - v)


## Unit damage multiplier (War Drum). x1+.
func dmg_mult() -> float:
	return 1.0 + relic("damage")


## Rite charge multiplier (Bone Flute). x1+.
func rite_gain() -> float:
	return 1.0 + relic("rite")


## Extra Army Cap (Hollow Crown).
func army_cap_bonus() -> int:
	return roundi(relic("cap"))


## Bone multiplier of every win (the Gravecaller). x1+.
func bone_mult() -> float:
	return 1.0 + aura_value("bone")


## Ultimate power (War Drum's cost). 0..1+.
func ult_power() -> float:
	return maxf(0.0, 1.0 + relic("ult_power"))
