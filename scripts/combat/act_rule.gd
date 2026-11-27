## ActRule: base class of an act's shared enemy rule (GDD §5.2), one file per
## act: scripts/combat/act_rules/<act id>.gd, loaded by the act id (an act
## without a file has no rule, so Act I's fights are untouched). One shared
## instance (no per-fight state here: keep it on the sim, e.g. sim.rule_stats).
## Its numbers are the act's CampaignData.ACTS row "rule_args". "At full
## strength" = waves RULE_FULL_FROM..RULE_FULL_TO of a stage (GDD §7.1):
## full(sim). Hooks, both optional, each called from ONE place:
##   board(sim, enemy_board) -> Array   BattleSim._init(): the enemies placed at
##                                      the start (a rule may hold some back and
##                                      bring them in later with sim.later()/spawn()).
##   on_dealt(sim, src, dst, amount, dot) CombatResolver.damage(): after a hit
##                                      landed `amount` (barrier + HP) on `dst`.
## Deal damage / heal only through CombatResolver; randomness only from sim.rng.
class_name ActRule
extends RefCounted

## Folder of the rule scripts (<act id>.gd).
const DIR: String = "res://scripts/combat/act_rules/"

## Act id -> shared rule instance (null when the act has no rule file).
static var _cache: Dictionary = {}


## The rule of act `act` (null when none).
static func for_act(act: String) -> ActRule:
	if not _cache.has(act):
		var path := DIR + act + ".gd"  # Its script.
		_cache[act] = (load(path) as GDScript).new() as ActRule if act != "" and ResourceLoader.exists(path) else null
	return _cache[act]


## The act's rule_args (CampaignData.ACTS row of sim.act; looked up once by the sim).
static func args(sim: BattleSim) -> Dictionary:
	return sim.rule_args


## True in the waves where the act's rule is at full strength (GDD §7.1; set once by the sim).
static func full(sim: BattleSim) -> bool:
	return sim.rule_full


## Whether wave `wave` of act `act` has the rule at full strength (waves 6-9 of a stage).
static func full_at(wave: int, act: String) -> bool:
	var wis := int(Campaign.locate(wave, act)["wave_in_stage"])  # Wave in its stage.
	return wis >= CampaignData.RULE_FULL_FROM and wis <= CampaignData.RULE_FULL_TO


## Adds `n` to the fight's rule counter `key` (sim.rule_stats; the autotest prints them).
static func count(sim: BattleSim, key: String, n: float) -> void:
	sim.rule_stats[key] = float(sim.rule_stats.get(key, 0.0)) + n


## Override: the enemy entries to create at the start (default: all of them).
func board(_sim: BattleSim, enemy_board: Array) -> Array:
	return enemy_board


## Override: a hit by `src` (may be null) landed `amount` on `dst` (`dot`: a bleed pulse).
func on_dealt(_sim: BattleSim, _src: BattleUnit, _dst: BattleUnit, _amount: float, _dot: bool) -> void:
	pass
