## Campaign: where a wave sits in the campaign (CampaignData; GDD §2.2, §7.1).
## Waves count from 1; each stage is FormationData.WAVES_PER_STAGE waves, the
## stages run in act order. Past the last act in the campaign order it wraps back
## to the first (the growth curve keeps climbing: DECISIONS C8). Also the one
## lookup of acts, stages and enemy kinds across CampaignData (Act I) and the
## later acts' data files (CampaignData.ACT_FILES, merged once and cached; the
## cache is filled the same way every run, so it never touches determinism).
class_name Campaign
extends RefCounted

## Every act row (CampaignData.ACTS rows with "position" = their index + 1, then
## each ACT_FILES ACT row), sorted by position. Filled by _load().
static var _all: Array[Dictionary] = []
## The campaign order: the acts at positions 1, 2, 3, ... up to the first gap.
static var _order: Array[Dictionary] = []
## Stage id -> STAGES row, every act's.
static var _stages: Dictionary = {}
## Kind id -> row of the later acts' kinds (EnemyData.KINDS holds Act I's).
static var _kinds: Dictionary = {}
## Kind id -> act id of the later acts' kinds (Act I kinds are absent).
static var _kind_act: Dictionary = {}


## Merges CampaignData and the act data files once.
static func _load() -> void:
	if not _all.is_empty():
		return
	for i in CampaignData.ACTS.size():
		var row: Dictionary = CampaignData.ACTS[i].duplicate()
		row["position"] = int(row.get("position", i + 1))
		_all.append(row)
	_stages = CampaignData.STAGES.duplicate()
	for path: String in CampaignData.ACT_FILES:
		var c := (load(path) as GDScript).get_script_constant_map()  # The act's constants.
		var act: Dictionary = c["ACT"]
		_all.append(act)
		_stages.merge(c["STAGES"])
		for k: String in c["KINDS"]:
			_kinds[k] = c["KINDS"][k]
			_kind_act[k] = String(act["id"])
	_all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["position"]) < int(b["position"]))
	for a: Dictionary in _all:
		if int(a["position"]) != _order.size() + 1:
			break
		_order.append(a)


## The acts in campaign order (positions 1.. without a gap).
static func acts() -> Array[Dictionary]:
	_load()
	return _order


## Every stage id in campaign order.
static func stage_ids() -> Array[String]:
	var out: Array[String] = []
	for a: Dictionary in acts():
		for s: String in a["stages"]:
			out.append(s)
	return out


## The act row of act `id` (any act, in the campaign order or not; {} when unknown).
static func act_row(id: String) -> Dictionary:
	_load()
	for a: Dictionary in _all:
		if String(a["id"]) == id:
			return a
	return {}


## The STAGES row of stage `id` (any act's).
static func stage_row(id: String) -> Dictionary:
	_load()
	return _stages[id]


## The enemy row of kind `id`: EnemyData.KINDS, then the later acts' KINDS.
static func kind(id: String) -> Dictionary:
	_load()
	return EnemyData.KINDS[id] if EnemyData.KINDS.has(id) else _kinds[id]


## The act id a later act's kind belongs to ("" for Act I's kinds and unknown ids).
static func act_of_kind(id: String) -> String:
	_load()
	return String(_kind_act.get(id, ""))


## Where wave `wave` (>= 1) sits. `act` "" = the campaign's own order; an act id
## keeps the wave inside that act (its three stages cycle every 30 waves).
## Returns {"act": id, "act_index": 0.. (the act's position - 1), "stage": id,
## "stage_in_act": 1..3, "wave_in_stage": 1..10, "lap": times the campaign
## (or the forced act) wrapped (0..)}.
static func locate(wave: int, act: String = "") -> Dictionary:
	var per := FormationData.WAVES_PER_STAGE  # Waves per stage.
	var n := maxi(wave, 1) - 1  # 0-based wave.
	var wis := n % per + 1  # Wave in its stage.
	var row := act_row(act)  # Forced act ({} = campaign order).
	if row.is_empty():
		var ids := stage_ids()
		var k := n / per  # 0-based stage over the whole campaign.
		var sid := ids[k % ids.size()]  # Its stage.
		for a: Dictionary in acts():
			var stages: Array = a["stages"]
			if stages.has(sid):
				return {"act": String(a["id"]), "act_index": int(a["position"]) - 1, "stage": sid,
						"stage_in_act": stages.find(sid) + 1, "wave_in_stage": wis, "lap": k / ids.size()}
	var st: Array = row["stages"]
	var j := (n / per) % st.size()  # Stage in the forced act.
	return {"act": act, "act_index": int(row["position"]) - 1, "stage": String(st[j]), "stage_in_act": j + 1,
			"wave_in_stage": wis, "lap": n / (per * st.size())}


## The STAGES row of wave `wave` (see locate() for `act`).
static func stage(wave: int, act: String = "") -> Dictionary:
	return stage_row(locate(wave, act)["stage"])


## What wave `wave` is: "regular" (1-4), "miniboss" (5), "large" (6-9) or "boss" (10).
static func wave_kind(wave: int) -> String:
	var wis := int(locate(wave)["wave_in_stage"])  # Wave in stage.
	if wis == 5:
		return "miniboss"
	if wis == FormationData.WAVES_PER_STAGE:
		return "boss"
	return "large" if wis >= CampaignData.RULE_FULL_FROM else "regular"


## A short label for wave `wave`, e.g. "Act I · the Desecrated Graveyard · 3/10".
static func label(wave: int, act: String = "") -> String:
	var loc := locate(wave, act)
	return "Act %s · %s · %d/%d" % [String(act_row(String(loc["act"]))["numeral"]),
			String(stage_row(loc["stage"])["name"]), int(loc["wave_in_stage"]), FormationData.WAVES_PER_STAGE]
