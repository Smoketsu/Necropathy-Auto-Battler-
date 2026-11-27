## Achievements (GDD §9.4; AchievementData): every row is a threshold on one
## lifetime MetaState counter that no prestige resets, so an achievement is
## DERIVED from the counters (earned() is pure) instead of stored: it can never
## be lost and needs no save field or migration (DECISIONS L7). The UI shows a
## banner for the ids in earned() after a fight that were not in it before
## (newly()).
class_name Achievements
extends RefCounted


## Value of counter `stat` in `m` (see AchievementData "stat").
static func value(m: MetaState, stat: String) -> int:
	if stat.begins_with("boss:"):
		return 1 if m.bosses_cleared.has(stat.substr(5)) else 0
	if stat.begins_with("kills:"):
		return int(m.kills.get(stat.substr(6), 0))
	match stat:
		"bosses":
			return m.bosses_cleared.size()
		"kills":
			var t := 0
			for k: String in m.kills:
				t += int(m.kills[k])
			return t
		"masteries":
			var t := 0
			for k: String in m.masteries:
				t += int(m.masteries[k])
			return t
		"mastery_max":
			var best := 0
			for k: String in m.masteries:
				best = maxi(best, int(m.masteries[k]))
			return best
		"evolutions":
			return m.evolutions.size()
		"trials":
			return m.trials_won.size()
	return int(m.get(stat))


## The UI rows: one per AchievementData.ORDER id: {"id", "name", "desc", "value", "n", "earned": bool}.
static func rows(m: MetaState) -> Array:
	var out: Array = []
	for id: String in AchievementData.ORDER:
		var a: Dictionary = AchievementData.ACHIEVEMENTS[id]
		var v := value(m, String(a["stat"]))
		out.append({"id": id, "name": a["name"], "desc": a["desc"], "value": v, "n": int(a["n"]), "earned": v >= int(a["n"])})
	return out


## Ids earned by `m`, in list order.
static func earned(m: MetaState) -> Array:
	var out: Array = []
	for r: Dictionary in rows(m):
		if bool(r["earned"]):
			out.append(String(r["id"]))
	return out


## Ids in earned(m) that are not in `before` (an earlier earned() list): the banners to show.
static func newly(m: MetaState, before: Array) -> Array:
	var out: Array = []
	for id: String in earned(m):
		if not before.has(id):
			out.append(id)
	return out
