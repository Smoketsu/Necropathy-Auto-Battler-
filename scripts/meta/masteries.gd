## Masteries (GDD §9.4, revised by owner decision: class levels are gone, so a
## mastery is earned by the class's LIFETIME kills; DECISIONS Z10): one per
## class, 3 levels at LichdomData.MASTERY_KILLS. Kept by Lichdom
## (MetaState.masteries); the bonus reaches a run only through
## MetaModifiers.mastery_mult() (read by Descent.sim_board()). Recorded after
## every fight by MetaModifiers.on_fight() (the one place).
class_name Masteries
extends RefCounted


## Mastery level `kills` lifetime kills earn (0..3).
static func level_for(kills: int) -> int:
	var n := 0
	for need: int in LichdomData.MASTERY_KILLS:
		if kills >= need:
			n += 1
	return n


## Raises `m`'s masteries from its lifetime kills (never lowers one).
static func record(m: MetaState) -> void:
	for k: String in m.kills:
		var n := level_for(int(m.kills[k]))
		if n > int(m.masteries.get(k, 0)):
			m.masteries[k] = n


## Mastery level of class `kind` in `m` (0..3).
static func of(m: MetaState, kind: String) -> int:
	return int(m.masteries.get(kind, 0))


## The UI row of class `kind`: {"level": 0..3, "kills": lifetime kills, "next": kills needed for the next
## level (-1 at 3), "bonus": HP / damage fraction now}.
static func row(m: MetaState, kind: String) -> Dictionary:
	var lv := of(m, kind)
	return {"level": lv, "kills": int(m.kills.get(kind, 0)),
			"next": LichdomData.MASTERY_KILLS[lv] if lv < LichdomData.MASTERY_KILLS.size() else -1,
			"bonus": LichdomData.MASTERY_BONUS * float(lv)}
