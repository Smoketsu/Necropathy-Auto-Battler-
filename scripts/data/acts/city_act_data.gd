## Act IV, the Last Line (GDD §7.3; Necropathy's Act VIII "the Last Line",
## Gravewatch's scripts/data/acts/city_act_data.gd): the last cities of the
## living answer the dead in rising order, gangs -> police -> army -> heroes.
## Read by Campaign (CampaignData.ACT_FILES): ACT (the act row), STAGES (its
## three stages, keys as CampaignData.STAGES plus "calls" below) and KINDS (its
## enemy kinds, keys as UnitData / EnemyData rows). Sprites are Necropathy's
## city/ and bosses/ art (copied from Gravewatch). Relative stats only: HP and
## damage are E_0 values on Act I's scale; Economy.enemy_scale() grows them.
## Data only, no logic.
##
## Stage row key of this act:
##   calls — the escalation clock's reinforcements (rule "escalation",
##           scripts/enemies/rules/escalation.gd): Array of {"tier": banner word,
##           "squad": [kind, ...]} in the order they are called; a wave calls the
##           first rule_args "calls" of them ("calls_full" in waves 6-9).
## Traits of this act (scripts/enemies/traits/city/, trait_args documented there):
##   city/vehicle — a ram on its first blow (stun), optional telegraphed shells.
##   city/super   — a Super's one power: "dash" (Blitz) or "smoke" (Nightjar; the
##                  Shogunate's kunoichi uses it too).
## Kits (scripts/enemies/bosses/): big_sal, mammoth, atlas, don_marrow, harrow, paragon.
extends RefCounted

## The act row (CampaignData.ACTS keys, plus position / rule_id / rule_args).
const ACT: Dictionary = {
	"id": "city", "name": "the Last Line", "numeral": "IV",  # GDD §7.3
	"position": 4,  # GDD §7.3 Part I, the fourth act (waves 91-120 once Acts II-III exist)
	"stages": ["skid_row", "fort_kessler", "liberty_heights"],  # GDD §7.3 (Necropathy's Act VIII stages)
	"rule": "Escalation: each wave the city calls reinforcements of the next tier",  # DECISIONS A4-1 (GDD §5.2 open: picked for the owner to confirm)
	"rule_kinds": ["riot_cop", "city_rifleman"],  # TUNING (not in GDD) the line infantry weighs more in waves 6-9 (not the tank: DECISIONS A4-4)
	"rule_id": "escalation",  # DECISIONS A4-1
	"rule_args": {
		"call_at_s": [9.0, 17.0],  # TUNING (not in GDD) fight seconds each call arrives (1st, 2nd)
		"calls": 1,  # TUNING (not in GDD) calls in waves 1-5 and 10
		"calls_full": 2,  # TUNING (not in GDD) calls in waves 6-9 ("the act's rule at full strength", GDD §7.1)
		"warn_s": 1.2,  # TUNING (not in GDD) s the arrival points are telegraphed before the squad appears
		"rear_px": 210.0,  # TUNING (not in GDD) px behind the centre line the squad arrives (behind the enemy grid's back row, 196 px)
		"gap_px": 34.0,  # TUNING (not in GDD) px between two members of a squad, along the front
	},
}

## Stage id -> row (CampaignData.STAGES keys + "calls").
const STAGES: Dictionary = {
	"skid_row": {
		"name": "Skid Row", "floor": "tiles/city_alley",  # GDD §7.3 (Necropathy skid_row; Gravewatch tile)
		"miniboss": "big_sal", "boss": "don_marrow",  # GDD §7.2 / Gravewatch CLAUDE.md Act IV row
		"table": {
			"skirmisher": [["street_thug", 3.0, 1]],  # TUNING (not in GDD) gang fodder
			"ranged": [["gang_gunner", 2.0, 1]],  # TUNING (not in GDD)
			"frontline": [["riot_cop", 2.0, 2], ["squad_car", 1.0, 4]],  # TUNING (not in GDD) the police arrive
			"support": [["field_medic", 1.0, 3]],  # TUNING (not in GDD)
		},
		"calls": [
			{"tier": "The police arrive", "squad": ["riot_cop", "riot_cop", "gang_gunner"]},  # TUNING (not in GDD) gangs call the police
			{"tier": "SWAT breaches", "squad": ["swat_breacher", "swat_breacher", "field_medic"]},  # TUNING (not in GDD)
		],
	},
	"fort_kessler": {
		"name": "Fort Kessler", "floor": "tiles/city_street",  # GDD §7.3 (Necropathy fort_kessler; Gravewatch tile)
		"miniboss": "mammoth", "boss": "harrow",  # GDD §7.2 / Gravewatch CLAUDE.md Act IV row
		"table": {
			"frontline": [["city_conscript", 3.0, 1], ["riot_cop", 1.0, 1], ["city_tank", 1.0, 4]],  # TUNING (not in GDD)
			"ranged": [["city_rifleman", 2.0, 1], ["city_machine_gunner", 1.0, 3]],  # TUNING (not in GDD)
			"skirmisher": [["swat_breacher", 1.0, 1], ["attack_helicopter", 1.0, 3]],  # TUNING (not in GDD)
			"support": [["field_medic", 1.0, 2]],  # TUNING (not in GDD)
		},
		"calls": [
			{"tier": "The army rolls in", "squad": ["city_conscript", "city_conscript", "city_rifleman"]},  # TUNING (not in GDD) police call the army
			{"tier": "Armour on the line", "squad": ["city_tank", "city_rifleman"]},  # TUNING (not in GDD)
		],
	},
	"liberty_heights": {
		"name": "Liberty Heights", "floor": "tiles/city_plaza",  # GDD §7.3 (Necropathy liberty_heights; Gravewatch tile)
		"miniboss": "atlas", "boss": "paragon",  # GDD §7.2 / Gravewatch CLAUDE.md Act IV row
		"table": {
			"frontline": [["city_conscript", 2.0, 1], ["city_tank", 1.0, 2]],  # TUNING (not in GDD)
			"ranged": [["city_rifleman", 2.0, 1], ["city_machine_gunner", 1.0, 1]],  # TUNING (not in GDD)
			"skirmisher": [["attack_helicopter", 1.5, 1], ["blitz", 1.0, 3], ["nightjar", 0.7, 5]],  # TUNING (not in GDD) the heroes arrive late in the stage (DECISIONS A4-4)
			"support": [["aurora", 1.0, 4]],  # TUNING (not in GDD)
		},
		"calls": [
			{"tier": "Heroes answer", "squad": ["blitz", "city_rifleman", "city_rifleman"]},  # TUNING (not in GDD) the army calls the heroes
			{"tier": "The League assembles", "squad": ["nightjar", "city_rifleman"]},  # TUNING (not in GDD) DECISIONS A4-4: no Aurora (her ward aura on a full-strength wave walled the probe)
		],
	},
}

## Kind id -> row (UnitData / EnemyData keys; trait_args documented in the trait files).
const KINDS: Dictionary = {
	# ---------------------------------------------------------------- gangs
	# Necropathy street_thug: gang fodder with a bat.
	"street_thug": {
		"name": "Street Thug", "sprite": "city/street_thug", "role": "skirmisher", "rank": "fodder",
		"hp": 30.0, "damage": 5.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 42 / 6, Act I scale (recruit 24 / 4)
		"range": 1.0, "speed": 60.0, "radius": 9.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Necropathy gang_gunner: two pistols, shoots from range.
	"gang_gunner": {
		"name": "Gang Gunner", "sprite": "city/gang_gunner", "role": "ranged", "rank": "fodder",
		"hp": 26.0, "damage": 5.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 3.5, "speed": 54.0, "radius": 9.0, "mass": 0.7, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/iron_shell", "shot_speed": 440.0,  # TUNING (not in GDD)
		"prefers": {"caster": 0.3, "support": 0.3},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# ---------------------------------------------------------------- police
	# Necropathy riot_cop: armour_front behind a tall shield (Act I's frontal shield).
	"riot_cop": {
		"name": "Riot Cop", "sprite": "city/riot_cop", "role": "frontline", "rank": "fodder",
		"hp": 72.0, "damage": 5.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 46.0, "radius": 11.0, "mass": 1.5, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shield_front", "trait_args": {"front_mult": 0.6},  # TUNING (not in GDD) Gravewatch front_mult 0.65
	},
	# Necropathy squad_car: a light vehicle that rams the first body it meets.
	"squad_car": {
		"name": "Squad Car", "sprite": "city/squad_car", "role": "frontline", "rank": "elite",
		"hp": 130.0, "damage": 9.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.0, "speed": 64.0, "radius": 14.0, "mass": 4.0, "armour": 0.35,  # TUNING (not in GDD) armoured hull
		"attack": "melee", "sound": "enemy_hit",
		"trait": "city/vehicle", "trait_args": {"ram_mult": 2.5, "ram_stun_s": 0.6, "shell_every_s": 0.0},  # TUNING (not in GDD)
	},
	# Necropathy swat_breacher: a shotgun blast at close range.
	"swat_breacher": {
		"name": "SWAT Breacher", "sprite": "city/swat_breacher", "role": "skirmisher", "rank": "elite",
		"hp": 90.0, "damage": 9.0, "interval": 1.5,  # TUNING (not in GDD)
		"range": 2.0, "speed": 50.0, "radius": 11.0, "mass": 1.2, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/iron_shell", "shot_speed": 420.0, "splash": 0.8,  # TUNING (not in GDD) a buckshot cone as a small blast
		"sound": "spear_cast",
	},
	# Necropathy field_medic: heals the squad.
	"field_medic": {
		"name": "Field Medic", "sprite": "city/field_medic", "role": "support", "rank": "fodder",
		"hp": 46.0, "damage": 3.0, "heal": 10.0, "interval": 2.4,  # TUNING (not in GDD) Necropathy 14 HP every 2.4 s
		"range": 3.0, "speed": 46.0, "radius": 10.0, "mass": 0.8, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/iron_shell", "shot_speed": 400.0,  # TUNING (not in GDD)
	},
	# ---------------------------------------------------------------- army
	# Necropathy conscript: army fodder with a bayonet.
	"city_conscript": {
		"name": "Conscript", "sprite": "city/conscript", "role": "frontline", "rank": "fodder",
		"hp": 50.0, "damage": 6.0, "interval": 1.1,  # TUNING (not in GDD)
		"range": 1.2, "speed": 54.0, "radius": 10.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Necropathy rifleman: aimed shots from long range.
	"city_rifleman": {
		"name": "Rifleman", "sprite": "city/rifleman", "role": "ranged", "rank": "fodder",
		"hp": 34.0, "damage": 8.0, "interval": 2.0,  # TUNING (not in GDD)
		"range": 4.5, "speed": 50.0, "radius": 10.0, "mass": 0.8, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/iron_shell", "shot_speed": 520.0,  # TUNING (not in GDD)
		"prefers": {"caster": 0.3, "support": 0.3, "ranged": 0.2},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# Fort Kessler's machine gunner: a belt-fed gun, many light rounds.
	"city_machine_gunner": {
		"name": "Machine Gunner", "sprite": "city/machine_gunner", "role": "ranged", "rank": "elite",
		"hp": 70.0, "damage": 3.5, "interval": 0.45,  # TUNING (not in GDD) sustained fire
		"range": 4.0, "speed": 38.0, "radius": 12.0, "mass": 1.5, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/iron_shell", "shot_speed": 560.0,  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# Necropathy tank: heavy armour, rams, and shells the undead lines.
	"city_tank": {
		"name": "Tank", "sprite": "city/tank", "role": "frontline", "rank": "elite",
		"hp": 230.0, "damage": 13.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 1.0, "speed": 34.0, "radius": 18.0, "mass": 8.0, "armour": 0.45,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "city/vehicle",
		"trait_args": {"ram_mult": 2.0, "ram_stun_s": 0.8,  # TUNING (not in GDD)
			"shell_every_s": 7.0, "shell_first_s": 3.0, "shell_r_tiles": 1.3, "shell_tele_s": 1.3, "shell_mult": 1.6},  # TUNING (not in GDD) Necropathy shell every 8 s landing 1.3 s later
	},
	# Fort Kessler's attack helicopter: strafes the back line.
	"attack_helicopter": {
		"name": "Attack Helicopter", "sprite": "city/attack_helicopter", "role": "skirmisher", "rank": "elite",
		"hp": 95.0, "damage": 5.0, "interval": 0.8,  # TUNING (not in GDD)
		"range": 3.0, "speed": 62.0, "radius": 14.0, "mass": 1.0, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/iron_shell", "shot_speed": 520.0,  # TUNING (not in GDD)
		"prefers": {"caster": 0.5, "support": 0.5, "ranged": 0.4},  # TUNING (not in GDD) hunts the back line
		"sound": "spear_cast",
	},
	# ---------------------------------------------------------------- heroes (Supers)
	# Blitz, the speedster: dashes through the undead lines.
	"blitz": {
		"name": "Blitz", "sprite": "city/blitz", "role": "skirmisher", "rank": "elite",
		"hp": 140.0, "damage": 11.0, "interval": 0.8,  # TUNING (not in GDD)
		"range": 1.0, "speed": 78.0, "radius": 11.0, "mass": 1.2, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.4, "support": 0.4},  # TUNING (not in GDD)
		"trait": "city/super",
		"trait_args": {"power": "dash", "first_s": 3.0, "every_s": 6.0, "dash_tiles": 6.0, "dash_s": 0.35, "dash_w_px": 6.0, "dash_mult": 1.6},  # TUNING (not in GDD) Necropathy's sprint
	},
	# Aurora, the flier: shields the heroes around her and heals them.
	"aurora": {
		"name": "Aurora", "sprite": "city/aurora", "role": "support", "rank": "elite",
		"hp": 120.0, "damage": 4.0, "heal": 12.0, "interval": 2.0,  # TUNING (not in GDD)
		"range": 3.0, "speed": 48.0, "radius": 12.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/radiant_bolt", "shot_speed": 340.0,  # TUNING (not in GDD)
		"trait": "aura", "trait_args": {"status": "sun_ward", "radius_tiles": 3.0, "every_ticks": 5, "seconds": 0.6},  # TUNING (not in GDD) Gravewatch ward_mult 0.7 within 110 px
	},
	# Nightjar, the vigilante: smoke bombs that blind (weaken) the undead.
	"nightjar": {
		"name": "Nightjar", "sprite": "city/nightjar", "role": "skirmisher", "rank": "elite",
		"hp": 150.0, "damage": 12.0, "interval": 0.9,  # TUNING (not in GDD)
		"range": 1.0, "speed": 62.0, "radius": 11.0, "mass": 1.2, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "city/super",
		"trait_args": {"power": "smoke", "first_s": 2.5, "every_s": 7.0, "smoke_r_tiles": 2.4, "smoke_tele_s": 0.8, "smoke_weaken_s": 3.5},  # TUNING (not in GDD) Gravewatch smoke every 7 s
	},
	# ---------------------------------------------------------------- minibosses (wave 5)
	# Skid Row's (Necropathy big_sal): calls his gang, swings his sledgehammer.
	"big_sal": {
		"name": "Big Sal", "sprite": "city/big_sal", "role": "frontline", "rank": "miniboss",
		"hp": 560.0, "damage": 13.0, "interval": 1.3,  # TUNING (not in GDD) Act I minibosses 500-650
		"range": 1.2, "speed": 42.0, "radius": 16.0, "mass": 6.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "big_sal",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 6.0, "attacks": [["call", 1], ["sledge", 1]],  # TUNING (not in GDD)
			"call_squad": [["street_thug", 2], ["gang_gunner", 1]], "call_tele_s": 0.8, "call_gap_px": 28.0,  # TUNING (not in GDD) Gravewatch: 3 street thugs every 12 s
			"sledge_r_tiles": 1.8, "sledge_tele_s": 1.0, "sledge_mult": 1.8, "sledge_stun_s": 0.8,  # TUNING (not in GDD)
		},
	},
	# Fort Kessler's (Necropathy mammoth): the super-heavy tank, two turrets.
	"mammoth": {
		"name": "The Mammoth", "sprite": "city/mammoth", "role": "frontline", "rank": "miniboss",
		"hp": 640.0, "damage": 14.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 1.2, "speed": 28.0, "radius": 22.0, "mass": 10.0, "armour": 0.45,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "mammoth",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.5, "attacks": [["shells", 1], ["charge", 1]],  # TUNING (not in GDD)
			"shell_count": 2, "shell_r_tiles": 1.4, "shell_tele_s": 1.3, "shell_mult": 1.8,  # TUNING (not in GDD) two turrets
			"charge_tele_s": 1.1, "charge_s": 0.7, "charge_len_tiles": 7.0, "charge_w_px": 10.0, "charge_mult": 1.6, "charge_stun_s": 0.6,  # TUNING (not in GDD)
		},
	},
	# Liberty Heights' (Necropathy atlas): throws cars, shakes the ground.
	"atlas": {
		"name": "Atlas", "sprite": "city/atlas", "role": "frontline", "rank": "miniboss",
		"hp": 620.0, "damage": 14.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.2, "speed": 40.0, "radius": 16.0, "mass": 8.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "atlas",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.5, "attacks": [["throw", 1], ["quake", 1]],  # TUNING (not in GDD)
			"throw_r_tiles": 1.5, "throw_tele_s": 1.4, "throw_mult": 2.2, "throw_stun_s": 1.0, "throw_sprite": "city/squad_car",  # TUNING (not in GDD) Necropathy: Atlas throws cars
			"quake_r_tiles": 2.2, "quake_tele_s": 1.0, "quake_mult": 1.5, "quake_stagger_s": 2.5,  # TUNING (not in GDD)
		},
	},
	# ---------------------------------------------------------------- bosses (wave 10)
	# Don Marrow, the Kingpin (Necropathy): the Bounty, the Call, the Last Stand; a gold minigun.
	"don_marrow": {
		"name": "Don Marrow, the Kingpin", "sprite": "bosses/don_marrow", "role": "ranged", "rank": "boss",
		"hp": 900.0, "damage": 5.0, "interval": 0.6,  # TUNING (not in GDD) a rotary gun: light, fast rounds
		"range": 4.0, "speed": 34.0, "radius": 18.0, "mass": 8.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/iron_shell", "shot_speed": 560.0,  # TUNING (not in GDD)
		"sound": "spear_cast",
		"kit": "don_marrow",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.85, 0.75],  # TUNING (not in GDD)
			"attacks": [["sweep", 1], ["bounty", 1]],  # GDD §7.2: his minigun sweep and the Bounty
			"sweep_len_tiles": 9.0, "sweep_w_px": 36.0, "sweep_tele_s": 1.0, "sweep_mult": 4.0,  # TUNING (not in GDD) Gravewatch sweep_reach 260 px; x his light round
			"bounty_squad": [["street_thug", 2], ["gang_gunner", 1]], "squad_tele_s": 0.9, "squad_gap_px": 28.0,  # TUNING (not in GDD) Gravewatch bounty_squad
			"call_squad": [["riot_cop", 2], ["swat_breacher", 1]],  # TUNING (not in GDD) the Call at phase 2 (Gravewatch call_squad)
			"cover_s": 60.0,  # TUNING (not in GDD) the Last Stand (phase 3): behind his limo's cover for the rest of the fight
		},
	},
	# General Harrow, the Hammer (Necropathy): Command (carpet bombing), the Hammer, Broken Arrow.
	"harrow": {
		"name": "General Harrow, the Hammer", "sprite": "bosses/harrow", "role": "frontline", "rank": "boss",
		"hp": 950.0, "damage": 14.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.3, "speed": 36.0, "radius": 20.0, "mass": 10.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "harrow",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 3.0, "cooldown_s": 5.5, "phase_cooldown": [1.0, 0.85, 0.8],  # TUNING (not in GDD)
			"attacks": [["carpet", 1], ["slam", 2], ["broken_arrow", 3]],  # GDD §7.2 (Necropathy's Command / the Hammer / Broken Arrow)
			"carpet_marks": 4, "carpet_r_tiles": 1.3, "carpet_tele_s": 1.3, "carpet_step_s": 0.2, "carpet_mult": 1.8,  # TUNING (not in GDD) Gravewatch carpet: 4 marks, 0.2 s apart
			"command_squad": [["city_rifleman", 2], ["city_conscript", 1]], "squad_tele_s": 1.0, "squad_gap_px": 30.0,  # TUNING (not in GDD) Command's rifle squad, at phase 2
			"armour_s": 60.0,  # TUNING (not in GDD) the Hammer's power armour (phase 2 on): status power_armour
			"slam_r_tiles": 2.0, "slam_tele_s": 0.9, "slam_mult": 2.2, "slam_stun_s": 0.8,  # TUNING (not in GDD)
			"arrow_r_tiles": 3.0, "arrow_tele_s": 2.6, "arrow_mult": 3.2,  # TUNING (not in GDD) Broken Arrow: a long countdown, a huge strike
		},
	},
	# Paragon, the Last Hero (Necropathy): heat vision, a punch, Hope, No Restraint.
	"paragon": {
		"name": "Paragon, the Last Hero", "sprite": "bosses/paragon", "role": "frontline", "rank": "boss",
		"hp": 880.0, "damage": 15.0, "interval": 1.1,  # TUNING (not in GDD) DECISIONS A4-4: 1000 walled the probe (Seraphine 850)
		"range": 1.2, "speed": 44.0, "radius": 16.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "paragon",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 4.5, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["heat_vision", 1], ["punch", 1], ["dive", 3]],  # GDD §7.2 (Necropathy's heat vision, the punch, No Restraint's dive)
			"heat_len_tiles": 10.0, "heat_w_px": 28.0, "heat_tele_s": 1.0, "heat_mult": 2.2,  # TUNING (not in GDD)
			"punch_tele_s": 0.6, "punch_mult": 2.5, "punch_stun_s": 1.0,  # TUNING (not in GDD) DECISIONS A4-4 (was 3.0)
			"hope_heroes": [["blitz", 1], ["aurora", 1]], "squad_tele_s": 1.0, "squad_gap_px": 34.0,  # TUNING (not in GDD) Hope (phase 2): the heroes answer
			"hope_mult": 0.5,  # TUNING (not in GDD) Gravewatch hope_ward: share of each hit he takes while a Super stands
			"hope_kinds": ["blitz", "aurora", "nightjar"],  # TUNING (not in GDD) the Supers that keep Hope alive
			"dive_r_tiles": 1.8, "dive_tele_s": 1.2, "dive_mult": 2.4, "dive_stun_s": 0.8,  # TUNING (not in GDD) No Restraint (phase 3)
		},
	},
}
