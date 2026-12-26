## Paths: once a stage (wave PathData.WAVE) the player picks the next fight: the
## normal wave, or Cursed Ground, a harder one that pays a reward when won
## (DECISIONS CG1-CG5). Static functions on a RunState: s.path = "" (not
## chosen) | "normal" | "cursed", for the next fight only. The offer (curse and
## reward) is a pure function of (run_seed, wave) and the boons owned, from its
## own RNG, so it needs no saving and touches no other random stream. The curse
## enters the fight through Descent.enemy_board() / begin(), the reward through
## Descent.finish().
class_name Paths
extends RefCounted


## True when run `s`'s next fight offers the choice (taken or not).
static func offered(s: RunState) -> bool:
	return not s.over and int(Campaign.locate(s.wave)["wave_in_stage"]) == PathData.WAVE


## True while the choice waits (Fight is refused until it is taken).
static func waiting(s: RunState) -> bool:
	return s.path == "" and offered(s)


## Takes path `id` (a PathData.PATHS id) for the next fight. "" or the refusal reason.
static func pick(s: RunState, id: String) -> String:
	if not waiting(s) or not PathData.PATHS.has(id):
		return "Not on offer"
	s.path = id
	return ""


## The next fight's Cursed Ground: {"curse": PathData.CURSES id, "act": the act id whose
## rule joins ("" for "tough"), "reward": PathData.REWARDS id}.
static func offer(s: RunState) -> Dictionary:
	var rng := RandomNumberGenerator.new()  # This offer's own random source.
	rng.seed = [s.run_seed, s.wave, "path"].hash()
	var curse := PathData.CURSES[rng.randi_range(0, PathData.CURSES.size() - 1)]
	var own := String(Campaign.locate(s.wave)["act"])  # The wave's own act.
	var acts: Array = CampaignData.ACTS.filter(func(a: Dictionary) -> bool:
		return a.has("rule_id") and String(a["id"]) != own).map(func(a: Dictionary) -> String: return String(a["id"]))
	var act := String(acts[rng.randi_range(0, acts.size() - 1)])
	if LastClaim.active(s):  # Those waves mix two acts already.
		curse = "tough"
	var rewards: Array = PathData.REWARDS.keys()
	if s.boons.size() + s.boon_picks >= BoonData.BOONS.size():  # No boon left to give.
		rewards.erase("boon")
	return {"curse": curse, "act": act if curse == "rule" else "", "reward": rewards[rng.randi_range(0, rewards.size() - 1)]}


## HP and damage multiplier of the next fight's foes (1 = not cursed).
static func enemy_mult(s: RunState) -> float:
	if s.path != "cursed":
		return 1.0
	return PathData.TOUGH_MULT if String(offer(s)["curse"]) == "tough" else PathData.RULE_MULT


## The BattleSim act key of the next fight: "own+other" when a second act's rule joins, else "" (the wave's act).
static func act_key(s: RunState) -> String:
	var other := String(offer(s)["act"]) if s.path == "cursed" else ""
	return "" if other == "" else String(Campaign.locate(s.wave)["act"]) + "+" + other


## Ends the path of the fight just fought (before s.wave moves on); a `won` cursed one pays its
## reward. Returns {"reward": PathData.REWARDS id ("" = none), "sigils": ids granted}.
static func settle(s: RunState, won: bool) -> Dictionary:
	var out := {"reward": "", "sigils": []}
	if won and s.path == "cursed":
		out["reward"] = String(offer(s)["reward"])
		var row: Dictionary = PathData.REWARDS[out["reward"]]
		s.gain(float(row.get("bone", 0)))
		for i in int(row.get("sigils", 0)):
			var id := Sigils._pick(s, s.wave, "path%d" % i)
			Sigils.grant(s, id)
			(out["sigils"] as Array).append(id)
		if row.has("boons"):
			Boons.grant(s, int(row["boons"]))
	s.path = ""
	return out


## The card's lines for path `id`: what the fight is, and what it pays.
static func lines(s: RunState, id: String) -> Array:
	if id == "normal":
		return ["The wave you scouted", "Pays the usual Bone"]
	var o := offer(s)
	var plus := "Foes have +%d%% HP and damage"  # The strength line.
	var out: Array = [plus % roundi((PathData.TOUGH_MULT - 1.0) * 100.0)]
	if String(o["curse"]) == "rule":
		out = [String(Campaign.act_row(o["act"])["rule"]), plus % roundi((PathData.RULE_MULT - 1.0) * 100.0)]
	out.append("Win: %s" % String(PathData.REWARDS[o["reward"]]["name"]))
	return out
