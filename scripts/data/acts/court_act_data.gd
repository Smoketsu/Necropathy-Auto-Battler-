## The Sanguine Court's data (Act III, waves 61-90; GDD §5.2, §7.3): vampires,
## bats, werewolves and witches of Necropathy's Sanguine Court (CourtEnemyData,
## Gravewatch's court_act_data.gd). CampaignData merges ACT (its ACTS row) and
## STAGES (Ravensmoor, the Witchwood, Castle Sanguis); EnemyData merges KINDS.
## Its rule, Bloodfeast, is the ActRule scripts/enemies/rules/bloodfeast.gd
## (numbers in ACT "rule_args"). Rows use EnemyData's keys (UnitData's + rank,
## plus the view-only "tint" documented in corsair_act_data.gd); HP and damage
## are E_0 values relative to Act I's rows. Data only.
extends RefCounted

## Blood-red tint of Isolde's three sisters (they wear the witch's art; drawn only).
const SISTER_TINT: Color = Color(1.25, 0.55, 0.6, 1.0)  # TUNING (not in GDD) Gravewatch: "her sisters wear it tinted"

## The act's CampaignData.ACTS row (keys documented there).
const ACT: Dictionary = {
	"id": "court", "name": "the Sanguine Court", "numeral": "III",  # GDD §7.3
	"stages": ["ravensmoor", "witchwood", "castle_sanguis"],  # Necropathy's Sanguine Court stages
	"rule": "Bloodfeast: enemies heal on hit",  # GDD §5.2
	"rule_kinds": ["ghoul", "vampire_noble", "vampire_bat"],  # TUNING (not in GDD) the hungriest of the Court
	"rule_id": "bloodfeast",  # GDD §5.2 the act rule, scripts/enemies/rules/bloodfeast.gd
	"rule_args": {
		"share": 0.15,  # TUNING (not in GDD) share of the damage an enemy deals that heals it, waves 1-5 and 10 (0..1)
		"share_full": 0.3,  # TUNING (not in GDD) the same at full strength, waves 6-9 (GDD §7.1)
	},
}

## Stage id -> CampaignData.STAGES row (keys documented there).
const STAGES: Dictionary = {
	"ravensmoor": {
		"name": "Ravensmoor", "floor": "tiles/ravensmoor_moor",  # Necropathy stage name / Gravewatch floor
		"miniboss": "old_greymane", "boss": "vargr",  # Gravewatch / Necropathy
		"table": {
			"frontline": [["blood_thrall", 3.0, 1]],  # TUNING (not in GDD)
			"skirmisher": [["ghoul", 2.5, 1], ["vampire_bat", 1.5, 2]],  # TUNING (not in GDD)
			"ranged": [["werewolf", 1.0, 3]],  # TUNING (not in GDD)
			"caster": [["vampire_noble", 1.0, 4]],  # TUNING (not in GDD)
		},
	},
	"witchwood": {
		"name": "the Witchwood", "floor": "tiles/witchwood_fen",  # Necropathy / Gravewatch
		"miniboss": "bog_mother", "boss": "isolde",  # Gravewatch / Necropathy
		"table": {
			"frontline": [["blood_thrall", 2.0, 1], ["bloated_thrall", 1.2, 3]],  # TUNING (not in GDD)
			"skirmisher": [["ghoul", 2.0, 1], ["vampire_bat", 1.0, 1]],  # TUNING (not in GDD)
			"ranged": [["werewolf", 1.0, 2]],  # TUNING (not in GDD)
			"support": [["crimson_witch", 1.0, 2]],  # TUNING (not in GDD)
		},
	},
	"castle_sanguis": {
		"name": "Castle Sanguis", "floor": "tiles/castle_sanguis_banquet",  # Necropathy / Gravewatch
		"miniboss": "chiropteran_king", "boss": "carmilla",  # Gravewatch / Necropathy
		"table": {
			"frontline": [["blood_knight", 2.0, 1], ["blood_thrall", 1.5, 1]],  # TUNING (not in GDD)
			"skirmisher": [["vampire_bat", 2.0, 1], ["chiropteran", 1.0, 3]],  # TUNING (not in GDD)
			"caster": [["vampire_noble", 1.2, 2]],  # TUNING (not in GDD)
			"support": [["crimson_witch", 0.8, 4]],  # TUNING (not in GDD)
		},
	},
}

## Enemy kinds of the Sanguine Court (EnemyData keys; trait / kit files document their args).
const KINDS: Dictionary = {
	# Fodder: a bitten servant, pale and slow, in mobs.
	"blood_thrall": {
		"name": "Blood Thrall", "sprite": "court/blood_thrall", "role": "frontline", "rank": "fodder",
		"hp": 48.0, "damage": 5.0, "interval": 1.1,  # TUNING (not in GDD)
		"range": 1.0, "speed": 46.0, "radius": 10.0, "mass": 1.0, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Fast fodder in swarms; flies over the front at the back line.
	"vampire_bat": {
		"name": "Vampire Bat", "sprite": "court/vampire_bat", "role": "skirmisher", "rank": "fodder",
		"hp": 22.0, "damage": 3.0, "interval": 0.8,  # TUNING (not in GDD)
		"range": 1.0, "speed": 95.0, "radius": 8.0, "mass": 0.4, "armour": 0.0,  # TUNING (not in GDD) Gravewatch 84 px/s
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"ranged": 0.5, "caster": 0.5, "support": 0.5},  # TUNING (not in GDD)
	},
	# Ravensmoor's pack fodder: eats what it kills and heals doing it.
	"ghoul": {
		"name": "Ghoul", "sprite": "court/ghoul", "role": "skirmisher", "rank": "fodder",
		"hp": 36.0, "damage": 5.0, "interval": 0.9,  # TUNING (not in GDD)
		"range": 1.0, "speed": 68.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "court/ghoul", "trait_args": {"feed_frac": 0.45},  # Necropathy eat_heal 0.45
	},
	# Blood-red plate and a halberd; every blow cleaves the body behind.
	"blood_knight": {
		"name": "Blood Knight", "sprite": "court/blood_knight", "role": "frontline", "rank": "elite",
		"hp": 150.0, "damage": 12.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.2, "speed": 40.0, "radius": 12.0, "mass": 3.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "lash", "trait_args": {"reach_px": 36.0, "second_mult": 0.5},  # Necropathy halberd cleave 0.5
	},
	# A silver-crossbow hunter until half HP, then a huge beast for good (Necropathy WEREBEAST).
	"werewolf": {
		"name": "Werewolf", "sprite": "court/werewolf", "role": "ranged", "rank": "elite",
		"hp": 110.0, "damage": 9.0, "interval": 2.0,  # TUNING (not in GDD)
		"range": 4.0, "speed": 44.0, "radius": 12.0, "mass": 1.5, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/enemy_arrow", "shot_speed": 360.0,  # TUNING (not in GDD) Gravewatch crossbow 360 px/s
		"sound": "spear_cast",
		"trait": "court/werewolf", "trait_args": {"beast_at": 0.5, "beast_kind": "werewolf_beast", "dmg_mult": 1.8},  # Necropathy beast_at 0.5; Gravewatch beast damage x2
	},
	# The werewolf's beast form (the werewolf trait swaps to this row; never in a table).
	"werewolf_beast": {
		"name": "Werewolf", "sprite": "court/werewolf_beast", "role": "frontline", "rank": "elite",
		"hp": 110.0, "damage": 9.0, "interval": 1.0,  # TUNING (not in GDD) hp / damage unused (the trait keeps the hunter's, x dmg_mult)
		"range": 1.0, "speed": 72.0, "radius": 15.0, "mass": 3.0, "armour": 0.1,  # TUNING (not in GDD) Gravewatch beast speed x1.55, 16 px body
		"attack": "melee", "sound": "enemy_hit",
	},
	# The Countess: a blood-drain beam that heals her.
	"vampire_noble": {
		"name": "Vampire Noble", "sprite": "court/vampire_noble", "role": "caster", "rank": "elite",
		"hp": 100.0, "damage": 8.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 3.0, "speed": 42.0, "radius": 11.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/shadow_bolt", "shot_speed": 320.0,  # TUNING (not in GDD)
		"sound": "spear_cast",
		"trait": "court/drain", "trait_args": {"first_s": 3.0, "every_s": 7.0, "pulses": 6, "pulse_s": 0.25, "mult": 0.6},  # Necropathy beam: 1.4 s, a hit every 0.25 s
	},
	# The Witchwood's coven: hex circles that weaken, and she heals the Court.
	"crimson_witch": {
		"name": "Crimson Witch", "sprite": "court/crimson_witch", "role": "support", "rank": "elite",
		"hp": 80.0, "damage": 4.0, "heal": 10.0, "interval": 2.2,  # TUNING (not in GDD)
		"range": 3.0, "speed": 42.0, "radius": 10.0, "mass": 0.9, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/shadow_bolt", "shot_speed": 320.0,  # TUNING (not in GDD)
		"trait": "mark_strike",
		"trait_args": {"first_s": 4.0, "every_s": 8.0, "pick": "densest", "r_tiles": 1.6, "tele_s": 1.2,  # TUNING (not in GDD) Gravewatch circle every 7 s
			"mult": 0.8, "status": "weaken", "status_s": 4.0, "fx": "abyssal_burst"},  # TUNING (not in GDD)
	},
	# Swollen with blood; dies into a pool that heals the Court standing in it.
	"bloated_thrall": {
		"name": "Bloated Thrall", "sprite": "court/bloated_thrall", "role": "frontline", "rank": "elite",
		"hp": 190.0, "damage": 13.0, "interval": 1.5,  # TUNING (not in GDD)
		"range": 1.0, "speed": 30.0, "radius": 15.0, "mass": 4.0, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "court/blood_pool", "trait_args": {"r_tiles": 2.0, "life_s": 6.0, "every_s": 1.0, "heal_mult": 1.0},  # TUNING (not in GDD) Gravewatch 70 px, 8 s
	},
	# Castle Sanguis' elite flier: a sonic shriek stuns a knot of undead.
	"chiropteran": {
		"name": "Chiropteran", "sprite": "court/chiropteran", "role": "skirmisher", "rank": "elite",
		"hp": 90.0, "damage": 8.0, "interval": 1.0,  # TUNING (not in GDD)
		"range": 1.0, "speed": 70.0, "radius": 12.0, "mass": 1.2, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"ranged": 0.4, "caster": 0.4, "support": 0.4},  # TUNING (not in GDD)
		"trait": "mark_strike",
		"trait_args": {"first_s": 3.0, "every_s": 10.0, "pick": "densest", "r_tiles": 1.5, "tele_s": 1.0,  # Gravewatch first 3 s, every 10 s, 1 s delay
			"mult": 0.5, "status": "stun", "status_s": 1.0, "fx": "volley_flash"},  # Gravewatch stun 1 s
	},
	# Isolde's three sisters (her phase 2): blood-red witches who hex and blast.
	"isolde_sister": {
		"name": "Sister of the Red Moon", "sprite": "court/crimson_witch", "tint": SISTER_TINT, "role": "caster", "rank": "elite",
		"hp": 120.0, "damage": 9.0, "interval": 2.0,  # TUNING (not in GDD) bot pass: 160 made Isolde a wall (DECISIONS A3)
		"range": 3.0, "speed": 30.0, "radius": 12.0, "mass": 2.0, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/shadow_bolt", "shot_speed": 300.0, "splash": 1.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"trait": "mark_strike",
		"trait_args": {"first_s": 2.0, "every_s": 7.0, "pick": "densest", "r_tiles": 1.5, "tele_s": 1.2,  # TUNING (not in GDD) Gravewatch every 6 s
			"mult": 1.2, "status": "weaken", "status_s": 4.0, "fx": "abyssal_burst"},  # TUNING (not in GDD)
	},
	# --- Minibosses (wave 5 of each stage; GDD §7.1) ---
	# Ravensmoor's: Old Greymane, the pack's alpha: a lunge, and a howl that drives his pack on.
	"old_greymane": {
		"name": "Old Greymane", "sprite": "court/old_greymane", "role": "frontline", "rank": "miniboss",
		"hp": 600.0, "damage": 13.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 48.0, "radius": 18.0, "mass": 7.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "old_greymane",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 6.0, "attacks": [["lunge", 1], ["howl", 1]],  # Necropathy howl + lunge; TUNING
			"charge_tele_s": 0.8, "charge_s": 0.35, "charge_len_tiles": 5.0, "charge_w_px": 8.0, "charge_mult": 2.0, "charge_stun_s": 0.4,  # TUNING (not in GDD)
			"howl_r_tiles": 6.0, "howl_s": 5.0,  # TUNING (not in GDD) Gravewatch 280 px, haste 5 s
		},
	},
	# The Witchwood's: the Bog Mother drags undead into the fen and slams the ground.
	"bog_mother": {
		"name": "The Bog Mother", "sprite": "court/bog_mother", "role": "frontline", "rank": "miniboss",
		"hp": 700.0, "damage": 12.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.3, "speed": 28.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "bog_mother",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 6.0, "attacks": [["drag", 1], ["slam", 1]],  # Gravewatch drag 10 s, slam 12 s
			"drag_count": 2, "drag_mult": 1.5, "drag_stun_s": 1.0, "drag_flight_s": 0.6, "drag_sprite": "corsair/grapple_hook",  # Necropathy drag_count 2; TUNING
			"slam_r_tiles": 2.0, "slam_tele_s": 1.2, "slam_mult": 2.0, "slam_stun_s": 0.8,  # Gravewatch slam delay 1.2 s, 70 px
		},
	},
	# Castle Sanguis': the Chiropteran King shrieks undead silent and carries one off.
	"chiropteran_king": {
		"name": "The Chiropteran King", "sprite": "court/chiropteran_king", "role": "skirmisher", "rank": "miniboss",
		"hp": 650.0, "damage": 11.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 50.0, "radius": 18.0, "mass": 6.0, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "chiropteran_king",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 6.0, "attacks": [["shriek", 1], ["grab", 1]],  # Necropathy great shriek + the carry-off
			"shriek_r_tiles": 2.4, "shriek_tele_s": 1.0, "shriek_mult": 1.2, "shriek_stun_s": 1.5,  # Gravewatch 110 px, 1 s delay; stun TUNING
			"grab_mult": 1.8, "grab_stun_s": 0.8, "grab_flight_s": 0.5, "grab_sprite": "court/vampire_bat",  # TUNING (not in GDD)
		},
	},
	# --- Stage bosses (wave 10; GDD §7.2) ---
	# Vargr, the Moon-Eater (Necropathy): the Hunt (lunges), the Turning (his pack), the Moon-Eater.
	"vargr": {
		"name": "Vargr, the Moon-Eater", "sprite": "bosses/vargr", "role": "frontline", "rank": "boss",
		"hp": 1000.0, "damage": 13.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.2, "speed": 48.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "vargr",
		"kit_args": {
			"phases": [0.66, 0.33],  # Necropathy: three phases by HP
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.85, 0.7],  # TUNING (not in GDD)
			"attacks": [["lunge", 1], ["howl", 2], ["moon_eater", 3]],  # Necropathy the Hunt, the Turning, the Moon-Eater
			"charge_tele_s": 0.8, "charge_s": 0.35, "charge_len_tiles": 7.0, "charge_w_px": 10.0, "charge_mult": 2.2, "charge_stun_s": 0.5,  # TUNING (not in GDD)
			"pack": [["werewolf", 2]], "pack_s": 1.0,  # Necropathy the Turning (Gravewatch 3 werewolves)
			"moon_r_tiles": 2.6, "moon_tele_s": 1.3, "moon_mult": 2.0, "moon_bleed_mult": 0.4, "moon_bleed_s": 4.0,  # TUNING (not in GDD) bleed dps = damage x moon_bleed_mult
		},
	},
	# Isolde Vane, the Witch of the Red Moon (Necropathy): hex circles, cauldron bombs; the Three Sisters at phase 2.
	"isolde": {
		"name": "Isolde Vane", "sprite": "bosses/isolde", "role": "caster", "rank": "boss",
		"hp": 950.0, "damage": 11.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 3.0, "speed": 36.0, "radius": 20.0, "mass": 8.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/shadow_bolt", "shot_speed": 300.0, "splash": 1.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"kit": "isolde",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Gravewatch 0.6 / 0.3)
			"first_s": 2.0, "cooldown_s": 4.5, "phase_cooldown": [1.0, 0.85, 0.65],  # Gravewatch the Red Moon: x0.65
			"attacks": [["hex", 1], ["bombs", 1]],  # Necropathy hex circles and cauldron bombs
			"hex_count": [1, 2, 2], "hex_r_tiles": 1.8, "hex_tele_s": 1.2, "hex_mult": 0.8, "hex_weaken_s": 3.0,  # Gravewatch 2 circles, 5 s; bot pass: fewer, shorter (DECISIONS A3)
			"bomb_count": [2, 2, 3], "bomb_r_tiles": 1.5, "bomb_tele_s": 1.2, "bomb_mult": 1.6,  # Gravewatch 2 bombs, 1.2 s
			"sisters": 3, "sister_kind": "isolde_sister", "sister_gap_px": 40.0, "cast_pose_s": 0.6,  # Necropathy the Three Sisters
		},
	},
	# Queen Carmilla (Necropathy): the Mist Dance, her Nobles; at phase 3 the Elder wakes in her place.
	"carmilla": {
		"name": "Queen Carmilla", "sprite": "bosses/carmilla", "role": "skirmisher", "rank": "boss",
		"hp": 1050.0, "damage": 12.0, "interval": 1.1,  # TUNING (not in GDD)
		"range": 1.2, "speed": 50.0, "radius": 18.0, "mass": 8.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "carmilla",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.85, 0.75],  # TUNING (not in GDD)
			"attacks": [["mist", 1], ["nobles", 2], ["buffet", 3]],  # Necropathy the Mist Dance, the Court, the Elder's wing buffet
			"mist_r_tiles": 1.6, "mist_tele_s": 0.9, "mist_mult": 2.0,  # TUNING (not in GDD)
			"nobles": 2, "noble_kind": "vampire_noble", "noble_gap_px": 34.0,  # Necropathy nobles step out beside her
			"elder_kind": "carmilla_elder", "elder_dmg_mult": 1.3, "elder_heal": 0.15,  # TUNING (not in GDD) the Waking: x damage, max HP share healed
			"buffet_r_tiles": 2.4, "buffet_tele_s": 1.1, "buffet_mult": 1.8, "buffet_stun_s": 0.8,  # Necropathy wing buffet; TUNING
			"cast_pose_s": 0.6,  # TUNING (not in GDD)
		},
	},
	# The Elder, the Bat-Winged Horror (Carmilla's kit swaps to this row at phase 3; never in a table).
	"carmilla_elder": {
		"name": "The Elder", "sprite": "bosses/elder", "role": "frontline", "rank": "boss",
		"hp": 1050.0, "damage": 12.0, "interval": 1.2,  # TUNING (not in GDD) hp / damage unused (the kit keeps hers, x elder_dmg_mult)
		"range": 1.4, "speed": 40.0, "radius": 26.0, "mass": 12.0, "armour": 0.3,  # Gravewatch horror radius 30, speed 22; TUNING
		"attack": "melee", "sound": "enemy_hit",
	},
}
