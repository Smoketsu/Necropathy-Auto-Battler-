## Act XIII, the Concord of Stars (GDD §7.3; Necropathy's Act IX "concord",
## Gravewatch's scripts/data/acts/concord_act_data.gd): one alien coalition come
## to reap a world with no souls left: the Greys' drones and saucers, the hive's
## broodlings and burrowers, the Vrask hunters, the Luminous sentinels of light.
## Merged by CampaignData.ACT_FILES: ACT (the act row), STAGES (its three stages,
## CampaignData.STAGES keys) and KINDS (its enemy kinds, UnitData / EnemyData
## keys). Sprites are Gravewatch's concord/ and bosses/ art. Relative stats only:
## HP and damage are E_0 values on Act I's scale (the wave curve grows them).
## Data only, no logic.
##
## Traits of this act (trait_args documented in the trait files):
##   concord/cloak     — the Vrask Hunter's shimmer: far hits cut until it strikes.
##   concord/emitter   — the Harvester's Reap Emitter lifts undead out of the fight.
##   shogunate/ambush  — the Burrower tunnels under the front to the back line.
##   shield_front      — the Lumen Sentinel's light shield.
##   aura              — the Star-Seer's ward on the aliens round her.
## Kits (scripts/enemies/bosses/): brood_matriarch, warbeast, luminous_archon,
## hive_mother, vrask_tal, harvester.
extends RefCounted

## The act row (CampaignData.ACTS keys, plus rule_id / rule_args).
const ACT: Dictionary = {
	"id": "concord", "name": "the Concord of Stars", "numeral": "XIII",  # GDD §7.3
	"stages": ["crash_site", "proving_moon", "ark"],  # GDD §7.3 (Necropathy's Act IX stages)
	"rule": "Abduction: saucers lift your back-row units out of the fight for 6 s",  # GDD §5.2; DECISIONS A13-1
	"rule_kinds": ["concord_grey_drone", "concord_grey_overseer"],  # TUNING (not in GDD) the Greys fly the saucers: they weigh more in waves 6-9
	"rule_id": "abduction",  # DECISIONS A13-1
	"rule_args": {
		"first_s": 5.0,  # TUNING (not in GDD) s to the first abduction
		"every_s": 11.0,  # TUNING (not in GDD) s between abductions (Necropathy Abduction every ~10 s)
		"tele_s": 1.5,  # TUNING (not in GDD) s the tractor beam shows before the lift
		"lift_s": 6.0,  # GDD §5.2 "out of the fight for 6 s"
		"lifts": 1,  # TUNING (not in GDD) units per abduction in waves 1-5 and 10
		"lifts_full": 2,  # TUNING (not in GDD) units per abduction in waves 6-9 (GDD §7.1 the rule at full strength)
		"saucer": "concord/saucer",  # TUNING (not in GDD) the flat sprite of the saucer (SpriteData.FLAT_SIZES)
		"hover_px": 70.0,  # TUNING (not in GDD) px the saucer hangs above its victim
		"swoop_px": 150.0,  # TUNING (not in GDD) px it flies in from
	},
}

## Stage id -> row (CampaignData.STAGES keys).
const STAGES: Dictionary = {
	"crash_site": {
		"name": "the Crash Site", "floor": "tiles/crash_site_crater",  # GDD §7.3 (Necropathy crash_site; Gravewatch tile)
		"miniboss": "concord_brood_matriarch", "boss": "concord_hive_mother",  # GDD §7.2 / Gravewatch CLAUDE.md Act XIII row
		"table": {
			"frontline": [["concord_burrower", 2.0, 1], ["concord_lumen_sentinel", 1.0, 3]],  # TUNING (not in GDD)
			"skirmisher": [["concord_broodling", 3.0, 1]],  # TUNING (not in GDD)
			"caster": [["concord_acid_spitter", 1.5, 1]],  # TUNING (not in GDD)
			"ranged": [["concord_grey_drone", 1.2, 2]],  # TUNING (not in GDD)
			"support": [["concord_prism", 0.8, 3]],  # TUNING (not in GDD)
		},
	},
	"proving_moon": {
		"name": "the Proving Moon", "floor": "tiles/proving_moon_duelling_ring",  # GDD §7.3 (Necropathy proving_moon; Gravewatch tile)
		"miniboss": "concord_warbeast", "boss": "concord_vrask_tal",  # GDD §7.2 / Gravewatch CLAUDE.md Act XIII row
		"table": {
			"frontline": [["concord_burrower", 1.5, 1], ["concord_lumen_sentinel", 1.2, 2]],  # TUNING (not in GDD)
			"skirmisher": [["concord_broodling", 2.0, 1], ["concord_vrask_hunter", 1.2, 2]],  # TUNING (not in GDD)
			"ranged": [["concord_grey_drone", 1.5, 1]],  # TUNING (not in GDD)
			"support": [["concord_prism", 0.8, 3]],  # TUNING (not in GDD)
		},
	},
	"ark": {
		"name": "the Ark of the Concord", "floor": "tiles/ark_bridge",  # GDD §7.3 (Necropathy ark; Gravewatch tile)
		"miniboss": "concord_luminous_archon", "boss": "concord_harvester",  # GDD §7.2 / Gravewatch CLAUDE.md Act XIII row
		"table": {
			"frontline": [["concord_burrower", 1.2, 1], ["concord_lumen_sentinel", 1.5, 1]],  # TUNING (not in GDD)
			"skirmisher": [["concord_vault_beast", 2.5, 1], ["concord_vrask_hunter", 1.0, 2]],  # TUNING (not in GDD)
			"ranged": [["concord_grey_drone", 1.5, 1]],  # TUNING (not in GDD)
			"support": [["concord_grey_overseer", 1.0, 2]],  # TUNING (not in GDD)
		},
	},
}

## Kind id -> row (UnitData / EnemyData keys; trait_args documented in the trait files).
const KINDS: Dictionary = {
	# Broodling (Necropathy): the hive's frail, fast swarm.
	"concord_broodling": {
		"name": "Broodling", "sprite": "concord/broodling", "role": "skirmisher", "rank": "fodder",
		"hp": 30.0, "damage": 5.0, "interval": 0.8,  # TUNING (not in GDD) Gravewatch 34 HP, frail and fast
		"range": 1.0, "speed": 82.0, "radius": 8.0, "mass": 0.5, "armour": 0.0,  # TUNING (not in GDD) Gravewatch speed 72
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.3, "ranged": 0.3},  # TUNING (not in GDD) the swarm runs for the soft back line
	},
	# Burrower (Necropathy BurrowerKit): an armoured digger that tunnels under the front once.
	"concord_burrower": {
		"name": "Burrower", "sprite": "concord/burrower", "role": "frontline", "rank": "fodder",
		"hp": 70.0, "damage": 7.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 150 HP, armour 3
		"range": 1.0, "speed": 44.0, "radius": 11.0, "mass": 1.5, "armour": 0.25,  # TUNING (not in GDD) armoured
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/ambush", "trait_args": {"at_s": 4.0, "behind_px": 22.0},  # TUNING (not in GDD) Gravewatch first 2.5 s, one dig
	},
	# Acid Spitter (Necropathy AcidPools.lob()): lobs acid that eats armour and nerve.
	"concord_acid_spitter": {
		"name": "Acid Spitter", "sprite": "concord/acid_spitter", "role": "caster", "rank": "fodder",
		"hp": 40.0, "damage": 7.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 80 / 12
		"range": 3.5, "speed": 44.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD) Gravewatch range 140 px
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 260.0, "splash": 0.8,  # TUNING (not in GDD) an arcing glob
		"sound": "mage_burst",
		"hit_status": ["weaken", 1.5, 1.0],  # TUNING (not in GDD) acid in the eyes
	},
	# Grey Drone (Necropathy probe): a Grey with a short probe beam.
	"concord_grey_drone": {
		"name": "Grey Drone", "sprite": "concord/grey_drone", "role": "ranged", "rank": "fodder",
		"hp": 38.0, "damage": 8.0, "interval": 1.8,  # TUNING (not in GDD) Gravewatch 95 HP
		"range": 4.0, "speed": 46.0, "radius": 9.0, "mass": 0.7, "armour": 0.05,  # TUNING (not in GDD) Gravewatch range 150 px
		"attack": "shot", "shot": "projectiles/frost_bolt", "shot_speed": 380.0,  # TUNING (not in GDD) a cold blue probe beam
		"prefers": {"caster": 0.3, "support": 0.3},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# Vault Beast (Necropathy): the Ark's caged beasts let loose, fast and heavy.
	"concord_vault_beast": {
		"name": "Vault Beast", "sprite": "concord/vault_beast", "role": "skirmisher", "rank": "fodder",
		"hp": 55.0, "damage": 7.0, "interval": 0.9,  # TUNING (not in GDD) Gravewatch 115 HP, a runner
		"range": 1.0, "speed": 70.0, "radius": 11.0, "mass": 1.2, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Vrask Hunter (Necropathy VraskHunterKit): a cloaked trophy hunter; only a near blow finds it.
	"concord_vrask_hunter": {
		"name": "Vrask Hunter", "sprite": "concord/vrask_hunter", "role": "skirmisher", "rank": "elite",
		"hp": 150.0, "damage": 14.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 430 / armour 3
		"range": 1.0, "speed": 62.0, "radius": 13.0, "mass": 2.0, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.4, "ranged": 0.3},  # TUNING (not in GDD) it stalks the back line
		"trait": "concord/cloak", "trait_args": {"near_tiles": 1.5, "cloak_mult": 0.4},  # TUNING (not in GDD) Gravewatch alpha 0.28 (seen only near)
	},
	# Lumen Sentinel (Necropathy lumen_shield 0.35): a construct of light behind a shield.
	"concord_lumen_sentinel": {
		"name": "Lumen Sentinel", "sprite": "concord/lumen_sentinel", "role": "frontline", "rank": "elite",
		"hp": 170.0, "damage": 11.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 480 / armour 3
		"range": 1.2, "speed": 38.0, "radius": 12.0, "mass": 3.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shield_front", "trait_args": {"front_mult": 0.65},  # TUNING (not in GDD) Necropathy lumen_shield 0.35 off a frontal hit
	},
	# Star-Seer (Gravewatch concord/prism): her ward softens every hit near her; a priority target.
	"concord_prism": {
		"name": "Star-Seer", "sprite": "concord/prism", "role": "support", "rank": "elite",
		"hp": 110.0, "damage": 8.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 360 HP
		"range": 3.5, "speed": 40.0, "radius": 11.0, "mass": 1.0, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/radiant_bolt", "shot_speed": 320.0,  # TUNING (not in GDD)
		"sound": "spear_cast",
		"trait": "aura", "trait_args": {"status": "sun_ward", "radius_tiles": 3.5, "every_ticks": 5, "seconds": 0.6},  # TUNING (not in GDD) Gravewatch radius 120 px, mult 0.72
	},
	# Grey Overseer (Gravewatch healer): mends the Greys' drones and beasts.
	"concord_grey_overseer": {
		"name": "Grey Overseer", "sprite": "concord/grey_overseer", "role": "support", "rank": "elite",
		"hp": 120.0, "damage": 6.0, "heal": 22.0, "interval": 2.2,  # TUNING (not in GDD) Gravewatch heal 26 every 2.4 s
		"range": 3.5, "speed": 40.0, "radius": 10.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/priest_bolt", "shot_speed": 300.0,  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# Reap Emitter (Necropathy ReapEmitterKit; the Harvester's Reaping): a pylon that lifts undead out of the fight.
	"concord_reap_emitter": {
		"name": "Reap Emitter", "sprite": "structures/reap_emitter", "role": "support", "rank": "elite",
		"hp": 220.0, "damage": 1.0, "interval": 9.0,  # TUNING (not in GDD) Gravewatch 900 HP, armour 2 (its blow is a token: the beam is the threat)
		"range": 1.0, "speed": 0.0, "radius": 13.0, "mass": 20.0, "armour": 0.2,  # TUNING (not in GDD) a still pylon
		"attack": "melee", "sound": "enemy_hit",
		"trait": "concord/emitter",
		"trait_args": {"first_s": 2.5, "every_s": 7.0, "tele_s": 1.4, "lift_s": 5.0, "hover_px": 70.0, "swoop_px": 150.0, "saucer": "concord/saucer"},  # TUNING (not in GDD) Gravewatch windup 2 s, every 7 s, lift 6 s
	},
	# ---------------------------------------------------------------- minibosses (wave 5)
	# The Crash Site's (Necropathy BroodMatriarchKit): egg sacs dropped over the undead lines.
	"concord_brood_matriarch": {
		"name": "The Brood Matriarch", "sprite": "concord/brood_matriarch", "role": "caster", "rank": "miniboss",
		"hp": 600.0, "damage": 13.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 3.0, "speed": 30.0, "radius": 20.0, "mass": 8.0, "armour": 0.25,  # TUNING (not in GDD) Gravewatch armour 4, a flier
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 260.0, "splash": 0.8,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"kit": "brood_matriarch",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.5, "attacks": [["sacs", 1], ["spit", 1]],  # TUNING (not in GDD) Gravewatch sacs every 8 s
			"sacs": 2, "sac_r_tiles": 1.0, "sac_tele_s": 1.4, "sac_mult": 1.2, "hatch": 2, "hatch_kind": "concord_broodling", "hatch_max": 8,  # TUNING (not in GDD) Gravewatch sacs 2, hatch 3, windup 1.4
			"spit_r_tiles": 1.2, "spit_tele_s": 1.0, "spit_mult": 1.6, "spit_weaken_s": 2.5,  # TUNING (not in GDD)
		},
	},
	# The Proving Moon's (Necropathy WarbeastKit): the Vrask's armoured war-mount.
	"concord_warbeast": {
		"name": "The Warbeast", "sprite": "concord/warbeast", "role": "frontline", "rank": "miniboss",
		"hp": 640.0, "damage": 15.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 1.3, "speed": 36.0, "radius": 22.0, "mass": 11.0, "armour": 0.3,  # TUNING (not in GDD) Gravewatch armour 5
		"attack": "melee", "sound": "enemy_hit",
		"kit": "warbeast",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["charge", 1], ["maul", 1]],  # TUNING (not in GDD) Gravewatch charge every 13 s
			"charge_tele_s": 0.9, "charge_s": 0.6, "charge_len_tiles": 8.0, "charge_w_px": 10.0, "charge_mult": 1.6, "charge_stun_s": 0.8,  # TUNING (not in GDD) Gravewatch windup 0.9, charge 1.2 s
			"maul_r_tiles": 1.6, "maul_tele_s": 0.9, "maul_mult": 1.8, "maul_stun_s": 0.8,  # TUNING (not in GDD)
		},
	},
	# The Ark's (Necropathy LuminousArchonKit): a being of living light; its beam blinds, its light wards.
	"concord_luminous_archon": {
		"name": "The Luminous Archon", "sprite": "concord/luminous_archon", "role": "caster", "rank": "miniboss",
		"hp": 600.0, "damage": 14.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 3.0, "speed": 30.0, "radius": 18.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD) Gravewatch armour 6, shield 0.25
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 320.0, "splash": 0.8,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"kit": "luminous_archon",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.0, "attacks": [["sweep", 1], ["lumen", 1]],  # TUNING (not in GDD) Gravewatch sweep every 8 s
			"sweep_len_tiles": 10.0, "sweep_w_px": 30.0, "sweep_tele_s": 1.2, "sweep_mult": 1.8, "sweep_weaken_s": 2.5,  # TUNING (not in GDD) Gravewatch width 34, windup 1.2
			"lumen_r_tiles": 3.0, "lumen_s": 5.0,  # TUNING (not in GDD)
		},
	},
	# ---------------------------------------------------------------- bosses (wave 10)
	# The Hive Mother (Necropathy BossHiveMother): egg waves, acid, the burrow, then flight.
	"concord_hive_mother": {
		"name": "The Hive Mother", "sprite": "bosses/hive_mother", "role": "frontline", "rank": "boss",
		"hp": 1000.0, "damage": 15.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.3, "speed": 28.0, "radius": 24.0, "mass": 12.0, "armour": 0.3,  # TUNING (not in GDD) Gravewatch armour 5
		"attack": "melee", "sound": "enemy_hit",
		"kit": "hive_mother",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch phase_hp 0.66 / 0.3)
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["eggs", 1], ["acid", 1], ["burrow", 2]],  # GDD §7.2 (Necropathy's egg waves, acid, the dive)
			"eggs": 4, "egg_kind": "concord_broodling", "egg_max": 8, "egg_tele_s": 1.0, "egg_gap_px": 24.0,  # TUNING (not in GDD) Gravewatch eggs 5, windup 1.0
			"acid_n": 2, "acid_r_tiles": 1.3, "acid_tele_s": 1.3, "acid_mult": 1.4, "acid_weaken_s": 2.5,  # TUNING (not in GDD) Gravewatch acid_targets 2, radius 48 px, delay 1.3
			"erupt_r_tiles": 1.6, "dive_tele_s": 1.6, "erupt_mult": 2.0, "erupt_stun_s": 0.8,  # TUNING (not in GDD) Gravewatch erupt_radius 90 px, under 2.6 s
			"form_kind": "hive_mother_flight", "form_mult": 1.3,  # TUNING (not in GDD) Gravewatch flight_sprite
		},
	},
	# The Hive Mother on the wing (phase 3; court/werewolf transform(); HP / damage unused).
	"hive_mother_flight": {
		"name": "The Hive Mother", "sprite": "bosses/hive_mother_flight", "role": "frontline", "rank": "boss",
		"hp": 1000.0, "damage": 15.0, "interval": 1.0,  # TUNING (not in GDD) hp / damage unused (the kit keeps hers, x form_mult)
		"range": 1.3, "speed": 42.0, "radius": 24.0, "mass": 12.0, "armour": 0.3,  # TUNING (not in GDD) faster on the wing
		"attack": "melee", "sound": "enemy_hit",
	},
	# Vrask'Tal, the Hunt-Lord (Necropathy BossVraskTal): the Stalk, the leap, skull trophies, the Last Trophy.
	"concord_vrask_tal": {
		"name": "Vrask'Tal, the Hunt-Lord", "sprite": "bosses/vrask_tal", "role": "frontline", "rank": "boss",
		"hp": 950.0, "damage": 17.0, "interval": 1.1,  # TUNING (not in GDD)
		"range": 1.3, "speed": 34.0, "radius": 22.0, "mass": 11.0, "armour": 0.3,  # TUNING (not in GDD) Gravewatch armour 5
		"attack": "melee", "sound": "enemy_hit",
		"kit": "vrask_tal",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch phase_hp 0.6 / 0.25)
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["leap", 1], ["stalk", 1], ["trophy", 3]],  # GDD §7.2 (Necropathy's leap, the Stalk, the Last Trophy)
			"leap_r_tiles": 1.6, "leap_tele_s": 1.1, "leap_mult": 2.0, "leap_stun_s": 0.8,  # TUNING (not in GDD) Gravewatch leap_radius 70 px, windup 1.1
			"cloak_s": 5.0, "near_tiles": 1.5, "cloak_mult": 0.5,  # TUNING (not in GDD) Gravewatch alpha 0.3, reveal 3 s
			"skull_step": 0.08, "skull_cap": 6,  # TUNING (not in GDD) Gravewatch skull_step 0.08, cap 8
			"bomb_r_tiles": 4.5, "trophy_s": 9.0, "bomb_mult": 3.0,  # TUNING (not in GDD) Gravewatch bomb_radius 240 px, trophy_time 22 s
		},
	},
	# The Harvester (Necropathy BossHarvester): the Council, the Reaping, the Gardener.
	"concord_harvester": {
		"name": "The Harvester", "sprite": "bosses/harvester", "role": "caster", "rank": "boss",
		"hp": 950.0, "damage": 16.0, "interval": 1.3,  # TUNING (not in GDD) the act's last boss (its Reaping shields it); DECISIONS A13-4 (was 1050)
		"range": 3.0, "speed": 26.0, "radius": 22.0, "mass": 12.0, "armour": 0.35,  # TUNING (not in GDD) Gravewatch armour 6
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 320.0, "splash": 1.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"kit": "harvester",
		"sigil": "crop_circles",  # TUNING (not in GDD) its first clear drops the Ghost Saucer's evolution sigil (DECISIONS A13-3)
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch reaping_hp 0.5)
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["swarm", 1], ["beams", 1]],  # GDD §7.2 (Necropathy's Council: swarms, Luminous beams)
			"swarm": 4, "swarm_kind": "concord_broodling", "swarm_tele_s": 1.0, "swarm_gap_px": 24.0,  # TUNING (not in GDD) Gravewatch swarm 6
			"beams": 3, "beam_len_tiles": 10.0, "beam_w_px": 24.0, "beam_tele_s": 1.2, "beam_mult": 1.6, "beam_weaken_s": 2.0,  # TUNING (not in GDD) Gravewatch beams 3
			"emitters": 2, "emitter_kind": "concord_reap_emitter", "emitter_gap_px": 90.0, "emitter_ahead_px": 60.0, "emitter_tele_s": 1.0,  # TUNING (not in GDD) Gravewatch emitters 3
			"reaping_mult": 0.4,  # TUNING (not in GDD) Gravewatch: immune while its emitters stand (here 40% gets through; DECISIONS A13-4, was 0.25)
			"form_kind": "harvester_true", "form_mult": 1.3,  # TUNING (not in GDD) Gravewatch true_sprite
		},
	},
	# The Gardener, the Harvester's true form (phase 3; court/werewolf transform(); HP / damage unused).
	"harvester_true": {
		"name": "The Harvester", "sprite": "bosses/harvester_true", "role": "caster", "rank": "boss",
		"hp": 1050.0, "damage": 16.0, "interval": 1.1,  # TUNING (not in GDD) hp / damage unused (the kit keeps its own, x form_mult)
		"range": 3.0, "speed": 30.0, "radius": 22.0, "mass": 12.0, "armour": 0.35,  # TUNING (not in GDD) Gravewatch gardener_speed 1.1
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 320.0, "splash": 1.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
	},
}
