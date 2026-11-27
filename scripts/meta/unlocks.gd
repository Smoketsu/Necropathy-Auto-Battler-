## Unlocks: the one reader of every unlock condition (GDD §3.1, §8.1, §9.1;
## DECISIONS R7, M4, S7, J3): a unit row's "unlock" key (open()) and a Part I
## item's (Commander, ultimate: met()). Conditions:
##   {}                              open from the start;
##   {"wave": N}                     the best wave of this descent OR of any earlier
##                                   descent (MetaState.best_wave_ever) reaches N;
##   {"boss": id}                    that boss (EnemyData kind) was ever beaten
##                                   (MetaState.bosses_cleared);
##   {"kills": {"class": id, "n": N}} that class's lifetime kills reach N (MetaState.kills);
##   {"ash": price}                  bought once with Soul Ash (MetaState.owned, Loadout.buy()).
## Any other condition stays closed. Without a meta save only {} and the
## descent's own best wave count (the M2 behaviour).
class_name Unlocks
extends RefCounted


## True when class `kind` may be offered in run `s`.
static func open(s: RunState, kind: String) -> bool:
	return met(s.meta.state, kind, UnitData.UNITS[kind].get("unlock", {}), s.best_wave)


## True when item `id` with condition `cond` is open for meta save `m` (may be
## null); `best_wave` = the running descent's best wave (0 outside a descent).
static func met(m: MetaState, id: String, cond: Dictionary, best_wave: int = 0) -> bool:
	if cond.is_empty():
		return true
	if cond.size() != 1:
		return false
	if cond.has("wave"):
		return maxi(best_wave, 0 if m == null else m.best_wave_ever) >= int(cond["wave"])
	if m == null:
		return false
	if cond.has("boss"):
		return m.bosses_cleared.has(String(cond["boss"]))
	if cond.has("kills"):
		var k: Dictionary = cond["kills"]  # {class, n}.
		return int(m.kills.get(String(k.get("class", "")), 0)) >= int(k.get("n", 0))
	if cond.has("ash"):
		return m.owned.has(id)
	return false


## Short lock text of condition `cond` for the UI ("" = no condition):
## "Reach wave 30", "Beat Sir Alaric" (the boss's EnemyData name when known),
## "Warriors: 10000 kills", "60 Soul Ash".
static func reason(cond: Dictionary) -> String:
	if cond.has("wave"):
		return "Reach wave %d" % int(cond["wave"])
	if cond.has("boss"):
		var k := String(cond["boss"])
		return "Beat %s" % (String(EnemyData.KINDS[k]["name"]) if EnemyData.KINDS.has(k) else k.capitalize())
	if cond.has("kills"):
		var c := String((cond["kills"] as Dictionary).get("class", ""))  # The class.
		var nm := String(UnitData.UNITS[c]["name"]) if UnitData.UNITS.has(c) else c.capitalize()
		return "%s: %d kills" % [nm, int((cond["kills"] as Dictionary).get("n", 0))]
	if cond.has("ash"):
		return "%d Soul Ash" % int(cond["ash"])
	return ""
