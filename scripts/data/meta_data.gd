## MetaData: every tunable number of the incremental layer outside the
## Ossuary rows (GDD §5.4, §9.1, §9.4): the save file, the offline estimate,
## the Reckoning's Soul Ash formula, difficulty levels, the Profane Oath and
## the multi-descent bot's policy. Logic lives in scripts/meta/ and
## scripts/save/; this file holds data only.
class_name MetaData
extends RefCounted

# --- Save -------------------------------------------------------------------------------

## Current save format version (SaveGame.migrate() brings older files up to it).
## Version 1 stored the Soul Ash as "ash" and had no lifetime / farm sections;
## version 2 had no prestige-II block ("p2": Lichdom, automation, masteries, Last Claim, trials). Range >= 1.
const SAVE_VERSION: int = 4  # TUNING (not in GDD) DECISIONS M1, L8, O3
## The save file (JSON). Own user:// (DECISIONS D4).
const SAVE_PATH: String = "user://ossuary_save.json"  # TUNING (not in GDD)
## The backup slot: the previous good save, copied before each overwrite and
## read when the main file fails to parse.
const BACKUP_PATH: String = "user://ossuary_save.bak.json"  # TUNING (not in GDD)

# --- Offline (GDD §5.4) -----------------------------------------------------------------

## Farm fights remembered for the offline estimate (the ring). Range 1-100.
const FARM_RING: int = 10  # GDD §5.4 "the last 10 farm-wave results"
## Real seconds between two fights with March On (added to each fight's sim time). Range 0-10.
const WAVE_PAUSE_S: float = 2.0  # GDD §2.1 "after a 2 s pause"
## Real seconds one sim second costs in the offline estimate: watch speed is a
## view concern, so the estimate assumes the 1x pace (DECISIONS M3). Range 0.01-10.
const REAL_S_PER_SIM_S: float = 1.0  # TUNING (not in GDD) DECISIONS M3
## Base offline cap (seconds); Long Vigil adds to it. Range 3600-86400.
const OFFLINE_CAP_S: int = EconomyData.OFFLINE_CAP_S  # GDD §5.4 / DECISIONS D3 (12 h)
## Shortest absence that shows the results card and pays (seconds). Range 0-600.
const OFFLINE_MIN_S: int = 60  # TUNING (not in GDD)

# --- Reckoning (GDD §9.1) ---------------------------------------------------------------

## Best wave this descent needed before the Reckoning opens. Range 1-450.
const RECKON_WAVE: int = 25  # GDD §9.1
## SA = floor(SA_SCALE * (W / SA_WAVE_DIV)^SA_EXP * M). Unitless. Range 0.1-10.
const SA_SCALE: float = 0.5  # GDD §9.1
## Wave divisor of the Soul Ash formula. Range 1-100.
const SA_WAVE_DIV: float = 10.0  # GDD §9.1
## Exponent of the Soul Ash formula (> 2 rewards pushing further). Range 1-4.
const SA_EXP: float = 2.2  # GDD §9.1

# --- Difficulty and Oath (GDD §9.2, §9.4) -----------------------------------------------

## Difficulty ids in picker order.
const DIFFICULTY_ORDER: Array[String] = ["initiate", "necromancer", "lich", "deathlord"]  # GDD §9.4
## The standard difficulty (a fresh save's choice; enemy and Soul Ash x1).
const DIFFICULTY_DEFAULT: String = "necromancer"  # GDD §9.4
## Difficulty rows. Keys:
##   name        — shown name.
##   enemy_mult  — enemy HP and damage multiplier. Range 0.5-3.
##   ash_mult    — Soul Ash multiplier of a Reckoning. Range 0.5-3 (GDD: x0.8 to x2.0).
const DIFFICULTIES: Dictionary = {
	"initiate": {"name": "Initiate", "enemy_mult": 0.85, "ash_mult": 0.8},  # GDD §9.4 ash; enemy TUNING (not in GDD)
	"necromancer": {"name": "Necromancer", "enemy_mult": 1.0, "ash_mult": 1.0},  # GDD §9.4 standard
	"lich": {"name": "Lich", "enemy_mult": 1.3, "ash_mult": 1.5},  # GDD §9.4 ash (Necropathy's); enemy TUNING (not in GDD)
	"deathlord": {"name": "Deathlord", "enemy_mult": 1.6, "ash_mult": 2.0},  # GDD §9.4 ash; enemy TUNING (not in GDD)
}
## Enemy HP and damage added per Profane Oath tier (x(1 + tier * this)). Range 0-1.
const OATH_ENEMY_PER_TIER: float = 0.15  # TUNING (not in GDD)
## Soul Ash added per Profane Oath tier (x(1 + tier * this)). Range 0-1.
const OATH_ASH_PER_TIER: float = 0.2  # TUNING (not in GDD)

# --- Head Start / Chosen Vanguard (GDD §9.2 Dominion) ----------------------------------

## Starting wave by Head Start level: index = level (0 = none). Range 1-450.
const HEAD_START_WAVES: Array[int] = [1, 10, 25, 50]  # GDD §9.2
## Class of Chosen Vanguard's starting 2-star unit (a tier-1 class). DECISIONS M6.
const VANGUARD_KIND: String = "warrior"  # TUNING (not in GDD)

# --- Multi-descent bot (GDD §12.2) ------------------------------------------------------

## Fights without a new best wave after which the bot Reckons (once the Reckoning is open). Range 5-500.
const BOT_STALL_FIGHTS: int = 60  # TUNING (not in GDD)
## Hard cap of fights in one bot descent (it Reckons there if the Reckoning is open, else stops). Range 50-5000.
const BOT_MAX_FIGHTS: int = 800  # TUNING (not in GDD)
## Default number of descents of `--descents`. Range 1-50.
const BOT_DESCENTS: int = 3  # TUNING (not in GDD)
## Ossuary rows the bot buys, in priority order: each pass buys the cheapest
## affordable row of this list, until nothing is affordable.
const BOT_OSSUARY: Array[String] = ["sharpened_bones", "necrotic_marrow", "grave_tithe", "legion_of_bone",
		"head_start", "ash_harvest", "commanders_presence", "bone_mail", "quickened_rites", "chosen_vanguard",
		"fates_thread", "last_rites"]  # TUNING (not in GDD)
## Sim hours between two points of the printed wave-vs-time curve. Range 0.1-10.
const BOT_CURVE_STEP_H: float = 0.5  # TUNING (not in GDD)
