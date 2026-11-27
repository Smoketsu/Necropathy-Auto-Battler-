## Act IX, the Inferno (GDD §7.3; Necropathy's Act VI "inferno", Gravewatch's
## scripts/data/acts/inferno_act_data.gd): hell comes to collect the souls the
## necromancer raised: the damned in chains, imps and hellhounds, cultists who
## tear portals open, succubi whose kiss turns the dead. Merged by
## CampaignData.ACT_FILES: ACT (the act row), STAGES (its three stages,
## CampaignData.STAGES keys) and KINDS (its enemy kinds, UnitData / EnemyData
## keys). Sprites are Necropathy's inferno/ and bosses/ art (copied from
## Gravewatch). Relative stats only: HP and damage are E_0 values on Act I's
## scale. Data only, no logic.
##
## Traits of this act (trait_args documented in the trait files):
##   inferno/burn      — burning bites: every blow sets its target alight (a bleed).
##   inferno/cultist   — the Pit Cultist tears a small portal open once (a squad).
##   inferno/kiss      — a succubus's kiss charms her target for a few seconds.
##   mark_strike       — the Lilim Witch's pit curse, the Fallen Angel's dive.
##   shogunate/smash   — the Hell Knight's sweep and the Demon Brute's slam.
## Kits (scripts/enemies/bosses/): gatekeeper, twin, seraph_general, moloch, lilith, morning_star.
extends RefCounted

## The act row (CampaignData.ACTS keys, plus rule_id / rule_args).
const ACT: Dictionary = {
	"id": "inferno", "name": "the Inferno", "numeral": "IX",  # GDD §7.3
	"stages": ["burning_gate", "silk_palace", "pandemonium"],  # GDD §7.3 (Necropathy's Act VI stages)
	"rule": "Temptation: hell's kiss turns your strongest undead for a few seconds",  # GDD §5.2 open row; DECISIONS A9-1
	"rule_kinds": ["lilim_witch", "fallen_angel"],  # TUNING (not in GDD) the witches and the fallen weigh more in waves 6-9 (not the succubus: the rule already kisses, DECISIONS A9-4)
	"rule_id": "temptation",  # DECISIONS A9-1
	"rule_args": {
		"first_s": 5.0,  # TUNING (not in GDD) s to the first kiss
		"every_s": 10.0,  # TUNING (not in GDD) s between kisses (Necropathy kiss every 10 s)
		"tele_s": 1.0,  # TUNING (not in GDD) s the kiss flies (its line is shown)
		"charm_s": 4.0,  # TUNING (not in GDD) s an undead fights for hell (Necropathy charm 6 s)
		"charms": 1,  # TUNING (not in GDD) undead per kiss in waves 1-5 and 10
		"charms_full": 2,  # TUNING (not in GDD) undead per kiss in waves 6-9 (GDD §7.1 the rule at full strength)
	},
}

## Stage id -> row (CampaignData.STAGES keys).
const STAGES: Dictionary = {
	"burning_gate": {
		"name": "the Burning Gate", "floor": "tiles/burning_gate_ash_plain",  # GDD §7.3 (Necropathy burning_gate; Gravewatch tile)
		"miniboss": "gatekeeper", "boss": "moloch",  # GDD §7.2 / Gravewatch CLAUDE.md Act IX row
		"table": {
			"frontline": [["damned", 3.0, 1], ["hell_knight", 1.2, 3]],  # TUNING (not in GDD)
			"skirmisher": [["hell_imp", 2.0, 1], ["lava_hound", 1.5, 2]],  # TUNING (not in GDD)
			"caster": [["pit_cultist", 1.0, 2]],  # TUNING (not in GDD)
		},
	},
	"silk_palace": {
		"name": "the Palace of Silk and Ash", "floor": "tiles/silk_palace_ballroom",  # GDD §7.3 (Necropathy silk_palace; Gravewatch tile)
		"miniboss": "twin_naamah", "boss": "lilith",  # GDD §7.2 / Gravewatch CLAUDE.md Act IX row
		"table": {
			"frontline": [["damned", 2.0, 1], ["demon_brute", 0.8, 4]],  # TUNING (not in GDD)
			"skirmisher": [["hell_imp", 1.5, 1]],  # TUNING (not in GDD)
			"support": [["inferno_succubus", 1.0, 2]],  # TUNING (not in GDD) DECISIONS A9-4 (was 1.5 from wave 1)
			"caster": [["lilim_witch", 1.2, 2]],  # TUNING (not in GDD)
		},
	},
	"pandemonium": {
		"name": "Pandemonium", "floor": "tiles/pandemonium_iron",  # GDD §7.3 (Necropathy pandemonium; Gravewatch tile)
		"miniboss": "seraph_general", "boss": "morning_star",  # GDD §7.2 / Gravewatch CLAUDE.md Act IX row
		"table": {
			"frontline": [["hell_knight", 2.0, 1], ["demon_brute", 1.0, 2]],  # TUNING (not in GDD)
			"skirmisher": [["lava_hound", 1.5, 1], ["fallen_angel", 1.2, 2], ["hell_imp", 1.0, 1]],  # TUNING (not in GDD)
			"caster": [["pit_cultist", 1.0, 3]],  # TUNING (not in GDD)
		},
	},
}

## Kind id -> row (UnitData / EnemyData keys; trait_args documented in the trait files).
const KINDS: Dictionary = {
	# The Damned (Necropathy): chained wailing souls dragged to the Pit.
	"damned": {
		"name": "The Damned", "sprite": "inferno/damned", "role": "frontline", "rank": "fodder",
		"hp": 50.0, "damage": 5.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 90 / 6
		"range": 1.0, "speed": 46.0, "radius": 10.0, "mass": 1.0, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Imp (Necropathy): fast winged imps with pitchforks that set what they stab alight.
	"hell_imp": {
		"name": "Imp", "sprite": "inferno/imp", "role": "skirmisher", "rank": "fodder",
		"hp": 32.0, "damage": 5.0, "interval": 0.9,  # TUNING (not in GDD) Gravewatch 64 / 3
		"range": 1.0, "speed": 80.0, "radius": 8.0, "mass": 0.5, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"ranged": 0.3, "caster": 0.3},  # TUNING (not in GDD) they fly at the back line
		"trait": "inferno/burn", "trait_args": {"burn_mult": 0.3, "burn_s": 2.0},  # TUNING (not in GDD)
	},
	# Hellhound (Necropathy "Hellhound"): lava hounds in packs, burning bites.
	"lava_hound": {
		"name": "Hellhound", "sprite": "inferno/lava_hound", "role": "skirmisher", "rank": "fodder",
		"hp": 45.0, "damage": 6.0, "interval": 0.8,  # TUNING (not in GDD) Gravewatch 100 / 7
		"range": 1.0, "speed": 76.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "inferno/burn", "trait_args": {"burn_mult": 0.4, "burn_s": 2.5},  # TUNING (not in GDD) Necropathy "a short fire trail"
	},
	# Hell Knight (Necropathy): ember armour and a burning greatsword; every third blow a sweep.
	"hell_knight": {
		"name": "Hell Knight", "sprite": "inferno/hell_knight", "role": "frontline", "rank": "elite",
		"hp": 140.0, "damage": 13.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 220 / 13
		"range": 1.2, "speed": 42.0, "radius": 12.0, "mass": 2.5, "armour": 0.25,  # TUNING (not in GDD) Necropathy "ember armour"
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/smash", "trait_args": {"every": 3, "r_tiles": 1.3, "tele_s": 0.6, "mult": 1.7, "stun_s": 0.3},  # TUNING (not in GDD) Necropathy sweep_every 7 s, windup 0.6
	},
	# Pit Cultist (Necropathy): a living man who chants and tears a portal open where he stands.
	"pit_cultist": {
		"name": "Pit Cultist", "sprite": "inferno/pit_cultist", "role": "caster", "rank": "fodder",
		"hp": 40.0, "damage": 7.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 150 / 5
		"range": 3.0, "speed": 40.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 300.0, "splash": 0.8,  # TUNING (not in GDD) hellfire
		"sound": "mage_burst",
		"trait": "inferno/cultist", "trait_args": {"chant_s": 6.0, "tele_s": 1.0, "squad": [["damned", 2], ["hell_imp", 1]], "gap_px": 28.0},  # TUNING (not in GDD) Gravewatch chant_after 6 s, squad 3 + 1
	},
	# Succubus (Necropathy): her kiss turns an undead against its own (Temptation's bearer).
	"inferno_succubus": {
		"name": "Succubus", "sprite": "inferno/succubus", "role": "support", "rank": "elite",
		"hp": 100.0, "damage": 9.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 330 / 8
		"range": 3.5, "speed": 54.0, "radius": 11.0, "mass": 1.0, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/shadow_bolt", "shot_speed": 320.0,  # TUNING (not in GDD) a kiss bolt
		"sound": "spear_cast",
		"trait": "inferno/kiss", "trait_args": {"first_s": 3.0, "every_s": 12.0, "tele_s": 0.8, "charm_s": 2.5},  # TUNING (not in GDD) Gravewatch kiss every 9 s, 5 s; DECISIONS A9-4 (was 10 s, 3 s)
	},
	# Lilim Witch (Necropathy): curses a pit open under the densest undead knot.
	"lilim_witch": {
		"name": "Lilim Witch", "sprite": "inferno/lilim_witch", "role": "caster", "rank": "elite",
		"hp": 95.0, "damage": 9.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 340 / 7
		"range": 3.5, "speed": 40.0, "radius": 11.0, "mass": 1.0, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 300.0, "splash": 1.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"trait": "mark_strike",
		"trait_args": {"first_s": 3.0, "every_s": 9.0, "tele_s": 1.2, "pick": "densest", "r_tiles": 1.4, "mult": 1.6,
			"status": "weaken", "status_s": 2.5, "fx": "corpse_explosion"},  # TUNING (not in GDD) Gravewatch pit every 10 s, telegraph 1.2
	},
	# Demon Brute (Necropathy): four arms, thick hide; every third blow a slam that stuns.
	"demon_brute": {
		"name": "Demon Brute", "sprite": "inferno/demon_brute", "role": "frontline", "rank": "elite",
		"hp": 260.0, "damage": 19.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 820 / 22
		"range": 1.2, "speed": 30.0, "radius": 17.0, "mass": 6.0, "armour": 0.35,  # TUNING (not in GDD) Necropathy "flat armour"
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/smash", "trait_args": {"every": 3, "r_tiles": 1.5, "tele_s": 0.7, "mult": 1.7, "stun_s": 0.8},  # TUNING (not in GDD) Gravewatch slam_every 3, radius 46 px
	},
	# Fallen Angel (Necropathy): dives from above with a burning spear onto the deepest undead.
	"fallen_angel": {
		"name": "Fallen Angel", "sprite": "inferno/fallen_angel", "role": "skirmisher", "rank": "elite",
		"hp": 120.0, "damage": 12.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 340 / 9
		"range": 1.0, "speed": 62.0, "radius": 11.0, "mass": 1.2, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.4, "support": 0.4},  # TUNING (not in GDD)
		"trait": "mark_strike",
		"trait_args": {"first_s": 3.0, "every_s": 10.0, "tele_s": 1.2, "pick": "deepest", "r_tiles": 1.3, "mult": 1.8,
			"status": "", "status_s": 0.0, "fx": "seraph_dive"},  # TUNING (not in GDD) Gravewatch dive every 12 s, delay 1.4
	},
	# Agrat, the younger twin (no chest: her sister is the miniboss): her kisses fall between Naamah's.
	"twin_agrat": {
		"name": "Agrat, the Younger Twin", "sprite": "inferno/twin_agrat", "role": "skirmisher", "rank": "elite",
		"hp": 260.0, "damage": 11.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 1200 / 18 (her sister's third)
		"range": 1.0, "speed": 46.0, "radius": 15.0, "mass": 5.0, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "inferno/kiss", "trait_args": {"first_s": 4.5, "every_s": 9.0, "tele_s": 0.8, "charm_s": 3.0},  # TUNING (not in GDD) Gravewatch first 7.5, every 9
	},
	# ---------------------------------------------------------------- minibosses (wave 5)
	# The Burning Gate's (Necropathy gatekeeper): a chained giant; chains that bind, a coffle of the damned.
	"gatekeeper": {
		"name": "The Gatekeeper", "sprite": "inferno/gatekeeper", "role": "frontline", "rank": "miniboss",
		"hp": 680.0, "damage": 15.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 1.4, "speed": 28.0, "radius": 24.0, "mass": 11.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "gatekeeper",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["chains", 1], ["coffle", 1]],  # TUNING (not in GDD) Gravewatch chain every 9 s, coffle 11 s
			"chain_len_tiles": 9.0, "chain_w_px": 14.0, "chain_tele_s": 1.0, "chain_mult": 1.3, "chain_stun_s": 1.2,  # TUNING (not in GDD) Gravewatch chain_disable 2.5 s
			"coffle": 3, "coffle_kind": "damned", "coffle_max": 5, "coffle_tele_s": 1.0, "coffle_gap_px": 28.0,  # TUNING (not in GDD) Gravewatch coffle_count 3
		},
	},
	# The Palace's (Necropathy twin_naamah): Naamah, the elder of the Twin Succubi; she rages when her sister falls.
	"twin_naamah": {
		"name": "Naamah, the Elder Twin", "sprite": "inferno/twin_naamah", "role": "skirmisher", "rank": "miniboss",
		"hp": 560.0, "damage": 13.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 46.0, "radius": 16.0, "mass": 6.0, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "twin",
		"kit_args": {
			"first_s": 2.0, "cooldown_s": 5.0, "attacks": [["sister", 1], ["kiss", 1]],  # TUNING (not in GDD) Gravewatch kiss every 9 s
			"sister_kind": "twin_agrat", "sister_tele_s": 0.8, "sister_gap_px": 40.0,  # GDD §7.2 "the Twin Succubi"
			"kiss_tele_s": 0.8, "kiss_charm_s": 3.5,  # TUNING (not in GDD) Gravewatch time 4 s
		},
	},
	# Pandemonium's (Necropathy seraph_general): the Judgment Cleave and the Wings of Ruin.
	"seraph_general": {
		"name": "The Fallen Seraph General", "sprite": "inferno/seraph_general", "role": "frontline", "rank": "miniboss",
		"hp": 640.0, "damage": 15.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 1.3, "speed": 40.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "seraph_general",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.0, "attacks": [["cleave", 1], ["feathers", 1]],  # TUNING (not in GDD) Gravewatch cleave every 7 s, feathers 8 s
			"cleave_r_tiles": 2.4, "cleave_half_deg": 55.0, "cleave_tele_s": 0.9, "cleave_mult": 2.0,  # TUNING (not in GDD) Gravewatch cleave_windup 0.8
			"feathers": 3, "feather_r_tiles": 1.2, "feather_tele_s": 1.2, "feather_mult": 1.4, "bleed_mult": 0.3, "bleed_s": 3.0,  # TUNING (not in GDD) Gravewatch feathers 3
		},
	},
	# ---------------------------------------------------------------- bosses (wave 10)
	# Moloch, the Furnace King (Necropathy): swallows a body (it comes back burning, his), fire waves, cracks.
	"moloch": {
		"name": "Moloch, the Furnace King", "sprite": "bosses/moloch", "role": "frontline", "rank": "boss",
		"hp": 1050.0, "damage": 16.0, "interval": 1.5,  # TUNING (not in GDD)
		"range": 1.3, "speed": 30.0, "radius": 24.0, "mass": 12.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "moloch",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["swallow", 1], ["fire_waves", 1], ["cracks", 2]],  # GDD §7.2 (Necropathy's swallow, fire waves, cracks)
			"swallow_tele_s": 0.7, "swallow_mult": 2.0, "swallow_charm_s": 4.0,  # TUNING (not in GDD) Necropathy "as his for 6 s"
			"fire_waves": 3, "wave_gap_px": 44.0, "wave_r_tiles": 1.2, "wave_tele_s": 1.3, "wave_mult": 1.6,  # TUNING (not in GDD) Gravewatch wave_pits 3, gap 70
			"cracks": [2, 2, 3], "crack_r_tiles": 1.3, "crack_tele_s": 1.5, "crack_mult": 1.8, "crack_stun_s": 0.8,  # TUNING (not in GDD) Gravewatch crack_count 2, delay 1.5
			"furnace_mult": 1.3,  # TUNING (not in GDD) phase 3
		},
	},
	# Lilith, Queen of the Night (Necropathy): charm waves, the kiss of ruin, a brood, her demon form.
	"lilith": {
		"name": "Lilith, Queen of the Night", "sprite": "bosses/lilith", "role": "caster", "rank": "boss",
		"hp": 880.0, "damage": 13.0, "interval": 1.2,  # TUNING (not in GDD) DECISIONS A9-4 (was 1000)
		"range": 3.0, "speed": 38.0, "radius": 18.0, "mass": 8.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/shadow_bolt", "shot_speed": 320.0, "splash": 1.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"kit": "lilith",
		"sigil": "sweet_surrender",  # TUNING (not in GDD) her first clear drops the Succubus's evolution sigil (DECISIONS A9-3)
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch demon_hp 0.35)
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["charm_wave", 1], ["kiss", 1], ["brood", 2]],  # GDD §7.2 (Necropathy's charm waves, the kiss, demon children)
			"wave_r_tiles": 1.8, "wave_tele_s": 1.3, "wave_charm_s": 3.0, "wave_max": 1,  # TUNING (not in GDD) Gravewatch wave_time 4 s; DECISIONS A9-4 (was 2)
			"kiss_tele_s": 0.7, "kiss_mult": 2.0, "kiss_weaken_s": 4.0,  # TUNING (not in GDD) Gravewatch kiss_time 6 s
			"brood": 3, "brood_kind": "hell_imp", "brood_tele_s": 0.9, "brood_gap_px": 26.0,  # TUNING (not in GDD) Gravewatch brood_count 3
			"form_kind": "lilith_demon", "form_mult": 1.3,  # TUNING (not in GDD)
		},
	},
	# Lilith's true demon form (phase 3; court/werewolf transform(); HP / damage unused).
	"lilith_demon": {
		"name": "Lilith, Queen of the Night", "sprite": "bosses/lilith_demon", "role": "frontline", "rank": "boss",
		"hp": 1000.0, "damage": 13.0, "interval": 1.0,  # TUNING (not in GDD) hp / damage unused (the kit keeps hers, x form_mult)
		"range": 1.3, "speed": 48.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD) Gravewatch demon_haste 1.25
		"attack": "melee", "sound": "enemy_hit",
	},
	# The Morning Star (Necropathy): the Angel (beams, the burning sword), then the Beast.
	"morning_star": {
		"name": "The Morning Star", "sprite": "bosses/morning_star", "role": "frontline", "rank": "boss",
		"hp": 1100.0, "damage": 16.0, "interval": 1.2,  # TUNING (not in GDD) the act finale
		"range": 1.3, "speed": 36.0, "radius": 20.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "morning_star",
		"sigil": "crown_of_horns",  # TUNING (not in GDD) his first clear drops the Archfiend's evolution sigil (DECISIONS A9-3)
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch beast_hp 0.5)
			"first_s": 2.5, "cooldown_s": 4.8, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["beam", 1], ["sword", 1], ["portal", 2], ["slam", 3]],  # GDD §7.2 (Necropathy's beams, sword, portals, the Beast's slams)
			"beam_len_tiles": 10.0, "beam_w_px": 30.0, "beam_tele_s": 1.2, "beam_mult": 2.2, "beam_weaken_s": 3.0,  # TUNING (not in GDD)
			"sword_r_tiles": 2.6, "sword_half_deg": 45.0, "sword_tele_s": 0.9, "sword_mult": 2.0,  # TUNING (not in GDD)
			"portal_squad": [["hell_knight", 2], ["hell_imp", 2]], "portal_tele_s": 1.0, "portal_gap_px": 32.0,  # TUNING (not in GDD) Gravewatch portal_squad
			"form_kind": "morning_star_beast", "form_mult": 1.3,  # TUNING (not in GDD)
			"slam_r_tiles": 2.6, "slam_tele_s": 1.1, "slam_mult": 2.2, "slam_stun_s": 0.8,  # TUNING (not in GDD) Gravewatch slam_damage 90
		},
	},
	# The Beast (phase 3): the throne-skull form (court/werewolf transform(); HP / damage unused).
	"morning_star_beast": {
		"name": "The Morning Star", "sprite": "bosses/morning_star_beast", "role": "frontline", "rank": "boss",
		"hp": 1100.0, "damage": 16.0, "interval": 1.3,  # TUNING (not in GDD) hp / damage unused (the kit keeps his, x form_mult)
		"range": 1.4, "speed": 30.0, "radius": 28.0, "mass": 14.0, "armour": 0.35,  # TUNING (not in GDD) Gravewatch beast_speed 0.8
		"attack": "melee", "sound": "enemy_hit",
	},
}
