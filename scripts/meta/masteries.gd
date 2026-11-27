## Masteries (GDD §9.4): one per class, 3 levels, earned when that class
## reaches level LichdomData.MASTERY_LEVELS (25 / 50 / 100) in a single
## descent. Kept by both prestiges (MetaState.masteries); the bonus reaches a
## run only through MetaModifiers.mastery_mult() (read by Descent.sim_board()).
## Recorded after every fight by MetaModifiers.on_fight() (the one place).
class_name Masteries
extends RefCounted


## Mastery level a class at class level `level` earns (0..3).
static func level_for(level: int) -> int:
	var n := 0
	for need: int in LichdomData.MASTERY_LEVELS:
		if level >= need:
			n += 1
	return n


## Raises `m`'s masteries from run `s`'s class levels (never lowers one).
static func record(m: MetaState, s: RunState) -> void:
	for k: String in s.class_levels:
		var n := level_for(int(s.class_levels[k]))
		if n > int(m.masteries.get(k, 0)):
			m.masteries[k] = n


## Mastery level of class `kind` in `m` (0..3).
static func of(m: MetaState, kind: String) -> int:
	return int(m.masteries.get(kind, 0))


## The UI row of class `kind`: {"level": 0..3, "next": class level needed for the next one (-1 at 3), "bonus": HP / damage fraction now}.
static func row(m: MetaState, kind: String) -> Dictionary:
	var lv := of(m, kind)
	return {"level": lv, "next": LichdomData.MASTERY_LEVELS[lv] if lv < LichdomData.MASTERY_LEVELS.size() else -1,
			"bonus": LichdomData.MASTERY_BONUS * float(lv)}
