## Act XV, the Turning Year (GDD §7.3; Necropathy's Turning Year, the campaign's
## finale; Gravewatch's scripts/data/acts/wild_act_data.gd): the world itself
## rising to take its dead back. Growth (Thornlings, Dryads, Treants, the
## Corpse-Bloom), the Wild Hunt (hounds, riders, the Great Stag), the fae (Fae
## Knights, Winter Fae, Will-o'-Wisps, the Masque's courtiers) and the spirits
## (the Spore Mother). Merged by CampaignData.ACT_FILES: ACT (the act row),
## STAGES (its three stages, CampaignData.STAGES keys) and KINDS (its enemy
## kinds, UnitData / EnemyData keys). Sprites are Necropathy's wild/ art (copied
## from Gravewatch; moss, bark, blossom pink, gold leaves and frost white). Kind
## ids carry a "wild_" prefix (unique across the acts). Relative stats only: HP
## and damage are E_0 values on Act I's scale. Data only, no logic.
##
## Traits of this act (trait_args documented in each trait file):
##   corsair/lunge     — reused by the Fae Knight: a short blink through the line.
##   shogunate/cavalry — reused by the Great Stag: the antler charge (BossKit.charge).
##   host/herald       — reused by the Rider (hounds) and the Corpse-Bloom (Thornling buds): a call.
##   mark_strike       — reused by the Spore Mother: a spore cloud that weakens.
##   hit_status        — the Treant's blows root (status "rooted"), the Winter Fae's bolts chill.
## Kits (scripts/enemies/bosses/): huntsman, winter_prince, gardener, stag_king,
## summer_queen, green_mother (the Last Claim). The act rule: rules/turning_year.gd.
extends RefCounted

## The act row (CampaignData.ACTS keys, plus rule_id / rule_args).
const ACT: Dictionary = {
	"id": "wild", "name": "the Turning Year", "numeral": "XV",  # GDD §7.3 (Necropathy's Act XV, the finale)
	"stages": ["greenwood", "fae_court", "world_tree"],  # GDD §7.3 (Necropathy's Act XV stages)
	"rule": "The Turning Year: the seasons turn in the fight; Spring roots, Summer hastes, Autumn sprouts, Winter chills",  # GDD §5.2 (open row; DECISIONS A15-1)
	"rule_kinds": ["wild_dryad", "wild_corpse_bloom", "wild_treant"],  # TUNING (not in GDD) the growth weighs more in waves 6-9
	"rule_id": "turning_year",  # DECISIONS A15-1
	"rule_args": {
		"first_s": 0.5,  # TUNING (not in GDD) s before the fight's first season is named
		"turn_s": 10.0,  # TUNING (not in GDD) s per season (waves 1-5 and 10); x 1 / stage "season" speed
		"turn_full_s": 7.0,  # TUNING (not in GDD) s per season in waves 6-9 ("the act's rule at full strength", GDD §7.1)
		"refresh_ticks": 10,  # TUNING (not in GDD) ticks between two re-applications of a season's status (0.5 s)
		"hold_s": 0.7,  # TUNING (not in GDD) s each re-application lasts (a little over refresh_ticks)
		# Spring: a thicket roots an undead (status "rooted": no walking) until an ally stands by it long enough to cut it free.
		"thicket_every_s": 3.0,  # TUNING (not in GDD) s between two thickets in Spring
		"thickets": 1, "thickets_full": 2,  # TUNING (not in GDD) thickets each time (waves 1-5 and 10 / waves 6-9)
		"thicket_max_s": 6.0,  # TUNING (not in GDD) s a thicket holds at most (it withers)
		"free_r_tiles": 1.6,  # TUNING (not in GDD) tiles from the rooted body (centre to centre) an ally must stand to cut it
		"free_s": 1.5,  # TUNING (not in GDD) s of an ally's work to cut a thicket (two allies cut twice as fast)
		# Summer: every enemy is hasted (status "rally" at this power, CombatResolver lerps it).
		"summer_power": 0.6, "summer_power_full": 0.9,  # TUNING (not in GDD) 0..1 of rally (attack x0.85, move x1.3)
		# Autumn: every sprout_every-th fodder / elite enemy to fall rises as an Autumn Sprout where it fell.
		"sprout_every": 3, "sprout_every_full": 2,  # TUNING (not in GDD) kills per sprout
		"sprout_kind": "wild_sprout",  # TUNING (not in GDD)
		"sprout_s": 1.0,  # TUNING (not in GDD) s the sprout shows before it rises
		# Winter: every undead is chilled (status "chill" at this power).
		"winter_power": 0.55, "winter_power_full": 0.8,  # TUNING (not in GDD) 0..1 of chill (move x0.6, attack x1.35)
		# The look (fx events, drawn by the view only).
		"season_names": ["Spring", "Summer", "Autumn", "Winter"],  # TUNING (not in GDD) banner names
		"season_lines": ["thickets root the dead", "the Wild runs faster", "the fallen sprout again", "the cold slows the dead"],  # TUNING (not in GDD) banner lines (Gravewatch RULE "rules")
		"season_fx": ["wild_bury", "holy_impact", "wild_leaves", "wild_snowfall"],  # TUNING (not in GDD) effects/ strip of each season's burst and drift
		"fx_size": 150.0,  # TUNING (not in GDD) px of a season burst / drift piece (Gravewatch ambient_d)
		"drift_s": 1.5,  # TUNING (not in GDD) s between two drift pieces in Autumn / Winter
	},
}

## Stage id -> row (CampaignData.STAGES keys; "season": the Turning Year's stage
## overrides, read only by rules/turning_year.gd: "hold" = a season index the
## stage keeps all fight (-1 / absent = none), "speed" = turn speed x).
const STAGES: Dictionary = {
	"greenwood": {
		"name": "the Greenwood", "floor": "tiles/greenwood_glade",  # GDD §7.3 (Necropathy greenwood; Gravewatch tile)
		"miniboss": "wild_huntsman", "boss": "wild_stag_king",  # GDD §7.2 / Gravewatch CLAUDE.md Act XV row
		"season": {"hold": -1, "speed": 1.0},  # TUNING (not in GDD) the year turns at its own pace
		"table": {
			"frontline": [["wild_fae_knight", 3.0, 1], ["wild_great_stag", 1.0, 3]],  # TUNING (not in GDD) Necropathy's Greenwood: knights, then the stags
			"skirmisher": [["wild_thornling", 3.0, 1], ["wild_hunt_hound", 2.5, 1], ["wild_wild_rider", 1.0, 4]],  # TUNING (not in GDD) the Wild Hunt
			"support": [["wild_dryad", 1.0, 2]],  # TUNING (not in GDD)
		},
	},
	"fae_court": {
		"name": "the Fae Court", "floor": "tiles/fae_court_revel",  # GDD §7.3 (Necropathy fae_court; Gravewatch tile)
		"miniboss": "wild_winter_prince", "boss": "wild_summer_queen",  # GDD §7.2 / Gravewatch CLAUDE.md Act XV row
		"season": {"hold": 1, "speed": 1.0},  # TUNING (not in GDD) Necropathy / Gravewatch: the endless summer (the Winter Prince brings his winter)
		"table": {
			"frontline": [["wild_masked_courtier", 2.5, 1], ["wild_fae_knight", 2.0, 1]],  # TUNING (not in GDD) the revel
			"skirmisher": [["wild_will_o_wisp", 2.0, 1]],  # TUNING (not in GDD)
			"caster": [["wild_winter_fae", 1.0, 2]],  # TUNING (not in GDD)
			"support": [["wild_dryad", 1.0, 1], ["wild_corpse_bloom", 0.8, 3]],  # TUNING (not in GDD)
		},
	},
	"world_tree": {
		"name": "the World-Tree", "floor": "tiles/world_tree_roots",  # GDD §7.3 (Necropathy world_tree; Gravewatch tile)
		"miniboss": "wild_gardener", "boss": "wild_green_mother",  # GDD §7.2 / Gravewatch CLAUDE.md Act XV row
		"season": {"hold": -1, "speed": 2.0},  # TUNING (not in GDD) the owner's brief (Gravewatch per 2): the year turns twice as fast
		"table": {
			"frontline": [["wild_fae_knight", 2.0, 1], ["wild_treant", 1.0, 2]],  # TUNING (not in GDD) the roots of the tree
			"skirmisher": [["wild_thornling", 3.0, 1], ["wild_great_stag", 1.0, 3]],  # TUNING (not in GDD)
			"caster": [["wild_spore_mother", 1.0, 2]],  # TUNING (not in GDD)
			"support": [["wild_corpse_bloom", 1.0, 1]],  # TUNING (not in GDD)
		},
	},
}

## Kind id -> row (UnitData / EnemyData keys; trait_args / kit_args documented in the trait and kit files).
const KINDS: Dictionary = {
	# Growth (Necropathy "Thornling | Fodder swarm"): twig creatures in swarms.
	"wild_thornling": {
		"name": "Thornling", "sprite": "wild/thornling", "role": "skirmisher", "rank": "fodder",
		"hp": 30.0, "damage": 4.0, "interval": 0.9,  # TUNING (not in GDD) Gravewatch 36 / 4
		"range": 1.0, "speed": 68.0, "radius": 8.0, "mass": 0.4, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Autumn's sprout (the act rule): a fallen foe rises once as a weak, gold-leaved Thornling.
	"wild_sprout": {
		"name": "Autumn Sprout", "sprite": "wild/thornling", "role": "skirmisher", "rank": "fodder",
		"hp": 24.0, "damage": 3.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 34 / 3
		"range": 1.0, "speed": 60.0, "radius": 8.0, "mass": 0.4, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"tint": Color(1.0, 0.75, 0.4),  # TUNING (not in GDD) gold autumn leaves (view only)
	},
	# The Hunt (Necropathy "Hound of the Wild Hunt"): spectral hounds, fast and light.
	"wild_hunt_hound": {
		"name": "Hound of the Hunt", "sprite": "wild/hunt_hound", "role": "skirmisher", "rank": "fodder",
		"hp": 48.0, "damage": 6.0, "interval": 0.8,  # TUNING (not in GDD) Gravewatch 70 / 6
		"range": 1.0, "speed": 80.0, "radius": 9.0, "mass": 0.7, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# The fae (Necropathy FaeKnightKit "short blinks through the ring"): leaf-plate and a thorn sword.
	"wild_fae_knight": {
		"name": "Fae Knight", "sprite": "wild/fae_knight", "role": "frontline", "rank": "fodder",
		"hp": 78.0, "damage": 7.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 125 / 8
		"range": 1.0, "speed": 48.0, "radius": 11.0, "mass": 1.6, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "corsair/lunge",
		"trait_args": {"first_s": 3.0, "every_s": 8.0, "reach_tiles": 4.0, "charge_tele_s": 0.6, "charge_s": 0.3,
			"charge_len_tiles": 3.0, "charge_w_px": 4.0, "charge_mult": 1.8, "charge_stun_s": 0.0},  # TUNING (not in GDD) Gravewatch blink every 10 s, damage x2
	},
	# Growth (Necropathy "heals the Wild"): a tree spirit in a leaf gown whose song heals the Wild round her.
	"wild_dryad": {
		"name": "Dryad", "sprite": "wild/dryad", "role": "support", "rank": "elite",
		"hp": 100.0, "damage": 4.0, "interval": 2.0,  # TUNING (not in GDD) Gravewatch heal every 2.4 s
		"heal": 12.0,  # TUNING (not in GDD) as the Choir Angel
		"range": 3.0, "speed": 42.0, "radius": 11.0, "mass": 0.9, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/radiant_bolt", "shot_speed": 280.0,  # TUNING (not in GDD)
		"sound": "priest_ward",
	},
	# Growth (Necropathy TreantKit "roots the summon it hits"): a walking oak; its blows root.
	"wild_treant": {
		"name": "Treant", "sprite": "wild/treant", "role": "frontline", "rank": "elite",
		"hp": 240.0, "damage": 13.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 860 / 18: the act's wall
		"range": 1.3, "speed": 30.0, "radius": 16.0, "mass": 6.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"hit_status": ["rooted", 1.2, 1.0],  # TUNING (not in GDD) Gravewatch root 1.6 s every 3rd blow; here every blow, shorter
	},
	# Growth (Necropathy CorpseBloomKit): a huge flower on bones that buds Thornlings as it creeps.
	"wild_corpse_bloom": {
		"name": "Corpse-Bloom", "sprite": "wild/corpse_bloom", "role": "support", "rank": "elite",
		"hp": 170.0, "damage": 6.0, "interval": 1.4,  # TUNING (not in GDD) Gravewatch 560 / 8
		"range": 1.2, "speed": 26.0, "radius": 15.0, "mass": 4.0, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "host/herald",
		"trait_args": {"first_s": 3.5, "every_s": 9.0, "calls": 2, "tele_s": 0.8, "squad": [["wild_thornling", 3]], "gap_px": 18.0},  # TUNING (not in GDD) Gravewatch three buds of 3 Thornlings
	},
	# The fae (Necropathy "frost bolts that chill"): a frost-lace gown and frost wings.
	"wild_winter_fae": {
		"name": "Winter Fae", "sprite": "wild/winter_fae", "role": "caster", "rank": "elite",
		"hp": 90.0, "damage": 7.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 280 / 6
		"range": 3.5, "speed": 44.0, "radius": 11.0, "mass": 0.9, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/frost_bolt", "shot_speed": 300.0,  # TUNING (not in GDD)
		"hit_status": ["chill", 1.5, 0.7],  # TUNING (not in GDD) Gravewatch freezes a tower 1.4 s; here a chill
		"sound": "mage_burst",
	},
	# The Hunt (Necropathy GreatStagKit): a huge stag with moss antlers; the antler charge carries it through the lines.
	"wild_great_stag": {
		"name": "Great Stag", "sprite": "wild/great_stag", "role": "frontline", "rank": "elite",
		"hp": 190.0, "damage": 12.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 660 / 16
		"range": 1.2, "speed": 46.0, "radius": 15.0, "mass": 4.5, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/cavalry",
		"trait_args": {"first_s": 4.0, "every_s": 10.0, "charge_tele_s": 0.9, "charge_s": 0.7, "charge_len_tiles": 7.0,
			"charge_w_px": 6.0, "charge_mult": 1.6, "charge_stun_s": 0.4},  # TUNING (not in GDD) Gravewatch every 10 s, windup 0.9
	},
	# The Hunt (Necropathy WildRiderKit, "two hounds"): a spectral horseman; his horn calls hounds behind him.
	"wild_wild_rider": {
		"name": "Rider of the Wild Hunt", "sprite": "wild/wild_rider", "role": "skirmisher", "rank": "elite",
		"hp": 160.0, "damage": 11.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 540 / 14
		"range": 1.2, "speed": 56.0, "radius": 14.0, "mass": 3.5, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "host/herald",
		"trait_args": {"first_s": 3.0, "every_s": 10.0, "calls": 2, "tele_s": 0.7, "squad": [["wild_hunt_hound", 2]], "gap_px": 20.0},  # TUNING (not in GDD) Gravewatch two calls of two hounds
	},
	# Spirits (Necropathy "Will-o'-Wisp"): a drifting cold light that pecks from a little way off.
	"wild_will_o_wisp": {
		"name": "Will-o'-Wisp", "sprite": "wild/will_o_wisp", "role": "skirmisher", "rank": "fodder",
		"hp": 40.0, "damage": 5.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 95 / 4
		"range": 2.0, "speed": 58.0, "radius": 9.0, "mass": 0.4, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/radiant_bolt", "shot_speed": 260.0,  # TUNING (not in GDD)
		"sound": "enemy_hit",
	},
	# Spirits (Necropathy SporeMotherKit): a mushroom matron; her spore clouds weaken the dead.
	"wild_spore_mother": {
		"name": "Spore Mother", "sprite": "wild/spore_mother", "role": "caster", "rank": "elite",
		"hp": 120.0, "damage": 7.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 400 / 8
		"range": 3.0, "speed": 38.0, "radius": 12.0, "mass": 1.2, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/radiant_bolt", "shot_speed": 260.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"trait": "mark_strike",
		"trait_args": {"first_s": 3.0, "every_s": 8.0, "tele_s": 0.8, "pick": "densest", "r_tiles": 1.6, "mult": 1.2,
			"status": "weaken", "status_s": 4.0, "fx": "spore_cloud"},  # TUNING (not in GDD) Gravewatch radius 95 px, weaken 0.7 for 4 s
	},
	# The Masque's courtiers: a gown of roses and a thorn rapier, each wearing the Summer Queen's face.
	"wild_masked_courtier": {
		"name": "Masked Courtier", "sprite": "wild/masked_courtier", "role": "frontline", "rank": "fodder",
		"hp": 80.0, "damage": 7.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 190 / 9
		"range": 1.0, "speed": 44.0, "radius": 11.0, "mass": 1.4, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# ---------------------------------------------------------------- minibosses (wave 5)
	# The Greenwood's (Necropathy HuntsmanKit): his horn shakes the dead near him and calls the pack.
	"wild_huntsman": {
		"name": "The Huntsman of the Wild Hunt", "sprite": "wild/huntsman", "role": "frontline", "rank": "miniboss",
		"hp": 640.0, "damage": 14.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.3, "speed": 34.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "huntsman",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["horn", 1], ["pack", 1]],  # TUNING (not in GDD) Gravewatch every 8 s, 6 calls
			"horn_r_tiles": 2.6, "horn_tele_s": 1.0, "horn_mult": 1.4, "horn_stun_s": 1.0,  # TUNING (not in GDD) Gravewatch radius 120 px, stun 1.4 s
			"pack": [["wild_hunt_hound", 3]], "pack_tele_s": 0.9, "pack_gap_px": 22.0,  # TUNING (not in GDD)
		},
	},
	# The Fae Court's (Necropathy WinterPrinceKit, "a minute of winter"): his arrival brings winter to the endless summer.
	"wild_winter_prince": {
		"name": "The Winter Prince", "sprite": "wild/winter_prince", "role": "frontline", "rank": "miniboss",
		"hp": 600.0, "damage": 14.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.3, "speed": 32.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "winter_prince",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.5, "attacks": [["winter", 1], ["breath", 1]],  # TUNING (not in GDD)
			"winter_s": 20.0,  # TUNING (not in GDD) s of Winter he forces on the Turning Year (Gravewatch a minute; a fight is shorter)
			"breath_r_tiles": 3.5, "breath_half_deg": 40.0, "breath_tele_s": 1.0, "breath_mult": 1.5, "breath_freeze_s": 1.2,  # TUNING (not in GDD) Gravewatch radius 120 px, freeze 1.6 s
		},
	},
	# The World-Tree's (Necropathy GardenerOfRootsKit): his roots seize the dead round him and the seeds he plants sprout.
	"wild_gardener": {
		"name": "The Gardener of Roots", "sprite": "wild/gardener_of_roots", "role": "frontline", "rank": "miniboss",
		"hp": 660.0, "damage": 15.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 1.3, "speed": 28.0, "radius": 24.0, "mass": 10.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "gardener",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["roots", 1], ["seeds", 1]],  # TUNING (not in GDD) Gravewatch every 11 s
			"roots_n": 2, "roots_r_tiles": 1.5, "roots_tele_s": 1.2, "roots_mult": 1.3, "roots_s": 2.0,  # TUNING (not in GDD) Gravewatch radius 100 px, root 1.4 s
			"seeds": [["wild_thornling", 2], ["wild_treant", 1]], "seeds_tele_s": 1.0, "seeds_gap_px": 26.0,  # TUNING (not in GDD)
		},
	},
	# ---------------------------------------------------------------- bosses (wave 10)
	# The Stag King (Necropathy BossStagKing): the Hunt calls riders and hounds; from two thirds the Rut
	# carries him through the lines; from a third the Antler Crown roots the dead round him in thorns.
	"wild_stag_king": {
		"name": "The Stag King", "sprite": "wild/stag_king", "role": "frontline", "rank": "boss",
		"hp": 1000.0, "damage": 16.0, "interval": 1.2,  # TUNING (not in GDD) above Seraiel (950): Part Three
		"range": 1.4, "speed": 34.0, "radius": 24.0, "mass": 11.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"sigil": "blood_scent",  # TUNING (not in GDD) the Hunt's sigil
		"kit": "stag_king",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.75],  # TUNING (not in GDD)
			"attacks": [["hunt", 1], ["rut", 2], ["crown", 3]],  # GDD §7.2 (Necropathy's Hunt, Rut and Antler Crown)
			"hunt": [["wild_hunt_hound", 3], ["wild_wild_rider", 1]], "hunt_tele_s": 1.0, "hunt_gap_px": 24.0,  # TUNING (not in GDD) Gravewatch hunt 3 hounds + a rider
			"charge_tele_s": 1.0, "charge_s": 0.8, "charge_len_tiles": 10.0, "charge_w_px": 10.0, "charge_mult": 2.2, "charge_stun_s": 0.6,  # TUNING (not in GDD) Gravewatch rut_damage 50, speed x2.4
			"crown_r_tiles": 3.0, "crown_tele_s": 1.2, "crown_mult": 1.6, "crown_root_s": 2.0,  # TUNING (not in GDD) Gravewatch crown_radius 150 px, choke 2 s
		},
	},
	# The Summer Queen (Necropathy BossSummerQueen): petals weaken the dead round her targets; at two
	# thirds and one third the Masque hides her among courtiers wearing her face (she takes little damage
	# while it holds); her summer hastes her court.
	"wild_summer_queen": {
		"name": "The Summer Queen", "sprite": "wild/summer_queen", "role": "caster", "rank": "boss",
		"hp": 980.0, "damage": 14.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 3.5, "speed": 24.0, "radius": 22.0, "mass": 10.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 300.0, "splash": 0.8,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"sigil": "mournsong",  # TUNING (not in GDD) the Court's song
		"kit": "summer_queen",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["petals", 1], ["revel", 1], ["masque", 2]],  # GDD §7.2 (Necropathy's petals and the Masque; the Bargain left out, as in Gravewatch)
			"petals": [2, 3, 3], "petal_r_tiles": 1.5, "petal_tele_s": 1.1, "petal_mult": 1.4, "petal_weaken_s": 4.0,  # TUNING (not in GDD) Gravewatch radius 140 px, x0.7 for 4 s
			"revel_r_tiles": 5.0, "revel_s": 4.0,  # TUNING (not in GDD) her court hasted (status rally) within this radius
			"masks": [0, 3, 4], "mask_tele_s": 1.0, "mask_gap_px": 30.0,  # TUNING (not in GDD) Gravewatch masks 4, p3 5
			"masque_s": 6.0, "masque_mult": 0.35,  # TUNING (not in GDD) s the Masque hides her / damage she takes meanwhile
		},
	},
	# The Green Mother (Necropathy BossGreenMother), the campaign's last boss: the Turning casts a season
	# burst; the Burial holds the dead in the earth; from a third of her HP the Last Claim borrows the
	# other acts' rules, one after another, taking half damage while each holds.
	"wild_green_mother": {
		"name": "The Green Mother", "sprite": "wild/green_mother", "role": "caster", "rank": "boss",
		"hp": 1150.0, "damage": 16.0, "interval": 1.4,  # TUNING (not in GDD) the campaign's last and hardest boss (the Voice 1050; 1250 lost two seeds of three at k 1, BALANCE Act XV)
		"range": 3.0, "speed": 16.0, "radius": 30.0, "mass": 14.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 280.0, "splash": 1.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"sigil": "heartwood",  # DECISIONS A15-3: the World-Root Warden's sigil drops from the boss that opens the Ossuary Oak
		"kit": "green_mother",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.85],  # TUNING (not in GDD)
			"attacks": [["turning", 1], ["burial", 1], ["call", 2]],  # GDD §7.2 (Necropathy's Turning, Burial and her call)
			"turn_r_tiles": 3.2, "turn_tele_s": 1.2, "turn_mult": 1.5, "turn_status_s": 3.0, "turn_hold_s": 8.0,  # TUNING (not in GDD) a burst of the season she turns to; s that season is held
			"turn_statuses": ["rooted", "weaken", "stagger", "chill"],  # TUNING (not in GDD) the burst's status by the season turned to (Spring..Winter)
			"burials": [1, 2, 3], "burial_r_tiles": 1.4, "burial_tele_s": 1.2, "burial_mult": 1.6, "burial_s": 2.5,  # TUNING (not in GDD) Gravewatch burial_radius 130 px, 3 s
			"call": [["wild_treant", 1], ["wild_thornling", 3]], "call_tele_s": 1.0, "call_gap_px": 26.0,  # TUNING (not in GDD) Gravewatch call
			"claims": ["court", "shogunate", "norse", "pantheon", "inferno", "host"],  # DECISIONS A15-2 the acts whose rules she borrows (shuffled once by sim.rng)
			"claim_first_s": 0.5, "claim_s": 7.0, "claim_gap_s": 1.5,  # TUNING (not in GDD) Necropathy 8 s a slot; s before the first, s each holds, s between two
			"claim_mult": 0.5,  # Necropathy LastClaim: half damage while a slot holds
		},
	},
}
