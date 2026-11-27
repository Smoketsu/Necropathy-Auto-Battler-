## UnitData: the undead unit classes (GDD §3). One row per class; the battle
## sim builds a BattleUnit from a row (EnemyData rows use the SAME keys, so
## both armies are one unit type with a `side`). Adding a class is a row here
## plus, if it has a new Rite, one file in scripts/combat/rites/ (see
## CLAUDE.md "Extension points"). Data only, no logic.
##
## Row keys (shared with EnemyData.KINDS; every key documented here):
##   name     — display name (String).
##   sprite   — SpriteData key of the still (its "_walk" strip is found by SpriteBank).
##   role     — "frontline" | "skirmisher" | "ranged" | "caster" | "support" | "siege"
##              (GDD §3.2); read by class preferences ("prefers") and formations.
##   kinship  — GDD §4.1 kinship id ("bone", "spirit", "clergy", ...); unused until M2.
##   tier     — shop tier 1..5 (GDD §3.1); unused until M2.
##   hp       — max HP at level 1, 1 star (HP).
##   damage   — damage per hit (HP); a blast deals it to everyone in "splash".
##   interval — seconds between basic actions (attack, heal or ward). Range 0.25-10.
##   range    — reach in Necropathy tiles (1 = melee; px = (range - 1) * TILE_PX + MELEE_REACH_PX, edge to edge).
##   speed    — move speed (px/s). Range 0-200.
##   radius   — body radius (px) for body-blocking and hit tests. Range 6-40.
##   mass     — push weight against other bodies (1 = a footman). Range 0.2-10.
##   armour   — fraction of incoming damage ignored (0..CombatData.ARMOUR_CAP).
##   attack   — basic attack: "melee" (instant hit + lunge), "shot" (homing
##              projectile, single target), "blast" (projectile that explodes, area).
##   shot     — SpriteData key of the projectile ("shot" / "blast" only).
##   shot_speed — projectile speed (px/s; "shot" / "blast" only). Range 100-1200.
##   splash   — blast radius in tiles ("blast" only).
##   heal     — optional: HP healed per action on the most wounded ally in reach
##              (a healer heals instead of attacking when someone needs it).
##   ward     — optional: barrier HP raised per action on the most threatened
##              ally in reach (absorbed before HP; the stronger barrier wins, no stacking).
##   crit     — optional: extra crit chance added to CombatData.BASE_CRIT (0..1).
##   prefers  — optional: role -> targeting bonus 0..1 (GDD §5.1 "class preferences").
##   undead_mult — optional: damage multiplier against undead targets (enemy rows: Purifier).
##   rite     — optional: Rite id = file scripts/combat/rites/<id>.gd ("" = none).
##   rite_args — optional: that Rite's own numbers (Dictionary; keys documented in the rite file).
##   sound    — optional: Sfx id played when the basic attack fires (SoundData.SOUNDS).
class_name UnitData
extends RefCounted

## Class id -> row (keys above).
const UNITS: Dictionary = {
	"warrior": {
		"name": "Skeleton Warrior", "sprite": "summons/warrior", "role": "frontline", "kinship": "bone", "tier": 1,
		"hp": 60.0,  # GDD §3.4
		"damage": 10.0,  # GDD §3.4
		"interval": 1.2,  # GDD §3.4
		"range": 1.0,  # GDD §3.4
		"speed": 85.0,  # TUNING (not in GDD) Necropathy warrior move_speed
		"radius": 10.0,  # TUNING (not in GDD) Necropathy warrior radius
		"mass": 2.0,  # TUNING (not in GDD)
		"armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee",
		"rite": "shield_bash",
		"rite_args": {"damage_mult": 2.0, "stun_s": 1.0},  # TUNING (not in GDD)
		"sound": "enemy_hit",
	},
	"archer": {
		"name": "Skeletal Archer", "sprite": "summons/archer", "role": "ranged", "kinship": "bone", "tier": 1,
		"hp": 30.0,  # GDD §3.4
		"damage": 8.0,  # GDD §3.4
		"interval": 1.6,  # GDD §3.4
		"range": 4.0,  # GDD §3.4
		"speed": 95.0,  # TUNING (not in GDD) Necropathy archer move_speed
		"radius": 9.0,  # TUNING (not in GDD)
		"mass": 0.8,  # TUNING (not in GDD)
		"armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/arrow",
		"shot_speed": 420.0,  # TUNING (not in GDD)
		"crit": 0.05,  # TUNING (not in GDD)
		"prefers": {"caster": 0.6, "support": 0.6, "ranged": 0.3},  # GDD §5.1 "Archers prefer enemy casters"
		"rite": "volley",
		"rite_args": {"arrows": 3, "damage_mult": 1.0},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	"mage": {
		"name": "Undead Mage", "sprite": "summons/mage", "role": "caster", "kinship": "spirit", "tier": 2,
		"hp": 35.0,  # GDD §3.4
		"damage": 14.0,  # GDD §3.4 "14 (area)"
		"interval": 2.5,  # GDD §3.4
		"range": 3.0,  # GDD §3.4
		"speed": 82.0,  # TUNING (not in GDD) Necropathy mage move_speed
		"radius": 10.0,  # TUNING (not in GDD)
		"mass": 0.8,  # TUNING (not in GDD)
		"armour": 0.0,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/mage_orb",
		"shot_speed": 300.0,  # TUNING (not in GDD)
		"splash": 1.2,  # TUNING (not in GDD) ~38 px
		"rite": "soul_nova",
		"rite_args": {"radius_tiles": 2.5, "damage_mult": 1.5},  # TUNING (not in GDD)
		"sound": "mage_burst",
	},
	"mender": {
		"name": "Grave Mender", "sprite": "summons/mender", "role": "support", "kinship": "clergy", "tier": 2,
		"hp": 40.0,  # GDD §3.4
		"damage": 3.0,  # GDD §3.4 "3 (heals 8)"
		"heal": 8.0,  # GDD §3.4 "heals 8"
		"interval": 2.0,  # GDD §3.4
		"range": 3.0,  # GDD §3.4
		"speed": 90.0,  # TUNING (not in GDD) Necropathy priest move_speed
		"radius": 10.0,  # TUNING (not in GDD)
		"mass": 0.8,  # TUNING (not in GDD)
		"armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/priest_bolt",
		"shot_speed": 360.0,  # TUNING (not in GDD)
		"rite": "mass_mend",
		"rite_args": {"heal": 12.0, "radius_tiles": 4.0},  # TUNING (not in GDD)
		"sound": "priest_ward",
	},
	"warder": {
		"name": "Crypt Warder", "sprite": "summons/warder", "role": "support", "kinship": "clergy", "tier": 2,
		"hp": 45.0,  # TUNING (not in GDD) Mender budget, sturdier
		"damage": 2.0,  # TUNING (not in GDD)
		"ward": 14.0,  # TUNING (not in GDD) barrier HP per ward
		"interval": 2.5,  # TUNING (not in GDD)
		"range": 3.0,  # TUNING (not in GDD)
		"speed": 90.0,  # TUNING (not in GDD) Necropathy priest move_speed
		"radius": 10.0,  # TUNING (not in GDD)
		"mass": 0.9,  # TUNING (not in GDD)
		"armour": 0.05,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/priest_bolt",
		"shot_speed": 360.0,  # TUNING (not in GDD)
		"rite": "bulwark",
		"rite_args": {"barrier": 18.0, "radius_tiles": 3.0},  # TUNING (not in GDD)
		"sound": "priest_ward",
	},
}
