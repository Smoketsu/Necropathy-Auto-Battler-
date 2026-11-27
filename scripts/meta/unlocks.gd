## Unlocks: the one reader of a unit row's "unlock" key (GDD §3.1, §9.1;
## DECISIONS R7, M4). Absent = open; {"wave": N} = open once the best wave of
## this descent OR of any earlier descent (MetaState.best_wave_ever) reaches N;
## {"boss": id} = open once that boss (EnemyData kind) was ever beaten
## (MetaState.bosses_cleared). Any other type stays closed. Without a meta
## save only the descent's own best wave counts (the M2 behaviour).
class_name Unlocks
extends RefCounted


## True when class `kind` may be offered in run `s`.
static func open(s: RunState, kind: String) -> bool:
	var u: Dictionary = UnitData.UNITS[kind].get("unlock", {})
	if u.is_empty():
		return true
	var m := s.meta.state  # Meta save (null = none).
	if u.size() == 1 and u.has("wave"):
		return maxi(s.best_wave, 0 if m == null else m.best_wave_ever) >= int(u["wave"])
	if u.size() == 1 and u.has("boss"):
		return m != null and m.bosses_cleared.has(String(u["boss"]))
	return false


## True when the Part I item `id` (a Commander, an ultimate) with unlock
## condition `cond` is open for meta save `m` (null = only {} is open): {} =
## open; {"wave": N} = best wave ever >= N; {"boss": kind} = that boss ever
## beaten; {"ash": price} = bought once (MetaState.owned, Loadout.buy()).
## Any other condition stays closed.
static func met(m: MetaState, id: String, cond: Dictionary) -> bool:
	if cond.is_empty():
		return true
	if m == null or cond.size() != 1:
		return false
	if cond.has("wave"):
		return m.best_wave_ever >= int(cond["wave"])
	if cond.has("boss"):
		return m.bosses_cleared.has(String(cond["boss"]))
	if cond.has("ash"):
		return m.owned.has(id)
	return false


## Short lock text of condition `cond` for the UI ("" = no condition):
## "Reach wave 30", "Beat Sir Alaric" (the boss's EnemyData name when known), "60 Soul Ash".
static func reason(cond: Dictionary) -> String:
	if cond.has("wave"):
		return "Reach wave %d" % int(cond["wave"])
	if cond.has("boss"):
		var k := String(cond["boss"])
		return "Beat %s" % (String(EnemyData.KINDS[k]["name"]) if EnemyData.KINDS.has(k) else k.capitalize())
	if cond.has("ash"):
		return "%d Soul Ash" % int(cond["ash"])
	return ""
