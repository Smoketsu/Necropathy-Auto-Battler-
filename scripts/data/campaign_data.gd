## CampaignData: the campaign's acts and stages (GDD §2.2, §7.1, §7.3). Each act
## is three stages of 10 waves; each stage has its name, floor, enemy table,
## miniboss (wave 5) and boss (wave 10). Act I (the Crimson Covenant) lives
## here (COVENANT_ACTS, COVENANT_STAGES); every later act is ONE data file
## scripts/data/acts/<act_id>_act_data.gd (consts ACT, STAGES, KINDS) listed
## once in ACT_FILES. ACTS / STAGES are the merged lists every reader uses,
## built once at load by the two merge helpers at the end (the only code here).
## Campaign (scripts/enemies/campaign.gd) maps a wave to its act / stage and
## FormationBuilder reads the stage.
class_name CampaignData
extends RefCounted

## Acts in campaign order (Necropathy's StageRegistry.ACT_ORDER). Row keys:
##   id         — act id (also accepted by FormationBuilder.build()'s `act` / --act=).
##   name       — faction display name.
##   numeral    — act number as shown ("I".."XV").
##   stages     — its three STAGES ids, in order.
##   rule       — the act's shared rule in words (GDD §5.2).
##   rule_kinds — enemy kinds that carry the rule: their weight is x RULE_WEIGHT_MULT
##                in waves RULE_FULL_FROM..RULE_FULL_TO ("the act's rule at full strength").
##   rule_id    — optional: the act's shared rule (GDD §5.2), an ActRule script
##                scripts/enemies/rules/<rule_id>.gd (absent = no rule, as Act I).
##   rule_args  — optional: that rule's numbers (keys documented in the rule file).
const COVENANT_ACTS: Array[Dictionary] = [
	{
		"id": "covenant", "name": "the Crimson Covenant", "numeral": "I",  # GDD §7.3
		"stages": ["graveyard", "crimson_march", "sanctum"],  # GDD §2.2
		"rule": "Chaplains heal; Purifiers deal bonus damage to undead",  # GDD §5.2
		"rule_kinds": ["chaplain", "purifier", "high_confessor"],  # TUNING (not in GDD) the healers and the Purifier
	},
]

## Stage id -> row:
##   name     — display name.
##   floor    — SpriteData key of its arena tile.
##   miniboss — EnemyData kind of wave 5 (rank "miniboss").
##   boss     — EnemyData kind of wave 10 (rank "boss").
##   table    — role (GDD §3.2) -> Array of [kind, weight (> 0), first wave IN THE
##              STAGE it may appear (1..10)]. A role with no eligible kind falls
##              back through FormationData.ROLE_FALLBACK.
##   opening  — optional: wave in stage -> [min, max] enemies, overriding
##              FormationData.COUNTS (the first stage's gentle start, DECISIONS C10).
##   opening_mult — optional: wave in stage -> HP / damage multiplier of those waves (0..1).
const COVENANT_STAGES: Dictionary = {
	"graveyard": {
		"name": "the Desecrated Graveyard", "floor": "tiles/graveyard",  # GDD §2.2
		"miniboss": "inquisitor", "boss": "alaric",  # GDD §7.2; miniboss DECISIONS C5
		"table": {
			"frontline": [["footman", 3.0, 1], ["templar", 1.0, 4]],  # TUNING (not in GDD)
			"skirmisher": [["recruit", 3.0, 1], ["purifier", 2.0, 2]],  # TUNING (not in GDD)
			"ranged": [["archer", 1.0, 1]],  # TUNING (not in GDD)
			"support": [["chaplain", 1.0, 3]],  # TUNING (not in GDD)
		},
		"opening": {1: [2, 3], 2: [3, 3], 3: [3, 4]},  # TUNING (not in GDD) DECISIONS C10: a 3-unit board can win
		"opening_mult": {1: 0.6, 2: 0.7, 3: 0.85},  # TUNING (not in GDD) DECISIONS C10
	},
	"crimson_march": {
		"name": "the Crimson March", "floor": "tiles/graveyard",  # GDD §2.2 (the March's tile is not copied yet)
		"miniboss": "templar_commander", "boss": "vael",  # GDD §7.2; miniboss DECISIONS C5
		"table": {
			"frontline": [["shieldbearer", 3.0, 1], ["footman", 1.0, 1], ["halberdier", 1.5, 3]],  # TUNING (not in GDD)
			"skirmisher": [["battle_sister", 2.0, 1], ["purifier", 1.5, 2], ["recruit", 1.0, 1]],  # TUNING (not in GDD)
			"ranged": [["archer", 1.0, 1]],  # TUNING (not in GDD)
			"support": [["banner_bearer", 1.0, 2], ["chaplain", 1.0, 3]],  # TUNING (not in GDD)
		},
	},
	"sanctum": {
		"name": "the Sanctum of Judgment", "floor": "tiles/graveyard",  # GDD §2.2 (the Sanctum's tile is not copied yet)
		"miniboss": "cathedral_guardian", "boss": "seraphine",  # GDD §7.2
		"table": {
			"frontline": [["sanctified_sentinel", 2.0, 1], ["sun_paladin", 1.5, 2], ["templar", 1.0, 1]],  # TUNING (not in GDD)
			"skirmisher": [["battle_sister", 1.0, 1], ["purifier", 1.0, 1]],  # TUNING (not in GDD)
			"ranged": [["archer", 1.0, 1]],  # TUNING (not in GDD)
			"caster": [["radiant_inquisitor", 1.0, 1]],  # TUNING (not in GDD)
			"support": [["high_confessor", 1.0, 2]],  # TUNING (not in GDD)
		},
	},
}

## Cell (Vector2i(col, row) on the enemy grid) where the miniboss / boss stands.
const LEAD_CELL: Vector2i = Vector2i(3, 1)  # TUNING (not in GDD) centre, one row back
## Rule-carrying kinds weigh this many times more in the rule waves.
const RULE_WEIGHT_MULT: float = 2.5  # TUNING (not in GDD) GDD §7.1 "the act's rule at full strength"
## First and last wave in a stage of "the act's rule at full strength".
const RULE_FULL_FROM: int = 6  # GDD §7.1
## See RULE_FULL_FROM.
const RULE_FULL_TO: int = 9  # GDD §7.1

## Later acts' data files IN CAMPAIGN ORDER, ONE line per act (each script has
## const ACT (an ACTS row), STAGES (its three stage rows, keys above plus the
## act's own) and KINDS (its enemy rows, EnemyData keys)). The list order is the
## campaign order: Act I's 30 waves, then 30 per line here.
const ACT_FILES: Array = [
	preload("res://scripts/data/acts/corsair_act_data.gd"),  # GDD §7.3 Act II, the Black Tide (waves 31-60)
	preload("res://scripts/data/acts/court_act_data.gd"),  # GDD §7.3 Act III, the Sanguine Court (waves 61-90)
	preload("res://scripts/data/acts/city_act_data.gd"),  # GDD §7.3 Act IV, the Last Line (waves 91-120)
	preload("res://scripts/data/acts/shogunate_act_data.gd"),  # GDD §7.3 Act V, the Shogunate (waves 121-150)
	preload("res://scripts/data/acts/norse_act_data.gd"),  # GDD §7.3 Act VI, the Hall of the Slain (waves 151-180)
	preload("res://scripts/data/acts/dynasty_act_data.gd"),  # GDD §7.3 Act VII, the Necropolis Dynasty (waves 181-210)
	preload("res://scripts/data/acts/pantheon_act_data.gd"),  # GDD §7.3 Act VIII, the Olympian Republic (waves 211-240 once Acts VI-VII sit before it)
	preload("res://scripts/data/acts/inferno_act_data.gd"),  # GDD §7.3 Act IX, the Inferno (waves 241-270 after Acts VI-VIII)
	preload("res://scripts/data/acts/host_act_data.gd"),  # GDD §7.3 Act X, the Celestial Host (waves 271-300 once Acts VI-IX sit before it)
	preload("res://scripts/data/acts/eye_act_data.gd"),  # GDD §7.3 Act XI, the Ancient Eye (waves 301-330 once Act X sits before it)
	preload("res://scripts/data/acts/empire_act_data.gd"),  # GDD §7.3 Act XII, the Electronic Empire (waves 331-360 once Act X sits before it)
	preload("res://scripts/data/acts/concord_act_data.gd"),  # GDD §7.3 Act XIII, the Concord of Stars (waves 361-390 once Acts X-XII sit before it)
	preload("res://scripts/data/acts/primeval_act_data.gd"),  # GDD §7.3 Act XIV, the Age of Titans (waves 391-420 once Acts X-XII sit before it)
	preload("res://scripts/data/acts/wild_act_data.gd"),  # GDD §7.3 Act XV, the Turning Year (waves 421-450 once Acts XI-XIV sit before it)
]

## Every act in campaign order: Act I's row, then each ACT_FILES script's ACT.
static var ACTS: Array[Dictionary] = _merged_acts()
## Every stage id -> row: Act I's, then each ACT_FILES script's STAGES.
static var STAGES: Dictionary = _merged_stages()


## COVENANT_ACTS + every ACT_FILES ACT row (load-time merge).
static func _merged_acts() -> Array[Dictionary]:
	var out: Array[Dictionary] = COVENANT_ACTS.duplicate()
	for f: GDScript in ACT_FILES:
		out.append(f.get_script_constant_map()["ACT"])
	return out


## COVENANT_STAGES + every ACT_FILES STAGES (load-time merge).
static func _merged_stages() -> Dictionary:
	var out: Dictionary = COVENANT_STAGES.duplicate()
	for f: GDScript in ACT_FILES:
		out.merge(f.get_script_constant_map()["STAGES"])
	return out
