## The Black Tide's data (Act II, waves 31-60; GDD §5.2, §7.3): the pirates of
## Necropathy's Black Tide (CorsairEnemyData, Gravewatch's corsair_act_data.gd)
## boarding the necromancer's ship. CampaignData merges ACT (its ACTS row) and
## STAGES (the Smuggler's Cutter, the Treasure Galleon, the Maelstrom);
## EnemyData merges KINDS. Its rule, Boarding, is the ActRule
## scripts/enemies/rules/boarding.gd (numbers in ACT "rule_args"). Rows use
## EnemyData's keys (UnitData's + rank); HP and damage are E_0 values set
## relative to Act I's rows (the growth curve E(w) scales them). Data only.
##
## Extra row key used here (read by UnitSprite only, never by the sim):
##   tint — optional Color multiplied into the sprite (the Maelstrom's drowned
##          crew reuse the living crew's art in spectral green).
extends RefCounted

## Spectral green of the drowned crew (Necropathy's `spectre` ramp; drawn only).
const GHOST_TINT: Color = Color(0.55, 1.15, 0.95, 0.85)  # TUNING (not in GDD) Gravewatch GHOST_TINT

## The act's CampaignData.ACTS row (keys documented there).
const ACT: Dictionary = {
	"id": "corsair", "name": "the Black Tide", "numeral": "II",  # GDD §7.3
	"stages": ["cutter", "galleon", "maelstrom"],  # Necropathy's Black Tide stages
	"rule": "Boarding: half the enemy wave arrives on your flank after 5 s",  # GDD §5.2
	"rule_kinds": ["tide_swashbuckler", "tide_grappler", "tide_boarding_bruiser"],  # TUNING (not in GDD) the boarding crews
	"rule_id": "boarding",  # GDD §5.2 the act rule, scripts/enemies/rules/boarding.gd
	"rule_args": {
		"delay_s": 5.0,  # GDD §5.2 "after 5 s": s from the start until the boarders land
		"tele_s": 1.2,  # TUNING (not in GDD) s the landing marks show before they land
		"share": 0.25,  # TUNING (not in GDD) share of the wave (lead excluded) that boards in waves 1-5 and 10 (0..1)
		"share_full": 0.5,  # GDD §5.2 "half the enemy wave", at full strength in waves 6-9 (GDD §7.1)
		"mark_r_px": 14.0,  # TUNING (not in GDD) radius of a landing mark (px)
		"inset_px": 16.0,  # TUNING (not in GDD) px inside the arena's top / bottom edge where they land
		"rows": [1, 2, 3],  # TUNING (not in GDD) undead grid rows (0 = front) whose flank they land on, in turn
	},
}

## Stage id -> CampaignData.STAGES row (keys documented there).
const STAGES: Dictionary = {
	"cutter": {
		"name": "the Smuggler's Cutter", "floor": "tiles/corsair_cutter",  # Necropathy stage name / Gravewatch floor
		"miniboss": "bosun_gorran", "boss": "crow",  # Gravewatch / Necropathy
		"table": {
			"frontline": [["tide_deckhand", 3.0, 1], ["tide_boarding_bruiser", 1.0, 4]],  # TUNING (not in GDD)
			"skirmisher": [["tide_powder_runner", 2.0, 1], ["tide_swashbuckler", 1.5, 3]],  # TUNING (not in GDD)
			"ranged": [["tide_musketeer", 1.0, 1]],  # TUNING (not in GDD)
			"support": [["tide_boatswain", 1.0, 3]],  # TUNING (not in GDD)
		},
	},
	"galleon": {
		"name": "the Treasure Galleon", "floor": "tiles/corsair_galleon",  # Necropathy / Gravewatch
		"miniboss": "old_hollow_eye", "boss": "marrec",  # Gravewatch / Necropathy
		"table": {
			"frontline": [["tide_deckhand", 2.0, 1], ["tide_hull_crab", 1.5, 2]],  # TUNING (not in GDD)
			"skirmisher": [["tide_swashbuckler", 2.0, 1]],  # TUNING (not in GDD)
			"ranged": [["tide_musketeer", 1.0, 1]],  # TUNING (not in GDD)
			"caster": [["tide_gunnery_mate", 1.0, 2], ["tide_voodoo_navigator", 1.0, 4]],  # TUNING (not in GDD)
			"support": [["tide_boatswain", 1.0, 3]],  # TUNING (not in GDD)
		},
	},
	"maelstrom": {
		"name": "the Maelstrom", "floor": "tiles/corsair_maelstrom",  # Necropathy / Gravewatch
		"miniboss": "ghost_bosun", "boss": "vandermere",  # Gravewatch / Necropathy
		"table": {
			"frontline": [["tide_ghost_deckhand", 3.0, 1], ["tide_boarding_bruiser", 1.0, 3]],  # TUNING (not in GDD)
			"skirmisher": [["tide_powder_runner", 1.5, 1]],  # TUNING (not in GDD)
			"ranged": [["tide_ghost_gunner", 1.0, 1], ["tide_grappler", 1.0, 2], ["tide_sea_serpent", 0.7, 6]],  # TUNING (not in GDD)
			"caster": [["tide_voodoo_navigator", 1.0, 3]],  # TUNING (not in GDD)
		},
	},
}

## Enemy kinds of the Black Tide (EnemyData keys; trait / kit files document their args).
const KINDS: Dictionary = {
	# --- The Brotherhood ---
	# Necropathy deckhand: cutlass fodder off the boats.
	"tide_deckhand": {
		"name": "Deckhand", "sprite": "corsair/deckhand", "role": "frontline", "rank": "fodder",
		"hp": 50.0, "damage": 5.0, "interval": 1.0,  # TUNING (not in GDD) a Footman's budget, quicker blade
		"range": 1.0, "speed": 56.0, "radius": 10.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Necropathy musketeer: a slow, hard musket ball from range.
	"tide_musketeer": {
		"name": "Musketeer", "sprite": "corsair/musketeer", "role": "ranged", "rank": "fodder",
		"hp": 30.0, "damage": 8.0, "interval": 2.4,  # TUNING (not in GDD)
		"range": 4.5, "speed": 50.0, "radius": 10.0, "mass": 0.7, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/mortar_shell", "shot_speed": 420.0,  # TUNING (not in GDD) Gravewatch musket 420 px/s
		"prefers": {"caster": 0.3, "support": 0.3},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# Necropathy powder runner: a lit keg; next to a foe (or shot down) it bursts on both sides.
	"tide_powder_runner": {
		"name": "Powder Runner", "sprite": "corsair/powder_runner", "role": "skirmisher", "rank": "fodder",
		"hp": 26.0, "damage": 3.0, "interval": 1.0,  # TUNING (not in GDD) fragile; the keg is the threat
		"range": 1.0, "speed": 80.0, "radius": 10.0, "mass": 0.7, "armour": 0.0,  # TUNING (not in GDD) Gravewatch speed 78
		"attack": "melee", "sound": "enemy_hit",
		"trait": "corsair/powder_keg",
		"trait_args": {"fuse_s": 0.9, "r_tiles": 1.8, "mult": 4.0, "ally_mult": 0.5},  # TUNING (not in GDD) Gravewatch fuse 0.9 s, 62 px blast
	},
	# Necropathy swashbuckler: a rapier lunge through the front line.
	"tide_swashbuckler": {
		"name": "Swashbuckler", "sprite": "corsair/swashbuckler", "role": "skirmisher", "rank": "elite",
		"hp": 80.0, "damage": 9.0, "interval": 1.0,  # TUNING (not in GDD)
		"range": 1.0, "speed": 66.0, "radius": 10.0, "mass": 1.0, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"ranged": 0.3, "caster": 0.3},  # TUNING (not in GDD)
		"trait": "corsair/lunge",
		"trait_args": {"first_s": 3.0, "every_s": 6.5, "reach_tiles": 4.0,  # TUNING (not in GDD) Gravewatch every 6.5 s
			"charge_tele_s": 0.6, "charge_s": 0.3, "charge_len_tiles": 4.0, "charge_w_px": 6.0, "charge_mult": 2.0, "charge_stun_s": 0.0},  # TUNING (not in GDD)
	},
	# Necropathy grappler: throws his hook over the front at the back line and drags a unit in.
	"tide_grappler": {
		"name": "Grappler", "sprite": "corsair/grappler", "role": "ranged", "rank": "elite",
		"hp": 70.0, "damage": 5.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 3.5, "speed": 50.0, "radius": 10.0, "mass": 1.0, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/mortar_shell", "shot_speed": 380.0,  # TUNING (not in GDD)
		"sound": "spear_cast",
		"trait": "corsair/hook",
		"trait_args": {"first_s": 3.0, "every_s": 8.0, "flight_s": 0.6, "mult": 1.5, "stun_s": 1.0, "sprite": "corsair/grapple_hook"},  # TUNING (not in GDD) Necropathy grapple every 7.5 s
	},
	# Necropathy boatswain: a bellow that speeds his crew (Necropathy +20% speed).
	"tide_boatswain": {
		"name": "Boatswain", "sprite": "corsair/boatswain", "role": "support", "rank": "elite",
		"hp": 90.0, "damage": 4.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 46.0, "radius": 11.0, "mass": 1.3, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "aura", "trait_args": {"status": "rally", "radius_tiles": 3.0, "every_ticks": 5, "seconds": 0.6},  # TUNING (not in GDD) Necropathy 200 px bellow
	},
	# Necropathy gunnery mate: lobs grenadoes into the undead lines.
	"tide_gunnery_mate": {
		"name": "Gunnery Mate", "sprite": "corsair/gunnery_mate", "role": "caster", "rank": "elite",
		"hp": 65.0, "damage": 8.0, "interval": 2.4,  # TUNING (not in GDD)
		"range": 4.0, "speed": 50.0, "radius": 10.0, "mass": 0.9, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/mortar_shell", "shot_speed": 260.0, "splash": 1.2,  # TUNING (not in GDD) Gravewatch grenado 260 px/s
		"prefers": {"ranged": 0.3, "caster": 0.3},  # TUNING (not in GDD)
		"sound": "mage_burst",
	},
	# Necropathy voodoo navigator: marks the densest undead knot; the sea strikes it 1.5 s later.
	"tide_voodoo_navigator": {
		"name": "Voodoo Navigator", "sprite": "corsair/voodoo_navigator", "role": "caster", "rank": "elite",
		"hp": 70.0, "damage": 5.0, "interval": 2.0,  # TUNING (not in GDD)
		"range": 3.5, "speed": 46.0, "radius": 10.0, "mass": 0.9, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/shadow_bolt", "shot_speed": 320.0,  # TUNING (not in GDD)
		"sound": "spear_cast",
		"trait": "mark_strike",
		"trait_args": {"first_s": 3.0, "every_s": 8.0, "pick": "densest", "r_tiles": 1.4, "tele_s": 1.5,  # Necropathy "the sea strikes it 1.5 s later"
			"mult": 2.0, "status": "stun", "status_s": 1.0, "fx": "tide_splash"},  # TUNING (not in GDD)
	},
	# Necropathy boarding bruiser: heavy armour, an axe that cleaves two bodies in a line.
	"tide_boarding_bruiser": {
		"name": "Boarding Bruiser", "sprite": "corsair/boarding_bruiser", "role": "frontline", "rank": "elite",
		"hp": 160.0, "damage": 13.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 1.0, "speed": 38.0, "radius": 14.0, "mass": 3.5, "armour": 0.35,  # TUNING (not in GDD) Necropathy flat armour 3
		"attack": "melee", "sound": "enemy_hit",
		"trait": "lash", "trait_args": {"reach_px": 40.0, "second_mult": 0.8},  # TUNING (not in GDD) Gravewatch reach 40, share 0.8
	},
	# Necropathy hull crab: the shell takes frontal hits.
	"tide_hull_crab": {
		"name": "Hull Crab", "sprite": "corsair/hull_crab", "role": "frontline", "rank": "elite",
		"hp": 140.0, "damage": 11.0, "interval": 1.5,  # TUNING (not in GDD)
		"range": 1.0, "speed": 34.0, "radius": 14.0, "mass": 3.5, "armour": 0.4,  # TUNING (not in GDD) Necropathy armour 4
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shield_front", "trait_args": {"front_mult": 0.6},  # TUNING (not in GDD) Gravewatch front 0.6
	},
	# Necropathy sea serpent: rises from the sea and spits; a spat-on body is held a moment.
	"tide_sea_serpent": {
		"name": "Sea Serpent", "sprite": "corsair/sea_serpent", "role": "ranged", "rank": "elite",
		"hp": 170.0, "damage": 12.0, "interval": 2.2,  # TUNING (not in GDD)
		"range": 4.0, "speed": 34.0, "radius": 18.0, "mass": 5.0, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/frost_bolt", "shot_speed": 380.0,  # TUNING (not in GDD) Gravewatch spit 380 px/s
		"hit_status": ["stun", 0.5, 1.0],  # TUNING (not in GDD) Gravewatch "grabbed"
		"sound": "mage_burst",
	},
	# --- The Maelstrom's drowned crew (Necropathy ghost_deckhand / ghost_gunner, spectral tint) ---
	"tide_ghost_deckhand": {
		"name": "Drowned Deckhand", "sprite": "corsair/deckhand", "tint": GHOST_TINT, "role": "frontline", "rank": "fodder",
		"hp": 58.0, "damage": 6.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 72 vs the deckhand's 62
		"range": 1.0, "speed": 60.0, "radius": 10.0, "mass": 1.0, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	"tide_ghost_gunner": {
		"name": "Drowned Gunner", "sprite": "corsair/musketeer", "tint": GHOST_TINT, "role": "ranged", "rank": "fodder",
		"hp": 34.0, "damage": 8.0, "interval": 2.2,  # TUNING (not in GDD)
		"range": 4.5, "speed": 50.0, "radius": 10.0, "mass": 0.7, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/shadow_bolt", "shot_speed": 360.0,  # TUNING (not in GDD) Gravewatch spectral ball
		"sound": "spear_cast",
	},
	# --- Minibosses (wave 5 of each stage; GDD §7.1) ---
	# The Cutter's: Bosun Gorran's chain sweep and bellow (Necropathy BosunGorranKit).
	"bosun_gorran": {
		"name": "Bosun Gorran", "sprite": "corsair/bosun_gorran", "role": "frontline", "rank": "miniboss",
		"hp": 600.0, "damage": 13.0, "interval": 1.2,  # TUNING (not in GDD) Act I minibosses 500-650
		"range": 1.2, "speed": 38.0, "radius": 18.0, "mass": 7.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "bosun_gorran",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 6.0, "attacks": [["sweep", 1], ["bellow", 1]],  # TUNING (not in GDD) Gravewatch sweep 7 s, bellow 10 s
			"sweep_r_tiles": 2.2, "sweep_tele_s": 1.0, "sweep_mult": 1.8, "sweep_stun_s": 0.5,  # TUNING (not in GDD) Gravewatch 72 px whirl
			"bellow_r_tiles": 5.0, "bellow_s": 4.0,  # TUNING (not in GDD) Gravewatch 180 px, 4 s
		},
	},
	# The Galleon's: Old Hollow-Eye, the kraken; its tentacles seize the deepest undead (Necropathy OldHollowEyeKit).
	"old_hollow_eye": {
		"name": "Old Hollow-Eye", "sprite": "corsair/old_hollow_eye", "role": "frontline", "rank": "miniboss",
		"hp": 700.0, "damage": 12.0, "interval": 1.5,  # TUNING (not in GDD)
		"range": 1.5, "speed": 26.0, "radius": 24.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "old_hollow_eye",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 6.5, "attacks": [["grab", 1]],  # TUNING (not in GDD) Gravewatch first 3 s, every 8 s
			"grab_count": 2, "grab_r_tiles": 1.4, "grab_tele_s": 1.2, "grab_mult": 2.0, "grab_stun_s": 1.5,  # TUNING (not in GDD) Gravewatch 48 px, 1.2 s
		},
	},
	# The Maelstrom's: the Ghost Bosun, whose whistle calls a spectral longboat onto the flank (Necropathy GhostBosunKit).
	"ghost_bosun": {
		"name": "The Ghost Bosun", "sprite": "corsair/ghost_bosun", "tint": GHOST_TINT, "role": "frontline", "rank": "miniboss",
		"hp": 650.0, "damage": 12.0, "interval": 1.1,  # TUNING (not in GDD)
		"range": 1.0, "speed": 40.0, "radius": 16.0, "mass": 6.0, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "ghost_bosun",
		"kit_args": {
			"first_s": 4.0, "cooldown_s": 12.0, "attacks": [["whistle", 1]],  # TUNING (not in GDD) Gravewatch first 4 s, every 14 s
			"whistle_s": 1.0, "crew": [["tide_ghost_deckhand", 3], ["tide_ghost_gunner", 1]],  # TUNING (not in GDD) Gravewatch 4 + 2 (smaller board)
		},
	},
	# --- Stage bosses (wave 10; GDD §7.2) ---
	# Captain Ezekiel Crow, the Gull King (Necropathy BossCrow): Broadside, the Leap, the Fire Ship.
	"crow": {
		"name": "Captain Crow, the Gull King", "sprite": "corsair/crow", "role": "frontline", "rank": "boss",
		"hp": 950.0, "damage": 12.0, "interval": 1.2,  # TUNING (not in GDD) Act I bosses 800-900
		"range": 1.3, "speed": 42.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "crow",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.85, 0.7],  # TUNING (not in GDD)
			"attacks": [["broadside", 1], ["leap", 1], ["fire_ship", 3]],  # Necropathy BossCrow: Broadside, the Leap, the Fire Ship (below 40%)
			"broadside_count": [2, 3, 3], "broadside_w_px": 24.0, "broadside_tele_s": 1.5,  # Necropathy three cannon lines, 1.5 s telegraph
			"broadside_mult": 1.8, "broadside_stun_s": 0.6,  # TUNING (not in GDD)
			"leap_r_tiles": 1.6, "leap_tele_s": 1.0, "leap_mult": 2.2, "leap_stun_s": 0.5,  # TUNING (not in GDD)
			"fire_w_px": 36.0, "fire_tele_s": 1.5, "fire_mult": 1.5, "fire_burn_mult": 0.4, "fire_burn_s": 4.0,  # TUNING (not in GDD) burn dps = damage x fire_burn_mult
		},
	},
	# Admiral Isabeau Marrec, the Sea Wolf (Necropathy BossMarrec): the Fleet, the lunge, Gold Fever; the Boarding at phase 2.
	"marrec": {
		"name": "Admiral Marrec, the Sea Wolf", "sprite": "corsair/marrec", "role": "skirmisher", "rank": "boss",
		"hp": 920.0, "damage": 12.0, "interval": 1.1,  # TUNING (not in GDD) bot pass: 1000 walled first descents (DECISIONS A2)
		"range": 1.2, "speed": 46.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "marrec",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.85, 0.7],  # TUNING (not in GDD)
			"attacks": [["lunge", 1], ["fleet", 1], ["gold_fever", 3]],  # Necropathy BossMarrec
			"charge_tele_s": 0.8, "charge_s": 0.35, "charge_len_tiles": 6.0, "charge_w_px": 8.0, "charge_mult": 2.0, "charge_stun_s": 0.3,  # Necropathy lunge every 5.5 s; TUNING
			"fleet_count": 2, "fleet_r_tiles": 1.5, "fleet_tele_s": 1.5, "fleet_mult": 2.0,  # TUNING (not in GDD) her flagship's broadside
			"gold_s": 5.0, "gold_taken": 0.65, "gold_coins": 4, "gold_spread_px": 40.0,  # Necropathy Gold Fever: coins cut her damage taken up to 50%
			"marines": [["tide_deckhand", 3], ["tide_swashbuckler", 1]], "marine_tele_s": 1.2,  # TUNING (not in GDD) the Boarding (Necropathy 6 marines), s of landing marks
		},
	},
	# Captain Cornelius Vandermere (Necropathy BossVandermere): Dead Men's Oath, the lantern volley, the Crew, the Maelstrom.
	"vandermere": {
		"name": "Captain Vandermere", "sprite": "corsair/vandermere", "role": "frontline", "rank": "boss",
		"hp": 1050.0, "damage": 12.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.3, "speed": 36.0, "radius": 24.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "vandermere",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.85, 0.7],  # TUNING (not in GDD)
			"attacks": [["lantern", 1], ["crew", 1], ["maelstrom", 3]],  # Necropathy BossVandermere
			"oath_taken": 0.6,  # TUNING (not in GDD) damage taken x this until phase 2 breaks the Oath (Gravewatch 0.35)
			"lantern_count": [3, 4, 5], "lantern_r_tiles": 1.2, "lantern_tele_s": 1.4, "lantern_mult": 2.0,  # TUNING (not in GDD)
			"crew_s": 1.0, "crew": [["tide_ghost_deckhand", 2], ["tide_ghost_gunner", 1]],  # TUNING (not in GDD)
			"maelstrom_r_tiles": 3.0, "maelstrom_tele_s": 1.6, "maelstrom_mult": 2.4, "maelstrom_pull_px": 40.0,  # TUNING (not in GDD)
		},
	},
}
