## Act VII, the Necropolis Dynasty (GDD §7.3; Necropathy's Dynasty act,
## Gravewatch's scripts/data/acts/dynasty_act_data.gd): the wrapped dead who
## return, khopesh guards and Nile archers, jackal warriors, Bastet's hunters,
## stone statues, and the gods of the dead. Merged by CampaignData.ACT_FILES:
## ACT (the act row), STAGES (its three stages, CampaignData.STAGES keys) and
## KINDS (its enemy kinds, UnitData / EnemyData keys). Sprites are Necropathy's
## dynasty/ art (copied from Gravewatch). Relative stats only: HP and damage are
## E_0 values on Act I's scale. Data only, no logic.
##
## Extra enemy row key of this act (read by the act rule, rules/rebirth.gd):
##   rebirth — optional bool: the kind returns once after it falls (Rebirth),
##             unless the killing blow was area damage. In waves 6-9 every
##             fodder / elite returns (the rule at full strength).
##
## No act-only traits: the kinds reuse lash (the khopesh's spinning slash),
## mark_strike (the heka priest's gold glyph), corsair/lunge (the jackal's spear),
## shogunate/ambush (Bastet's hunter dives through the sand), shogunate/grapple
## (the crocodile's jaws). Kits (scripts/enemies/bosses/): sand_colossus,
## lion_warden, devourers_whelp, anubis, sekhmet, osiris.
extends RefCounted

## The act row (CampaignData.ACTS keys, plus rule_id / rule_args).
const ACT: Dictionary = {
	"id": "dynasty", "name": "the Necropolis Dynasty", "numeral": "VII",  # GDD §7.3
	"stages": ["necropolis", "lioness_temple", "two_truths"],  # GDD §7.3 (Necropathy's Act VII stages)
	"rule": "Rebirth: fallen enemies return once unless killed by area damage",  # GDD §5.2
	"rule_kinds": ["dyn_mummy", "khopesh_guard", "jackal_warrior"],  # TUNING (not in GDD) the returning dead weigh more in waves 6-9
	"rule_id": "rebirth",  # GDD §5.2
	"rule_args": {
		"rise_s": 2.5,  # TUNING (not in GDD) seconds the gold Name lies on the body before it rises (Necropathy Rebirth 4 s)
		"rise_hp": 0.5,  # TUNING (not in GDD) share of max HP it returns with (Necropathy RISE_HP 0.5)
		"all_full": true,  # TUNING (not in GDD) waves 6-9: every fodder / elite returns, not only "rebirth" rows
	},
}

## Stage id -> row (CampaignData.STAGES keys).
const STAGES: Dictionary = {
	"necropolis": {
		"name": "the Necropolis of Sand", "floor": "tiles/necropolis_dunes",  # GDD §7.3 (Necropathy necropolis; Gravewatch tile)
		"miniboss": "sand_colossus", "boss": "anubis",  # GDD §7.2 / Gravewatch CLAUDE.md Act VII row
		"table": {
			"frontline": [["dyn_mummy", 3.0, 1], ["khopesh_guard", 1.5, 2]],  # TUNING (not in GDD)
			"skirmisher": [["dyn_mummy_runner", 2.0, 1], ["scarab_swarm", 1.5, 1], ["jackal_warrior", 1.0, 3]],  # TUNING (not in GDD)
			"ranged": [["nile_archer", 1.0, 1]],  # TUNING (not in GDD)
			"support": [["embalmer", 1.0, 3]],  # TUNING (not in GDD)
			"caster": [["heka_priest", 1.0, 5]],  # TUNING (not in GDD)
		},
	},
	"lioness_temple": {
		"name": "the Temple of the Lioness", "floor": "tiles/lioness_temple_avenue",  # GDD §7.3 (Necropathy lioness_temple; Gravewatch tile)
		"miniboss": "lion_warden", "boss": "sekhmet",  # GDD §7.2 / Gravewatch CLAUDE.md Act VII row
		"table": {
			"frontline": [["khopesh_guard", 2.0, 1], ["dyn_mummy", 2.0, 1], ["awakening_statue", 1.0, 3]],  # TUNING (not in GDD)
			"skirmisher": [["bastet_hunter", 1.5, 1], ["dyn_mummy_runner", 1.5, 1], ["jackal_warrior", 1.0, 2]],  # TUNING (not in GDD)
			"ranged": [["nile_archer", 1.0, 1]],  # TUNING (not in GDD)
			"support": [["embalmer", 1.0, 2]],  # TUNING (not in GDD)
			"caster": [["heka_priest", 1.0, 2]],  # TUNING (not in GDD)
		},
	},
	"two_truths": {
		"name": "the Hall of Two Truths", "floor": "tiles/two_truths_scales",  # GDD §7.3 (Necropathy two_truths; Gravewatch tile)
		"miniboss": "devourers_whelp", "boss": "osiris",  # GDD §7.2 / Gravewatch CLAUDE.md Act VII row
		"table": {
			"frontline": [["khopesh_guard", 2.0, 1], ["crocodile_warden", 1.5, 1], ["awakening_statue", 1.0, 2], ["dyn_mummy", 1.0, 1]],  # TUNING (not in GDD)
			"skirmisher": [["jackal_warrior", 1.5, 1], ["bastet_hunter", 1.0, 2], ["scarab_swarm", 1.0, 1]],  # TUNING (not in GDD)
			"ranged": [["nile_archer", 1.0, 1]],  # TUNING (not in GDD)
			"support": [["embalmer", 1.0, 1]],  # TUNING (not in GDD)
			"caster": [["heka_priest", 1.0, 1]],  # TUNING (not in GDD)
		},
	},
}

## Kind id -> row (UnitData / EnemyData keys; trait_args documented in the trait files).
const KINDS: Dictionary = {
	# The wrapped dead (Necropathy "mummy"): a slow shambler that returns; the act's rule kind.
	"dyn_mummy": {
		"name": "Mummy", "sprite": "dynasty/mummy", "role": "frontline", "rank": "fodder",
		"hp": 48.0, "damage": 6.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 78 / 7
		"range": 1.0, "speed": 40.0, "radius": 10.0, "mass": 1.2, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"rebirth": true,  # GDD §5.2 Rebirth
	},
	# The wrapped dead, female (Necropathy "mummy_female"): a faster walker that returns.
	"dyn_mummy_runner": {
		"name": "Hurrying Mummy", "sprite": "dynasty/mummy_female", "role": "skirmisher", "rank": "fodder",
		"hp": 34.0, "damage": 5.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 56 / 6
		"range": 1.0, "speed": 58.0, "radius": 9.0, "mass": 0.9, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"rebirth": true,  # GDD §5.2 Rebirth
	},
	# Sacred scarabs (Necropathy "scarab_swarm"): a fast, thin swarm; beasts do not return.
	"scarab_swarm": {
		"name": "Scarab Swarm", "sprite": "dynasty/scarab_swarm", "role": "skirmisher", "rank": "fodder",
		"hp": 26.0, "damage": 3.0, "interval": 0.7,  # TUNING (not in GDD) Gravewatch 40 / 4
		"range": 1.0, "speed": 74.0, "radius": 9.0, "mass": 0.5, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.3, "support": 0.3},  # TUNING (not in GDD)
	},
	# Khopesh Guard (Necropathy "khopesh_guard"): the spinning slash cuts a second body; returns.
	"khopesh_guard": {
		"name": "Khopesh Guard", "sprite": "dynasty/khopesh_guard", "role": "frontline", "rank": "fodder",
		"hp": 68.0, "damage": 8.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 150 / 12
		"range": 1.0, "speed": 44.0, "radius": 11.0, "mass": 1.4, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "lash", "trait_args": {"reach_px": 34.0, "second_mult": 0.6},  # TUNING (not in GDD) Gravewatch cleave 0.6
		"rebirth": true,  # GDD §5.2 Rebirth
	},
	# Nile Archer (Necropathy "nile_archer"): shoots from the column.
	"nile_archer": {
		"name": "Nile Archer", "sprite": "dynasty/nile_archer", "role": "ranged", "rank": "fodder",
		"hp": 32.0, "damage": 7.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 80 / 16 per 8 s volley
		"range": 5.0, "speed": 46.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/enemy_arrow", "shot_speed": 480.0,  # TUNING (not in GDD)
		"prefers": {"caster": 0.3, "support": 0.3},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# Heka Priest (Necropathy "heka_priest"): writes a gold glyph that weakens what stands in it.
	"heka_priest": {
		"name": "Heka Priest", "sprite": "dynasty/heka_priest", "role": "caster", "rank": "fodder",
		"hp": 44.0, "damage": 6.0, "interval": 1.4,  # TUNING (not in GDD) Gravewatch 160 / 6
		"range": 3.0, "speed": 40.0, "radius": 11.0, "mass": 1.0, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/priest_bolt", "shot_speed": 300.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"trait": "mark_strike",
		"trait_args": {"first_s": 2.0, "every_s": 9.0, "tele_s": 1.2, "pick": "densest", "r_tiles": 1.4, "mult": 0.8,
			"status": "weaken", "status_s": 4.0, "fx": "holy_impact"},  # TUNING (not in GDD) Gravewatch glyph every 9 s, x0.6 for 5 s
	},
	# Embalmer (Necropathy "embalmer"): she tends the column's wounds.
	"embalmer": {
		"name": "Embalmer", "sprite": "dynasty/embalmer", "role": "support", "rank": "fodder",
		"hp": 46.0, "damage": 3.0, "interval": 1.6, "heal": 8.0,  # TUNING (not in GDD) Gravewatch heal 16 per 2.6 s
		"range": 3.0, "speed": 44.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Jackal Warrior (Necropathy "jackal_warrior"): a spear lunge through the line; returns.
	"jackal_warrior": {
		"name": "Jackal Warrior", "sprite": "dynasty/jackal_warrior", "role": "skirmisher", "rank": "elite",
		"hp": 120.0, "damage": 11.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 320 / 14
		"range": 1.2, "speed": 54.0, "radius": 12.0, "mass": 1.6, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "corsair/lunge",
		"trait_args": {"first_s": 3.0, "every_s": 9.0, "reach_tiles": 3.5, "charge_tele_s": 0.6, "charge_s": 0.4,
			"charge_len_tiles": 4.5, "charge_w_px": 6.0, "charge_mult": 1.8, "charge_stun_s": 0.3},  # TUNING (not in GDD) Gravewatch lunge every 11 s, 30 dmg
		"rebirth": true,  # GDD §5.2 Rebirth
	},
	# Bastet Hunter (Necropathy "bastet_hunter"): dives into the sand and comes up behind the lines.
	"bastet_hunter": {
		"name": "Bastet Hunter", "sprite": "dynasty/bastet_hunter", "role": "skirmisher", "rank": "elite",
		"hp": 105.0, "damage": 11.0, "interval": 0.9,  # TUNING (not in GDD) Gravewatch 330 / 13
		"range": 1.0, "speed": 62.0, "radius": 11.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.4, "support": 0.4, "ranged": 0.3},  # TUNING (not in GDD)
		"trait": "shogunate/ambush", "trait_args": {"at_s": 2.5, "behind_px": 26.0},  # TUNING (not in GDD) Gravewatch sand dive first 2.5 s
	},
	# Crocodile Warden (Necropathy "crocodile_warden"): a heavy whose jaws hold the body it bites; returns.
	"crocodile_warden": {
		"name": "Crocodile Warden", "sprite": "dynasty/crocodile_warden", "role": "frontline", "rank": "elite",
		"hp": 210.0, "damage": 15.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 560 / 20
		"range": 1.1, "speed": 34.0, "radius": 15.0, "mass": 4.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/grapple", "trait_args": {"every": 3, "hold_s": 1.5},  # TUNING (not in GDD) Gravewatch grapple_every 3, 1.8 s
		"rebirth": true,  # GDD §5.2 Rebirth
	},
	# Awakening Statue (Necropathy "ushabti_statue"): a stone servant woken from its row; thick stone.
	"awakening_statue": {
		"name": "Awakening Statue", "sprite": "dynasty/ushabti_statue", "role": "frontline", "rank": "elite",
		"hp": 200.0, "damage": 13.0, "interval": 1.4,  # TUNING (not in GDD) Gravewatch 620 / 16
		"range": 1.0, "speed": 30.0, "radius": 12.0, "mass": 4.0, "armour": 0.4,  # TUNING (not in GDD) Necropathy flat armour 7
		"attack": "melee", "sound": "enemy_hit",
	},
	# Sekhmet's red-wine jar (Necropathy "wine_jar"): she drinks while it stands.
	"wine_jar": {
		"name": "Red Wine Jar", "sprite": "dynasty/canopic_jar", "role": "support", "rank": "fodder",
		"tint": Color(1.0, 0.45, 0.45),  # Gravewatch: the canopic jar, wine red (view only)
		"hp": 110.0, "damage": 0.0, "interval": 60.0,  # TUNING (not in GDD) Gravewatch 700; it never strikes (one empty "blow" a minute)
		"range": 1.0, "speed": 0.0, "radius": 12.0, "mass": 10.0, "armour": 0.0,  # TUNING (not in GDD) it stands where it was set
		"attack": "melee",
	},
	# ---------------------------------------------------------------- minibosses (wave 5)
	# The Necropolis' (Necropathy sand_colossus): a ground slam that stuns, and a sandstorm that blinds.
	"sand_colossus": {
		"name": "The Sand Colossus", "sprite": "dynasty/sand_colossus", "role": "frontline", "rank": "miniboss",
		"hp": 640.0, "damage": 14.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 4000 / 26
		"range": 1.3, "speed": 26.0, "radius": 22.0, "mass": 10.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "sand_colossus",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["slam", 1], ["sandstorm", 1]],  # TUNING (not in GDD) Gravewatch slam every 8 s
			"slam_r_tiles": 2.4, "slam_tele_s": 1.2, "slam_mult": 1.8, "slam_stun_s": 1.2,  # TUNING (not in GDD) Gravewatch radius 110 px, disable 1.6
			"storm": 2, "storm_r_tiles": 1.6, "storm_tele_s": 1.2, "storm_mult": 0.8, "storm_weaken_s": 4.0,  # TUNING (not in GDD) the slam "blinds"
		},
	},
	# The Temple's (Necropathy lion_warden): a slam, and a roar that drives the column on.
	"lion_warden": {
		"name": "The Lion Warden", "sprite": "dynasty/lion_warden", "role": "frontline", "rank": "miniboss",
		"hp": 660.0, "damage": 14.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 5800 / 28
		"range": 1.3, "speed": 28.0, "radius": 22.0, "mass": 10.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "lion_warden",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["slam", 1], ["roar", 1]],  # TUNING (not in GDD) Gravewatch slam every 9 s, roar every 12 s
			"slam_r_tiles": 2.4, "slam_tele_s": 1.2, "slam_mult": 1.8, "slam_stun_s": 1.0,  # TUNING (not in GDD) Gravewatch radius 110 px
			"roar_r_tiles": 5.0, "roar_s": 4.0,  # TUNING (not in GDD) Gravewatch roar 220 px, haste x1.4 for 4 s
		},
	},
	# The Hall's (Necropathy devourers_whelp): it eats the fallen and grows stronger; a snapping lunge.
	"devourers_whelp": {
		"name": "The Devourer's Whelp", "sprite": "dynasty/devourers_whelp", "role": "skirmisher", "rank": "miniboss",
		"hp": 580.0, "damage": 14.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 3200 / 26
		"range": 1.2, "speed": 40.0, "radius": 20.0, "mass": 8.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "devourers_whelp",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.0, "attacks": [["devour", 1], ["lunge", 1]],  # TUNING (not in GDD)
			"devour_r_tiles": 3.0, "devour_tele_s": 0.8, "devour_heal": 0.06, "devour_max": 4, "devour_frenzy_s": 5.0,  # TUNING (not in GDD) Gravewatch heal 0.025 per corpse, haste to x1.5
			"charge_tele_s": 0.8, "charge_s": 0.45, "charge_len_tiles": 6.0, "charge_w_px": 8.0, "charge_mult": 1.8, "charge_stun_s": 0.5,  # TUNING (not in GDD)
		},
	},
	# ---------------------------------------------------------------- bosses (wave 10)
	# Anubis, Opener of the Way (Necropathy): the Procession, the Embalming, the Jackal.
	"anubis": {
		"name": "Anubis, Opener of the Way", "sprite": "dynasty/anubis", "role": "frontline", "rank": "boss",
		"hp": 1040.0, "damage": 14.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 15500 / 30; probe (DECISIONS A7-4): 960 fell at k 0.5
		"range": 1.4, "speed": 30.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "anubis",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Necropathy embalm_hp 0.66, jackal_hp 0.33)
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.75],  # TUNING (not in GDD)
			"attacks": [["procession", 1], ["embalm", 2], ["jackal", 3]],  # GDD §7.2 (Necropathy's three phases)
			"procession": [["dyn_mummy", 3], ["dyn_mummy_runner", 1]], "procession_tele_s": 1.0, "procession_gap_px": 26.0,  # TUNING (not in GDD) Gravewatch marchers 5
			"embalm_n": 3, "embalm_r_tiles": 8.0, "embalm_tele_s": 1.2, "embalm_hp": 0.5,  # TUNING (not in GDD) Gravewatch embalm_rise 0.5
			"charge_tele_s": 0.7, "charge_s": 0.5, "charge_len_tiles": 8.0, "charge_w_px": 10.0, "charge_mult": 2.2, "charge_stun_s": 0.5,  # TUNING (not in GDD) Gravewatch lunge 70 dmg
		},
	},
	# Sekhmet, the Lioness of Retribution (Necropathy): the Hunt, the Red Wind, the Feast.
	"sekhmet": {
		"name": "Sekhmet, the Lioness of Retribution", "sprite": "dynasty/sekhmet", "role": "skirmisher", "rank": "boss",
		"hp": 940.0, "damage": 14.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 10000 / 32
		"range": 1.2, "speed": 40.0, "radius": 20.0, "mass": 8.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "sekhmet",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Necropathy wind_hp 0.66, feast_hp 0.33)
			"first_s": 3.0, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["leap", 1], ["red_wind", 2], ["feast", 3]],  # GDD §7.2 (Necropathy's Hunt, Red Wind and Feast)
			"leap_r_tiles": 1.8, "leap_tele_s": 0.9, "leap_mult": 2.0, "leap_stun_s": 1.0, "leap_s": 0.25,  # TUNING (not in GDD) Gravewatch leap 90 px, 60 dmg, disable 1.6
			"wind_r_tiles": 5.0, "wind_s": 6.0,  # TUNING (not in GDD) Gravewatch wind_haste 1.3: frenzy on her and her kin
			"feast_kind": "wine_jar", "feast": [["wine_jar", 2]], "feast_tele_s": 1.0, "feast_gap_px": 50.0,  # TUNING (not in GDD) Gravewatch three jars
			"drink_every_s": 1.0, "drink_heal": 0.015, "stumble_s": 3.0,  # TUNING (not in GDD) Gravewatch drink 2% / 4 s, stumble 5 s
		},
	},
	# Osiris and Ammit (Necropathy): the Judge, the Weighing, the Devourer; one body, one health bar.
	"osiris": {
		"name": "Osiris and Ammit", "sprite": "dynasty/osiris", "role": "caster", "rank": "boss",
		"hp": 1000.0, "damage": 13.0, "interval": 1.4,  # TUNING (not in GDD) Gravewatch 18000 / 34
		"range": 3.0, "speed": 24.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 300.0, "splash": 1.0,  # TUNING (not in GDD) the crook's light
		"sound": "mage_burst",
		"kit": "osiris",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Necropathy: the Judge; the Weighing; ammit_hp 0.4 -> the Devourer at the third)
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["judge", 1], ["court", 1], ["devour", 3]],  # GDD §7.2
			"glyphs": 3, "glyph_r_tiles": 1.4, "glyph_tele_s": 1.3, "glyph_mult": 1.2, "glyph_weaken_s": 5.0,  # TUNING (not in GDD) Gravewatch glyphs 3, x0.55 for 6 s
			"court": [["khopesh_guard", 2], ["embalmer", 1]], "court_tele_s": 1.0, "court_gap_px": 28.0,  # TUNING (not in GDD) Gravewatch court
			"weigh_n": 4, "weigh_r_tiles": 10.0, "weigh_tele_s": 1.5, "weigh_hp": 0.6,  # TUNING (not in GDD) Gravewatch weigh_rise 0.6
			"ammit_kind": "ammit", "ammit_dmg": 1.3,  # TUNING (not in GDD) phase 3: the Devourer
			"charge_tele_s": 0.7, "charge_s": 0.5, "charge_len_tiles": 8.0, "charge_w_px": 10.0, "charge_mult": 2.4, "charge_stun_s": 0.6,  # TUNING (not in GDD) Gravewatch charge 90
			"eat_heal": 0.03,  # TUNING (not in GDD) share of max HP Ammit heals per undead the charge kills
		},
	},
	# Ammit the Devourer: Osiris's third phase (the boss row is swapped to this one; never in a table).
	"ammit": {
		"name": "Ammit the Devourer", "sprite": "dynasty/ammit", "role": "skirmisher", "rank": "boss",
		"hp": 1000.0, "damage": 13.0, "interval": 1.0,  # TUNING (not in GDD) HP is kept from Osiris (transform)
		"range": 1.2, "speed": 48.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD) Gravewatch ammit_speed x1.7
		"attack": "melee", "sound": "enemy_hit",
		"kit": "osiris", "kit_args": {},  # the swap keeps the unit's kit and kit_args (transform() changes the row only)
	},
}
