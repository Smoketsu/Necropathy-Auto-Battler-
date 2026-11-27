## Campaign: where a wave sits in the campaign (CampaignData; GDD §2.2, §7.1).
## Waves count from 1; each stage is FormationData.WAVES_PER_STAGE waves, the
## stages run in ACTS order. Past the last built stage the campaign wraps back to
## the first (the growth curve keeps climbing: DECISIONS C8). Stateless.
class_name Campaign
extends RefCounted


## Every stage id in campaign order.
static func stage_ids() -> Array[String]:
	var out: Array[String] = []
	for a: Dictionary in CampaignData.ACTS:
		for s: String in a["stages"]:
			out.append(s)
	return out


## The ACTS row of act `id` ({} when unknown).
static func act_row(id: String) -> Dictionary:
	for a: Dictionary in CampaignData.ACTS:
		if String(a["id"]) == id:
			return a
	return {}


## Where wave `wave` (>= 1) sits. `act` "" = the campaign's own order; an act id
## keeps the wave inside that act (its three stages cycle every 30 waves).
## Returns {"act": id, "act_index": 0.., "stage": id, "stage_in_act": 1..3,
## "wave_in_stage": 1..10, "lap": times the campaign wrapped (0..)}.
static func locate(wave: int, act: String = "") -> Dictionary:
	var per := FormationData.WAVES_PER_STAGE  # Waves per stage.
	var n := maxi(wave, 1) - 1  # 0-based wave.
	var wis := n % per + 1  # Wave in its stage.
	var row := act_row(act)  # Forced act ({} = campaign order).
	if row.is_empty():
		var ids := stage_ids()
		var k := n / per  # 0-based stage over the whole campaign.
		var sid := ids[k % ids.size()]  # Its stage.
		for i in CampaignData.ACTS.size():
			var stages: Array = CampaignData.ACTS[i]["stages"]
			if stages.has(sid):
				return {"act": String(CampaignData.ACTS[i]["id"]), "act_index": i, "stage": sid,
						"stage_in_act": stages.find(sid) + 1, "wave_in_stage": wis, "lap": k / ids.size()}
	var st: Array = row["stages"]
	var j := (n / per) % st.size()  # Stage in the forced act.
	return {"act": act, "act_index": CampaignData.ACTS.find(row), "stage": String(st[j]), "stage_in_act": j + 1,
			"wave_in_stage": wis, "lap": n / (per * st.size())}


## The STAGES row of wave `wave` (see locate() for `act`).
static func stage(wave: int, act: String = "") -> Dictionary:
	return CampaignData.STAGES[locate(wave, act)["stage"]]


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
	return "Act %s · %s · %d/%d" % [String(CampaignData.ACTS[int(loc["act_index"])]["numeral"]),
			String(CampaignData.STAGES[loc["stage"]]["name"]), int(loc["wave_in_stage"]), FormationData.WAVES_PER_STAGE]
