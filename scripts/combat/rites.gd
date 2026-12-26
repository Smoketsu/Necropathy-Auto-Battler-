## Rites: the Rite meter and the behaviour-by-name hook (GDD §5.3). Every unit
## fills its meter by its role (RoleData.ROLES): on its basic actions (rite_hit),
## over time (rite_s) and on losing HP (rite_hurt, from CombatResolver); at
## RITE_MAX it casts the Rite its row names ("rite": id). A Rite is the file
## scripts/combat/rites/<id>.gd (extends Rite), loaded by name once and shared
## by every unit (per-unit state lives on the unit, never on the Rite), so a
## new class ability is one new file and one row key. Its numbers come from
## the row's "rite_args".
class_name Rites
extends RefCounted

## Folder holding the Rite scripts (<id>.gd).
const DIR: String = "res://scripts/combat/rites/"

## Rite id -> its shared Rite instance (null when the file is missing).
static var _cache: Dictionary = {}


## Adds `amount` x u.rite_gain (Spirit) to `u`'s Rite meter (capped at
## RITE_MAX). Units without a Rite stay at 0.
static func charge(u: BattleUnit, amount: float) -> void:
	if amount <= 0.0 or String(u.row.get("rite", "")) == "":
		return
	u.rite = minf(u.rite + amount * u.rite_gain, CombatData.RITE_MAX)


## The shared behaviour of Rite `id`, or null when no such file exists.
static func behaviour(id: String) -> Rite:
	if not _cache.has(id):
		var path := DIR + id + ".gd"  # The Rite's script.
		_cache[id] = (load(path) as GDScript).new() as Rite if ResourceLoader.exists(path) else null
	return _cache[id]


## Casts `u`'s Rite when its meter is full and it can act; the meter empties
## only when the Rite found something to do (else it retries next tick).
## Returns true when it cast.
static func try_cast(sim: BattleSim, u: BattleUnit) -> bool:
	if u.rite < CombatData.RITE_MAX:
		return false
	var b := behaviour(String(u.row.get("rite", "")))  # Its Rite.
	if b == null or not b.cast(sim, u, u.row.get("rite_args", {})):
		return false
	u.rite = 0.0
	u.rites_cast += 1
	u.act_tick = sim.tick
	if sim.record_events:
		sim.emit({"type": "rite", "src": u.id, "rite": String(u.row["rite"])})
	if not u.keywords.is_empty():
		CombatResolver.keyword_rite(sim, u)
	return true
