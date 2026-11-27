## ActRule: base class of an act's shared enemy rule (GDD §5.2), one script per
## rule, scripts/enemies/rules/<rule_id>.gd, named by the act row's "rule_id"
## (CampaignData.ACT_FILES); its numbers in the act row's "rule_args". Unlike a
## trait, a rule gets a FRESH instance per fight (state lives on it), made by
## for_fight() when the fight's enemy board belongs to that act, so the rule is
## switched on only by that act's waves: every other act's fight has
## BattleSim.rule == null and is untouched. Hooks, all optional:
##   setup(sim)                      once, after both armies are built.
##   step(sim)                       every tick, after the enemy traits and kits.
##   hit(sim, src, dst, amount)      ONE damage factor in CombatResolver.damage()
##                                   (attacker present, not a DoT; after the crit).
## Deal damage and statuses only through CombatResolver, spawn only through
## sim.spawn(), randomness only from sim.rng.
class_name ActRule
extends RefCounted

## Folder of the rule scripts.
const RULE_DIR: String = "res://scripts/enemies/rules/"

## Act id this rule belongs to (CampaignData act id).
var act: String = ""
## The act row's "rule_args" (keys documented in the rule file).
var args: Dictionary = {}
## Wave in its stage of this fight (1..FormationData.WAVES_PER_STAGE).
var wave_in_stage: int = 1


## The rule of the act whose kinds make up `enemy_board` (the first entry with a
## later act's kind decides), set up on `sim`; null when that act has none.
static func for_fight(sim: BattleSim, enemy_board: Array) -> ActRule:
	var id := ""  # Act of the board.
	for e: Dictionary in enemy_board:
		id = Campaign.act_of_kind(String(e["kind"]))
		if id != "":
			break
	if id == "":
		return null
	var row := Campaign.act_row(id)
	var path := RULE_DIR + String(row.get("rule_id", "")) + ".gd"  # Its script.
	if String(row.get("rule_id", "")) == "" or not ResourceLoader.exists(path):
		return null
	var r := (load(path) as GDScript).new() as ActRule
	r.act = id
	r.args = row.get("rule_args", {})
	r.wave_in_stage = (maxi(sim.wave, 1) - 1) % FormationData.WAVES_PER_STAGE + 1
	r.setup(sim)
	return r


## True in the waves of "the act's rule at full strength" (GDD §7.1: 6-9).
func full_strength() -> bool:
	return wave_in_stage >= CampaignData.RULE_FULL_FROM and wave_in_stage <= CampaignData.RULE_FULL_TO


## Once, after both armies are built.
func setup(_sim: BattleSim) -> void:
	pass


## Every tick, after the enemy traits and kits.
func step(_sim: BattleSim) -> void:
	pass


## The damage of a hit of `amount` by `src` (not null) on `dst` under this rule.
func hit(_sim: BattleSim, _src: BattleUnit, _dst: BattleUnit, amount: float) -> float:
	return amount


## Counters for the autotest's "act rule" line ({name: int}); {} = nothing to report.
func report() -> Dictionary:
	return {}
