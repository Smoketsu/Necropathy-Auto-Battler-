## Act V, the Shogunate of the Rising Sun (GDD §7.3; Necropathy's Act V,
## Gravewatch's scripts/data/acts/shogunate_act_data.gd): ashigaru ranks,
## samurai duelists, teppo volleys, ninja from the shadows, oni and yokai, and
## the gods of the land. Read by Campaign (CampaignData.ACT_FILES): ACT (the act
## row), STAGES (its three stages, CampaignData.STAGES keys) and KINDS (its enemy
## kinds, UnitData / EnemyData keys). Sprites are Necropathy's shogunate/ and
## bosses/ art (copied from Gravewatch). Relative stats only: HP and damage are
## E_0 values on Act I's scale. Data only, no logic.
##
## Traits of this act (scripts/enemies/traits/shogunate/, trait_args documented there):
##   shogunate/ambush   — From the Shadows: once, the ninja blinks behind the undead lines.
##   shogunate/grapple  — every Nth blow holds its target (a stun).
##   shogunate/smash    — every Nth blow smashes a telegraphed circle (stun).
##   shogunate/cavalry  — a telegraphed charge every few seconds (BossKit.charge).
##   shogunate/kitsune  — conjures fox-fire illusions (shogunate/fox_fire fades).
##   city/super "smoke" — the kunoichi's smoke bombs (shared with Nightjar).
## Kits (scripts/enemies/bosses/): shuten_doji, general_left, kirin, kage, shogun, amaterasu.
extends RefCounted

## The act row (CampaignData.ACTS keys, plus position / rule_id / rule_args).
const ACT: Dictionary = {
	"id": "shogunate", "name": "the Shogunate of the Rising Sun", "numeral": "V",  # GDD §7.3
	"position": 5,  # GDD §7.3 Part I, the fifth act (waves 121-150 once Acts II-III exist)
	"stages": ["province", "kurogane", "sun_road"],  # GDD §7.3 (Necropathy's Act V stages)
	"rule": "The Draw: the first enemy hit each wave is a heavy iai cut",  # GDD §5.2
	"rule_kinds": ["samurai", "kiba_musha", "sohei"],  # TUNING (not in GDD) the duelists weigh more in waves 6-9
	"rule_id": "draw",  # GDD §5.2
	"rule_args": {
		"draw_mult": 3.0,  # TUNING (not in GDD) damage x of an iai cut
		"draws": 1,  # GDD §5.2 "the first enemy hit each wave"
		"draws_full": 3,  # TUNING (not in GDD) cuts in waves 6-9 ("the act's rule at full strength", GDD §7.1)
	},
}

## Stage id -> row (CampaignData.STAGES keys).
const STAGES: Dictionary = {
	"province": {
		"name": "the Burning Province", "floor": "tiles/province_paddies",  # GDD §7.3 (Necropathy province; Gravewatch tile)
		"miniboss": "shuten_doji", "boss": "kage",  # GDD §7.2 / Gravewatch CLAUDE.md Act V row
		"table": {
			"frontline": [["ashigaru", 3.0, 1], ["samurai", 1.5, 1], ["oni", 1.0, 4]],  # TUNING (not in GDD)
			"skirmisher": [["ninja", 2.0, 1], ["kappa", 1.5, 2]],  # TUNING (not in GDD)
			"ranged": [["teppo_gunner", 1.0, 2]],  # TUNING (not in GDD)
		},
	},
	"kurogane": {
		"name": "Castle Kurogane", "floor": "tiles/kurogane_courtyard",  # GDD §7.3 (Necropathy kurogane; Gravewatch tile)
		"miniboss": "general_left", "boss": "shogun",  # GDD §7.2 / Gravewatch CLAUDE.md Act V row
		"table": {
			"frontline": [["ashigaru", 2.0, 1], ["samurai", 2.0, 1]],  # TUNING (not in GDD)
			"skirmisher": [["kiba_musha", 1.5, 2], ["kunoichi", 1.0, 3]],  # TUNING (not in GDD)
			"ranged": [["teppo_gunner", 1.5, 1]],  # TUNING (not in GDD)
			"support": [["hatamoto", 1.0, 2]],  # TUNING (not in GDD)
		},
	},
	"sun_road": {
		"name": "the Road to the Sun", "floor": "tiles/sun_road_steps",  # GDD §7.3 (Necropathy sun_road; Gravewatch tile)
		"miniboss": "kirin", "boss": "amaterasu",  # GDD §7.2 / Gravewatch CLAUDE.md Act V row
		"table": {
			"frontline": [["sohei", 2.0, 1], ["samurai", 1.5, 1], ["oni", 1.0, 3]],  # TUNING (not in GDD)
			"skirmisher": [["onryo", 2.0, 1], ["kiba_musha", 1.0, 1]],  # TUNING (not in GDD)
			"caster": [["kitsune", 1.0, 2]],  # TUNING (not in GDD)
			"ranged": [["teppo_gunner", 1.0, 1]],  # TUNING (not in GDD)
		},
	},
}

## Kind id -> row (UnitData / EnemyData keys; trait_args documented in the trait files).
const KINDS: Dictionary = {
	# Spear levies in wide ranks (Necropathy "Ashigaru | Fodder"): the yari reaches a little further.
	"ashigaru": {
		"name": "Ashigaru", "sprite": "shogunate/ashigaru", "role": "frontline", "rank": "fodder",
		"hp": 55.0, "damage": 5.0, "interval": 1.1,  # TUNING (not in GDD) Gravewatch 72 / 6
		"range": 1.5, "speed": 50.0, "radius": 10.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Katana duelist (Necropathy "Samurai"): the act's rule kind (The Draw).
	"samurai": {
		"name": "Samurai", "sprite": "shogunate/samurai", "role": "frontline", "rank": "elite",
		"hp": 115.0, "damage": 12.0, "interval": 1.2,  # TUNING (not in GDD) Gravewatch 200 / 12
		"range": 1.0, "speed": 52.0, "radius": 11.0, "mass": 1.6, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Arquebus line (Necropathy "Teppo Gunner"): a slow, heavy volley from far away.
	"teppo_gunner": {
		"name": "Teppo Gunner", "sprite": "shogunate/teppo_gunner", "role": "ranged", "rank": "fodder",
		"hp": 32.0, "damage": 13.0, "interval": 3.5,  # TUNING (not in GDD) Necropathy volley every 6 s
		"range": 5.0, "speed": 44.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/iron_shell", "shot_speed": 560.0,  # TUNING (not in GDD)
		"prefers": {"caster": 0.3, "support": 0.3},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# From the Shadows (Necropathy "Ninja"): appears behind the undead lines.
	"ninja": {
		"name": "Ninja", "sprite": "shogunate/ninja", "role": "skirmisher", "rank": "fodder",
		"hp": 40.0, "damage": 8.0, "interval": 0.9,  # TUNING (not in GDD)
		"range": 1.0, "speed": 70.0, "radius": 9.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.4, "support": 0.4, "ranged": 0.3},  # TUNING (not in GDD)
		"trait": "shogunate/ambush", "trait_args": {"at_s": 2.5, "behind_px": 26.0},  # TUNING (not in GDD)
	},
	# Kappa (Necropathy): a river imp that grapples the body it fights.
	"kappa": {
		"name": "Kappa", "sprite": "shogunate/kappa", "role": "skirmisher", "rank": "fodder",
		"hp": 50.0, "damage": 6.0, "interval": 1.0,  # TUNING (not in GDD)
		"range": 1.0, "speed": 62.0, "radius": 9.0, "mass": 0.9, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/grapple", "trait_args": {"every": 3, "hold_s": 1.2},  # TUNING (not in GDD) Gravewatch grapple_every 3, 1.4 s
	},
	# Oni (Necropathy): an iron kanabō; every third blow smashes the ground.
	"oni": {
		"name": "Oni", "sprite": "shogunate/oni", "role": "frontline", "rank": "elite",
		"hp": 230.0, "damage": 17.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 1.1, "speed": 32.0, "radius": 15.0, "mass": 5.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/smash", "trait_args": {"every": 3, "r_tiles": 1.4, "tele_s": 0.6, "mult": 1.6, "stun_s": 1.0},  # TUNING (not in GDD) Gravewatch smash_every 3
	},
	# Onryō (Necropathy): a vengeful ghost whose touch saps the will (weaken).
	"onryo": {
		"name": "Onryo", "sprite": "shogunate/onryo", "role": "skirmisher", "rank": "fodder",
		"hp": 32.0, "damage": 4.0, "interval": 1.0,  # TUNING (not in GDD)
		"range": 1.0, "speed": 56.0, "radius": 9.0, "mass": 0.5, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"hit_status": ["weaken", 2.5, 0.5],  # TUNING (not in GDD) a chill of dread: x0.875 damage out
	},
	# Kunoichi (Necropathy): smoke bombs that blind the undead around her.
	"kunoichi": {
		"name": "Kunoichi", "sprite": "shogunate/kunoichi", "role": "skirmisher", "rank": "elite",
		"hp": 100.0, "damage": 10.0, "interval": 1.0,  # TUNING (not in GDD)
		"range": 1.0, "speed": 66.0, "radius": 11.0, "mass": 1.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"caster": 0.4, "support": 0.4},  # TUNING (not in GDD)
		"trait": "city/super",
		"trait_args": {"power": "smoke", "first_s": 2.0, "every_s": 8.0, "smoke_r_tiles": 2.2, "smoke_tele_s": 0.8, "smoke_weaken_s": 3.0},  # TUNING (not in GDD) Gravewatch smoke_every 8, "blind summons 2 s"
	},
	# Hatamoto (Necropathy): the banner guard; soldiers near him march and strike faster.
	"hatamoto": {
		"name": "Hatamoto", "sprite": "shogunate/hatamoto", "role": "support", "rank": "elite",
		"hp": 120.0, "damage": 8.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 44.0, "radius": 12.0, "mass": 1.5, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "aura", "trait_args": {"status": "rally", "radius_tiles": 3.0, "every_ticks": 5, "seconds": 0.6},  # TUNING (not in GDD) Gravewatch banner_aura 100 px
	},
	# Kiba-musha (Necropathy): a mounted samurai; a telegraphed charge breaks through.
	"kiba_musha": {
		"name": "Kiba-musha", "sprite": "shogunate/kiba_musha", "role": "skirmisher", "rank": "elite",
		"hp": 130.0, "damage": 13.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.0, "speed": 64.0, "radius": 14.0, "mass": 3.0, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/cavalry",
		"trait_args": {"first_s": 2.5, "every_s": 8.0, "charge_tele_s": 0.8, "charge_s": 0.5, "charge_len_tiles": 6.0,
			"charge_w_px": 6.0, "charge_mult": 1.5, "charge_stun_s": 0.4},  # TUNING (not in GDD) Gravewatch charge every 9 s
	},
	# Kitsune (Necropathy): conjures fox-fire illusions of herself.
	"kitsune": {
		"name": "Kitsune", "sprite": "shogunate/kitsune", "role": "caster", "rank": "elite",
		"hp": 95.0, "damage": 8.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 3.0, "speed": 46.0, "radius": 11.0, "mass": 0.9, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 300.0, "splash": 1.0,  # TUNING (not in GDD) fox-fire bolts
		"sound": "mage_burst",
		"trait": "shogunate/kitsune", "trait_args": {"first_s": 3.0, "every_s": 9.0, "count": 2, "max": 4, "kind": "fox_fire", "gap_px": 28.0, "conjure_tele_s": 0.5},  # TUNING (not in GDD) Gravewatch count 2, max 4
	},
	# A fox-fire illusion: soaks blows, fades after a while.
	"fox_fire": {
		"name": "Fox-fire Illusion", "sprite": "shogunate/kitsune", "role": "skirmisher", "rank": "fodder",
		"hp": 40.0, "damage": 2.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 56.0, "radius": 10.0, "mass": 0.6, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shogunate/fox_fire", "trait_args": {"life_s": 9.0},  # TUNING (not in GDD) Gravewatch life 9 s
	},
	# Sōhei (Necropathy): warrior monk; the naginata strikes from reach.
	"sohei": {
		"name": "Sohei", "sprite": "shogunate/sohei", "role": "frontline", "rank": "elite",
		"hp": 120.0, "damage": 13.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.8, "speed": 44.0, "radius": 12.0, "mass": 2.0, "armour": 0.2,  # TUNING (not in GDD) Gravewatch reach 60 px
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"frontline": 0.3},  # TUNING (not in GDD)
	},
	# ---------------------------------------------------------------- minibosses (wave 5)
	# The Burning Province's (Necropathy shuten_doji): an oni smash and sake barrels lobbed at the lines.
	"shuten_doji": {
		"name": "Shuten-doji, the Oni King", "sprite": "shogunate/shuten_doji", "role": "frontline", "rank": "miniboss",
		"hp": 640.0, "damage": 14.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 1.3, "speed": 30.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "shuten_doji",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.5, "attacks": [["barrels", 1], ["smash", 1]],  # TUNING (not in GDD)
			"smash_r_tiles": 2.0, "smash_tele_s": 1.0, "smash_mult": 2.0, "smash_stun_s": 1.0,  # TUNING (not in GDD)
			"barrels": 2, "barrel_r_tiles": 1.5, "barrel_tele_s": 1.4, "barrel_mult": 1.8, "barrel_sprite": "projectiles/corpse_boulder",  # TUNING (not in GDD) Gravewatch barrels 2
		},
	},
	# Castle Kurogane's (Necropathy general_left): a cavalry charge, then a war cry for his riders.
	"general_left": {
		"name": "The General of the Left", "sprite": "shogunate/general_left", "role": "frontline", "rank": "miniboss",
		"hp": 600.0, "damage": 14.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 1.2, "speed": 44.0, "radius": 20.0, "mass": 9.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "general_left",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 5.0, "attacks": [["charge", 1], ["war_cry", 1]],  # TUNING (not in GDD)
			"charge_tele_s": 0.9, "charge_s": 0.55, "charge_len_tiles": 8.0, "charge_w_px": 10.0, "charge_mult": 1.9, "charge_stun_s": 0.6,  # TUNING (not in GDD) Gravewatch charges 2
			"cry_r_tiles": 4.0, "cry_s": 5.0,  # TUNING (not in GDD) rally on every ally within reach
		},
	},
	# The Road to the Sun's (Necropathy kirin): a dazzling flash and a blessing on its kin.
	"kirin": {
		"name": "The Kirin", "sprite": "shogunate/kirin", "role": "frontline", "rank": "miniboss",
		"hp": 600.0, "damage": 13.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.2, "speed": 46.0, "radius": 20.0, "mass": 8.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "kirin",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["dazzle", 1], ["blessing", 1]],  # TUNING (not in GDD)
			"dazzle_r_tiles": 2.6, "dazzle_tele_s": 1.0, "dazzle_mult": 1.3, "dazzle_weaken_s": 3.0, "dazzle_stun_s": 0.5,  # TUNING (not in GDD) Gravewatch: dazzles in 140 px
			"bless_r_tiles": 3.5, "bless_s": 6.0,  # TUNING (not in GDD) Gravewatch ward 0.7 within 110 px for 6 s
		},
	},
	# ---------------------------------------------------------------- bosses (wave 10)
	# Kage, Mistress of the Hidden Hand (Necropathy): shadow clones, a shadow strike, smoke.
	"kage": {
		"name": "Kage, Mistress of the Hidden Hand", "sprite": "bosses/kage", "role": "skirmisher", "rank": "boss",
		"hp": 900.0, "damage": 13.0, "interval": 1.0,  # TUNING (not in GDD)
		"range": 1.0, "speed": 50.0, "radius": 16.0, "mass": 6.0, "armour": 0.2,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "kage",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 4.5, "phase_cooldown": [1.0, 0.85, 0.75],  # TUNING (not in GDD)
			"attacks": [["split", 1], ["shadow_strike", 1], ["smoke", 2]],  # GDD §7.2 (Necropathy's clones, strike and smoke)
			"clones": [2, 3, 3], "clone_kind": "kage_clone", "clone_gap_px": 36.0, "clone_tele_s": 0.8, "clone_max": 4,  # TUNING (not in GDD) Gravewatch clones 2 / 3
			"hidden_mult": 0.5,  # TUNING (not in GDD) from phase 2, share of a hit she takes while a shadow stands (Gravewatch hidden_mult)
			"strike_tele_s": 0.8, "strike_s": 0.3, "strike_w_px": 8.0, "strike_mult": 2.2,  # TUNING (not in GDD)
			"smoke_r_tiles": 1.8, "smoke_tele_s": 1.2, "smoke_mult": 1.2, "smoke_weaken_s": 4.0,  # TUNING (not in GDD) Gravewatch smoke_radius 110 px
		},
	},
	# Kage's shadow clone: her very look; weaker.
	"kage_clone": {
		"name": "Shadow of Kage", "sprite": "bosses/kage", "role": "frontline", "rank": "fodder",
		"hp": 150.0, "damage": 7.0, "interval": 1.0,  # TUNING (not in GDD) Gravewatch 380 / 12
		"range": 1.0, "speed": 48.0, "radius": 14.0, "mass": 3.0, "armour": 0.1,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
	},
	# Shogun Kurogane (Necropathy): his regiments march, he draws the blade; under a third he duels.
	"shogun": {
		"name": "Shogun Kurogane", "sprite": "bosses/shogun", "role": "frontline", "rank": "boss",
		"hp": 1000.0, "damage": 15.0, "interval": 1.1,  # TUNING (not in GDD)
		"range": 1.3, "speed": 38.0, "radius": 20.0, "mass": 10.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "shogun",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.0, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.9, 0.5],  # TUNING (not in GDD) the duel: cuts twice as often
			"attacks": [["regiment", 1], ["iai", 1]],  # GDD §7.2 (Necropathy's regiments and iai duel)
			"regiments": [["ashigaru", 3], ["teppo_gunner", 2], ["samurai", 2], ["kiba_musha", 2]],  # TUNING (not in GDD) Gravewatch's six regiments, cut down
			"squad_tele_s": 1.0, "squad_gap_px": 30.0,  # TUNING (not in GDD)
			"guard_mult": 0.5,  # TUNING (not in GDD) phase 2: share of a hit he takes while a regiment soldier stands (Gravewatch guard_mult 0.1)
			"iai_len_tiles": 6.0, "iai_w_px": 22.0, "iai_tele_s": 0.8, "iai_mult": 2.6,  # TUNING (not in GDD) Gravewatch cut_reach 150 px
		},
	},
	# Amaterasu, the Sun Goddess (Necropathy): the mirror's beam, the noon suns, the eclipse.
	"amaterasu": {
		"name": "Amaterasu, the Sun Goddess", "sprite": "bosses/amaterasu", "role": "caster", "rank": "boss",
		"hp": 1000.0, "damage": 11.0, "interval": 1.4,  # TUNING (not in GDD)
		"range": 3.0, "speed": 34.0, "radius": 20.0, "mass": 8.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 320.0, "splash": 1.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"kit": "amaterasu",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 (Necropathy noon_hp 0.66, sunset_hp 0.33)
			"first_s": 2.5, "cooldown_s": 4.8, "phase_cooldown": [1.0, 0.9, 0.8],  # TUNING (not in GDD)
			"attacks": [["mirror_beam", 1], ["suns", 2], ["eclipse", 3]],  # GDD §7.2 (dawn: the mirror; noon: the suns; sunset: the eclipse)
			"beam_len_tiles": 10.0, "beam_w_px": 34.0, "beam_tele_s": 1.2, "beam_mult": 2.4,  # TUNING (not in GDD)
			"suns": [2, 3, 4], "sun_r_tiles": 1.3, "sun_tele_s": 1.6, "sun_mult": 2.0,  # TUNING (not in GDD) Gravewatch shell_count 2, 60 px
			"eclipse_r_tiles": 3.4, "eclipse_tele_s": 1.8, "eclipse_mult": 2.4, "eclipse_weaken_s": 4.0,  # TUNING (not in GDD)
			"cast_pose_s": 0.6,  # TUNING (not in GDD)
		},
	},
}
