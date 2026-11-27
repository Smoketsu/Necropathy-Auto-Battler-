## ActRule: base class of an act's shared enemy rule (GDD §5.2), the ONE act-rule
## mechanism (DECISIONS J1). One script per rule, scripts/enemies/rules/<rule_id>.gd,
## named by the act row's "rule_id" (CampaignData.ACTS); its numbers in the act
## row's "rule_args". A rule gets a FRESH instance per fight (its state lives on
## it), made by for_fight() from the fight's act (BattleSim.act), so every other
## act's fight has BattleSim.rule == null and is untouched (Act I has no rule).
## Hooks, all optional, each called from ONE place:
##   board(sim, enemy_board) -> Array   BattleSim._init(), before the enemies are
##                                      built: the entries to place now (a rule may
##                                      hold some back, count them in sim.pending and
##                                      bring them in later with sim.later()/spawn()).
##   setup(sim)                         once, after both armies are built.
##   step(sim)                          BattleSim.step(), every tick after the enemy
##                                      traits and kits.
##   hit(sim, src, dst, amount) -> float ONE damage factor in CombatResolver.damage()
##                                      (attacker present, not a DoT; after the crit).
##   on_dealt(sim, src, dst, amount, dot) CombatResolver.damage(), after a hit
##                                      landed `amount` (barrier + HP) on `dst`.
##   on_kill(sim, src, dst, area)       CombatResolver.damage(), after that hit
##                                      killed `dst` (`area`: an area blow).
## Counters for the autotest's "act rules:" line: count(key, n) (report() returns
## them; a rule may override report()). Deal damage and statuses only through
## CombatResolver, spawn only through sim.spawn(), randomness only from sim.rng.
class_name ActRule
extends RefCounted

## Folder of the rule scripts.
const RULE_DIR: String = "res://scripts/enemies/rules/"

## Act id this rule belongs to (CampaignData.ACTS id).
var act: String = ""
## The act row's "rule_args" (keys documented in the rule file).
var args: Dictionary = {}
## Wave in its stage of this fight (1..FormationData.WAVES_PER_STAGE).
var wave_in_stage: int = 1
## This fight's counters (name -> amount >= 0; report() returns them).
var stats: Dictionary = {}


## A fresh rule of act `p_act` for `sim` (null when the act has no "rule_id").
## Called once by BattleSim._init() before the enemies are built.
static func for_fight(sim: BattleSim, p_act: String) -> ActRule:
	if p_act.contains("+"):  # Two acts' rules in one fight (the Last Claim, GDD §7.4): rules/claim_pair.gd.
		return (load(RULE_DIR + "claim_pair.gd") as GDScript).call("make", sim, p_act) as ActRule
	var row := Campaign.act_row(p_act)
	var id := String(row.get("rule_id", ""))  # Its script name.
	if id == "":
		return null
	var r := (load(RULE_DIR + id + ".gd") as GDScript).new() as ActRule
	r.act = p_act
	r.args = row.get("rule_args", {})
	r.wave_in_stage = int(Campaign.locate(sim.wave, p_act)["wave_in_stage"])
	return r


## The fight's rule that has method `method` (sim.rule itself, or its part in a
## Last Claim pair, rules/claim_pair.gd "parts"); null when none has it. The one
## way a kit reaches its own act's rule (the Turning Year's force_season / claim).
static func find(sim: BattleSim, method: String) -> ActRule:
	if sim.rule == null:
		return null
	var rules: Array = sim.rule.get("parts") if "parts" in sim.rule else [sim.rule]
	for r: Variant in rules:
		if (r as ActRule).has_method(method):
			return r
	return null


## True in the waves of "the act's rule at full strength" (GDD §7.1: 6-9).
func full_strength() -> bool:
	return wave_in_stage >= CampaignData.RULE_FULL_FROM and wave_in_stage <= CampaignData.RULE_FULL_TO


## Adds `n` to this fight's counter `key`.
func count(key: String, n: float) -> void:
	stats[key] = float(stats.get(key, 0.0)) + n


## The enemy entries to create at the start (default: all of them).
func board(_sim: BattleSim, enemy_board: Array) -> Array:
	return enemy_board


## Once, after both armies are built.
func setup(_sim: BattleSim) -> void:
	pass


## Every tick, after the enemy traits and kits.
func step(_sim: BattleSim) -> void:
	pass


## The damage of a hit of `amount` by `src` (not null) on `dst` under this rule.
func hit(_sim: BattleSim, _src: BattleUnit, _dst: BattleUnit, amount: float) -> float:
	return amount


## A hit by `src` (may be null) landed `amount` on `dst` (`dot`: a bleed pulse).
func on_dealt(_sim: BattleSim, _src: BattleUnit, _dst: BattleUnit, _amount: float, _dot: bool) -> void:
	pass


## A hit by `src` (may be null) killed `dst` (`area`: it was an area blow).
func on_kill(_sim: BattleSim, _src: BattleUnit, _dst: BattleUnit, _area: bool) -> void:
	pass


## Counters for the autotest's "act rules:" line ({name: amount}); {} = nothing.
func report() -> Dictionary:
	return stats
