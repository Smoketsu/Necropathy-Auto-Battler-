## MetaState: everything that survives a Reckoning (GDD §9.1), as plain
## JSON-safe data (ints, floats, strings, Arrays, Dictionaries), no nodes.
## Soul Ash, Ossuary levels, the Oath tier and difficulty chosen for the next
## descents, permanent unit unlocks (boss first clears, the best wave ever),
## lifetime stats and the farm-result ring of the offline estimate.
## Effects reach a run only through MetaModifiers (RunState.meta).
## The second prestige layer (Lichdom, GDD §9.3) and the endgame keep their
## fields in the "p2" block; Lichdom resets soul_ash / ossuary / oath / the pin
## (Lichdom.lichdom()); nothing else moves.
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
## The last MetaData.FARM_RING farm fights, oldest first: [sim ticks incl. the pause (int), Bone paid (whole float, DECISIONS O1), won 0|1] (JSON writes whole numbers exactly).
var farm_ring: Array = []

# --- Prestige II and the endgame (GDD §7.4, §9.3-§9.5; saved in to_dict()'s "p2" block) ---
## Phylacteries in hand (>= 0; spent on automation).
var phylacteries: int = 0
## Phylacteries earned over the save's life (>= 0; each one is x LichdomData.PHYLACTERY_MULT, spending never lowers it).
var phylacteries_total: int = 0
## Lichdoms made (>= 0).
var lichdoms: int = 0
## Best wave won since the last Lichdom (read through cycle_best(); only kept once lichdoms > 0).
var cycle_best_wave: int = 0
## Automation id (LichdomData.AUTOMATION) -> switched on (bool); a missing id = not bought.
var automation: Dictionary = {}
## Bone auto-level and auto-shop always leave in hand (whole float, >= 0; DECISIONS O1).
var auto_reserve: float = 0.0
## Auto-Reckon's wave: Reckon once the descent's best wave reaches it (0 = at the Soul Ash per hour peak). Range 0-10000.
var auto_reckon_wave: int = 0
## Auto-Reckon's tracking of the current descent: {"seed": run seed, "ticks": sim ticks, "peak": best Soul Ash per sim hour} ({} = none).
var auto_track: Dictionary = {}
## Formation memory: up to LichdomData.FORMATION_SLOTS boards, each an Array of [kind, col, row] ([] = empty slot).
var formations: Array = []
## Formation memory slot restored after a reset (-1 = none). Range -1..FORMATION_SLOTS-1.
var formation_slot: int = -1
## Class id -> mastery level 1..3 (GDD §9.4; a missing class = 0).
var masteries: Dictionary = {}
## Best Last Claim record: waves cleared past the last built wave (>= 0).
var last_claim_best: int = 0
## Oath trial ids won at least once (TrialData).
var trials_won: Array = []
## Cosmetic flags earned (trial rewards; TrialData "flag"), never power.
var cosmetics: Array = []


## Level of Ossuary upgrade `id` (0 = not bought).
func level(id: String) -> int:
	return int(ossuary.get(id, 0))


## Best wave of this Lichdom cycle (the first cycle's best is the best ever).
func cycle_best() -> int:
	return best_wave_ever if lichdoms == 0 else cycle_best_wave


## The prestige-II fields as a JSON-safe Dictionary.
func _p2() -> Dictionary:
	return {
		"phylacteries": phylacteries, "phylacteries_total": phylacteries_total, "lichdoms": lichdoms,
		"cycle_best_wave": cycle_best_wave, "automation": automation.duplicate(), "auto_reserve": Economy.to_save(auto_reserve),
		"auto_reckon_wave": auto_reckon_wave, "auto_track": auto_track.duplicate(), "formations": formations.duplicate(true),
		"formation_slot": formation_slot, "masteries": masteries.duplicate(), "last_claim_best": last_claim_best,
		"trials_won": trials_won.duplicate(), "cosmetics": cosmetics.duplicate(),
	}


## The whole state as a JSON-safe Dictionary. The "p2" block appears only when
## a prestige-II field differs from its default, so an older state keeps its
## checksum (DECISIONS L8).
func to_dict() -> Dictionary:
	var d := _base_dict()
	var p := _p2()
	if JSON.stringify(p, "", true) != JSON.stringify(MetaState.new()._p2(), "", true):
		d["p2"] = p
	return d


## The fields of the first meta layer (save version 2).
func _base_dict() -> Dictionary:
	return {
		"soul_ash": soul_ash, "soul_ash_total": soul_ash_total, "ossuary": ossuary.duplicate(),
		"oath": oath, "difficulty": difficulty, "best_wave_ever": best_wave_ever,
		"bosses_cleared": bosses_cleared.duplicate(), "reckonings": reckonings,
		"kills": kills.duplicate(), "farm_ring": farm_ring.map(func(r: Array) -> Array: return [r[0], Economy.to_save(float(r[1])), r[2]]),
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
		m.farm_ring.append([int(r[0]), Economy.from_save(r[1]), int(r[2])])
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
	var p: Dictionary = d.get("p2", {})
	for k: String in ["phylacteries", "phylacteries_total", "lichdoms", "cycle_best_wave",
			"auto_reckon_wave", "last_claim_best"]:
		m.set(k, int(p.get(k, 0)))
	m.auto_reserve = Economy.from_save(p.get("auto_reserve", 0.0))
	m.formation_slot = int(p.get("formation_slot", -1))
	var au: Dictionary = p.get("automation", {})
	for k: String in au:
		if LichdomData.AUTOMATION.has(k):
			m.automation[k] = bool(au[k])
	var tr: Dictionary = p.get("auto_track", {})
	if not tr.is_empty():
		m.auto_track = {"seed": int(tr["seed"]), "ticks": int(tr["ticks"]), "peak": float(tr["peak"])}
	for f in p.get("formations", []):
		var slot: Array = []
		for e in f:
			slot.append([String(e[0]), int(e[1]), int(e[2])])
		m.formations.append(slot)
	var ms: Dictionary = p.get("masteries", {})
	for k: String in ms:
		m.masteries[k] = int(ms[k])
	for k: String in ["trials_won", "cosmetics"]:
		for v in p.get(k, []):
			(m.get(k) as Array).append(String(v))
	return m


## Checksum of the whole state (save checks).
func checksum() -> int:
	return JSON.stringify(to_dict(), "", true).hash()
