## Act XI, the Ancient Eye (GDD §7.3; Necropathy's Act XI "eye", built there as
## Act II; Gravewatch's scripts/data/acts/eye_act_data.gd): a drowned faith that
## fights the necromancer FOR THE DEAD. Cultists of the Eye, things of the deep,
## and Claims: an undead that falls near a claimer rises as a hostile Drowned
## Thrall wearing its body. Part III opens here. Merged by
## CampaignData.ACT_FILES: ACT (the act row), STAGES (its three stages,
## CampaignData.STAGES keys) and KINDS (its enemy kinds, UnitData / EnemyData
## keys). Sprites are Necropathy's eye/ and bosses/ art (copied from
## Gravewatch). Relative stats only: HP and damage are E_0 values on Act I's
## scale. Data only, no logic.
##
## Row key of this act (read by rules/claims.gd):
##   claimer — optional (enemy rows): true = an undead falling within the rule's
##             claim_r_tiles of it is claimed (in waves 6-9 every enemy claims).
##
## Traits of this act (trait_args documented in the trait files):
##   eye/split         — the Gibbering Mass splits into lesser masses when it dies.
##   mark_strike       — the Deep Kin's leap, the Tide Caller's water line, the
##                       Scribe's curse, the Hierophant's gaze.
##   corsair/hook      — the Spawn of the Deep's tentacle grab.
##   inferno/kiss      — the Siren's song (a short charm).
## Kits (scripts/enemies/bosses/): harbourmaster, librarian, grand_hierophant, merrow, archivist, vhalneth, vhalneth_arm.
extends RefCounted

## The act row (CampaignData.ACTS keys, plus rule_id / rule_args).
const ACT: Dictionary = {
	"id": "eye", "name": "the Ancient Eye", "numeral": "XI",  # GDD §7.3
	"stages": ["harbour", "archive", "spire"],  # GDD §7.3 (Necropathy's Act XI stages)
	"rule": "Claims: your fallen units rise as hostile Drowned Thralls",  # GDD §5.2
	"rule_kinds": ["eye_chanter", "eye_hierophant", "eye_scribe"],  # TUNING (not in GDD) the claimers weigh more in waves 6-9
	"rule_id": "claims",  # GDD §5.2; DECISIONS A11-1
	"rule_args": {
		"claim_r_tiles": 3.5,  # TUNING (not in GDD) reach of a claimer (Necropathy claim radius ~120 px)
		"all_full": true,  # TUNING (not in GDD) in waves 6-9 every enemy claims (GDD §7.1 the rule at full strength)
		"thrall_kind": "eye_thrall",  # GDD §5.2 the Drowned Thrall (EnemyData kind)
		"thrall_hp": 0.6,  # TUNING (not in GDD) a thrall's HP / damage multiplier, x the wave's growth (0..1)
		"life_s": 15.0,  # GDD §15.0 Necropathy "rises 15 s as a hostile Drowned Thrall"
		"rise_s": 1.0,  # TUNING (not in GDD) s the drowned body lies before it rises (its circle shown)
		"max_thralls": 4,  # TUNING (not in GDD) thralls per fight in waves 1-5 and 10
		"max_thralls_full": 6,  # TUNING (not in GDD) thralls per fight in waves 6-9
		"soul_back": 20.0,  # TUNING (not in GDD) Soul meter (0..UltimateData.SOUL_MAX) a slain thrall gives back (Necropathy: "its soul is Dread Rally charge")
		"tint": Color(0.6, 0.95, 0.88),  # TUNING (not in GDD) the drowned teal over the claimed body (view only)
	},
}

## Stage id -> row (CampaignData.STAGES keys).
const STAGES: Dictionary = {
	"harbour": {
		"name": "Gullhaven Harbour", "floor": "tiles/harbour_market",  # GDD §7.3 (Necropathy harbour; Gravewatch tile)
		"miniboss": "harbourmaster", "boss": "merrow",  # GDD §7.2 / Gravewatch CLAUDE.md Act XI row
		"table": {
			"frontline": [["eye_initiate", 3.0, 1], ["deep_kin", 1.5, 2]],  # TUNING (not in GDD)
			"skirmisher": [["eye_initiate", 1.0, 1]],  # TUNING (not in GDD)
			"ranged": [["netcaster", 1.0, 1]],  # TUNING (not in GDD)
			"caster": [["tide_caller", 1.0, 3]],  # TUNING (not in GDD)
			"support": [["eye_chanter", 1.0, 2]],  # TUNING (not in GDD)
		},
	},
	"archive": {
		"name": "the Hollow Archive", "floor": "tiles/archive_halls",  # GDD §7.3 (Necropathy archive; Gravewatch tile)
		"miniboss": "librarian", "boss": "archivist",  # GDD §7.2 / Gravewatch CLAUDE.md Act XI row
		"table": {
			"frontline": [["eye_initiate", 2.0, 1], ["gibbering_mass", 1.0, 3]],  # TUNING (not in GDD)
			"skirmisher": [["ink_wraith", 2.0, 1]],  # TUNING (not in GDD)
			"caster": [["eye_scribe", 1.2, 1]],  # TUNING (not in GDD)
			"support": [["spore_pilgrim", 1.0, 2], ["eye_chanter", 0.6, 4]],  # TUNING (not in GDD)
		},
	},
	"spire": {
		"name": "Ul-Thalos, the Risen Spire", "floor": "tiles/spire_steps",  # GDD §7.3 (Necropathy spire; Gravewatch tile)
		"miniboss": "grand_hierophant", "boss": "vhalneth",  # GDD §7.2 / Gravewatch CLAUDE.md Act XI row
		"table": {
			"frontline": [["eye_initiate", 2.0, 1], ["eye_spawn", 1.0, 2]],  # TUNING (not in GDD)
			"skirmisher": [["deep_kin", 1.5, 1]],  # TUNING (not in GDD)
			"caster": [["eye_hierophant", 1.0, 2]],  # TUNING (not in GDD)
			"support": [["eye_siren", 1.0, 3]],  # TUNING (not in GDD)
		},
	},
}

## Kind id -> row (UnitData / EnemyData keys; trait_args documented in the trait files).
const KINDS: Dictionary = {
	# Initiate of the Eye (Necropathy): a robed, hunched cultist in big crowds.
	"eye_initiate": {
		"name": "Initiate of the Eye", "sprite": "eye/eye_initiate", "role": "frontline", "rank": "fodder",
		"hp": 52.0, "damage": 5.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 70 / 5
		"range": 1.0, "speed": 50.0, "radius": 9.0, "mass": 1.0, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Chanter of the Eye (Necropathy): the squad leader that CLAIMS the dead around it; kill it first.
	"eye_chanter": {
		"name": "Chanter of the Eye", "sprite": "eye/eye_chanter", "role": "support", "rank": "elite",
		"hp": 110.0, "damage": 8.0, "interval": 1.4,  # TUNING (not in GDD) Gravewatch 320 / 7
		"range": 3.5, "speed": 44.0, "radius": 10.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/shadow_bolt", "shot_speed": 300.0,  # TUNING (not in GDD) a bolt from the eye staff
		"sound": "spear_cast", "claimer": true,  # GDD §5.2 a claimer
	},
	# The Drowned Thrall (the Claims rule spawns it; it wears the fallen undead's look, its row's sprite is the fallback).
	"eye_thrall": {
		"name": "Drowned Thrall", "sprite": "summons/drowned_thrall_ally", "role": "frontline", "rank": "fodder",
		"hp": 60.0, "damage": 7.0, "interval": 1.2,  # TUNING (not in GDD) x the rule's thrall_hp x the wave's growth
		"range": 1.0, "speed": 44.0, "radius": 10.0, "mass": 1.5, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Deep Kin (Necropathy): a bruiser of the deep; a telegraphed LEAP onto its target claws all there.
	"deep_kin": {
		"name": "Deep Kin", "sprite": "eye/deep_kin", "role": "frontline", "rank": "fodder",
		"hp": 70.0, "damage": 7.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 160 / 8
		"range": 1.0, "speed": 54.0, "radius": 11.0, "mass": 1.6, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "mark_strike",
		"trait_args": {"first_s": 2.5, "every_s": 8.0, "tele_s": 0.9, "pick": "target", "r_tiles": 1.0, "mult": 1.6,
			"status": "", "status_s": 0.0, "fx": "tide_splash"},  # TUNING (not in GDD) Gravewatch leap
	},
	# Tide Caller (Necropathy): raises a WATER LINE over the densest knot: it soaks (stuns) the undead there.
	"tide_caller": {
		"name": "Tide Caller", "sprite": "eye/tide_caller", "role": "caster", "rank": "fodder",
		"hp": 48.0, "damage": 6.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 130 / 6
		"range": 3.5, "speed": 44.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/frost_bolt", "shot_speed": 280.0, "splash": 0.7,  # TUNING (not in GDD) a gout of brine
		"sound": "mage_burst",
		"trait": "mark_strike",
		"trait_args": {"first_s": 4.0, "every_s": 10.0, "tele_s": 1.2, "pick": "densest", "r_tiles": 1.3, "mult": 1.0,
			"status": "stun", "status_s": 1.0, "fx": "tide_splash"},  # TUNING (not in GDD) Gravewatch water line, disable 1.5 s
	},
	# Netcaster (Necropathy): throws weighted nets: every hit slows (the net drags).
	"netcaster": {
		"name": "Netcaster", "sprite": "eye/netcaster", "role": "ranged", "rank": "fodder",
		"hp": 44.0, "damage": 6.0, "interval": 1.4,  # TUNING (not in GDD) Gravewatch 140 / 6
		"range": 3.5, "speed": 46.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/enemy_arrow", "shot_speed": 320.0,  # TUNING (not in GDD)
		"sound": "spear_cast",
		"hit_status": ["chill", 1.5, 0.6],  # TUNING (not in GDD) the net drags (Gravewatch: a netted tower is stunned)
	},
	# Scribe of the Unwritten (Necropathy): inks a curse on the densest knot (they deal less); a claimer.
	"eye_scribe": {
		"name": "Scribe of the Unwritten", "sprite": "eye/scribe", "role": "caster", "rank": "fodder",
		"hp": 46.0, "damage": 7.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 120 / 6
		"range": 3.5, "speed": 44.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/archive_page", "shot_speed": 260.0, "splash": 0.7,  # TUNING (not in GDD) a flying page
		"sound": "mage_burst", "claimer": true,  # TUNING (not in GDD) Gravewatch: the Scribe's curse makes claimers
		"trait": "mark_strike",
		"trait_args": {"first_s": 3.5, "every_s": 10.0, "tele_s": 1.0, "pick": "densest", "r_tiles": 1.3, "mult": 0.6,
			"status": "weaken", "status_s": 3.0, "fx": "drowned_tendrils"},  # TUNING (not in GDD)
	},
	# Ink Wraith (Necropathy): a flanker that dives through the ink straight at the back line.
	"ink_wraith": {
		"name": "Ink Wraith", "sprite": "eye/ink_wraith", "role": "skirmisher", "rank": "fodder",
		"hp": 42.0, "damage": 7.0, "interval": 0.9,  # TUNING (not in GDD) Gravewatch 110 / 7
		"range": 1.0, "speed": 82.0, "radius": 9.0, "mass": 0.5, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"ranged": 0.5, "caster": 0.5, "support": 0.4},  # TUNING (not in GDD) it surfaces among the back line
	},
	# Pilgrim of the Spore (Necropathy): its spores choke (every hit weakens) and it mends the cult.
	"spore_pilgrim": {
		"name": "Pilgrim of the Spore", "sprite": "eye/spore_pilgrim", "role": "support", "rank": "fodder",
		"hp": 56.0, "damage": 5.0, "interval": 1.5, "heal": 6.0,  # TUNING (not in GDD) Gravewatch 150 / 5; the spores mend the cult
		"range": 3.0, "speed": 40.0, "radius": 10.0, "mass": 0.8, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/priest_bolt", "shot_speed": 260.0,  # TUNING (not in GDD) a spore puff
		"sound": "priest_ward",
		"hit_status": ["weaken", 2.0, 0.6],  # TUNING (not in GDD) Gravewatch spore clouds choke the bodies
	},
	# Gibbering Mass (Necropathy): a tank that SPLITS when killed: two lesser masses, each into two of the least.
	"gibbering_mass": {
		"name": "Gibbering Mass", "sprite": "eye/gibbering_mass", "role": "frontline", "rank": "elite",
		"hp": 170.0, "damage": 11.0, "interval": 1.4,  # TUNING (not in GDD) Gravewatch 520 / 12
		"range": 1.0, "speed": 32.0, "radius": 14.0, "mass": 4.0, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "eye/split", "trait_args": {"kind": "gibbering_lesser", "n": 2, "gap_px": 16.0},  # GDD §7.3 Necropathy "splits when killed"
	},
	# The first split (same art, smaller).
	"gibbering_lesser": {
		"name": "Lesser Mass", "sprite": "eye/gibbering_lesser", "role": "frontline", "rank": "fodder",
		"hp": 60.0, "damage": 7.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 180 / 8
		"range": 1.0, "speed": 32.0, "radius": 11.0, "mass": 2.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "eye/split", "trait_args": {"kind": "gibbering_least", "n": 2, "gap_px": 12.0},  # TUNING (not in GDD)
	},
	# The last split.
	"gibbering_least": {
		"name": "Least Mass", "sprite": "eye/gibbering_least", "role": "frontline", "rank": "fodder",
		"hp": 22.0, "damage": 4.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 60 / 4
		"range": 1.0, "speed": 36.0, "radius": 8.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Siren of the Eye (Necropathy): her SONG turns an undead against its own for a short while.
	"eye_siren": {
		"name": "Siren of the Eye", "sprite": "eye/eye_siren", "role": "support", "rank": "elite",
		"hp": 105.0, "damage": 9.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 330 / 8
		"range": 3.5, "speed": 46.0, "radius": 11.0, "mass": 1.0, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/shadow_bolt", "shot_speed": 300.0,  # TUNING (not in GDD) a note of her song
		"sound": "spear_cast",
		"trait": "inferno/kiss", "trait_args": {"first_s": 4.0, "every_s": 13.0, "tele_s": 0.9, "charm_s": 2.5},  # TUNING (not in GDD) Gravewatch song (Act IX's Succubus numbers)
	},
	# Spawn of the Deep (Necropathy): tentacled and armoured; a tentacle grabs the deepest undead and drags it in.
	"eye_spawn": {
		"name": "Spawn of the Deep", "sprite": "eye/eye_spawn", "role": "frontline", "rank": "elite",
		"hp": 220.0, "damage": 15.0, "interval": 1.4,  # TUNING (not in GDD) Gravewatch 560 / 16
		"range": 1.2, "speed": 34.0, "radius": 14.0, "mass": 5.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "corsair/hook",
		"trait_args": {"first_s": 3.0, "every_s": 9.0, "flight_s": 0.6, "mult": 1.4, "stun_s": 1.0, "sprite": ""},  # TUNING (not in GDD) Gravewatch grab (a tentacle, no thrown object)
	},
	# Hierophant of the Eye (Necropathy): claims the dead like a Chanter; its gaze weakens the densest knot.
	"eye_hierophant": {
		"name": "Hierophant of the Eye", "sprite": "eye/eye_hierophant", "role": "caster", "rank": "elite",
		"hp": 130.0, "damage": 10.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 420 / 9
		"range": 3.5, "speed": 40.0, "radius": 11.0, "mass": 1.2, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/shadow_bolt", "shot_speed": 280.0, "splash": 0.8,  # TUNING (not in GDD)
		"sound": "mage_burst", "claimer": true,  # GDD §5.2 Gravewatch: claims like a Chanter
		"trait": "mark_strike",
		"trait_args": {"first_s": 3.0, "every_s": 9.0, "tele_s": 1.2, "pick": "densest", "r_tiles": 1.4, "mult": 1.4,
			"status": "weaken", "status_s": 2.5, "fx": "abyssal_burst"},  # TUNING (not in GDD)
	},
	# ---------------------------------------------------------------- minibosses (wave 5)
	# Gullhaven's (Necropathy HarbourmasterKit): a hulking Deep Kin with a chained anchor: the hurl and the sweep.
	"harbourmaster": {
		"name": "The Harbourmaster", "sprite": "eye/harbourmaster", "role": "frontline", "rank": "miniboss",
		"hp": 700.0, "damage": 15.0, "interval": 1.5,  # TUNING (not in GDD)
		"range": 1.4, "speed": 26.0, "radius": 24.0, "mass": 11.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit", "claimer": true,  # TUNING (not in GDD) the harbour's dead are his
		"kit": "harbourmaster",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["hurl", 1], ["sweep", 1]],  # TUNING (not in GDD) Gravewatch gap 6 s, alternating
			"hurl_len_tiles": 9.0, "hurl_w_px": 20.0, "hurl_tele_s": 0.9, "hurl_mult": 1.6, "hurl_stun_s": 1.2,  # TUNING (not in GDD) Gravewatch hurl_range 240, windup 0.9
			"sweep_r_tiles": 2.4, "sweep_tele_s": 1.0, "sweep_mult": 1.8,  # TUNING (not in GDD) Gravewatch sweep_radius 80, windup 1.0
		},
	},
	# The Archive's (Necropathy LibrarianKit): a floating eye wrapped in tendrils: the Index beam and the tendril lash.
	"librarian": {
		"name": "The Librarian", "sprite": "eye/librarian", "role": "caster", "rank": "miniboss",
		"hp": 620.0, "damage": 13.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 3.0, "speed": 30.0, "radius": 22.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/shadow_bolt", "shot_speed": 300.0, "splash": 0.9,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"kit": "librarian",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["index", 1], ["lash", 1]],  # TUNING (not in GDD) Gravewatch gap 6 s
			"beam_len_tiles": 10.0, "beam_w_px": 40.0, "beam_tele_s": 1.2, "beam_mult": 1.5, "beam_weaken_s": 3.0,  # TUNING (not in GDD) Gravewatch beam_len 300, beam_w 46, windup 1.2
			"lash_r_tiles": 2.6, "lash_tele_s": 0.9, "lash_mult": 1.6, "lash_stun_s": 0.6,  # TUNING (not in GDD) Gravewatch lash_radius 84
		},
	},
	# The Spire's (Gravewatch eye_grand_hierophant): his Ascension calls Spawns of the Deep out of the sea; he claims far.
	"grand_hierophant": {
		"name": "The Grand Hierophant", "sprite": "eye/grand_hierophant", "role": "caster", "rank": "miniboss",
		"hp": 640.0, "damage": 13.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 3.0, "speed": 28.0, "radius": 22.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/shadow_bolt", "shot_speed": 300.0, "splash": 0.9,  # TUNING (not in GDD)
		"sound": "mage_burst", "claimer": true, "tint": Color(0.95, 0.85, 1.0),  # GDD §5.2; Gravewatch biolume sheen
		"kit": "grand_hierophant",
		"kit_args": {
			"first_s": 4.0, "cooldown_s": 6.0, "attacks": [["ascension", 1], ["gaze", 1]],  # TUNING (not in GDD) Gravewatch first 5 s, retry 12 s
			"asc_tele_s": 1.5, "asc_squad": [["eye_spawn", 2]], "asc_gap_px": 36.0, "asc_max": 4,  # TUNING (not in GDD) Gravewatch calls 2, call_gap 36
			"gaze_r_tiles": 1.6, "gaze_tele_s": 1.2, "gaze_mult": 1.4, "gaze_n": 2, "gaze_weaken_s": 3.0,  # TUNING (not in GDD)
		},
	},
	# ---------------------------------------------------------------- bosses (wave 10)
	# Abbot Silas Merrow, Voice of the Deep (Necropathy BossMerrow): Brine Wave, Limb Lash, Whirl, the Change.
	"merrow": {
		"name": "Abbot Merrow, Voice of the Deep", "sprite": "bosses/merrow", "role": "caster", "rank": "boss",
		"hp": 1100.0, "damage": 15.0, "interval": 1.3,  # TUNING (not in GDD) Part Three's first boss
		"range": 2.5, "speed": 30.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/frost_bolt", "shot_speed": 300.0, "splash": 0.9,  # TUNING (not in GDD) a gout of brine
		"sound": "mage_burst", "claimer": true,  # GDD §5.2 his flock claims; so does he
		"kit": "merrow",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Necropathy change_hp 0.5 -> phase 3)
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["brine_wave", 1], ["lash", 1], ["whirl", 2]],  # GDD §7.2 (Necropathy's Brine Wave, Limb Lash, Whirl)
			"wave_n": 2, "wave_r_tiles": 1.6, "wave_tele_s": 1.2, "wave_mult": 1.4, "wave_stun_s": 1.0,  # TUNING (not in GDD) Gravewatch wave_count 2, delay 1.2, radius 50
			"lash_n": 2, "lash_len_tiles": 7.0, "lash_w_px": 18.0, "lash_tele_s": 0.7, "lash_mult": 1.8,  # TUNING (not in GDD) Gravewatch lash_targets 2, windup 0.7
			"whirl_r_tiles": 3.0, "whirl_tele_s": 1.0, "whirl_mult": 1.6, "whirl_stun_s": 0.8,  # TUNING (not in GDD) Gravewatch whirl_radius 100, windup 1.0
			"change_kind": "merrow_changed", "change_mult": 1.3,  # TUNING (not in GDD) Gravewatch change_speed 1.5: phase 3, the Change
		},
	},
	# Merrow after the Change (phase 3; court/werewolf transform(); HP / damage unused).
	"merrow_changed": {
		"name": "Abbot Merrow, Voice of the Deep", "sprite": "bosses/merrow_changed", "role": "frontline", "rank": "boss",
		"hp": 1100.0, "damage": 15.0, "interval": 1.0,  # TUNING (not in GDD) hp / damage unused (the kit keeps his, x change_mult)
		"range": 1.4, "speed": 46.0, "radius": 24.0, "mass": 11.0, "armour": 0.3,  # TUNING (not in GDD) Gravewatch change_speed 1.5
		"attack": "melee", "sound": "enemy_hit", "claimer": true,
	},
	# The Archivist, Keeper of the Unwritten (Necropathy BossArchivist): Recitation, Footnotes, Erasure.
	"archivist": {
		"name": "The Archivist", "sprite": "bosses/archivist", "role": "caster", "rank": "boss",
		"hp": 1050.0, "damage": 15.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 3.0, "speed": 30.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/archive_page", "shot_speed": 280.0, "splash": 0.9,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"kit": "archivist",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch phase_hp [0.66, 0.33])
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.75],  # TUNING (not in GDD) Gravewatch recite_every_p3 6.5 / 10
			"attacks": [["recite", 1], ["footnotes", 1], ["erasure", 2]],  # GDD §7.2 (Necropathy's Recitation, Footnotes, Erasure)
			"pages": [3, 3, 5], "page_r_tiles": 1.1, "page_tele_s": 1.1, "page_mult": 1.3, "page_weaken_s": 2.5,  # TUNING (not in GDD) Gravewatch pages 3, pages_p3 5
			"foot_n": 2, "foot_kind": "archivist_copy", "foot_life_s": 8.0, "foot_gap_px": 40.0, "foot_tele_s": 0.9,  # TUNING (not in GDD) Gravewatch foot_time 8, foot_gap 40
			"erase_r_tiles": 2.4, "erase_half_deg": 50.0, "erase_tele_s": 1.0, "erase_mult": 1.8, "erase_stun_s": 1.0,  # TUNING (not in GDD) Gravewatch erase_range 220, erase_time 4 s
		},
	},
	# One of the Archivist's FOOTNOTES: a paler copy that walks beside her, strikes softly and fades.
	"archivist_copy": {
		"name": "A Footnote", "sprite": "bosses/archivist", "role": "frontline", "rank": "elite",
		"hp": 120.0, "damage": 6.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch: a copy that takes no damage; here a soft decoy
		"range": 1.2, "speed": 34.0, "radius": 20.0, "mass": 6.0, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"tint": Color(0.75, 0.8, 1.0, 0.7),  # TUNING (not in GDD) Gravewatch: a paler, see-through copy
	},
	# Vhal'Neth, the Dreaming Mother (Necropathy BossVhalneth): she never walks. Dreaming while her arms stand
	# (wounded only x dream_mult), Stirring (her Gaze, the Call), Waking (the roar, her risen face).
	"vhalneth": {
		"name": "Vhal'Neth, the Dreaming Mother", "sprite": "bosses/vhalneth", "role": "caster", "rank": "boss",
		"hp": 850.0, "damage": 11.0, "interval": 1.3,  # TUNING (not in GDD) the act's last boss (DECISIONS A11-4: was 1150 HP, 16 damage)
		"range": 4.0, "speed": 0.0, "radius": 22.0, "mass": 12.0, "armour": 0.3,  # GDD §7.3 Necropathy "she never walks"; DECISIONS A11-4 body 30 -> 22 (a wall the undead could not get round)
		"attack": "blast", "shot": "projectiles/shadow_bolt", "shot_speed": 300.0, "splash": 0.7,  # TUNING (not in GDD) DECISIONS A11-4 (was 1.0)
		"sound": "mage_burst",  # DECISIONS A11-4: no claimer (her cult claims for her; the finale snowballed)
		"kit": "vhalneth",
		"sigil": "crushing_depths",  # TUNING (not in GDD) her first clear drops the Spawn of the Deep's evolution sigil (DECISIONS A11-2)
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch stir_hp 0.7, wake_hp 0.35)
			"first_s": 3.0, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["arms", 1], ["gaze", 1], ["call", 2], ["roar", 3]],  # GDD §7.2 (Necropathy's arms, Gaze, the Call, the Waking roar)
			"arm_kind": "vhalneth_arm", "arm_n": 2, "arm_max": 3, "arm_gap_px": 70.0, "arm_tele_s": 1.2,  # TUNING (not in GDD) Gravewatch arms 3, regrow 2: here 2, +1 a phase (max 3), regrown once all are cut
			"dream_mult": 0.85,  # TUNING (not in GDD) Gravewatch wound 0.3; DECISIONS A11-4 (was 0.5): damage she takes while an arm stands
			"gaze_r_tiles": 1.8, "gaze_tele_s": 1.2, "gaze_mult": 1.2, "gaze_weaken_s": 4.0,  # TUNING (not in GDD) Gravewatch gaze_radius 120, gaze_mult 0.6, gaze_time 6
			"call_squad": [["eye_initiate", 3]], "call_tele_s": 1.2, "call_gap_px": 30.0,  # TUNING (not in GDD) Gravewatch call 6 + 1; DECISIONS A11-4 (was 3 + a Spawn)
			"roar_r_tiles": 4.5, "roar_tele_s": 1.3, "roar_mult": 1.2, "roar_stun_s": 1.4,  # TUNING (not in GDD) Gravewatch roar_radius 220, roar_stun 1.6
			"wake_kind": "vhalneth_waking", "wake_mult": 1.3,  # TUNING (not in GDD) phase 3: the Waking
		},
	},
	# Vhal'Neth Waking (phase 3; court/werewolf transform(); HP / damage unused).
	"vhalneth_waking": {
		"name": "Vhal'Neth, the Dreaming Mother", "sprite": "bosses/vhalneth_waking", "role": "caster", "rank": "boss",
		"hp": 850.0, "damage": 11.0, "interval": 1.1,  # TUNING (not in GDD) hp / damage unused (the kit keeps hers, x wake_mult)
		"range": 4.0, "speed": 0.0, "radius": 24.0, "mass": 12.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/shadow_bolt", "shot_speed": 320.0, "splash": 0.9,  # TUNING (not in GDD) DECISIONS A11-4 (was 1.2)
		"sound": "mage_burst",
	},
	# An Arm of Vhal'Neth (Necropathy ArmKit): it stands where it rose and SLAMS a telegraphed lane toward the undead.
	"vhalneth_arm": {
		"name": "Arm of Vhal'Neth", "sprite": "eye/vhalneth_arm", "role": "frontline", "rank": "elite",
		"hp": 150.0, "damage": 9.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 1500 (her eighth); DECISIONS A11-4 HP 240 -> 150, damage 12 -> 9
		"range": 1.6, "speed": 0.0, "radius": 18.0, "mass": 20.0, "armour": 0.1,  # TUNING (not in GDD) it never walks
		"attack": "melee", "sound": "enemy_hit",
		"kit": "vhalneth_arm",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 10.0, "attacks": [["lane", 1]],  # TUNING (not in GDD) Gravewatch first 4, every 10
			"lane_n": 2, "lane_step_px": 44.0, "lane_r_tiles": 1.1, "lane_tele_s": 1.4, "lane_mult": 1.3, "lane_stun_s": 0.5,  # TUNING (not in GDD) Gravewatch circles 3, step 44, radius 34, delay 1.4; DECISIONS A11-4 circles 3 -> 2, lane_mult 1.6 -> 1.3, stun 0.8 -> 0.5
		},
	},
}
