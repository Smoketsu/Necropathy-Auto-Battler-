## Act VIII, the Olympian Republic (GDD §7.3; Necropathy's Act IV "pantheon",
## Gravewatch's scripts/data/acts/pantheon_act_data.gd): Greek gods commanding
## Roman legions; hoplites lock shields, heroes grow with glory, the gods strike
## the field. Merged by CampaignData.ACT_FILES: ACT (the act row), STAGES (its
## three stages, CampaignData.STAGES keys plus "wrath") and KINDS (its enemy
## kinds, UnitData / EnemyData keys). Sprites are Necropathy's pantheon/ and
## bosses/ art (copied from Gravewatch). Relative stats only: HP and damage are
## E_0 values on Act I's scale. Data only, no logic.
##
## Extra stage key of this act:
##   wrath — the god of Wrath of the Gods on this stage (scripts/enemies/rules/wrath.gd):
##           {"name": shown text, "fx": effect strip id, "status": CombatData id ("" = none)}.
## Traits of this act (trait_args documented in the trait files):
##   shield_front          — the Phalanx: hits from the front are cut (hoplites, legionaries, wardens).
##   pantheon/glory        — the Hero grows with every undead it fells.
##   mark_strike           — the Cyclops's boulder, the Gorgon's petrifying gaze.
##   shogunate/ambush      — the Amazon leaps behind the undead lines once.
##   shogunate/smash       — the Bronze Titan's stomp every third blow.
## Kits (scripts/enemies/bosses/): Polyphemus reuses shuten_doji (boulders, stomp),
## Ares reuses general_left (spear charge, war cry); cerberus, achilles, zeus, hades.
extends RefCounted

## The act row (CampaignData.ACTS keys, plus rule_id / rule_args).
const ACT: Dictionary = {
	"id": "pantheon", "name": "the Olympian Republic", "numeral": "VIII",  # GDD §7.3
	"stages": ["ilion", "olympus", "underworld"],  # GDD §7.3 (Necropathy's Act IV stages)
	"rule": "Wrath of the Gods: telegraphed strikes hit both armies",  # GDD §5.2 open row; DECISIONS A8-1
	"rule_kinds": ["hoplite", "legionary", "shade_hoplite"],  # TUNING (not in GDD) the phalanx holds while the gods strike
	"rule_id": "wrath",  # DECISIONS A8-1
	"rule_args": {
		"first_s": 4.0,  # TUNING (not in GDD) s to the first strike
		"every_s": 9.0,  # TUNING (not in GDD) s between strikes (Gravewatch wrath every 9-12 s)
		"every_full_s": 6.0,  # TUNING (not in GDD) s between strikes in waves 6-9 (GDD §7.1 the rule at full strength)
		"tele_s": 1.4,  # TUNING (not in GDD) s of warning (Gravewatch delay 1.3-1.5)
		"r_tiles": 1.6,  # TUNING (not in GDD) circle radius (tiles; Gravewatch 50-60 px)
		"hp_frac": 0.15,  # TUNING (not in GDD) share of each unit's max HP a strike deals
		"boss_mult": 0.25,  # TUNING (not in GDD) x that on bosses and minibosses (Gravewatch boss_mult)
		"status_s": 1.0,  # TUNING (not in GDD) s of the stage's status
	},
}

## Stage id -> row (CampaignData.STAGES keys, plus "wrath").
const STAGES: Dictionary = {
	"ilion": {
		"name": "the Shores of Ilion", "floor": "tiles/ilion_beach",  # GDD §7.3 (Necropathy ilion; Gravewatch tile)
		"miniboss": "polyphemus", "boss": "achilles",  # GDD §7.2 / Gravewatch CLAUDE.md Act VIII row
		"wrath": {"name": "Poseidon's Wave", "fx": "tide_splash", "status": "chill"},  # TUNING (not in GDD) Gravewatch wrath "wave" on Ilion
		"table": {
			"frontline": [["hoplite", 3.0, 1], ["legionary", 1.5, 3], ["cyclops", 0.8, 4]],  # TUNING (not in GDD)
			"skirmisher": [["wolf_of_rome", 2.0, 1], ["shade_of_dead", 1.5, 1]],  # TUNING (not in GDD)
			"ranged": [["centaur_archer", 1.2, 2]],  # TUNING (not in GDD)
		},
	},
	"olympus": {
		"name": "Mount Olympus", "floor": "tiles/olympus_terrace",  # GDD §7.3 (Necropathy olympus; Gravewatch tile)
		"miniboss": "ares", "boss": "zeus",  # GDD §7.2 / Gravewatch CLAUDE.md Act VIII row
		"wrath": {"name": "Zeus's Lightning", "fx": "beam_hit", "status": "stun"},  # TUNING (not in GDD) Gravewatch wrath "lightning" on Olympus
		"table": {
			"frontline": [["hoplite", 2.0, 1], ["pan_hero", 1.2, 2]],  # TUNING (not in GDD)
			"skirmisher": [["moon_hound", 2.0, 1], ["amazon", 1.2, 3]],  # TUNING (not in GDD)
			"ranged": [["centaur_archer", 1.2, 1]],  # TUNING (not in GDD)
			"caster": [["gorgon", 1.0, 3]],  # TUNING (not in GDD)
		},
	},
	"underworld": {
		"name": "the Asphodel Underworld", "floor": "tiles/underworld_asphodel",  # GDD §7.3 (Necropathy underworld; Gravewatch tile)
		"miniboss": "cerberus", "boss": "hades",  # GDD §7.2 / Gravewatch CLAUDE.md Act VIII row
		"wrath": {"name": "Hades' Fissures", "fx": "abyssal_burst", "status": "weaken"},  # TUNING (not in GDD) Gravewatch wrath "fissure" in the Underworld
		"table": {
			"frontline": [["shade_hoplite", 3.0, 1], ["pan_hero", 1.0, 2], ["bronze_titan", 0.8, 4]],  # TUNING (not in GDD)
			"skirmisher": [["shade_of_dead", 2.5, 1]],  # TUNING (not in GDD)
			"ranged": [["shade_archer", 1.5, 1]],  # TUNING (not in GDD)
		},
	},
}

## Kind id -> row (UnitData / EnemyData keys; trait_args documented in the trait files).
const KINDS: Dictionary = {
	# Shade of the Dead (Necropathy): a hooded ghost of Troy's dead; its touch is the grave's chill.
	"shade_of_dead": {
		"name": "Shade of the Dead", "sprite": "pantheon/shade_of_dead", "role": "skirmisher", "rank": "fodder",
		"hp": 40.0, "damage": 5.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 70 / 3
		"range": 1.0, "speed": 58.0, "radius": 9.0, "mass": 0.5, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"hit_status": ["chill", 1.5, 0.6],  # TUNING (not in GDD) a ghost's chill
	},
	# Wolf of Rome (Necropathy): bronze wolves in packs, fast to the back line.
	"wolf_of_rome": {
		"name": "Wolf of Rome", "sprite": "pantheon/wolf_of_rome", "role": "skirmisher", "rank": "fodder",
		"hp": 48.0, "damage": 7.0, "interval": 0.9,  # TUNING (not in GDD) Gravewatch 90 / 7
		"range": 1.0, "speed": 74.0, "radius": 9.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD) Necropathy "fast lunges"
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"ranged": 0.3, "caster": 0.3},  # TUNING (not in GDD)
	},
	# Moon Hound (Necropathy): Artemis's lean hounds on Olympus.
	"moon_hound": {
		"name": "Moon Hound", "sprite": "pantheon/moon_hound", "role": "skirmisher", "rank": "fodder",
		"hp": 42.0, "damage": 6.0, "interval": 0.85,  # TUNING (not in GDD) Gravewatch 80 / 6
		"range": 1.0, "speed": 78.0, "radius": 8.0, "mass": 0.7, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"ranged": 0.3, "caster": 0.3},  # TUNING (not in GDD)
	},
	# Hoplite (Necropathy): the Phalanx; the shield front cuts every hit from ahead.
	"hoplite": {
		"name": "Hoplite", "sprite": "pantheon/hoplite", "role": "frontline", "rank": "fodder",
		"hp": 70.0, "damage": 8.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 170 / 10
		"range": 1.4, "speed": 42.0, "radius": 11.0, "mass": 1.8, "armour": 0.15,  # TUNING (not in GDD) the spear outreaches a sword
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shield_front", "trait_args": {"front_mult": 0.45},  # TUNING (not in GDD) GDD §7.3 "heavily reduced damage from the front" (Gravewatch 0.35)
	},
	# Legionary (Necropathy): the Phalanx with the testudo; a heavier shield.
	"legionary": {
		"name": "Legionary", "sprite": "pantheon/legionary", "role": "frontline", "rank": "elite",
		"hp": 130.0, "damage": 11.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 180 / 11
		"range": 1.0, "speed": 40.0, "radius": 11.0, "mass": 2.0, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shield_front", "trait_args": {"front_mult": 0.35},  # TUNING (not in GDD) Gravewatch front_mult 0.35
	},
	# Shade Hoplite: a hoplite of the dead, pale and quicker (the Hoplite's look, tinted).
	"shade_hoplite": {
		"name": "Shade Hoplite", "sprite": "pantheon/hoplite", "role": "frontline", "rank": "fodder", "tint": Color(0.6, 0.8, 1.0, 0.85),  # TUNING (not in GDD) Gravewatch's ghost tint
		"hp": 60.0, "damage": 7.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 150 / 9
		"range": 1.4, "speed": 46.0, "radius": 11.0, "mass": 1.6, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shield_front", "trait_args": {"front_mult": 0.5},  # TUNING (not in GDD) Gravewatch 0.4
	},
	# Centaur Archer (Necropathy): fires while it gallops.
	"centaur_archer": {
		"name": "Centaur Archer", "sprite": "pantheon/centaur_archer", "role": "ranged", "rank": "fodder",
		"hp": 45.0, "damage": 10.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 4.5, "speed": 56.0, "radius": 13.0, "mass": 2.0, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/enemy_arrow", "shot_speed": 520.0,  # TUNING (not in GDD) Gravewatch speed 520
		"prefers": {"caster": 0.3, "support": 0.3},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# Shade Archer (Necropathy): the archers of Troy's dead (the Underworld's ranged kind).
	"shade_archer": {
		"name": "Shade Archer", "sprite": "pantheon/shade_archer", "role": "ranged", "rank": "fodder",
		"hp": 34.0, "damage": 9.0, "interval": 1.5,  # TUNING (not in GDD)
		"range": 4.5, "speed": 48.0, "radius": 10.0, "mass": 0.6, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/enemy_arrow", "shot_speed": 480.0,  # TUNING (not in GDD) Gravewatch speed 480
		"prefers": {"caster": 0.3, "support": 0.3},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# Hero (Necropathy "Hero"): a demigod; Glory: every undead it fells makes it stronger.
	"pan_hero": {
		"name": "Hero", "sprite": "pantheon/hero", "role": "frontline", "rank": "elite",
		"hp": 150.0, "damage": 13.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 540 / 18
		"range": 1.0, "speed": 48.0, "radius": 12.0, "mass": 2.5, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "pantheon/glory", "trait_args": {"dmg_gain": 0.2, "hp_gain": 0.15, "max_stacks": 5},  # TUNING (not in GDD) Gravewatch hp_gain 0.2, max 5
	},
	# Cyclops (Necropathy): hurls boulders onto the densest knot (a telegraphed landing circle).
	"cyclops": {
		"name": "Cyclops", "sprite": "pantheon/cyclops", "role": "frontline", "rank": "elite",
		"hp": 240.0, "damage": 18.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 720 / 22
		"range": 1.2, "speed": 30.0, "radius": 16.0, "mass": 5.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "mark_strike",
		"trait_args": {"first_s": 3.0, "every_s": 9.0, "tele_s": 1.4, "pick": "densest", "r_tiles": 1.4, "mult": 1.8,
			"status": "stun", "status_s": 0.6, "fx": "golem_slam"},  # TUNING (not in GDD) Gravewatch throw every 9 s, delay 1.4
	},
	# Amazon (Necropathy): leaps over the front line onto the undead behind it.
	"amazon": {
		"name": "Amazon", "sprite": "pantheon/amazon", "role": "skirmisher", "rank": "elite",
		"hp": 120.0, "damage": 13.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 440 / 16
		"range": 1.0, "speed": 66.0, "radius": 12.0, "mass": 1.5, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.4, "support": 0.4, "ranged": 0.3},  # TUNING (not in GDD)
		"trait": "shogunate/ambush", "trait_args": {"at_s": 2.0, "behind_px": 26.0},  # TUNING (not in GDD) Gravewatch leap_first 1 s
	},
	# Gorgon (Necropathy): her gaze turns the deepest undead to stone (a telegraphed circle, a long stun).
	"gorgon": {
		"name": "Gorgon", "sprite": "pantheon/gorgon", "role": "caster", "rank": "elite",
		"hp": 100.0, "damage": 9.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 400 / 10
		"range": 3.0, "speed": 40.0, "radius": 12.0, "mass": 1.2, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/radiant_bolt", "shot_speed": 380.0,  # TUNING (not in GDD) Gravewatch gaze speed 420
		"sound": "mage_burst",
		"trait": "mark_strike",
		"trait_args": {"first_s": 3.0, "every_s": 11.0, "tele_s": 1.1, "pick": "deepest", "r_tiles": 1.0, "mult": 0.8,
			"status": "stun", "status_s": 2.0, "fx": "frost_shatter"},  # TUNING (not in GDD) Gravewatch gaze every 11 s, petrify 2.5 s
	},
	# Bronze Titan (Necropathy): the colossus; every third blow stomps a circle and stuns.
	"bronze_titan": {
		"name": "Bronze Titan", "sprite": "pantheon/bronze_titan", "role": "frontline", "rank": "elite",
		"hp": 300.0, "damage": 20.0, "interval": 1.7,  # TUNING (not in GDD) Gravewatch 1150 / 28
		"range": 1.2, "speed": 26.0, "radius": 18.0, "mass": 7.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/smash", "trait_args": {"every": 3, "r_tiles": 1.5, "tele_s": 0.7, "mult": 1.6, "stun_s": 1.0},  # TUNING (not in GDD) Gravewatch stomp_every 3, stun 1.4
	},
	# Achilles' Myrmidon guard: hoplites he calls into a shield wall (the Hoplite's look, dark bronze).
	"myrmidon_guard": {
		"name": "Myrmidon of Achilles", "sprite": "pantheon/hoplite", "role": "frontline", "rank": "fodder", "tint": Color(0.8, 0.7, 0.55),  # TUNING (not in GDD)
		"hp": 90.0, "damage": 10.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 260 / 12
		"range": 1.4, "speed": 44.0, "radius": 11.0, "mass": 2.0, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shield_front", "trait_args": {"front_mult": 0.35},  # TUNING (not in GDD) Gravewatch 0.3
	},
	# Tartarus Warden: Hades' ring of the dead (the Legionary's look, Tartarus dark).
	"tartarus_warden": {
		"name": "Tartarus Warden", "sprite": "pantheon/legionary", "role": "frontline", "rank": "fodder", "tint": Color(0.5, 0.45, 0.7),  # TUNING (not in GDD) Gravewatch tint
		"hp": 150.0, "damage": 11.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 650 / 14
		"range": 1.0, "speed": 36.0, "radius": 12.0, "mass": 3.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shield_front", "trait_args": {"front_mult": 0.4},  # TUNING (not in GDD) Gravewatch 0.35
	},
	# A Claimed Shade: an undead Hades reclaimed, risen where it fell as his (soul-teal: one of yours, stolen).
	"claimed_shade": {
		"name": "Claimed Shade", "sprite": "pantheon/shade_of_dead", "role": "skirmisher", "rank": "fodder", "tint": Color(0.55, 1.0, 0.8, 0.9),  # TUNING (not in GDD) Gravewatch tint
		"hp": 60.0, "damage": 7.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 160 / 6
		"range": 1.0, "speed": 54.0, "radius": 9.0, "mass": 0.6, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# ---------------------------------------------------------------- minibosses (wave 5)
	# The Shores of Ilion's (Necropathy polyphemus): boulder volleys and a stomp (Shuten-doji's kit: barrels / smash).
	"polyphemus": {
		"name": "Polyphemus the Cyclops", "sprite": "pantheon/polyphemus", "role": "frontline", "rank": "miniboss",
		"hp": 660.0, "damage": 15.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 1.3, "speed": 28.0, "radius": 24.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "shuten_doji",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.5, "attacks": [["barrels", 1], ["smash", 1]],  # TUNING (not in GDD)
			"smash_r_tiles": 2.0, "smash_tele_s": 1.0, "smash_mult": 2.0, "smash_stun_s": 1.0,  # TUNING (not in GDD) his stomp
			"barrels": 2, "barrel_r_tiles": 1.5, "barrel_tele_s": 1.5, "barrel_mult": 1.8, "barrel_sprite": "projectiles/corpse_boulder",  # TUNING (not in GDD) Gravewatch boulders 2, delay 1.5
		},
	},
	# Mount Olympus's (Necropathy ares): the spear charge and the war-cry (the General of the Left's kit).
	"ares": {
		"name": "Ares, God of War", "sprite": "pantheon/ares", "role": "frontline", "rank": "miniboss",
		"hp": 620.0, "damage": 15.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.3, "speed": 44.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "general_left",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.0, "attacks": [["charge", 1], ["war_cry", 1]],  # TUNING (not in GDD)
			"charge_tele_s": 0.9, "charge_s": 0.5, "charge_len_tiles": 8.0, "charge_w_px": 10.0, "charge_mult": 2.0, "charge_stun_s": 0.6,  # TUNING (not in GDD) Gravewatch charge every 8 s
			"cry_r_tiles": 4.0, "cry_s": 5.0,  # TUNING (not in GDD) Gravewatch cry_radius 170 px, 5 s
		},
	},
	# The Asphodel Underworld's (Necropathy cerberus): fire from three heads and three bites a blow.
	"cerberus": {
		"name": "Cerberus, Hound of the Gates", "sprite": "pantheon/cerberus", "role": "frontline", "rank": "miniboss",
		"hp": 640.0, "damage": 12.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.2, "speed": 46.0, "radius": 22.0, "mass": 9.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "cerberus",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 6.0, "attacks": [["breath", 1]],  # TUNING (not in GDD) Gravewatch breath every 9 s
			"breath_r_tiles": 3.2, "breath_half_deg": 32.0, "breath_tele_s": 1.1, "breath_mult": 1.6, "burn_mult": 0.3, "burn_s": 3.0,  # TUNING (not in GDD)
			"bites": 3, "bite_mult": 0.6,  # GDD §7.2 / Necropathy "three heads, three attacks"; mult TUNING
		},
	},
	# ---------------------------------------------------------------- bosses (wave 10)
	# Achilles, the Unkillable (Necropathy): his shield front takes little, his heel everything.
	"achilles": {
		"name": "Achilles, the Unkillable", "sprite": "bosses/achilles", "role": "frontline", "rank": "boss",
		"hp": 800.0, "damage": 15.0, "interval": 1.0,  # TUNING (not in GDD) lower than Act V's bosses: his front cuts most hits
		"range": 1.4, "speed": 46.0, "radius": 18.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "achilles",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.75],  # TUNING (not in GDD)
			"attacks": [["lunge", 1], ["guard", 2]],  # GDD §7.2 (Necropathy's lunge, the Myrmidons; the rage is phase 3)
			"front_mult": 0.4, "heel_mult": 1.4, "heel_cd_s": 6.0, "heel_stagger_s": 1.5,  # TUNING (not in GDD) Necropathy: front 10%, the heel full and a stagger
			"charge_tele_s": 0.9, "charge_s": 0.45, "charge_len_tiles": 7.0, "charge_w_px": 8.0, "charge_mult": 2.2, "charge_stun_s": 0.5,  # TUNING (not in GDD) Gravewatch lunge every 10 s
			"guard": 2, "guard_kind": "myrmidon_guard", "guard_max": 4, "guard_tele_s": 0.8, "guard_gap_px": 30.0,  # TUNING (not in GDD) Gravewatch guard_count 3, max 5
			"rage_kind": "achilles_rage", "rage_mult": 1.3, "rage_front_mult": 0.7,  # TUNING (not in GDD) Gravewatch rage_front_mult 0.5
		},
	},
	# Achilles in his rage (phase 3): helmet and shield thrown down (court/werewolf transform(); HP / damage unused).
	"achilles_rage": {
		"name": "Achilles, the Unkillable", "sprite": "bosses/achilles_rage", "role": "frontline", "rank": "boss",
		"hp": 800.0, "damage": 15.0, "interval": 0.9,  # TUNING (not in GDD) hp / damage unused (the kit keeps his, x rage_mult)
		"range": 1.4, "speed": 60.0, "radius": 18.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD) Gravewatch rage_speed 1.4
		"attack": "melee", "sound": "enemy_hit",
	},
	# Zeus, King of the Gods (Necropathy): storms, the thunderbolt, then his true form.
	"zeus": {
		"name": "Zeus, King of the Gods", "sprite": "bosses/zeus", "role": "caster", "rank": "boss",
		"hp": 1050.0, "damage": 13.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 3.0, "speed": 32.0, "radius": 20.0, "mass": 10.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 360.0, "splash": 1.0,  # TUNING (not in GDD) lightning bolts
		"sound": "mage_burst",
		"kit": "zeus",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch throne_hp 0.6, form_hp 0.3)
			"first_s": 2.5, "cooldown_s": 4.8, "phase_cooldown": [1.0, 0.9, 0.85],  # TUNING (not in GDD)
			"attacks": [["storm", 1], ["bolt", 1], ["stomp", 3]],  # GDD §7.2 (Necropathy's storms, the thunderbolt, the true form's stomp)
			"storm": [2, 3, 3], "storm_r_tiles": 1.3, "storm_tele_s": 1.4, "storm_mult": 1.8, "storm_stun_s": 0.6,  # TUNING (not in GDD) Gravewatch storm_count 1 +1 per phase
			"bolt_len_tiles": 10.0, "bolt_w_px": 26.0, "bolt_tele_s": 1.1, "bolt_mult": 2.2,  # TUNING (not in GDD)
			"form_kind": "zeus_colossus", "form_mult": 1.25,  # TUNING (not in GDD)
			"stomp_r_tiles": 2.4, "stomp_tele_s": 1.1, "stomp_mult": 2.0, "stomp_stun_s": 0.8,  # TUNING (not in GDD) Gravewatch stomp_radius 110 px
		},
	},
	# Zeus's true form (phase 3): the colossus (court/werewolf transform(); HP / damage unused).
	"zeus_colossus": {
		"name": "Zeus, King of the Gods", "sprite": "bosses/zeus_colossus", "role": "frontline", "rank": "boss",
		"hp": 1050.0, "damage": 13.0, "interval": 1.4,  # TUNING (not in GDD) hp / damage unused (the kit keeps his, x form_mult)
		"range": 1.4, "speed": 28.0, "radius": 28.0, "mass": 14.0, "armour": 0.3,  # TUNING (not in GDD) Gravewatch form_speed 0.8
		"attack": "melee", "sound": "enemy_hit",
	},
	# Hades, Lord of the Dead (Necropathy): fissures, the Helm of Darkness, his ring of wardens, the Reclaiming.
	"hades": {
		"name": "Hades, Lord of the Dead", "sprite": "bosses/hades", "role": "frontline", "rank": "boss",
		"hp": 1000.0, "damage": 14.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.4, "speed": 36.0, "radius": 20.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "hades",
		"sigil": "myrmidon_oath",  # TUNING (not in GDD) his first clear drops the Myrmidon Shade's evolution sigil (DECISIONS A8-3)
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch reclaim_hp 0.66, lord_hp 0.33)
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.75],  # TUNING (not in GDD)
			"attacks": [["fissures", 1], ["helm", 1], ["ring", 2]],  # GDD §7.2 (Necropathy's fissures, the Helm of Darkness, the ring of the dead)
			"fissures": 3, "fissure_r_tiles": 1.2, "fissure_gap_px": 40.0, "fissure_tele_s": 1.3, "fissure_mult": 1.8, "fissure_stun_s": 0.6,  # TUNING (not in GDD) Gravewatch count 3, gap 40, radius 40
			"helm_s": 3.0, "helm_mult": 0.4,  # TUNING (not in GDD) Gravewatch cloak_time 2.5
			"ring": 2, "ring_kind": "tartarus_warden", "ring_max": 3, "ring_tele_s": 1.0, "ring_gap_px": 34.0,  # TUNING (not in GDD) Gravewatch ring_count 3
			"claim_r_tiles": 4.0, "claim_kind": "claimed_shade", "claim_max": 3,  # TUNING (not in GDD) Necropathy's Claims: the dead are his
		},
	},
}
