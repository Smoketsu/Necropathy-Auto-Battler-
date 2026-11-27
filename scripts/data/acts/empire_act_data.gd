## Act XII, the Electronic Empire (GDD §7.3; Necropathy's Act XII "empire", built
## there as Act III; Gravewatch's scripts/data/acts/empire_act_data.gd): a
## machine power that saw the Ancient Eye's beacons and came. About 60% of its
## kinds shoot from range, and its shots obey Line of Fire: they stop on the
## first undead in their line, so the front row shields the back. Merged by
## CampaignData.ACT_FILES: ACT (the act row), STAGES (its three stages,
## CampaignData.STAGES keys) and KINDS (its enemy kinds, UnitData / EnemyData
## keys). Sprites are Necropathy's empire/ and bosses/ art (copied from
## Gravewatch). Relative stats only: HP and damage are E_0 values on Act I's
## scale. Data only, no logic.
##
## Traits of this act (trait_args documented in the trait files):
##   empire/lock_on    — the Spotter paints a target, then a rail slug flies
##                       (a shot: Line of Fire stops it on the first undead).
##   shield_front      — the Aegis Bot's tower shield.
##   shogunate/smash   — the Juggernaut's flame wash.
##   inferno/cultist   — the Fabricator builds a drone squad once.
##   corsair/lunge     — the Valkyrie Duelist's jet lunge.
## Kits (scripts/enemies/bosses/): trojan_horse, beta_build, valkyrie_prime, kestrel, motherboard, deus_ex_machina.
extends RefCounted

## The act row (CampaignData.ACTS keys, plus rule_id / rule_args).
const ACT: Dictionary = {
	"id": "empire", "name": "the Electronic Empire", "numeral": "XII",  # GDD §7.3
	"stages": ["wastes", "assembly", "citadel"],  # GDD §7.3 (Necropathy's Act XII stages)
	"rule": "Line of Fire: Empire shots stop on the first undead in their line; the guns hit hard",  # GDD §5.2 open row; DECISIONS A12-1
	"rule_kinds": ["line_trooper", "spotter", "kill_drone"],  # TUNING (not in GDD) the riflemen weigh more in waves 6-9
	"rule_id": "line_of_fire",  # DECISIONS A12-1
	"rule_args": {
		"block_px": 6.0,  # TUNING (not in GDD) extra half width of a shot's line (px) an undead body blocks (plus its radius)
		"shot_mult": 1.15,  # TUNING (not in GDD) x damage of every Empire shooter's hit in waves 1-5 and 10
		"shot_mult_full": 1.35,  # TUNING (not in GDD) x in waves 6-9 (GDD §7.1 the rule at full strength)
	},
}

## Stage id -> row (CampaignData.STAGES keys).
const STAGES: Dictionary = {
	"wastes": {
		"name": "the Scrap Wastes", "floor": "tiles/wastes_slag",  # GDD §7.3 (Necropathy wastes; Gravewatch tile)
		"miniboss": "trojan_horse", "boss": "kestrel",  # GDD §7.2 / Gravewatch CLAUDE.md Act XII row
		"table": {
			"frontline": [["aegis_bot", 2.0, 1]],  # TUNING (not in GDD)
			"skirmisher": [["scout_drone", 2.0, 1]],  # TUNING (not in GDD)
			"ranged": [["line_trooper", 3.0, 1], ["spotter", 1.0, 3]],  # TUNING (not in GDD)
			"siege": [["mortar_walker", 1.0, 4]],  # TUNING (not in GDD)
		},
	},
	"assembly": {
		"name": "the Assembly Halls", "floor": "tiles/assembly_conveyor",  # GDD §7.3 (Necropathy assembly; Gravewatch tile)
		"miniboss": "beta_build", "boss": "motherboard",  # GDD §7.2 / Gravewatch CLAUDE.md Act XII row
		"table": {
			"frontline": [["aegis_bot", 2.0, 1], ["juggernaut", 1.0, 3]],  # TUNING (not in GDD)
			"ranged": [["line_trooper", 3.0, 1]],  # TUNING (not in GDD)
			"support": [["arc_engineer", 1.0, 2]],  # TUNING (not in GDD)
			"siege": [["fabricator", 1.0, 2]],  # TUNING (not in GDD)
		},
	},
	"citadel": {
		"name": "the Iron Citadel", "floor": "tiles/citadel_courts",  # GDD §7.3 (Necropathy citadel; Gravewatch tile)
		"miniboss": "valkyrie_prime", "boss": "deus_ex_machina",  # GDD §7.2 / Gravewatch CLAUDE.md Act XII row
		"table": {
			"frontline": [["aegis_bot", 1.5, 1]],  # TUNING (not in GDD)
			"skirmisher": [["valkyrie_duelist", 1.5, 1], ["kill_drone", 1.5, 2]],  # TUNING (not in GDD)
			"ranged": [["line_trooper", 2.0, 1], ["spotter", 1.0, 2], ["sentry_turret", 1.0, 3]],  # TUNING (not in GDD)
		},
	},
}

## Kind id -> row (UnitData / EnemyData keys; trait_args documented in the trait files).
const KINDS: Dictionary = {
	# Scout Drone (Necropathy): a palm-sized chrome drone with one amber eye; swarms and zaps up close.
	"scout_drone": {
		"name": "Scout Drone", "sprite": "empire/scout_drone", "role": "skirmisher", "rank": "fodder",
		"hp": 26.0, "damage": 4.0, "interval": 0.9,  # TUNING (not in GDD) Gravewatch 34 / 3
		"range": 2.0, "speed": 78.0, "radius": 8.0, "mass": 0.4, "armour": 0.0,  # TUNING (not in GDD) Necropathy "short-range zaps"
		"attack": "shot", "shot": "projectiles/scrap_bolt", "shot_speed": 420.0,  # TUNING (not in GDD) Gravewatch speed 420
		"sound": "spear_cast",
		"prefers": {"ranged": 0.3, "caster": 0.3},  # TUNING (not in GDD) it buzzes over the front
	},
	# Line Trooper (Necropathy): the Empire's rifleman; marching fire.
	"line_trooper": {
		"name": "Line Trooper", "sprite": "empire/line_trooper", "role": "ranged", "rank": "fodder",
		"hp": 44.0, "damage": 6.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 110 / 7
		"range": 4.0, "speed": 46.0, "radius": 10.0, "mass": 0.9, "armour": 0.1,  # TUNING (not in GDD) Gravewatch range 170 px
		"attack": "shot", "shot": "projectiles/soul_round", "shot_speed": 400.0,  # TUNING (not in GDD) Gravewatch speed 380
		"sound": "spear_cast",
	},
	# Aegis Bot (Necropathy): a squat walker behind a tower shield; frontal hits barely scratch it.
	"aegis_bot": {
		"name": "Aegis Bot", "sprite": "empire/aegis_bot", "role": "frontline", "rank": "fodder",
		"hp": 64.0, "damage": 6.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 135 / 8
		"range": 1.0, "speed": 40.0, "radius": 12.0, "mass": 2.5, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shield_front", "trait_args": {"front_mult": 0.55},  # TUNING (not in GDD) Gravewatch front_mult 0.5
	},
	# Spotter (Necropathy): a tall coated marksman; he PAINTS an undead (Lock-On), then a rail slug flies.
	"spotter": {
		"name": "Spotter", "sprite": "empire/spotter", "role": "ranged", "rank": "elite",
		"hp": 105.0, "damage": 9.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 330 / 8
		"range": 5.0, "speed": 40.0, "radius": 11.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD) Gravewatch range 260
		"attack": "shot", "shot": "projectiles/empire_rail", "shot_speed": 900.0,  # TUNING (not in GDD) Gravewatch rail speed 900
		"sound": "spear_cast",
		"trait": "empire/lock_on", "trait_args": {"first_s": 2.5, "every_s": 9.0, "paint_s": 1.5, "mult": 3.0, "pick": "deepest"},  # TUNING (not in GDD) Necropathy LockOn 1.5 s paint, "heavy rail shot"
	},
	# Mortar Walker (Necropathy): a four-legged walker whose shells arc OVER the front (Line of Fire does not stop them).
	"mortar_walker": {
		"name": "Mortar Walker", "sprite": "empire/mortar_walker", "role": "siege", "rank": "elite",
		"hp": 140.0, "damage": 11.0, "interval": 2.2,  # TUNING (not in GDD) Gravewatch 420 / 10
		"range": 6.0, "speed": 34.0, "radius": 13.0, "mass": 3.0, "armour": 0.2,  # TUNING (not in GDD) Gravewatch range 290
		"attack": "blast", "shot": "projectiles/mortar_shell", "shot_speed": 220.0, "splash": 1.2,  # TUNING (not in GDD) Gravewatch radius 44
		"sound": "mage_burst",
	},
	# Arc Engineer (Necropathy): a cyborg with a toolkit drum; repairs the machines round it, arcs at the undead.
	"arc_engineer": {
		"name": "Arc Engineer", "sprite": "empire/arc_engineer", "role": "support", "rank": "elite",
		"hp": 95.0, "damage": 6.0, "interval": 1.4, "heal": 10.0,  # TUNING (not in GDD) Gravewatch 300 / 6, heal 14 every 3 s
		"range": 3.5, "speed": 42.0, "radius": 11.0, "mass": 1.0, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/scrap_bolt", "shot_speed": 400.0,  # TUNING (not in GDD) an arc
		"sound": "priest_ward",
	},
	# Juggernaut (Necropathy): an armoured flamethrower walker; every third blow its flame washes the bodies round it.
	"juggernaut": {
		"name": "Juggernaut", "sprite": "empire/juggernaut", "role": "frontline", "rank": "elite",
		"hp": 270.0, "damage": 16.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 820 / 14
		"range": 1.3, "speed": 28.0, "radius": 15.0, "mass": 6.0, "armour": 0.35,  # TUNING (not in GDD) flat armour 8
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/smash", "trait_args": {"every": 3, "r_tiles": 1.5, "tele_s": 0.9, "mult": 1.8, "stun_s": 0.0},  # TUNING (not in GDD) Gravewatch windup 0.9, damage 34
	},
	# Fabricator (Necropathy): a crawling factory that builds a squad of Scout Drones ahead of itself.
	"fabricator": {
		"name": "Fabricator", "sprite": "empire/fabricator", "role": "siege", "rank": "elite",
		"hp": 160.0, "damage": 6.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 480 / 6
		"range": 3.0, "speed": 22.0, "radius": 14.0, "mass": 4.0, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/scrap_bolt", "shot_speed": 380.0,  # TUNING (not in GDD)
		"sound": "spear_cast",
		"trait": "inferno/cultist", "trait_args": {"chant_s": 4.0, "tele_s": 1.0, "squad": [["scout_drone", 3]], "gap_px": 24.0},  # TUNING (not in GDD) Gravewatch first 4 s, max 3
	},
	# Valkyrie Duelist (Necropathy, female): a chrome duellist with jet thrusters; she LUNGES through the line.
	"valkyrie_duelist": {
		"name": "Valkyrie Duelist", "sprite": "empire/valkyrie_duelist", "role": "skirmisher", "rank": "elite",
		"hp": 115.0, "damage": 11.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 360 / 10
		"range": 1.0, "speed": 62.0, "radius": 11.0, "mass": 1.2, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"ranged": 0.3, "caster": 0.3},  # TUNING (not in GDD)
		"trait": "corsair/lunge",
		"trait_args": {"first_s": 2.5, "every_s": 10.0, "reach_tiles": 4.0, "charge_tele_s": 0.7, "charge_s": 0.5, "charge_len_tiles": 5.0,
			"charge_w_px": 8.0, "charge_mult": 2.0, "charge_stun_s": 0.0},  # TUNING (not in GDD) Gravewatch windup 0.7, dash_time 0.6, dash_mult 2.0
	},
	# Sentry Turret (Necropathy): a domed emplacement; it plants and keeps firing amber bolts.
	"sentry_turret": {
		"name": "Sentry Turret", "sprite": "empire/sentry_turret", "role": "ranged", "rank": "elite",
		"hp": 170.0, "damage": 10.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 520 / 10
		"range": 5.5, "speed": 14.0, "radius": 13.0, "mass": 6.0, "armour": 0.25,  # TUNING (not in GDD) it barely moves once planted
		"attack": "shot", "shot": "projectiles/iron_shell", "shot_speed": 520.0,  # TUNING (not in GDD) Gravewatch speed 520
		"sound": "spear_cast",
	},
	# Kill-Drone (Necropathy): the armoured drone; it strafes the undead line.
	"kill_drone": {
		"name": "Kill-Drone", "sprite": "empire/kill_drone", "role": "skirmisher", "rank": "elite",
		"hp": 80.0, "damage": 8.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 200 / 6
		"range": 3.0, "speed": 66.0, "radius": 12.0, "mass": 0.8, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/scrap_bolt", "shot_speed": 460.0,  # TUNING (not in GDD) Gravewatch speed 460
		"sound": "spear_cast",
		"prefers": {"ranged": 0.3, "caster": 0.3, "support": 0.3},  # TUNING (not in GDD)
	},
	# Kestrel's hologram decoy: walks ahead of her and draws the undead's blows, then flickers out.
	"kestrel_decoy": {
		"name": "Decoy Drone", "sprite": "bosses/kestrel", "role": "frontline", "rank": "fodder",
		"hp": 90.0, "damage": 3.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 260 / 4
		"range": 1.0, "speed": 34.0, "radius": 18.0, "mass": 4.0, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"tint": Color(0.55, 0.9, 1.0, 0.6),  # TUNING (not in GDD) Gravewatch: a flickering cyan hologram of her
	},
	# The Motherboard's tripod turret: built beside it, never moves, fires.
	"motherboard_turret": {
		"name": "Motherboard Turret", "sprite": "empire/motherboard_turret", "role": "ranged", "rank": "fodder",
		"hp": 90.0, "damage": 6.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 300 / 4
		"range": 5.0, "speed": 0.0, "radius": 10.0, "mass": 6.0, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/iron_shell", "shot_speed": 520.0,  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# Deus Ex Machina's Shield Drone: it hovers by the planted Siege Core; while one flies the core is shielded.
	"deus_shield_drone": {
		"name": "Shield Drone", "sprite": "empire/deus_shield_drone", "role": "support", "rank": "fodder",
		"hp": 110.0, "damage": 3.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 420 / 0
		"range": 3.0, "speed": 0.0, "radius": 10.0, "mass": 6.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/scrap_bolt", "shot_speed": 420.0,  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# ---------------------------------------------------------------- minibosses (wave 5)
	# The Scrap Wastes' (Necropathy TrojanKit): a horse-shaped drone tank: a rocket volley and the stomp.
	"trojan_horse": {
		"name": "The Trojan Horse", "sprite": "empire/trojan_horse", "role": "frontline", "rank": "miniboss",
		"hp": 700.0, "damage": 14.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 1.4, "speed": 26.0, "radius": 26.0, "mass": 12.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "trojan_horse",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["volley", 1], ["stomp", 1]],  # TUNING (not in GDD) Gravewatch volley 8 s, stomp 6 s
			"volley_n": 4, "volley_r_tiles": 1.0, "volley_tele_s": 1.2, "volley_mult": 1.3, "volley_stun_s": 0.5,  # TUNING (not in GDD) Gravewatch volley_count 4
			"stomp_r_tiles": 2.2, "stomp_tele_s": 0.9, "stomp_mult": 1.8, "stomp_stun_s": 0.6,  # TUNING (not in GDD)
		},
	},
	# The Assembly Halls' (Necropathy BetaBuildKit): an unfinished mech: a rivet burst and the swipe.
	"beta_build": {
		"name": "The Beta Build", "sprite": "empire/beta_build", "role": "frontline", "rank": "miniboss",
		"hp": 640.0, "damage": 14.0, "interval": 1.5,  # TUNING (not in GDD)
		"range": 1.4, "speed": 24.0, "radius": 24.0, "mass": 11.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "shot": "projectiles/soul_round", "shot_speed": 520.0, "sound": "enemy_hit",  # TUNING (not in GDD) the rivets fly as shots
		"kit": "beta_build",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.0, "attacks": [["rivets", 1], ["swipe", 1]],  # TUNING (not in GDD) Gravewatch rivets 8 s, swipe 6 s
			"rivets_n": 5, "rivets_tele_s": 0.7, "rivets_mult": 1.0,  # TUNING (not in GDD) Gravewatch rivets_count 5, windup 0.7
			"swipe_r_tiles": 2.4, "swipe_half_deg": 60.0, "swipe_tele_s": 0.8, "swipe_mult": 2.0,  # TUNING (not in GDD)
		},
	},
	# The Iron Citadel's (Necropathy ValkyrieKit): Valkyrie 2.0, jet pack and arm blade: the jet dash and a missile storm.
	"valkyrie_prime": {
		"name": "Valkyrie 2.0", "sprite": "empire/valkyrie_prime", "role": "skirmisher", "rank": "miniboss",
		"hp": 600.0, "damage": 15.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.2, "speed": 40.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "valkyrie_prime",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.0, "attacks": [["dash", 1], ["storm", 1]],  # TUNING (not in GDD) Gravewatch dash 12 s, storm 8 s
			"charge_tele_s": 0.8, "charge_s": 0.6, "charge_len_tiles": 7.0, "charge_w_px": 10.0, "charge_mult": 2.2, "charge_stun_s": 0.5,  # TUNING (not in GDD) Gravewatch dash_windup 0.8, dash_mult 2.2
			"storm_n": 3, "storm_r_tiles": 1.4, "storm_tele_s": 1.2, "storm_mult": 1.5,  # TUNING (not in GDD) Gravewatch storm_radius 60
		},
	},
	# ---------------------------------------------------------------- bosses (wave 10)
	# Kestrel, the Dead Pixel (Necropathy BossKestrel): triple Lock-On, hologram decoys, then twin blades and a charge.
	"kestrel": {
		"name": "Kestrel, the Dead Pixel", "sprite": "bosses/kestrel", "role": "ranged", "rank": "boss",
		"hp": 1050.0, "damage": 16.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 5.0, "speed": 30.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/empire_rail", "shot_speed": 1000.0,  # TUNING (not in GDD) Gravewatch rail speed 1000
		"sound": "spear_cast",
		"kit": "kestrel",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch phase_hp [0.66, 0.33])
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["lock", 1], ["decoys", 2], ["charge", 3]],  # GDD §7.2 (Necropathy's Lock-On, decoys, blades and charge)
			"locks": 3, "paint_s": 1.6, "lock_mult": 2.5,  # TUNING (not in GDD) Gravewatch locks 3, pose_time 1.6
			"decoy_n": 3, "decoy_kind": "kestrel_decoy", "decoy_life_s": 10.0, "decoy_tele_s": 0.8, "decoy_gap_px": 40.0,  # TUNING (not in GDD) Gravewatch decoy_count 3
			"blades_kind": "kestrel_blades", "blades_mult": 1.3,  # TUNING (not in GDD) Gravewatch blade_haste 1.5: phase 3
			"charge_tele_s": 0.9, "charge_s": 0.7, "charge_len_tiles": 8.0, "charge_w_px": 10.0, "charge_mult": 2.2, "charge_stun_s": 1.0,  # TUNING (not in GDD) Gravewatch charge_stun 2.0, charge_time 1.2
		},
	},
	# Kestrel's blades (phase 3; court/werewolf transform(); HP / damage unused).
	"kestrel_blades": {
		"name": "Kestrel, the Dead Pixel", "sprite": "bosses/kestrel_blades", "role": "skirmisher", "rank": "boss",
		"hp": 1050.0, "damage": 16.0, "interval": 0.8,  # TUNING (not in GDD) hp / damage unused; Gravewatch slash_every 2 s, blade_haste 1.5
		"range": 1.3, "speed": 52.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# The Motherboard (Necropathy BossMotherboard): the construction titan: grab and hurl, stamps, turrets, the overclock.
	"motherboard": {
		"name": "The Motherboard", "sprite": "bosses/motherboard", "role": "frontline", "rank": "boss",
		"hp": 1150.0, "damage": 17.0, "interval": 1.5,  # TUNING (not in GDD)
		"range": 1.5, "speed": 24.0, "radius": 28.0, "mass": 14.0, "armour": 0.4,  # TUNING (not in GDD) Gravewatch armour 7
		"attack": "melee", "sound": "enemy_hit",
		"kit": "motherboard",
		"sigil": "overclock",  # TUNING (not in GDD) its first clear drops the Grave Drone's evolution sigil (DECISIONS A12-2)
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch load_hp 0.6, overclock_hp 0.3)
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.65],  # TUNING (not in GDD) Gravewatch overclock_mult 0.65
			"attacks": [["grab", 1], ["stamps", 1], ["turrets", 2]],  # GDD §7.2 (Necropathy's grab and hurl, stamps, turrets)
			"grab_tele_s": 0.8, "grab_mult": 1.6, "hurl_r_tiles": 1.3, "hurl_mult": 1.4, "hurl_stun_s": 1.2,  # TUNING (not in GDD) Gravewatch hurl_radius 46, delay 0.9
			"stamp_n": 2, "stamp_r_tiles": 1.4, "stamp_tele_s": 1.5, "stamp_mult": 1.5, "stamp_stun_s": 1.0,  # TUNING (not in GDD) Gravewatch stamps 2, delay 1.5, radius 46
			"turret_squad": [["motherboard_turret", 2]], "turret_max": 3, "turret_tele_s": 1.0, "turret_gap_px": 40.0,  # TUNING (not in GDD) Gravewatch turret_cap 3
		},
	},
	# Deus Ex Machina, Varn wired into its core (Necropathy BossDeusExMachina): the Walker, the Siege Core, the Founder.
	"deus_ex_machina": {
		"name": "Deus Ex Machina", "sprite": "bosses/deus_ex_machina", "role": "frontline", "rank": "boss",
		"hp": 1200.0, "damage": 17.0, "interval": 1.4,  # TUNING (not in GDD) the act's last boss
		"range": 1.5, "speed": 22.0, "radius": 30.0, "mass": 16.0, "armour": 0.4,  # TUNING (not in GDD)
		"attack": "melee", "shot": "projectiles/soul_round", "shot_speed": 560.0, "sound": "enemy_hit",  # TUNING (not in GDD) the chaingun's rounds fly as shots
		"kit": "deus_ex_machina",
		"sigil": "recoil_frame",  # TUNING (not in GDD) its first clear drops the Iron Revenant's evolution sigil (DECISIONS A12-2)
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch siege_hp 0.6, founder_hp 0.3)
			"first_s": 2.5, "cooldown_s": 4.8, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["chaingun", 1], ["salvo", 1], ["drones", 2], ["lance", 2], ["pulse", 3]],  # GDD §7.2 (Necropathy's chaingun, salvo, Siege Core drones, lance, Founder pulse)
			"chain_n": 6, "chain_tele_s": 0.6, "chain_mult": 0.8,  # TUNING (not in GDD) Gravewatch chain_count 6
			"salvo_n": 4, "salvo_r_tiles": 1.2, "salvo_tele_s": 1.3, "salvo_mult": 1.5,  # TUNING (not in GDD) Gravewatch salvo_locks 4
			"drones": 3, "drone_kind": "deus_shield_drone", "drone_gap_px": 50.0, "drone_tele_s": 1.0, "shield_mult": 0.4,  # TUNING (not in GDD) Gravewatch drones 3 (immune; here x0.4 while one flies)
			"siege_kind": "deus_siege",  # TUNING (not in GDD) phase 2: the Siege Core plants
			"lance_len_tiles": 11.0, "lance_w_px": 26.0, "lance_tele_s": 1.4, "lance_mult": 2.6,  # TUNING (not in GDD) Gravewatch lance damage 90, range 380
			"founder_kind": "deus_founder", "founder_mult": 1.3,  # TUNING (not in GDD) phase 3: the Founder
			"pulse_r_tiles": 3.6, "pulse_tele_s": 1.1, "pulse_mult": 1.6, "pulse_stun_s": 0.8,  # TUNING (not in GDD) Gravewatch pulse_r0 120, pulse_max 240
		},
	},
	# The Siege Core (phase 2; court/werewolf transform(); HP / damage unused): knelt and planted.
	"deus_siege": {
		"name": "Deus Ex Machina", "sprite": "bosses/deus_ex_machina_siege", "role": "frontline", "rank": "boss",
		"hp": 1200.0, "damage": 17.0, "interval": 1.4,  # TUNING (not in GDD) hp / damage unused
		"range": 1.5, "speed": 0.0, "radius": 30.0, "mass": 18.0, "armour": 0.45,  # TUNING (not in GDD) planted
		"attack": "melee", "shot": "projectiles/soul_round", "shot_speed": 560.0, "sound": "enemy_hit",
	},
	# The Founder (phase 3; court/werewolf transform(); HP / damage unused): the cracked core, Varn's face in the light.
	"deus_founder": {
		"name": "Deus Ex Machina", "sprite": "bosses/deus_ex_machina_founder", "role": "frontline", "rank": "boss",
		"hp": 1200.0, "damage": 17.0, "interval": 1.2,  # TUNING (not in GDD) hp / damage unused
		"range": 1.5, "speed": 34.0, "radius": 30.0, "mass": 16.0, "armour": 0.35,  # TUNING (not in GDD) Gravewatch founder_speed 1.6
		"attack": "melee", "shot": "projectiles/soul_round", "shot_speed": 560.0, "sound": "enemy_hit",
	},
}
