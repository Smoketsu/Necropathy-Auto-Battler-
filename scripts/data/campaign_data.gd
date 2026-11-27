## CampaignData: the campaign's acts and stages (GDD §2.2, §7.1, §7.3). Each act
## is three stages of 10 waves; each stage has its name, floor, enemy table,
## miniboss (wave 5) and boss (wave 10). Act I (the Crimson Covenant) is built;
## the other 14 acts are new ACTS rows + STAGES rows (their kinds in their own
## enemy data file). Campaign (scripts/enemies/campaign.gd) maps a wave to its
## act / stage and FormationBuilder reads the stage. Data only, no logic.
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
const ACTS: Array[Dictionary] = [
	{
		"id": "covenant", "name": "the Crimson Covenant", "numeral": "I",  # GDD §7.3
		"stages": ["graveyard", "crimson_march", "sanctum"],  # GDD §2.2
		"rule": "Chaplains heal; Purifiers deal bonus damage to undead",  # GDD §5.2
		"rule_kinds": ["chaplain", "purifier", "high_confessor"],  # TUNING (not in GDD) the healers and the Purifier
	},
]

## Later acts' data files (one line per act), each a script with constants:
##   ACT    — an ACTS row (keys above) plus "position" (1-based campaign place,
##            1..15) and optionally "rule_id" (ActRule script
##            scripts/enemies/rules/<rule_id>.gd, the act's shared rule, GDD §5.2)
##            and "rule_args" (that rule's numbers, documented in the rule file);
##   STAGES — its three stage rows (keys below);
##   KINDS  — its enemy kinds (EnemyData.KINDS keys).
## Campaign merges them: an act joins the campaign ORDER only once every act
## before its position exists (Acts IV-V wait for Acts II-III); a forced act
## (--act=ID) works at any time.
const ACT_FILES: Array[String] = [
	"res://scripts/data/acts/city_act_data.gd",  # GDD §7.3 Act IV, the Last Line (position 4)
	"res://scripts/data/acts/shogunate_act_data.gd",  # GDD §7.3 Act V, the Shogunate (position 5)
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
const STAGES: Dictionary = {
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
