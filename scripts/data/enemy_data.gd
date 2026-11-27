## EnemyData: the enemy kinds (GDD §5.2, §7). Each stage's enemy table, miniboss
## and boss live in CampaignData.STAGES. A later act puts its kinds in its own
## data file (const KINDS of scripts/data/acts/<act_id>_act_data.gd, listed in
## CampaignData.ACT_FILES); KINDS at the end is Act I's rows merged with theirs at load.
## Rows use exactly UnitData's keys (documented there: "trait", "kit" and their
## args are the enemy-only ones), plus:
##   rank   — "fodder" | "elite" | "miniboss" | "boss" (boss_half statuses, boss
##            mark rule, the view's bars and poses). A "boss" / "miniboss" row has a "kit".
## Names, sprites and relative strength come from Necropathy's
## scripts/data/enemy_data.gd (the Crimson Covenant, Act I), retuned for
## grid fights: HP and damage are E_0, the wave-1 values; the wave curve
## (EconomyData.ENEMY_GROWTH) multiplies them. Data only, no logic.
class_name EnemyData
extends RefCounted

## Act I's kind id -> row (UnitData keys + rank).
const COVENANT_KINDS: Dictionary = {
	# Necropathy: "Weak basic infantry, mass waves."
	"recruit": {
		"name": "Covenant Recruit", "sprite": "enemies/recruit", "role": "skirmisher", "rank": "fodder",
		"hp": 24.0,  # TUNING (not in GDD) Necropathy 14, x1.7 for grid fights
		"damage": 4.0,  # TUNING (not in GDD)
		"interval": 1.0,  # TUNING (not in GDD) Necropathy attack_interval
		"range": 1.0, "speed": 58.0, "radius": 9.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD) Necropathy speed / radius
		"attack": "melee", "sound": "enemy_hit",
	},
	# Necropathy: "moderate damage resistance".
	"footman": {
		"name": "Crimson Footman", "sprite": "enemies/footman", "role": "frontline", "rank": "fodder",
		"hp": 60.0,  # TUNING (not in GDD) Necropathy 36
		"damage": 6.0,  # TUNING (not in GDD)
		"interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 50.0, "radius": 11.0, "mass": 1.0, "armour": 0.3,  # TUNING (not in GDD) Necropathy armor 0.3
		"attack": "melee", "sound": "enemy_hit",
	},
	"archer": {
		"name": "Zealous Archer", "sprite": "enemies/archer", "role": "ranged", "rank": "fodder",
		"hp": 26.0,  # TUNING (not in GDD) Necropathy 18
		"damage": 6.0,  # TUNING (not in GDD)
		"interval": 2.2,  # TUNING (not in GDD)
		"range": 4.0, "speed": 55.0, "radius": 9.0, "mass": 0.7, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/enemy_arrow", "shot_speed": 330.0,  # TUNING (not in GDD) Necropathy 230 px/s
		"prefers": {"caster": 0.4, "support": 0.4},  # TUNING (not in GDD)
		"sound": "spear_cast",
	},
	# GDD §5.2 Act I rule: "Chaplains heal".
	"chaplain": {
		"name": "Covenant Chaplain", "sprite": "enemies/chaplain", "role": "support", "rank": "fodder",
		"hp": 44.0,  # TUNING (not in GDD) Necropathy 32
		"damage": 3.0,  # TUNING (not in GDD)
		"heal": 9.0,  # TUNING (not in GDD) Necropathy heal_amount 3, every 5 s
		"interval": 2.5,  # TUNING (not in GDD)
		"range": 3.0, "speed": 48.0, "radius": 10.0, "mass": 0.8, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/priest_bolt", "shot_speed": 300.0,  # TUNING (not in GDD)
	},
	# GDD §5.2 Act I rule: "Purifiers deal bonus damage to undead".
	"purifier": {
		"name": "Purifier", "sprite": "enemies/purifier", "role": "skirmisher", "rank": "fodder",
		"hp": 36.0,  # TUNING (not in GDD) Necropathy 26, fragile on purpose
		"damage": 6.0,  # TUNING (not in GDD)
		"interval": 1.0,  # TUNING (not in GDD)
		"range": 1.0, "speed": 66.0, "radius": 10.0, "mass": 0.9, "armour": 0.0,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"undead_mult": 1.5,  # GDD §5.2 / Necropathy undead_damage_mult 1.5
		"prefers": {"support": 0.3, "caster": 0.3},  # TUNING (not in GDD)
	},
	# Necropathy: "Heavy charging melee" (the charge is a later boss-kit style ability).
	"templar": {
		"name": "Templar Knight", "sprite": "enemies/templar", "role": "frontline", "rank": "elite",
		"hp": 120.0,  # TUNING (not in GDD) Necropathy 65
		"damage": 11.0,  # TUNING (not in GDD)
		"interval": 1.3,  # TUNING (not in GDD)
		"range": 1.0, "speed": 46.0, "radius": 13.0, "mass": 3.0, "armour": 0.3,  # TUNING (not in GDD) Necropathy mass 3 / armor 0.3
		"attack": "melee", "sound": "enemy_hit",
	},
	# ------------------------------------------------ The Crimson March (Necropathy MarchEnemyData)
	# "Takes less damage from the front".
	"shieldbearer": {
		"name": "Covenant Shieldbearer", "sprite": "enemies/shieldbearer", "role": "frontline", "rank": "fodder",
		"hp": 70.0, "damage": 5.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 44.0, "radius": 11.0, "mass": 1.5, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "shield_front", "trait_args": {"front_mult": 0.55},  # TUNING (not in GDD) Necropathy front 0.5
	},
	# "Hits blockers hard, long reach" (Necropathy 12 px reach, heavy armour).
	"halberdier": {
		"name": "Crimson Halberdier", "sprite": "enemies/halberdier", "role": "frontline", "rank": "elite",
		"hp": 105.0, "damage": 12.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 1.6, "speed": 42.0, "radius": 12.0, "mass": 2.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"prefers": {"frontline": 0.4},  # TUNING (not in GDD) hits blockers
	},
	# "Nearby enemies move faster".
	"banner_bearer": {
		"name": "Banner Bearer", "sprite": "enemies/banner_bearer", "role": "support", "rank": "elite",
		"hp": 80.0, "damage": 4.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.0, "speed": 44.0, "radius": 12.0, "mass": 1.2, "armour": 0.15,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "aura", "trait_args": {"status": "rally", "radius_tiles": 3.0, "every_ticks": 5, "seconds": 0.6},  # TUNING (not in GDD) Necropathy 90 px
	},
	# "Lash hits two blockers in a line" (Necropathy battle_sister: a 62 px lash).
	"battle_sister": {
		"name": "Sister of the Scourge", "sprite": "enemies/battle_sister", "role": "skirmisher", "rank": "elite",
		"hp": 75.0, "damage": 8.0, "interval": 1.1,  # TUNING (not in GDD)
		"range": 1.4, "speed": 68.0, "radius": 10.0, "mass": 0.9, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "lash", "trait_args": {"reach_px": 40.0, "second_mult": 1.0},  # TUNING (not in GDD)
	},
	# ------------------------------------------------ The Sanctum of Judgment (Necropathy SanctumEnemyData)
	# "Flat armour 6": the heaviest plate of the act.
	"sanctified_sentinel": {
		"name": "Sanctified Sentinel", "sprite": "enemies/sanctified_sentinel", "role": "frontline", "rank": "elite",
		"hp": 150.0, "damage": 12.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 1.2, "speed": 36.0, "radius": 15.0, "mass": 4.0, "armour": 0.5,  # TUNING (not in GDD) DECISIONS C9
		"attack": "melee", "sound": "enemy_hit",
	},
	# "Holy zones, suppression": radiant blasts that weaken (DECISIONS C9).
	"radiant_inquisitor": {
		"name": "Radiant Inquisitor", "sprite": "enemies/radiant_inquisitor", "role": "caster", "rank": "elite",
		"hp": 70.0, "damage": 8.0, "interval": 2.2,  # TUNING (not in GDD)
		"range": 3.0, "speed": 46.0, "radius": 12.0, "mass": 0.9, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 300.0, "splash": 1.2,  # TUNING (not in GDD)
		"hit_status": ["weaken", 3.0, 0.6],  # TUNING (not in GDD) suppression
		"prefers": {"caster": 0.3, "support": 0.3, "ranged": 0.3},  # TUNING (not in GDD)
		"sound": "mage_burst",
	},
	# "Heals and revives" (the revive is not kept: DECISIONS C9).
	"high_confessor": {
		"name": "High Confessor", "sprite": "enemies/high_confessor", "role": "support", "rank": "elite",
		"hp": 80.0, "damage": 4.0, "heal": 14.0, "interval": 2.2,  # TUNING (not in GDD)
		"range": 3.0, "speed": 42.0, "radius": 12.0, "mass": 0.9, "armour": 0.05,  # TUNING (not in GDD)
		"attack": "shot", "shot": "projectiles/radiant_bolt", "shot_speed": 300.0,  # TUNING (not in GDD)
	},
	# "20% ward aura on nearby enemies".
	"sun_paladin": {
		"name": "Sun Paladin", "sprite": "enemies/sun_paladin", "role": "frontline", "rank": "elite",
		"hp": 150.0, "damage": 13.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.0, "speed": 42.0, "radius": 14.0, "mass": 3.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"trait": "aura", "trait_args": {"status": "sun_ward", "radius_tiles": 3.0, "every_ticks": 5, "seconds": 0.6},  # TUNING (not in GDD) Necropathy 110 px
	},
	# ------------------------------------------------ Minibosses (wave 5 of each stage; GDD §7.1)
	# The Graveyard's (Gravewatch's pick): the Covenant Inquisitor. Kit: Condemn.
	"inquisitor": {
		"name": "Covenant Inquisitor", "sprite": "enemies/inquisitor", "role": "frontline", "rank": "miniboss",
		"hp": 500.0, "damage": 12.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.2, "speed": 40.0, "radius": 17.0, "mass": 6.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "inquisitor",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 6.0, "attacks": [["condemn", 1]],  # TUNING (not in GDD)
			"condemn_r_tiles": 1.6, "condemn_tele_s": 1.3, "condemn_mult": 1.8, "condemn_weaken_s": 4.0,  # TUNING (not in GDD)
		},
	},
	# The Crimson March's (Gravewatch's pick): a Templar commander. Kit: the Templar charge.
	"templar_commander": {
		"name": "Templar Commander", "sprite": "enemies/templar", "role": "frontline", "rank": "miniboss",
		"hp": 550.0, "damage": 12.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.0, "speed": 44.0, "radius": 16.0, "mass": 6.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "templar_commander",
		"kit_args": {
			"first_s": 2.5, "cooldown_s": 6.5, "attacks": [["charge", 1]],  # TUNING (not in GDD)
			"charge_tele_s": 0.9, "charge_s": 0.45, "charge_len_tiles": 8.0, "charge_w_px": 8.0,  # TUNING (not in GDD)
			"charge_mult": 1.8, "charge_stun_s": 0.5,  # TUNING (not in GDD)
		},
	},
	# The Sanctum's (Necropathy cathedral_guardian: slams, a sweeping beam).
	"cathedral_guardian": {
		"name": "Cathedral Guardian", "sprite": "enemies/cathedral_guardian", "role": "frontline", "rank": "miniboss",
		"hp": 650.0, "damage": 11.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 1.3, "speed": 30.0, "radius": 24.0, "mass": 10.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "cathedral_guardian",
		"kit_args": {
			"first_s": 3.0, "cooldown_s": 5.5, "attacks": [["slam", 1], ["beam", 1]],  # TUNING (not in GDD)
			"slam_r_tiles": 2.4, "slam_tele_s": 1.1, "slam_mult": 2.0, "slam_stun_s": 0.6,  # TUNING (not in GDD)
			"beam_len_tiles": 10.0, "beam_w_px": 14.0, "beam_tele_s": 1.2, "beam_mult": 1.6,  # TUNING (not in GDD)
		},
	},
	# ------------------------------------------------ Stage bosses (wave 10; GDD §7.2)
	# Sir Alaric, the Gravebreaker: Hammerfall and Divine Charge.
	"alaric": {
		"name": "Sir Alaric", "sprite": "bosses/alaric", "role": "frontline", "rank": "boss",
		"hp": 800.0, "damage": 12.0, "interval": 1.3,  # TUNING (not in GDD)
		"range": 1.3, "speed": 42.0, "radius": 22.0, "mass": 10.0, "armour": 0.3,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "alaric",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2 "usually 66% and 33%"
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.8, 0.65],  # TUNING (not in GDD)
			"attacks": [["hammerfall", 1], ["charge", 1]],  # GDD §7.2 "Hammerfall and Divine Charge"
			"hammer_r_tiles": 1.8, "hammer_tele_s": 1.2, "hammer_mult": 2.0, "hammer_stun_s": 1.0,  # TUNING (not in GDD)
			"hammer_count": [1, 2, 3],  # TUNING (not in GDD) circles per Hammerfall in phases 1, 2, 3
			"charge_tele_s": 1.0, "charge_s": 0.5, "charge_len_tiles": 9.0, "charge_w_px": 10.0,  # TUNING (not in GDD)
			"charge_mult": 2.0, "charge_stun_s": 0.5,  # TUNING (not in GDD)
		},
	},
	# Marshal Vael, the Crimson Bulwark: Radiant Cleave, Shieldwall, Crusader's Command.
	"vael": {
		"name": "Marshal Vael", "sprite": "bosses/vael", "role": "frontline", "rank": "boss",
		"hp": 900.0, "damage": 12.0, "interval": 1.2,  # TUNING (not in GDD)
		"range": 1.3, "speed": 42.0, "radius": 20.0, "mass": 10.0, "armour": 0.35,  # TUNING (not in GDD)
		"attack": "melee", "sound": "enemy_hit",
		"kit": "vael",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.5, "cooldown_s": 5.0, "phase_cooldown": [1.0, 0.85, 0.7],  # TUNING (not in GDD)
			"attacks": [["radiant_cleave", 1], ["shieldwall", 2]],  # TUNING (not in GDD) Necropathy VAEL kit
			"cleave_r_tiles": 3.2, "cleave_half_deg": 55.0, "cleave_tele_s": 1.0, "cleave_mult": 2.0,  # TUNING (not in GDD) Necropathy cleave sector
			"wall_s": 4.0,  # TUNING (not in GDD) Necropathy Shieldwall 4 s
			"command_squad": [["footman", 2], ["shieldbearer", 2]],  # TUNING (not in GDD) Crusader's Command at phase 3
			"command_tele_s": 1.0, "command_gap_px": 30.0,  # TUNING (not in GDD)
		},
	},
	# Grand Inquisitor Seraphine: Divine Judgment, her blink, the Judgment nova; attendants.
	"seraphine": {
		"name": "Grand Inquisitor Seraphine", "sprite": "bosses/seraphine", "role": "caster", "rank": "boss",
		"hp": 850.0, "damage": 10.0, "interval": 1.6,  # TUNING (not in GDD)
		"range": 3.0, "speed": 38.0, "radius": 18.0, "mass": 8.0, "armour": 0.25,  # TUNING (not in GDD)
		"attack": "blast", "shot": "projectiles/radiant_bolt", "shot_speed": 300.0, "splash": 1.0,  # TUNING (not in GDD)
		"sound": "mage_burst",
		"kit": "seraphine",
		"kit_args": {
			"phases": [0.66, 0.33],  # GDD §7.2
			"first_s": 2.0, "cooldown_s": 4.5, "phase_cooldown": [1.0, 0.85, 0.75],  # TUNING (not in GDD)
			"attacks": [["divine_judgment", 1], ["blink", 2], ["judgment_nova", 3]],  # GDD §7.2 "Seraphine's Divine Judgment"
			"judgment_count": [3, 4, 5], "judgment_r_tiles": 1.3, "judgment_tele_s": 1.4, "judgment_mult": 2.2,  # TUNING (not in GDD)
			"blink_tiles": 3.0,  # TUNING (not in GDD) px from her target she reappears (x TILE_PX)
			"nova_r_tiles": 3.2, "nova_tele_s": 1.6, "nova_mult": 2.8,  # TUNING (not in GDD)
			"attendants": 2, "attendant_kind": "high_confessor", "attendant_gap_px": 34.0,  # TUNING (not in GDD) Necropathy: High Confessor attendants, at phase 2
			"cast_pose_s": 0.6,  # TUNING (not in GDD)
		},
	},
}

## Every enemy kind id -> row: COVENANT_KINDS, then each CampaignData.ACT_FILES script's KINDS.
static var KINDS: Dictionary = _merged()


## COVENANT_KINDS + every act file's KINDS (load-time merge).
static func _merged() -> Dictionary:
	var out: Dictionary = COVENANT_KINDS.duplicate()
	for f: GDScript in CampaignData.ACT_FILES:
		out.merge(f.get_script_constant_map()["KINDS"])
	return out
