## EnemyData: the enemy kinds and each act's enemy table (GDD §5.2, §7.1).
## Rows use exactly UnitData's keys (documented there), plus:
##   rank   — "fodder" | "elite" | "miniboss" | "boss" (death effects, later boss rules).
## Names, sprites and relative strength come from Necropathy's
## scripts/data/enemy_data.gd (the Crimson Covenant, Act I), retuned for
## grid fights: HP and damage are E_0, the wave-1 values; the wave curve
## (EconomyData.ENEMY_GROWTH) multiplies them. Data only, no logic.
class_name EnemyData
extends RefCounted

## Kind id -> row (UnitData keys + rank).
const KINDS: Dictionary = {
	# Necropathy: "Weak basic infantry, mass waves."
	"recruit": {
		"name": "Covenant Recruit", "sprite": "enemies/recruit", "role": "skirmisher", "rank": "fodder",
		"hp": 24.0,  # TUNING (not in GDD) Necropathy 14, x1.7 for grid fights
		"damage": 4.0,  # TUNING (not in GDD)
		"interval": 1.0,  # TUNING (not in GDD) Necropathy attack_interval
		"range": 1.0, "speed": 58.0, "radius": 9.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD) Necropathy speed / radius
		"attack": "melee", "sound": "enemy_hit",
	},
	# Necropathy: "moderate damage resistance".
	"footman": {
		"name": "Crimson Footman", "sprite": "enemies/footman", "role": "frontline", "rank": "fodder",
		"hp": 60.0,  # TUNING (not in GDD) Necropathy 36
		"damage": 6.0,  # TUNING (not in GDD)
		"interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 50.0, "radius": 11.0, "mass": 1.0, "armour": 0.3,  # TUNING (not in GDD) Necropathy armor 0.3
		"attack": "melee", "sound": "enemy_hit",
	},
	"archer": {
		"name": "Zealous Archer", "sprite": "enemies/archer", "role": "ranged", "rank": "fodder",
		"hp": 26.0,  # TUNING (not in GDD) Necropathy 18
		"damage": 6.0,  # TUNING (not in GDD)
		"interval": 2.2,  # TUNING (not in GDD)
		"range": 4.0, "speed": 55.0, "radius": 9.0, "mass": 0.7, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/enemy_arrow", "shot_speed": 330.0,  # TUNING (not in GDD) Necropathy 230 px/s
		"prefers": {"caster": 0.4, "support": 0.4},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# GDD §5.2 Act I rule: "Chaplains heal".
	"chaplain": {
		"name": "Covenant Chaplain", "sprite": "enemies/chaplain", "role": "support", "rank": "fodder",
		"hp": 44.0,  # TUNING (not in GDD) Necropathy 32
		"damage": 3.0,  # TUNING (not in GDD)
		"heal": 9.0,  # TUNING (not in GDD) Necropathy heal_amount 3, every 5 s
		"interval": 2.5,  # TUNING (not in GDD)
		"range": 3.0, "speed": 48.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/priest_bolt", "shot_speed": 300.0,  # TUNING (not in GDD)
	},
	# GDD §5.2 Act I rule: "Purifiers deal bonus damage to undead".
	"purifier": {
		"name": "Purifier", "sprite": "enemies/purifier", "role": "skirmisher", "rank": "fodder",
		"hp": 36.0,  # TUNING (not in GDD) Necropathy 26, fragile on purpose
		"damage": 6.0,  # TUNING (not in GDD)
		"interval": 1.0,  # TUNING (not in GDD)
		"range": 1.0, "speed": 66.0, "radius": 10.0, "mass": 0.9, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"undead_mult": 1.5,  # GDD §5.2 / Necropathy undead_damage_mult 1.5
		"prefers": {"support": 0.3, "caster": 0.3},  # TUNING (not in GDD)
	},
	# Necropathy: "Heavy charging melee" (the charge is a later boss-kit style ability).
	"templar": {
		"name": "Templar Knight", "sprite": "enemies/templar", "role": "frontline", "rank": "elite",
		"hp": 120.0,  # TUNING (not in GDD) Necropathy 65
		"damage": 11.0,  # TUNING (not in GDD)
		"interval": 1.3,  # TUNING (not in GDD)
		"range": 1.0, "speed": 46.0, "radius": 13.0, "mass": 3.0, "armour": 0.3,  # TUNING (not in GDD) Necropathy mass 3 / armor 0.3
		"attack": "melee", "sound": "enemy_hit",
	},
}

## Act id -> enemy table for FormationBuilder: role -> Array of
## [kind id, weight (relative, > 0), first wave it may appear (1..)].
## A template slot of a role with no eligible kind falls back through
## FormationData.ROLE_FALLBACK.
const ACTS: Dictionary = {
	"covenant": {
		"frontline": [["footman", 3.0, 1], ["templar", 1.0, 4]],  # TUNING (not in GDD)
		"skirmisher": [["recruit", 3.0, 1], ["purifier", 2.0, 2]],  # TUNING (not in GDD)
		"ranged": [["archer", 1.0, 1]],  # TUNING (not in GDD)
		"support": [["chaplain", 1.0, 3]],  # TUNING (not in GDD)
	},
}
