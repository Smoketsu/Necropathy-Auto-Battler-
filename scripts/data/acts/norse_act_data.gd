## Act VI, the Hall of the Slain (GDD §7.3; Necropathy's Norse act, Gravewatch's
## scripts/data/acts/norse_act_data.gd): raiders and shield-maidens, berserkers,
## barrow-draugr, the einherjar of the hall, valkyries, frost and fire giants,
## and the gods at the end of the world. Merged by CampaignData.ACT_FILES: ACT
## (the act row), STAGES (its three stages, CampaignData.STAGES keys) and KINDS
## (its enemy kinds, UnitData / EnemyData keys). Sprites are Necropathy's norse/
## art (copied from Gravewatch). Relative stats only: HP and damage are E_0
## values on Act I's scale. Data only, no logic.
##
## Extra enemy row key of this act (read by the act rule, rules/berserkergang.gd):
##   berserk_always — optional bool: the Berserkergang is on from the first step
##                    (the Berserker, Necropathy berserk_always), not only when hurt.
##
## Traits of this act (scripts/enemies/traits/norse/, trait_args documented there):
##   norse/einherjar — the einherjar rise once more when they fall.
## Reused: shield_front (the shield-maiden), aura (the skald's war-song), mark_strike
## (the valkyrie's spear dive), corsair/lunge (wolves), shogunate/smash (the fire-giant's stomp).
## Kits (scripts/enemies/bosses/): barrow_wight, einherjar_champion, muspel_giant,
## hrimgar, sigrun, odin, fenrir.
extends RefCounted

## The act row (CampaignData.ACTS keys, plus rule_id / rule_args).
const ACT: Dictionary = {
	"id": "norse", "name": "the Hall of the Slain", "numeral": "VI",  # GDD §7.3
	"stages": ["barrow_fields", "valgard", "vigrid"],  # GDD §7.3 (Necropathy's Act VI stages)
	"rule": "Berserkergang: wounded enemies fly into a rage and hit harder",  # DECISIONS A6-1 (GDD §5.2 open row)
	"rule_kinds": ["norse_raider", "norse_berserker"],  # TUNING (not in GDD) the raiders weigh more in waves 6-9
	"rule_id": "berserkergang",  # DECISIONS A6-1
	"rule_args": {
		"at": 0.5,  # TUNING (not in GDD) HP share at or below which an enemy goes berserk (Necropathy BERSERK share 0.4-0.5)
		"at_full": 0.75,  # TUNING (not in GDD) the same in waves 6-9 ("the act's rule at full strength", GDD §7.1)
		"refresh_ticks": 5,  # TUNING (not in GDD) ticks between rage checks (the status lasts a little longer)
		"rage_s": 0.4,  # TUNING (not in GDD) seconds each refresh of the "berserk" status lasts
	},
}

## Stage id -> row (CampaignData.STAGES keys).
const STAGES: Dictionary = {
	"barrow_fields": {
		"name": "the Barrow Fields", "floor": "tiles/norse_snow",  # GDD §7.3 (Necropathy barrow_fields; Gravewatch tile)
		"miniboss": "barrow_wight", "boss": "hrimgar",  # GDD §7.2 / Gravewatch CLAUDE.md Act VI row
		"table": {
			"frontline": [["norse_draugr", 2.0, 1], ["norse_draugr_female", 1.5, 1], ["norse_shield_maiden", 1.0, 2]],  # TUNING (not in GDD)
			"skirmisher": [["norse_raider", 2.5, 1], ["norse_wolf", 1.5, 1], ["norse_berserker", 1.0, 4]],  # TUNING (not in GDD)
			"caster": [["norse_seer", 1.0, 3]],  # TUNING (not in GDD)
			"support": [["norse_skald", 1.0, 2]],  # TUNING (not in GDD)
			"siege": [["norse_frost_giant", 1.0, 6]],  # TUNING (not in GDD)
		},
	},
	"valgard": {
		"name": "Valgard, the Hall of the Slain", "floor": "tiles/norse_planks",  # GDD §7.3 (Necropathy valgard; Gravewatch tile)
		"miniboss": "einherjar_champion", "boss": "sigrun",  # GDD §7.2 / Gravewatch CLAUDE.md Act VI row
		"table": {
			"frontline": [["norse_einherjar", 2.0, 1], ["norse_shield_maiden", 2.0, 1]],  # TUNING (not in GDD)
			"skirmisher": [["norse_raider", 2.0, 1], ["norse_berserker", 1.5, 2], ["norse_valkyrie", 1.0, 3]],  # TUNING (not in GDD)
			"caster": [["norse_seer", 1.0, 2]],  # TUNING (not in GDD)
			"support": [["norse_skald", 1.0, 1]],  # TUNING (not in GDD)
			"siege": [["norse_frost_giant", 1.0, 5]],  # TUNING (not in GDD)
		},
	},
	"vigrid": {
		"name": "Vigrid, the Last Field", "floor": "tiles/norse_ash",  # GDD §7.3 (Necropathy vigrid; Gravewatch tile)
		"miniboss": "muspel_giant", "boss": "odin",  # GDD §7.2 / Gravewatch CLAUDE.md Act VI row
		"table": {
			"frontline": [["norse_einherjar", 1.5, 1], ["norse_shield_maiden", 1.0, 1], ["norse_fire_giant", 1.0, 4]],  # TUNING (not in GDD)
			"skirmisher": [["norse_raider", 2.0, 1], ["norse_wolf", 2.0, 1], ["norse_berserker", 1.5, 1], ["norse_valkyrie", 1.0, 2]],  # TUNING (not in GDD)
			"caster": [["norse_seer", 1.0, 2]],  # TUNING (not in GDD)
			"support": [["norse_skald", 1.0, 1]],  # TUNING (not in GDD)
			"siege": [["norse_frost_giant", 1.0, 3]],  # TUNING (not in GDD)
		},
	},
}

## Kind id -> row (UnitData / EnemyData keys; trait_args documented in the trait files).
const KINDS: Dictionary = {
	# Raiders (Necropathy "Raider"): axe and round shield, in crowds; the act's rule kind.
	"norse_raider": {
		"name": "Raider", "sprite": "norse/raider", "role": "skirmisher", "rank": "fodder",
		"hp": 50.0, "damage": 6.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 84 / 7
		"range": 1.0, "speed": 54.0, "radius": 10.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Shield-Maiden (Necropathy): shield and spear; much less from the front.
	"norse_shield_maiden": {
		"name": "Shield-Maiden", "sprite": "norse/shield_maiden", "role": "frontline", "rank": "fodder",
		"hp": 70.0, "damage": 7.0, "interval": 1.15,  # TUNING (not in GDD) Gravewatch 220 / 11
		"range": 1.2, "speed": 46.0, "radius": 11.0, "mass": 1.4, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shield_front", "trait_args": {"front_mult": 0.7},  # TUNING (not in GDD) Gravewatch front_mult 0.7
	},
	# Berserker (Necropathy): bear pelt, two axes, in the fury from the first step.
	"norse_berserker": {
		"name": "Berserker", "sprite": "norse/berserker", "role": "skirmisher", "rank": "elite",
		"hp": 120.0, "damage": 12.0, "interval": 0.9,  # TUNING (not in GDD) Gravewatch 460 / 18
		"range": 1.0, "speed": 56.0, "radius": 13.0, "mass": 1.8, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"berserk_always": true,  # Necropathy berserk_always
	},
	# Skald (Necropathy): a war-song; warriors near him march and strike faster.
	"norse_skald": {
		"name": "Skald", "sprite": "norse/skald", "role": "support", "rank": "fodder",
		"hp": 50.0, "damage": 4.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 44.0, "radius": 11.0, "mass": 1.0, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "aura", "trait_args": {"status": "rally", "radius_tiles": 3.0, "every_ticks": 5, "seconds": 0.6},  # TUNING (not in GDD) Gravewatch song_radius 100 px
	},
	# Valkyrie (Necropathy): her spear dive lands on a telegraphed circle and stuns.
	"norse_valkyrie": {
		"name": "Valkyrie", "sprite": "norse/valkyrie", "role": "skirmisher", "rank": "elite",
		"hp": 100.0, "damage": 8.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 270 / 8
		"range": 1.0, "speed": 60.0, "radius": 12.0, "mass": 1.0, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"ranged": 0.3, "caster": 0.3},  # TUNING (not in GDD) she flies over the front
		"trait": "mark_strike",
		"trait_args": {"first_s": 3.0, "every_s": 10.0, "tele_s": 1.2, "pick": "deepest", "r_tiles": 1.4, "mult": 1.8,
			"status": "stun", "status_s": 1.2, "fx": "holy_impact"},  # TUNING (not in GDD) Gravewatch spear dive: every 11 s, 60 px, stun 1.5
	},
	# Seer (Necropathy): her curse blinds (weakens) what it touches.
	"norse_seer": {
		"name": "Seer", "sprite": "norse/seer", "role": "caster", "rank": "fodder",
		"hp": 40.0, "damage": 6.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 3.5, "speed": 44.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/frost_bolt", "shot_speed": 300.0,  # TUNING (not in GDD)
		"hit_status": ["weaken", 3.0, 1.0],  # TUNING (not in GDD) Necropathy curse_time 1.5 s blind
		"sound": "mage_burst",
	},
	# Draugr (Necropathy): barrow-dead in rusted mail; its cold touch slows.
	"norse_draugr": {
		"name": "Draugr", "sprite": "norse/draugr", "role": "frontline", "rank": "fodder",
		"hp": 58.0, "damage": 6.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 160 / 8
		"range": 1.0, "speed": 40.0, "radius": 10.0, "mass": 1.2, "armour": 0.2,  # TUNING (not in GDD) Necropathy flat armour 3
		"attack": "melee", "sound": "enemy_hit",
		"hit_status": ["chill", 1.5, 0.6],  # TUNING (not in GDD) Gravewatch chill 0.6 s delay
	},
	# The female draugr: the same barrow-dead (Necropathy alternates the art).
	"norse_draugr_female": {
		"name": "Draugr", "sprite": "norse/draugr_female", "role": "frontline", "rank": "fodder",
		"hp": 58.0, "damage": 6.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 40.0, "radius": 10.0, "mass": 1.2, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"hit_status": ["chill", 1.5, 0.6],  # TUNING (not in GDD)
	},
	# Wolves of the wastes (Necropathy): fast packs that lunge through the line.
	"norse_wolf": {
		"name": "Wolf of the Wastes", "sprite": "norse/wolf_of_the_wastes", "role": "skirmisher", "rank": "fodder",
		"hp": 32.0, "damage": 5.0, "interval": 0.9,  # TUNING (not in GDD) Gravewatch 60 / 6
		"range": 1.0, "speed": 74.0, "radius": 9.0, "mass": 0.7, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "corsair/lunge",
		"trait_args": {"first_s": 2.0, "every_s": 5.0, "reach_tiles": 3.0, "charge_tele_s": 0.6, "charge_s": 0.35,
			"charge_len_tiles": 3.5, "charge_w_px": 5.0, "charge_mult": 1.4, "charge_stun_s": 0.0},  # TUNING (not in GDD) Gravewatch lunge every 4 s, windup 0.6
	},
	# Frost giant (Necropathy): hurls a boulder over the front; the frost chills where it lands.
	"norse_frost_giant": {
		"name": "Frost Giant", "sprite": "norse/frost_giant", "role": "siege", "rank": "elite",
		"hp": 200.0, "damage": 15.0, "interval": 2.6,  # TUNING (not in GDD) Gravewatch 650 / boulder 30 every 10 s
		"range": 5.0, "speed": 26.0, "radius": 16.0, "mass": 5.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/corpse_boulder", "shot_speed": 220.0, "splash": 1.2,  # TUNING (not in GDD)
		"hit_status": ["chill", 2.0, 0.8],  # TUNING (not in GDD) "frozen"
		"sound": "mage_burst",
	},
	# Einherjar (Necropathy): gold-lit heroes of the hall who rise once more when they fall.
	"norse_einherjar": {
		"name": "Einherjar", "sprite": "norse/einherjar", "role": "frontline", "rank": "fodder",
		"hp": 60.0, "damage": 8.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 190 / 12
		"range": 1.0, "speed": 46.0, "radius": 11.0, "mass": 1.3, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "norse/einherjar", "trait_args": {"rise_hp": 0.5},  # TUNING (not in GDD) Gravewatch rise_hp 0.5
	},
	# Fire-giant of Muspelheim (Necropathy): every third blow a telegraphed stomp that stuns.
	"norse_fire_giant": {
		"name": "Fire Giant", "sprite": "norse/fire_giant", "role": "frontline", "rank": "elite",
		"hp": 230.0, "damage": 17.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 750 / 28
		"range": 1.2, "speed": 26.0, "radius": 17.0, "mass": 6.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/smash", "trait_args": {"every": 3, "r_tiles": 1.6, "tele_s": 0.8, "mult": 1.6, "stun_s": 1.0},  # TUNING (not in GDD) Gravewatch stomp 90 px, disable 1.2
	},
	# Raven of Odin: the All-Father's birds, called in flocks.
	"norse_raven": {
		"name": "Raven of Odin", "sprite": "norse/raven", "role": "skirmisher", "rank": "fodder",
		"hp": 24.0, "damage": 3.0, "interval": 0.9,  # TUNING (not in GDD) Gravewatch 55 / 3
		"range": 1.0, "speed": 84.0, "radius": 8.0, "mass": 0.4, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.4, "support": 0.4, "ranged": 0.4},  # TUNING (not in GDD) they peck at the back line
	},
	# ---------------------------------------------------------------- minibosses (wave 5)
	# The Barrow Fields' (Necropathy barrow_wight): a howl that stuns all round him, and the draugr he calls.
	"barrow_wight": {
		"name": "The Barrow-Wight", "sprite": "norse/barrow_wight", "role": "frontline", "rank": "miniboss",
		"hp": 620.0, "damage": 13.0, "interval": 1.4,  # TUNING (not in GDD) Gravewatch 3900 / 26
		"range": 1.2, "speed": 30.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "barrow_wight",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["howl", 1], ["call", 1]],  # TUNING (not in GDD) Gravewatch howl every 11 s
			"howl_r_tiles": 2.4, "howl_tele_s": 1.0, "howl_mult": 1.3, "howl_stun_s": 1.0,  # TUNING (not in GDD) Gravewatch radius 125 px, stun 1 s
			"call": [["norse_draugr", 1], ["norse_draugr_female", 1]], "call_tele_s": 1.0, "call_gap_px": 30.0,  # TUNING (not in GDD) Gravewatch call_count 1
		},
	},
	# Valgard's (Necropathy einherjar_champion): the hero's sweep cuts every body round him; his horn wakes the hall.
	"einherjar_champion": {
		"name": "The Einherjar Champion", "sprite": "norse/einherjar_champion", "role": "frontline", "rank": "miniboss",
		"hp": 600.0, "damage": 14.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 3100 / 28
		"range": 1.3, "speed": 34.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "einherjar_champion",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.0, "attacks": [["sweep", 1], ["horn", 1]],  # TUNING (not in GDD) Gravewatch sweep every 6 s, horn every 18 s
			"sweep_r_tiles": 1.8, "sweep_tele_s": 0.8, "sweep_mult": 2.0,  # TUNING (not in GDD) Gravewatch sweep 75 px, 35 dmg
			"horn": [["norse_einherjar", 2]], "horn_tele_s": 1.0, "horn_gap_px": 26.0,  # TUNING (not in GDD) Gravewatch horn_count 2
		},
	},
	# Vigrid's (Necropathy muspel_giant): a stomp that stuns, and Muspel's fire lobbed onto the lines.
	"muspel_giant": {
		"name": "The Fire-Giant of the South", "sprite": "norse/fire_giant", "role": "frontline", "rank": "miniboss",
		"tint": Color(1.25, 0.85, 0.7),  # TUNING (not in GDD) hotter than the Fire Giants he leads (view only)
		"hp": 640.0, "damage": 14.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 3600 / 30
		"range": 1.3, "speed": 26.0, "radius": 22.0, "mass": 10.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "muspel_giant",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["stomp", 1], ["fire", 1]],  # TUNING (not in GDD) Gravewatch stomp every 8 s, tracks every 4 s
			"stomp_r_tiles": 2.4, "stomp_tele_s": 1.0, "stomp_mult": 1.8, "stomp_stun_s": 1.2,  # TUNING (not in GDD) Gravewatch radius 110 px, disable 1.4
			"fire": 2, "fire_r_tiles": 1.4, "fire_tele_s": 1.3, "fire_mult": 1.6, "fire_burn_dps": 0.25, "fire_burn_s": 3.0,  # TUNING (not in GDD) burning tracks: x its damage per s
		},
	},
	# ---------------------------------------------------------------- bosses (wave 10)
	# Hrimgar the Draugr-King (Necropathy): the cleave, the barrow-mist, and he rises from the grave with his dead.
	"hrimgar": {
		"name": "Hrimgar the Draugr-King", "sprite": "norse/hrimgar", "role": "frontline", "rank": "boss",
		"hp": 960.0, "damage": 15.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 5200 x3 lives / 30
		"range": 1.3, "speed": 30.0, "radius": 22.0, "mass": 10.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "hrimgar",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Necropathy: the Grave, the Barrow Lord, the Last Rising)
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["cleave", 1], ["mist", 1], ["call", 2]],  # GDD §7.2 (Necropathy's cleave, barrow-mist and the risen draugr)
			"cleave_r_tiles": 2.2, "cleave_half_deg": 55.0, "cleave_tele_s": 0.8, "cleave_mult": 2.2,  # TUNING (not in GDD) Gravewatch cleave 70
			"mist": [2, 2, 3], "mist_r_tiles": 1.6, "mist_tele_s": 1.2, "mist_mult": 1.2, "mist_chill_s": 3.0,  # TUNING (not in GDD) Gravewatch mist 120 px, disable 2 s
			"call": [["norse_draugr", 1], ["norse_draugr_female", 1]], "call_tele_s": 1.0, "call_gap_px": 30.0,  # TUNING (not in GDD) Gravewatch call_count 2
			"rise_tele_s": 1.6, "rise_heal": 0.1,  # TUNING (not in GDD) each phase he sinks into his barrow and rises healed (Gravewatch rise_hp 0.85 / 0.75)
			"rise_squad": [["norse_draugr", 2], ["norse_draugr_female", 1]],  # TUNING (not in GDD) the dead rise with him
		},
	},
	# Sigrun, the Shield-Queen (Necropathy): the Charge, the Holmgang duel, the Doors of the Hall.
	"sigrun": {
		"name": "Sigrun, the Shield-Queen", "sprite": "norse/sigrun", "role": "frontline", "rank": "boss",
		"hp": 1000.0, "damage": 15.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 7000 / 34
		"range": 1.3, "speed": 36.0, "radius": 20.0, "mass": 9.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "sigrun",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 3.0, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["charge", 1], ["holmgang", 2], ["doors", 3]],  # GDD §7.2 (Necropathy's Charge, Holmgang and Doors of the Hall)
			"charge_tele_s": 0.8, "charge_s": 0.55, "charge_len_tiles": 8.0, "charge_w_px": 10.0, "charge_mult": 2.0, "charge_stun_s": 0.6,  # TUNING (not in GDD) Gravewatch charge 90
			"duel_s": 6.0, "duel_mult": 0.4, "duel_tele_s": 0.8,  # TUNING (not in GDD) Gravewatch duel 10 s, x0.5 from anyone else
			"doors": [["norse_einherjar", 2]], "doors_open": [["norse_einherjar", 4]], "doors_tele_s": 1.0, "doors_gap_px": 30.0,  # TUNING (not in GDD) Gravewatch doors_count 4
		},
	},
	# Odin the All-Father (Necropathy): Gungnir, his ravens, Ragnarok's fire; Fenrir at his side.
	"odin": {
		"name": "Odin the All-Father", "sprite": "norse/odin", "role": "caster", "rank": "boss",
		"hp": 880.0, "damage": 13.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 9500 / 32; probe (DECISIONS A6-4): 1000 walled k 1 with Fenrir beside him
		"range": 2.5, "speed": 30.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/radiant_bolt", "shot_speed": 420.0,  # TUNING (not in GDD) Gungnir's lesser throws
		"sound": "spear_cast",
		"kit": "odin",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Necropathy: the Wolf, the All-Father, Ragnarok)
			"first_s": 3.0, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["gungnir", 1], ["ravens", 1], ["ragnarok", 3]],  # GDD §7.2
			"wolf_kind": "fenrir", "wolf_gap_px": 50.0,  # GDD §7.2 "Odin and Fenrir"
			"spear_len_tiles": 10.0, "spear_w_px": 22.0, "spear_tele_s": 1.0, "spear_mult": 2.6,  # TUNING (not in GDD) Gravewatch spear 120 dmg, range 380
			"ravens": [["norse_raven", 3]], "raven_tele_s": 0.8, "raven_gap_px": 24.0,  # TUNING (not in GDD) Gravewatch raven_count 3
			"unchain_frenzy_s": 30.0,  # TUNING (not in GDD) phase 2: Fenrir's chain breaks (frenzy)
			"fire": [3, 3, 4], "fire_r_tiles": 1.5, "fire_tele_s": 1.4, "fire_mult": 1.8,  # TUNING (not in GDD) Gravewatch fire_count 2, 70 px
			"cast_pose_s": 0.6,  # TUNING (not in GDD)
		},
	},
	# Fenrir (Necropathy FenrirKit): the great wolf at Odin's side swallows the undead whole.
	"fenrir": {
		"name": "Fenrir", "sprite": "norse/fenrir", "role": "skirmisher", "rank": "miniboss",
		"hp": 300.0, "damage": 11.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 4600 / 30; probe (DECISIONS A6-4): 520 / 13 walled k 1 (he grows with Odin's boss scale) (a miniboss's bar: Odin is the wave's boss)
		"range": 1.2, "speed": 50.0, "radius": 20.0, "mass": 8.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "fenrir",
		"kit_args": {
			"first_s": 4.0, "cooldown_s": 9.0, "attacks": [["swallow", 1]],  # TUNING (not in GDD) Gravewatch swallow every 11 s
			"swallow_reach_tiles": 4.0, "swallow_tele_s": 0.8, "swallow_hp": 0.35, "swallow_mult": 2.5, "swallow_heal": 0.1,  # TUNING (not in GDD) whole at or below 35% HP, else a x2.5 bite (probe, DECISIONS A6-4: 50% / x3 every 7 s walled k 1)
		},
	},
}
