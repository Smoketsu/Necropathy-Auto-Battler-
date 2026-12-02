## MetaState: everything that survives a run (GDD §9.1, revised by owner
## decision: DECISIONS Z7-Z11), as plain JSON-safe data (ints, floats, strings,
## Arrays, Dictionaries), no nodes. Soul Ash, Ossuary levels, the Oath tier,
## difficulty and start act chosen for the next runs, permanent unlocks (boss
## first clears, the best wave ever) and lifetime stats. Effects reach a run
## only through MetaModifiers (RunState.meta).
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
## Profane Oath tier chosen for the runs (0..the Profane Oath level bought). Changed between runs only.
var oath: int = 0
## Difficulty id chosen for the runs (MetaData.DIFFICULTIES). Between runs only.
var difficulty: String = MetaData.DIFFICULTY_DEFAULT
## Act the next run starts at (1-based; Prestige.start_acts() says which are open). Between runs only.
var start_act: int = 1
## Highest wave ever won, over every run (opens {"wave": N} unlocks for good).
var best_wave_ever: int = 0
## Boss kinds (EnemyData ids) ever beaten (opens {"boss": id} unlocks and start acts for good).
var bosses_cleared: Array = []
## Runs ended (lives out or abandoned; >= 0).
var runs: int = 0
## Undead class id -> enemies it killed over the save's life (>= 0; masteries read it).
var kills: Dictionary = {}
## Commander id picked for the next runs (CommanderData; "" = none, the
## default: the baselines were recorded without one). Between runs only.
var commander: String = ""
## Ultimate id picked for the next runs (UltimateData; "" = none, the default). Between runs only.
var ultimate: String = ""
## Relic ids equipped for the next runs (RelicData; at most the relic slots). Between runs only.
var relics: Array = []
## Ids bought with Soul Ash for good: relics and {"ash": N} Commanders / ultimates.
var owned: Array = []
## Evolution ids made at least once (EvolutionData; the UI shows a recipe only once known).
var evolutions: Array = []
## Sigil id pinned by the Reliquary: carried into the next run if the ended run holds it ("" = none).
var pinned_sigil: String = ""

# --- Prestige II and the endgame (GDD §7.4, §9.3-§9.5; saved in to_dict()'s "p2" block) ---
## Phylacteries earned over the save's life (>= 0; each one is x LichdomData.PHYLACTERY_MULT unit HP and damage).
var phylacteries_total: int = 0
## Lichdoms made (>= 0).
var lichdoms: int = 0
## Best wave won since the last Lichdom (read through cycle_best(); only kept once lichdoms > 0).
var cycle_best_wave: int = 0
## Class id -> mastery level 1..3 (GDD §9.4; a missing class = 0).
var masteries: Dictionary = {}
## Best Last Claim record: waves won past the last built wave (>= 0).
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
		"phylacteries_total": phylacteries_total, "lichdoms": lichdoms, "cycle_best_wave": cycle_best_wave,
		"masteries": masteries.duplicate(), "last_claim_best": last_claim_best,
		"trials_won": trials_won.duplicate(), "cosmetics": cosmetics.duplicate(),
	}


## The whole state as a JSON-safe Dictionary. The "p2" block appears only when
## a prestige-II field differs from its default (DECISIONS L8).
func to_dict() -> Dictionary:
	var d := {
		"soul_ash": soul_ash, "soul_ash_total": soul_ash_total, "ossuary": ossuary.duplicate(),
		"oath": oath, "difficulty": difficulty, "start_act": start_act, "best_wave_ever": best_wave_ever,
		"bosses_cleared": bosses_cleared.duplicate(), "runs": runs, "kills": kills.duplicate(),
		"commander": commander, "ultimate": ultimate, "relics": relics.duplicate(), "owned": owned.duplicate(),
		"evolutions": evolutions.duplicate(), "pinned_sigil": pinned_sigil,
	}
	var p := _p2()
	if JSON.stringify(p, "", true) != JSON.stringify(MetaState.new()._p2(), "", true):
		d["p2"] = p
	return d


## A state rebuilt from to_dict() output (also after JSON, which turns ints
## into floats: every number is converted back; missing keys keep defaults).
static func from_dict(d: Dictionary) -> MetaState:
	var m := MetaState.new()
	for k: String in ["soul_ash", "soul_ash_total", "oath", "best_wave_ever", "runs"]:
		m.set(k, int(d.get(k, 0)))
	m.start_act = clampi(int(d.get("start_act", 1)), 1, CampaignData.ACTS.size())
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
	for k: String in ["phylacteries_total", "lichdoms", "cycle_best_wave", "last_claim_best"]:
		m.set(k, int(p.get(k, 0)))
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
