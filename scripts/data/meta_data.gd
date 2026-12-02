## MetaData: every tunable number of the incremental layer outside the
## Ossuary rows (GDD §9.1, §9.4): the save file, the end of a run's Soul Ash
## formula, difficulty levels, the Profane Oath and the multi-run bot's policy. Logic lives in scripts/meta/ and
## scripts/save/; this file holds data only.
class_name MetaData
extends RefCounted

# --- Save -------------------------------------------------------------------------------

## Current save format version (SaveGame.migrate() brings older files up to it).
## Version 1 stored the Soul Ash as "ash" and had no lifetime / farm sections;
## version 2 had no prestige-II block; version 4 was the idle loop's last
## (farm ring, automation, class levels, a run that never ended): version 5
## keeps its meta and drops its run (DECISIONS Z11). Range >= 1.
const SAVE_VERSION: int = 5  # TUNING (not in GDD) DECISIONS M1, L8, O3, Z11
## The save file (JSON). Own user:// (DECISIONS D4).
const SAVE_PATH: String = "user://ossuary_save.json"  # TUNING (not in GDD)
## The backup slot: the previous good save, copied before each overwrite and
## read when the main file fails to parse.
const BACKUP_PATH: String = "user://ossuary_save.bak.json"  # TUNING (not in GDD)
## Ossuary rows retired with the idle loop (DECISIONS Z9): id -> [level-1 Soul Ash price, price growth per level]
## as they were sold, so a version-4 save gets every Soul Ash it spent on them back.
const RETIRED_ROWS: Dictionary = {
	"head_start": [15, 3.0],  # TUNING (not in GDD) DECISIONS Z9: the old row's price
	"fates_thread": [6, 2.0],  # TUNING (not in GDD) DECISIONS Z9: the old row's price
	"long_vigil": [6, 1.5],  # TUNING (not in GDD) DECISIONS Z9: the old row's price
}

# --- Real time (for the bots' run-length estimate) -----------------------------------------

## Real seconds a player spends per round outside the fight at 1x (planning, the result hold), added to each
## fight's sim time in the MetaBot's minutes. Range 0-120.
const ROUND_PLAN_S: float = 15.0  # TUNING (not in GDD) DECISIONS Z12

# --- End of a run: Soul Ash (GDD §9.1) --------------------------------------------------

## SA = floor(SA_SCALE * (W / SA_WAVE_DIV)^SA_EXP * M), W = the highest wave won in the run. Unitless. Range 0.1-20.
const SA_SCALE: float = 2.0  # TUNING (not in GDD) DECISIONS Z7 (GDD §9.1's shape, scaled for runs that each pay)
## Wave divisor of the Soul Ash formula. Range 1-100.
const SA_WAVE_DIV: float = 10.0  # GDD §9.1
## Exponent of the Soul Ash formula (> 2 rewards going further). Range 1-4.
const SA_EXP: float = 2.2  # GDD §9.1

# --- Difficulty and Oath (GDD §9.2, §9.4) -----------------------------------------------

## Difficulty ids in picker order.
const DIFFICULTY_ORDER: Array[String] = ["initiate", "necromancer", "lich", "deathlord"]  # GDD §9.4
## The standard difficulty (a fresh save's choice; enemy and Soul Ash x1).
const DIFFICULTY_DEFAULT: String = "necromancer"  # GDD §9.4
## Difficulty rows. Keys:
##   name        — shown name.
##   enemy_mult  — enemy HP and damage multiplier. Range 0.5-3.
##   ash_mult    — Soul Ash multiplier of a run's end. Range 0.5-3 (GDD: x0.8 to x2.0).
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

# --- Chosen Vanguard (GDD §9.2 Dominion) -----------------------------------------------

## Class of Chosen Vanguard's starting 2-star unit (a tier-1 class). DECISIONS M6.
const VANGUARD_KIND: String = "warrior"  # TUNING (not in GDD)

# --- Multi-run bot (GDD §12.2) ----------------------------------------------------------

## Default number of runs of `--runs`. Range 1-1000.
const BOT_RUNS: int = 20  # TUNING (not in GDD)
## The bot starts each run at the deepest open act whose first wave is at least this many waves below its
## best wave ever (so a run still climbs a stretch before it meets its wall; DECISIONS Z12). Range 0-200.
const BOT_START_BACK: int = 30  # TUNING (not in GDD)
## After a Lichdom the bot's reference wave is at least this fraction of its best wave ever (MetaBot.start_act()). Range 0-1.
const BOT_LICH_START_FRAC: float = 0.6  # TUNING (not in GDD)
## Ossuary rows the bot buys, in priority order: each pass buys the cheapest
## affordable row of this list, until nothing is affordable.
const BOT_OSSUARY: Array[String] = ["sharpened_bones", "necrotic_marrow", "grave_wards", "legion_of_bone",
		"grave_tithe", "ash_harvest", "commanders_presence", "bone_mail", "quickened_rites", "chosen_vanguard",
		"last_rites", "dark_tithe"]  # TUNING (not in GDD)
