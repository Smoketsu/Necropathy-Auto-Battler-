## MetaState: everything that survives a Reckoning (GDD §9.1), as plain
## JSON-safe data (ints, floats, strings, Arrays, Dictionaries), no nodes.
## Soul Ash, Ossuary levels, the Oath tier and difficulty chosen for the next
## descents, permanent unit unlocks (boss first clears, the best wave ever),
## lifetime stats and the farm-result ring of the offline estimate.
## Effects reach a run only through MetaModifiers (RunState.meta).
## A second prestige layer (Lichdom, GDD §9.3) adds its own fields here and
## resets soul_ash / ossuary / oath on its own reset; nothing else moves.
class_name MetaState
extends RefCounted

## Soul Ash in hand (>= 0).
var soul_ash: int = 0
## Soul Ash earned over the save's life (>= 0; spending never lowers it).
var soul_ash_total: int = 0
## Ossuary upgrade id -> level bought (>= 1; a missing id is level 0).
var ossuary: Dictionary = {}
## Profane Oath tier chosen for the descents (0..the Profane Oath level bought).
## Changed between descents only (the UI's pre-descent picker).
var oath: int = 0
## Difficulty id chosen for the descents (MetaData.DIFFICULTIES). Between descents only.
var difficulty: String = MetaData.DIFFICULTY_DEFAULT
## Highest wave ever won, over every descent (opens {"wave": N} unlocks for good).
var best_wave_ever: int = 0
## Boss kinds (EnemyData ids) ever beaten (opens {"boss": id} unlocks for good).
var bosses_cleared: Array = []
## Reckonings made (>= 0).
var reckonings: int = 0
## Undead class id -> enemies it killed over the save's life (>= 0).
var kills: Dictionary = {}
## Commander id picked for the next descents (CommanderData; "" = none, the
## default: the baselines were recorded without one). Between descents only.
var commander: String = ""
## Ultimate id picked for the next descents (UltimateData; "" = none, the default). Between descents only.
var ultimate: String = ""
## Relic ids equipped for the next descents (RelicData; at most the relic slots). Between descents only.
var relics: Array = []
## Ids bought with Soul Ash for good: relics and {"ash": N} Commanders / ultimates.
var owned: Array = []
## Evolution ids made at least once (EvolutionData; the UI shows a recipe only once known).
var evolutions: Array = []
## Sigil id pinned by the Reliquary: carried into the next descent if the run holds it ("" = none).
var pinned_sigil: String = ""
## The last MetaData.FARM_RING farm fights, oldest first: [sim ticks incl. the pause, Bone paid, won 0|1] (ints keep JSON exact).
var farm_ring: Array = []


## Level of Ossuary upgrade `id` (0 = not bought).
func level(id: String) -> int:
	return int(ossuary.get(id, 0))


## The whole state as a JSON-safe Dictionary.
func to_dict() -> Dictionary:
	return {
		"soul_ash": soul_ash, "soul_ash_total": soul_ash_total, "ossuary": ossuary.duplicate(),
		"oath": oath, "difficulty": difficulty, "best_wave_ever": best_wave_ever,
		"bosses_cleared": bosses_cleared.duplicate(), "reckonings": reckonings,
		"kills": kills.duplicate(), "farm_ring": farm_ring.duplicate(true),
		"commander": commander, "ultimate": ultimate, "relics": relics.duplicate(), "owned": owned.duplicate(),
		"evolutions": evolutions.duplicate(), "pinned_sigil": pinned_sigil,
	}


## A state rebuilt from to_dict() output (also after JSON, which turns ints
## into floats: every number is converted back; missing keys keep defaults).
static func from_dict(d: Dictionary) -> MetaState:
	var m := MetaState.new()
	for k: String in ["soul_ash", "soul_ash_total", "oath", "best_wave_ever", "reckonings"]:
		m.set(k, int(d.get(k, 0)))
	m.difficulty = String(d.get("difficulty", MetaData.DIFFICULTY_DEFAULT))
	if not MetaData.DIFFICULTIES.has(m.difficulty):
		m.difficulty = MetaData.DIFFICULTY_DEFAULT
	var o: Dictionary = d.get("ossuary", {})
	for k: String in o:
		if OssuaryData.ROWS.has(k):
			m.ossuary[k] = int(o[k])
	var ks: Dictionary = d.get("kills", {})
	for k: String in ks:
		m.kills[k] = int(ks[k])
	for b in d.get("bosses_cleared", []):
		m.bosses_cleared.append(String(b))
	for r in d.get("farm_ring", []):
		m.farm_ring.append([int(r[0]), int(r[1]), int(r[2])])
	m.commander = String(d.get("commander", ""))
	if not CommanderData.COMMANDERS.has(m.commander):
		m.commander = ""
	m.ultimate = String(d.get("ultimate", ""))
	if not UltimateData.ULTIMATES.has(m.ultimate):
		m.ultimate = ""
	for k: String in ["relics", "owned", "evolutions"]:
		for v in d.get(k, []):
			(m.get(k) as Array).append(String(v))
	m.pinned_sigil = String(d.get("pinned_sigil", ""))
	return m


## Checksum of the whole state (save checks).
func checksum() -> int:
	return JSON.stringify(to_dict(), "", true).hash()
