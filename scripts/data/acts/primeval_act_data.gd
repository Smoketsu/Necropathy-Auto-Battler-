## Act XIV, the Age of Titans (GDD §7.3; Necropathy's Act XIV "primeval",
## Gravewatch's scripts/data/acts/primeval_act_data.gd): a world before the dead,
## where great beasts rule: raptor packs, armoured horned and club-tailed
## giants, crocodiles in the bogs, pterosaurs overhead, and the herds that
## stampede through it all. Merged by CampaignData.ACT_FILES: ACT (the act row),
## STAGES (its three stages, CampaignData.STAGES keys, each with a "herd" row
## for the act rule) and KINDS (its enemy kinds, UnitData / EnemyData keys).
## Sprites are Gravewatch's primeval/ art. Relative stats only: HP and damage
## are E_0 values on Act I's scale (the wave curve grows them). Data only.
##
## Traits of this act (trait_args documented in the trait files):
##   primeval/pack     — the Razorclaw hits harder for every packmate near it.
##   primeval/nest     — Ironjaw's nest hatches Scuttlers until it is broken.
##   corsair/lunge     — the Bog Croc's lunge bite out of the water.
##   shogunate/cavalry — the Horncharger's charge.
##   shogunate/smash   — the Tyrant's and the Clubtail's crushing blows.
##   mark_strike       — the Stormwing's gust.
##   aura              — the Razorclaw Alpha's hunting cry ("rally").
## Kits (scripts/enemies/bosses/): ironjaw, mother_clubtail, thunderwing, scarmaw,
## ironbrow, gravejaw.
extends RefCounted

## The act row (CampaignData.ACTS keys, plus rule_id / rule_args).
const ACT: Dictionary = {
	"id": "primeval", "name": "the Age of Titans", "numeral": "XIV",  # GDD §7.3
	"stages": ["fern_basin", "great_plain", "last_day"],  # GDD §7.3 (Necropathy's Act XIV stages)
	"rule": "Stampedes: herds cross the field and trample both armies; a hurt herd turns back",  # GDD §5.2 open row; DECISIONS A14-1
	"rule_kinds": ["prim_horncharger", "prim_duckbill"],  # TUNING (not in GDD) the herd beasts weigh more in waves 6-9
	"rule_id": "stampedes",  # DECISIONS A14-1
	"rule_args": {
		"first_s": 6.0,  # TUNING (not in GDD) s to the first stampede
		"every_s": 12.0,  # TUNING (not in GDD) s between stampedes in waves 1-5 and 10
		"every_full_s": 9.0,  # TUNING (not in GDD) s between stampedes in waves 6-9 (GDD §7.1 the rule at full strength)
		"tele_s": 1.6,  # TUNING (not in GDD) s the lane shows (Gravewatch: trails marked 4 s ahead)
		"herds": 1,  # TUNING (not in GDD) herds per stampede in waves 1-5 and 10
		"herds_full": 2,  # TUNING (not in GDD) herds per stampede in waves 6-9
		"lane_w_px": 44.0,  # TUNING (not in GDD) about one grid column (48 px)
		"speed_px": 280.0,  # TUNING (not in GDD) px/s: the arena's 840 px in 3 s
		"hp_frac": 0.12,  # TUNING (not in GDD) of each trampled unit's own max HP (Wrath strikes 0.15)
		"boss_mult": 0.25,  # TUNING (not in GDD) the titans shrug it off
		"stun_s": 0.6,  # TUNING (not in GDD) knocked down
		"herd_hp": 50.0,  # TUNING (not in GDD) E_0 hurt the herd takes before it turns back (x the wave's enemy growth)
		"blow_mult": 1.0,  # TUNING (not in GDD) each trampled undead strikes it once with its damage
	},
}

## Stage id -> row (CampaignData.STAGES keys; "herd" = the act rule's herd: shown text and the beasts' unit sprite).
const STAGES: Dictionary = {
	"fern_basin": {
		"name": "the Fern Basin", "floor": "tiles/fern_basin_fern_floor",  # GDD §7.3 (Necropathy fern_basin; Gravewatch tile)
		"miniboss": "prim_ironjaw", "boss": "prim_scarmaw",  # GDD §7.2 / Gravewatch CLAUDE.md Act XIV row
		"herd": {"name": "Stampede", "sprite": "primeval/longneck"},  # TUNING (not in GDD) longnecks in the ferns
		"table": {
			"frontline": [["prim_bog_croc", 2.0, 1], ["prim_tyrant", 0.7, 4]],  # TUNING (not in GDD)
			"skirmisher": [["prim_scuttler", 2.5, 1], ["prim_razorclaw", 2.0, 1]],  # TUNING (not in GDD)
			"caster": [["prim_frill_spitter", 1.2, 2]],  # TUNING (not in GDD)
			"support": [["prim_razorclaw_alpha", 0.8, 3]],  # TUNING (not in GDD)
		},
	},
	"great_plain": {
		"name": "the Great Plain", "floor": "tiles/great_plain_dust_flats",  # GDD §7.3 (Necropathy great_plain; Gravewatch tile)
		"miniboss": "prim_mother_clubtail", "boss": "prim_ironbrow",  # GDD §7.2 / Gravewatch CLAUDE.md Act XIV row
		"herd": {"name": "Stampede", "sprite": "primeval/duckbill"},  # TUNING (not in GDD) the duckbill herds of the plain
		"table": {
			"frontline": [["prim_duckbill", 2.0, 1], ["prim_horncharger", 1.2, 2], ["prim_clubtail", 0.9, 3]],  # TUNING (not in GDD)
			"skirmisher": [["prim_scuttler", 2.0, 1], ["prim_razorclaw", 1.5, 1]],  # TUNING (not in GDD)
			"caster": [["prim_frill_spitter", 1.2, 2]],  # TUNING (not in GDD)
		},
	},
	"last_day": {
		"name": "the Last Day", "floor": "tiles/last_day_scorched_plain",  # GDD §7.3 (Necropathy last_day; Gravewatch tile)
		"miniboss": "prim_thunderwing", "boss": "prim_gravejaw",  # GDD §7.2 / Gravewatch CLAUDE.md Act XIV row
		"herd": {"name": "Stampede", "sprite": "primeval/horncharger"},  # TUNING (not in GDD) the hornchargers flee the falling sky
		"table": {
			"frontline": [["prim_horncharger", 1.5, 1], ["prim_tyrant", 1.0, 2]],  # TUNING (not in GDD)
			"skirmisher": [["prim_razorclaw", 2.0, 1], ["prim_skyraider", 2.0, 1], ["prim_stormwing", 0.9, 3]],  # TUNING (not in GDD)
			"caster": [["prim_frill_spitter", 1.2, 1]],  # TUNING (not in GDD)
		},
	},
}

## Kind id -> row (UnitData / EnemyData keys; trait_args documented in the trait files).
const KINDS: Dictionary = {
	# Scuttler (Necropathy): small fast scavengers in swarms.
	"prim_scuttler": {
		"name": "Scuttler", "sprite": "primeval/scuttler", "role": "skirmisher", "rank": "fodder",
		"hp": 26.0, "damage": 4.0, "interval": 0.8,  # TUNING (not in GDD) Gravewatch 34 / 3
		"range": 1.0, "speed": 84.0, "radius": 7.0, "mass": 0.4, "armour": 0.0,  # TUNING (not in GDD) Gravewatch speed 74
		"attack": "melee", "sound": "enemy_hit",
	},
	# Razorclaw (Necropathy "Pack Instinct"): raptors that hunt as one.
	"prim_razorclaw": {
		"name": "Razorclaw", "sprite": "primeval/razorclaw", "role": "skirmisher", "rank": "fodder",
		"hp": 50.0, "damage": 6.0, "interval": 0.9,  # TUNING (not in GDD) Gravewatch 110 / 8
		"range": 1.0, "speed": 70.0, "radius": 11.0, "mass": 0.9, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.3, "support": 0.3},  # TUNING (not in GDD) they flank for the soft ones
		"trait": "primeval/pack", "trait_args": {"r_tiles": 2.5, "per_mate": 0.15, "max_mates": 3, "every_ticks": 10},  # TUNING (not in GDD) Necropathy Pack Instinct
	},
	# Razorclaw Alpha (Gravewatch banner_aura): her hunting cry drives the pack on.
	"prim_razorclaw_alpha": {
		"name": "Razorclaw Alpha", "sprite": "primeval/razorclaw_alpha", "role": "support", "rank": "elite",
		"hp": 150.0, "damage": 12.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 480 / 12
		"range": 1.0, "speed": 64.0, "radius": 13.0, "mass": 1.5, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "aura", "trait_args": {"status": "rally", "radius_tiles": 3.5, "every_ticks": 5, "seconds": 0.6},  # TUNING (not in GDD) Gravewatch radius 110 px, speed x1.3
	},
	# Frill-Spitter (Necropathy): spits blinding venom from behind the herd.
	"prim_frill_spitter": {
		"name": "Frill-Spitter", "sprite": "primeval/frill_spitter", "role": "caster", "rank": "fodder",
		"hp": 45.0, "damage": 7.0, "interval": 1.6,  # TUNING (not in GDD) Gravewatch 105 / 12
		"range": 3.5, "speed": 50.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD) Gravewatch range 200 px
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 260.0, "splash": 0.7,  # TUNING (not in GDD) an arcing gob of venom
		"sound": "mage_burst",
		"hit_status": ["weaken", 1.5, 1.0],  # TUNING (not in GDD) venom in the eyes
	},
	# Bog Croc (Necropathy BogCrocKit): it lurks low, then lunges and bites.
	"prim_bog_croc": {
		"name": "Bog Croc", "sprite": "primeval/bog_croc", "role": "frontline", "rank": "fodder",
		"hp": 80.0, "damage": 8.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 250 / 10, armour 2
		"range": 1.0, "speed": 46.0, "radius": 12.0, "mass": 1.8, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "corsair/lunge",
		"trait_args": {"first_s": 2.5, "every_s": 9.0, "reach_tiles": 3.0, "charge_tele_s": 0.6, "charge_s": 0.3,
			"charge_len_tiles": 2.5, "charge_w_px": 6.0, "charge_mult": 1.6, "charge_stun_s": 0.3},  # TUNING (not in GDD) Gravewatch lunge 60 px
	},
	# Duckbill (Necropathy herd beast): a big, placid herd animal that pushes and tramples.
	"prim_duckbill": {
		"name": "Duckbill", "sprite": "primeval/duckbill", "role": "frontline", "rank": "fodder",
		"hp": 95.0, "damage": 5.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 300 HP (a herd beast: soaks, barely bites)
		"range": 1.0, "speed": 48.0, "radius": 15.0, "mass": 3.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Skyraider (Necropathy): a pterosaur that dives for the back line.
	"prim_skyraider": {
		"name": "Skyraider", "sprite": "primeval/skyraider", "role": "skirmisher", "rank": "fodder",
		"hp": 42.0, "damage": 6.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 95 / 4, a flier
		"range": 1.0, "speed": 76.0, "radius": 10.0, "mass": 0.6, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.5, "ranged": 0.5, "support": 0.4},  # TUNING (not in GDD) it flies over the front
	},
	# Tyrant (Necropathy TyrantKit): a tyrant lizard; every third bite crushes and stuns.
	"prim_tyrant": {
		"name": "Tyrant", "sprite": "primeval/tyrant", "role": "frontline", "rank": "elite",
		"hp": 270.0, "damage": 19.0, "interval": 1.5,  # TUNING (not in GDD) Gravewatch 950 / 26, armour 4
		"range": 1.3, "speed": 32.0, "radius": 18.0, "mass": 6.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/smash", "trait_args": {"every": 3, "r_tiles": 1.4, "tele_s": 0.7, "mult": 1.8, "stun_s": 0.8},  # TUNING (not in GDD) Gravewatch roar_stun 1.6
	},
	# Horncharger (Necropathy HornchargerKit): a horned giant that charges through the line.
	"prim_horncharger": {
		"name": "Horncharger", "sprite": "primeval/horncharger", "role": "frontline", "rank": "elite",
		"hp": 180.0, "damage": 14.0, "interval": 1.3,  # TUNING (not in GDD) Gravewatch 540 / 16, armour 3
		"range": 1.2, "speed": 40.0, "radius": 16.0, "mass": 5.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/cavalry",
		"trait_args": {"first_s": 3.0, "every_s": 10.0, "charge_tele_s": 0.8, "charge_s": 0.5, "charge_len_tiles": 6.0,
			"charge_w_px": 8.0, "charge_mult": 1.6, "charge_stun_s": 0.6},  # TUNING (not in GDD) Gravewatch every 12 s, windup 0.8, speed x2.4
	},
	# Clubtail (Necropathy ClubtailKit: flat armour 5): an armoured giant whose club tail sweeps.
	"prim_clubtail": {
		"name": "Clubtail", "sprite": "primeval/clubtail", "role": "frontline", "rank": "elite",
		"hp": 200.0, "damage": 13.0, "interval": 1.4,  # TUNING (not in GDD) Gravewatch 600 / 14, armour 6
		"range": 1.2, "speed": 30.0, "radius": 16.0, "mass": 6.0, "armour": 0.4,  # TUNING (not in GDD) the heaviest armour of the act
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/smash", "trait_args": {"every": 3, "r_tiles": 1.6, "tele_s": 0.8, "mult": 1.5, "stun_s": 0.5},  # TUNING (not in GDD) Gravewatch sweep reach 70 px
	},
	# Stormwing (Necropathy StormwingKit): a pterosaur whose wing gust knocks the ring flat.
	"prim_stormwing": {
		"name": "Stormwing", "sprite": "primeval/stormwing", "role": "skirmisher", "rank": "elite",
		"hp": 140.0, "damage": 11.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 420 / 10, a flier
		"range": 1.0, "speed": 58.0, "radius": 14.0, "mass": 1.5, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.3, "ranged": 0.3},  # TUNING (not in GDD)
		"trait": "mark_strike",
		"trait_args": {"first_s": 3.0, "every_s": 10.0, "tele_s": 1.0, "pick": "densest", "r_tiles": 1.6, "mult": 1.2,
			"status": "stun", "status_s": 0.6, "fx": "frost_nova"},  # TUNING (not in GDD) Gravewatch gust radius 110 px, windup 1.0
	},
	# Primeval Nest (Gravewatch primeval/nest; Ironjaw's): hatches Scuttlers until it is broken.
	"prim_nest": {
		"name": "Primeval Nest", "sprite": "primeval/primeval_nest", "role": "support", "rank": "elite",
		"hp": 200.0, "damage": 1.0, "interval": 9.0,  # TUNING (not in GDD) Gravewatch 700 HP (its "blow" is a token: the brood is the threat)
		"range": 1.0, "speed": 0.0, "radius": 14.0, "mass": 20.0, "armour": 0.15,  # TUNING (not in GDD) a still nest
		"attack": "melee", "sound": "enemy_hit",
		"trait": "primeval/nest", "trait_args": {"first_s": 2.0, "every_s": 6.0, "tele_s": 0.8, "brood": 2, "max": 6, "kind": "prim_scuttler", "gap_px": 22.0},  # TUNING (not in GDD) Gravewatch every 6 s, brood 3
	},
	# Scarmaw's Alpha-Guard (Gravewatch banner_aura): joins her when her blood is up.
	"prim_scarmaw_guard": {
		"name": "Scarmaw's Alpha-Guard", "sprite": "primeval/scarmaw_guard", "role": "skirmisher", "rank": "elite",
		"hp": 260.0, "damage": 14.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 1300 / 16
		"range": 1.0, "speed": 64.0, "radius": 13.0, "mass": 2.0, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "aura", "trait_args": {"status": "rally", "radius_tiles": 4.0, "every_ticks": 5, "seconds": 0.6},  # TUNING (not in GDD) Gravewatch radius 130 px
	},
	# ---------------------------------------------------------------- minibosses (wave 5)
	# The Fern Basin's (Necropathy IronjawKit): Ironjaw, the Nest Mother; her nest and her jaws.
	"prim_ironjaw": {
		"name": "Ironjaw, the Nest Mother", "sprite": "primeval/ironjaw", "role": "frontline", "rank": "miniboss",
		"hp": 640.0, "damage": 15.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 1.3, "speed": 30.0, "radius": 22.0, "mass": 11.0, "armour": 0.3,  # TUNING (not in GDD) Gravewatch armour 5
		"attack": "melee", "sound": "enemy_hit",
		"kit": "ironjaw",
		"kit_args": {
			"first_s": 2.0, "cooldown_s": 5.5, "attacks": [["nest", 1], ["crush", 1]],  # TUNING (not in GDD)
			"nest_kind": "prim_nest", "nest_tele_s": 1.0, "nest_gap_px": 50.0,  # TUNING (not in GDD) Gravewatch nest_ward 0.7 (here the nest's brood)
			"crush_tele_s": 0.7, "crush_mult": 2.0, "bleed_mult": 0.4, "bleed_s": 3.0,  # TUNING (not in GDD)
		},
	},
	# The Great Plain's (Necropathy tail_sweep): Mother Clubtail, an armoured matriarch.
	"prim_mother_clubtail": {
		"name": "Mother Clubtail", "sprite": "primeval/mother_clubtail", "role": "frontline", "rank": "miniboss",
		"hp": 700.0, "damage": 14.0, "interval": 1.5,  # TUNING (not in GDD) armoured: more HP, less bite
		"range": 1.3, "speed": 26.0, "radius": 24.0, "mass": 12.0, "armour": 0.4,  # TUNING (not in GDD) Gravewatch armour 8
		"attack": "melee", "sound": "enemy_hit",
		"kit": "mother_clubtail",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.0, "attacks": [["sweep", 1], ["guard", 1]],  # TUNING (not in GDD) Gravewatch every 6.5 s
			"sweep_r_tiles": 2.2, "sweep_tele_s": 1.0, "sweep_mult": 1.7, "sweep_stun_s": 1.0,  # TUNING (not in GDD) Gravewatch reach 100 px, disable 1.4 s
			"guard_r_tiles": 3.0, "guard_s": 5.0,  # TUNING (not in GDD)
		},
	},
	# The Last Day's (Necropathy gust): Thunderwing, the Sky King, a giant pterosaur.
	"prim_thunderwing": {
		"name": "Thunderwing, the Sky King", "sprite": "primeval/thunderwing", "role": "skirmisher", "rank": "miniboss",
		"hp": 580.0, "damage": 14.0, "interval": 1.2,  # TUNING (not in GDD) a flier: less HP
		"range": 1.2, "speed": 40.0, "radius": 22.0, "mass": 9.0, "armour": 0.2,  # TUNING (not in GDD) Gravewatch armour 3
		"attack": "melee", "sound": "enemy_hit",
		"kit": "thunderwing",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.0, "attacks": [["gust", 1], ["dive", 1]],  # TUNING (not in GDD) Gravewatch every 9 s
			"gust_r_tiles": 2.2, "gust_tele_s": 1.2, "gust_mult": 1.3, "gust_stun_s": 1.0,  # TUNING (not in GDD) Gravewatch radius 170 px, windup 1.2
			"charge_tele_s": 0.8, "charge_s": 0.5, "charge_len_tiles": 8.0, "charge_w_px": 10.0, "charge_mult": 1.6, "charge_stun_s": 0.5,  # TUNING (not in GDD)
		},
	},
	# ---------------------------------------------------------------- bosses (wave 10)
	# Scarmaw, the Great Raptor (Necropathy BossScarmaw): the Hunt, the leap, the ambush, Blood Up.
	"prim_scarmaw": {
		"name": "Scarmaw, the Great Raptor", "sprite": "primeval/scarmaw", "role": "skirmisher", "rank": "boss",
		"hp": 900.0, "damage": 16.0, "interval": 1.0,  # TUNING (not in GDD) she walks and leaps: lighter than the plain's titan
		"range": 1.2, "speed": 44.0, "radius": 20.0, "mass": 9.0, "armour": 0.25,  # TUNING (not in GDD) Gravewatch armour 4
		"attack": "melee", "sound": "enemy_hit",
		"kit": "scarmaw",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch ambush_hp 0.6, blood_hp 0.3)
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["hunt", 1], ["leap", 1], ["ambush", 2]],  # GDD §7.2 (Necropathy's Hunt, leap, the Ambush)
			"hunt": [["prim_razorclaw", 3], ["prim_razorclaw_alpha", 1]], "hunt_tele_s": 1.0, "hunt_gap_px": 26.0,  # Gravewatch hunt squad
			"leap_r_tiles": 1.4, "leap_tele_s": 0.9, "leap_mult": 1.8, "leap_stun_s": 0.6,  # TUNING (not in GDD) Gravewatch leap_radius 50 px, windup 0.9
			"ambush_tele_s": 1.0, "behind_px": 24.0, "ambush_mult": 2.0, "bleed_mult": 0.4, "bleed_s": 3.0,  # TUNING (not in GDD) Gravewatch ambush_lunge 90
			"guard_kind": "prim_scarmaw_guard", "blood_s": 60.0,  # TUNING (not in GDD) Gravewatch blood_haste 1.3 (the rest of the fight)
		},
	},
	# Old Ironbrow, the Horned Titan (Necropathy BossIronbrow): the Charge, his herd, the Break.
	"prim_ironbrow": {
		"name": "Old Ironbrow, the Horned Titan", "sprite": "primeval/ironbrow", "role": "frontline", "rank": "boss",
		"hp": 1050.0, "damage": 17.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.3, "speed": 30.0, "radius": 26.0, "mass": 13.0, "armour": 0.35,  # TUNING (not in GDD) Gravewatch armour 6
		"attack": "melee", "sound": "enemy_hit",
		"kit": "ironbrow",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch break_hp 0.4)
			"first_s": 2.5, "cooldown_s": 5.5, "phase_cooldown": [1.0, 0.9, 0.65],  # TUNING (not in GDD) the Break: he charges more often (Gravewatch every 12 -> 8 s)
			"attacks": [["charge", 1], ["herd", 2]],  # GDD §7.2 (Necropathy's Charge and his stampeding herd)
			"charge_tele_s": 1.0, "charge_s": 0.6, "charge_len_tiles": 9.0, "charge_w_px": 12.0, "charge_mult": 2.0, "charge_stun_s": 1.0,  # TUNING (not in GDD) Gravewatch windup 1.0, gore 60
			"herd_sprite": "primeval/duckbill", "tele_s": 1.4, "lane_w_px": 44.0, "speed_px": 300.0, "hp_frac": 0.15, "boss_mult": 0.0,  # TUNING (not in GDD) his herd spares him and his kin's titans (boss_mult 0)
			"stun_s": 0.6, "herd_hp": 120.0, "blow_mult": 1.0,  # TUNING (not in GDD) Gravewatch herd 4 duckbills
			"form_kind": "ironbrow_broken", "form_mult": 1.2,  # TUNING (not in GDD)
		},
	},
	# Old Ironbrow after the Break (phase 3; court/werewolf transform(); HP / damage unused).
	"ironbrow_broken": {
		"name": "Old Ironbrow, the Horned Titan", "sprite": "primeval/ironbrow_broken", "role": "frontline", "rank": "boss",
		"hp": 1050.0, "damage": 17.0, "interval": 1.2,  # TUNING (not in GDD) hp / damage unused (the kit keeps his, x form_mult)
		"range": 1.3, "speed": 34.0, "radius": 26.0, "mass": 13.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Old Gravejaw, the Tyrant King (Necropathy BossGravejaw): the Bite, the Roar, Fire from the Sky, the Last Day.
	"prim_gravejaw": {
		"name": "Old Gravejaw, the Tyrant King", "sprite": "primeval/gravejaw", "role": "frontline", "rank": "boss",
		"hp": 1150.0, "damage": 18.0, "interval": 1.3,  # TUNING (not in GDD) the act finale, its heaviest
		"range": 1.4, "speed": 28.0, "radius": 28.0, "mass": 14.0, "armour": 0.35,  # TUNING (not in GDD) Gravewatch armour 6
		"attack": "melee", "sound": "enemy_hit",
		"kit": "gravejaw",
		"sigil": "petrified_horns",  # TUNING (not in GDD) his first clear drops the Bonehorn's evolution sigil (DECISIONS A14-3)
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch last_hp 0.2)
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["bite", 1], ["roar", 1], ["meteors", 2]],  # GDD §7.2 (Necropathy's Bite, Roar, Fire from the Sky)
			"bite_tele_s": 0.8, "bite_mult": 2.0, "swallow_s": 3.0,  # TUNING (not in GDD) Gravewatch: swallows a body whole
			"roar_r_tiles": 2.6, "roar_tele_s": 1.2, "roar_stun_s": 1.2, "call": [["prim_scuttler", 4]], "call_gap_px": 22.0,  # TUNING (not in GDD) Gravewatch roar_radius 150 px, call 8
			"meteors": [2, 2, 3], "meteor_r_tiles": 1.4, "meteor_tele_s": 1.5, "meteor_mult": 1.8, "meteor_stun_s": 0.6,  # TUNING (not in GDD) Gravewatch meteor_mult 0.5
			"rampage_mult": 1.3,  # TUNING (not in GDD) the Last Day
		},
	},
}
