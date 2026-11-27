## Unlocks: the one reader of a unit row's "unlock" key (GDD §3.1, §9.1;
## DECISIONS R7, M4). Absent = open; {"wave": N} = open once the best wave of
## this descent OR of any earlier descent (MetaState.best_wave_ever) reaches N;
## {"boss": id} = open once that boss (EnemyData kind) was ever beaten
## (MetaState.bosses_cleared); {"kills": {"class": id, "n": N}} = open once that
## class's lifetime kills reach N (MetaState.kills). Any other type stays closed. Without a meta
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
	if u.size() == 1 and u.has("kills"):
		var k: Dictionary = u["kills"]  # {class, n}.
		return m != null and int(m.kills.get(String(k.get("class", "")), 0)) >= int(k.get("n", 0))
	return false
