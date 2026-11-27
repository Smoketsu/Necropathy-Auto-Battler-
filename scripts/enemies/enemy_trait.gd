## EnemyTrait: base class of an enemy's passive trait (scripts/enemies/traits/<id>.gd,
## row "trait") and of the boss / miniboss kits (BossKit, scripts/enemies/bosses/<id>.gd,
## row "kit"). One shared instance per file (no per-unit state here: keep it in
## u.vars); its numbers come from the row's "trait_args" / "kit_args", passed in as
## u.kit_args. Hooks, all optional:
##   setup(sim, u)                     when the unit is created.
##   step(sim, u)                      every tick, after the units act (auras, kits).
##   incoming(sim, u, src, amount)     a damage factor on hits it takes (one factor
##                                     in CombatResolver.damage(), before armour).
##   on_attack(sim, u, t)              after each of its basic attacks on `t`.
##   on_death(sim, u)                  right after it died (CombatResolver.kill()).
## Deal damage, heal and apply statuses only through CombatResolver; randomness
## only from sim.rng; spawn only through sim.spawn().
class_name EnemyTrait
extends RefCounted

## Folder of trait scripts (row "trait").
const TRAIT_DIR: String = "res://scripts/enemies/traits/"
## Folder of boss / miniboss kit scripts (row "kit").
const KIT_DIR: String = "res://scripts/enemies/bosses/"

## Script path -> shared instance (null when the file is missing).
static var _cache: Dictionary = {}


## The shared trait or kit of data row `row` (its "kit" wins over its "trait"), or null.
static func for_row(row: Dictionary) -> EnemyTrait:
	var path := ""  # Script to load.
	if String(row.get("kit", "")) != "":
		path = KIT_DIR + String(row["kit"]) + ".gd"
	elif String(row.get("trait", "")) != "":
		path = TRAIT_DIR + String(row["trait"]) + ".gd"
	else:
		return null
	if not _cache.has(path):
		_cache[path] = (load(path) as GDScript).new() as EnemyTrait if ResourceLoader.exists(path) else null
	return _cache[path]


## The unit was just created (u.kit_args is set).
func setup(_sim: BattleSim, _u: BattleUnit) -> void:
	pass


## Once per tick, after every unit acted.
func step(_sim: BattleSim, _u: BattleUnit) -> void:
	pass


## Returns the damage `u` takes from a hit of `amount` by `src` (may be null).
func incoming(_sim: BattleSim, _u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	return amount


## After `u`'s basic attack on `t`.
func on_attack(_sim: BattleSim, _u: BattleUnit, _t: BattleUnit) -> void:
	pass


## Right after `u` died (it is no longer alive).
func on_death(_sim: BattleSim, _u: BattleUnit) -> void:
	pass
