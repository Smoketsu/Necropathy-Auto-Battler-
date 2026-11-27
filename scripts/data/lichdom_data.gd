## LichdomData: every tunable number of the second prestige layer and the
## endgame (GDD §5.4, §7.4, §9.1, §9.3, §9.4): Lichdom and its Phylacteries,
## the automation rows, masteries, the Last Claim and the MetaBot's Lichdom
## policy. Logic lives in scripts/meta/ (Lichdom, Automation, Masteries,
## LastClaim) and scripts/run/ (FarmSkip, Policy); this file holds data only.
class_name LichdomData
extends RefCounted

# --- Lichdom (GDD §9.1, §9.3) ------------------------------------------------------------

## Wave whose clear (in this Lichdom cycle) opens a Lichdom: the end of Act V. Range 1-450.
const LICHDOM_WAVE: int = 150  # GDD §9.1 "First clear of Act V (wave 150)"
## Phylacteries a Lichdom pays: floor(PHY_SCALE * (W / LICHDOM_WAVE)^PHY_EXP),
## W = the best wave of this Lichdom cycle (0 below LICHDOM_WAVE). Range 0.1-20.
const PHY_SCALE: float = 3.0  # TUNING (not in GDD) DECISIONS L1
## Exponent of the Phylactery formula (> 1 rewards going past wave 150). Range 1-8.
const PHY_EXP: float = 1.0  # TUNING (not in GDD) DECISIONS L1
## Unit HP, unit damage and Bone multiplier per Phylactery EARNED (x this^n, multiplicative). Range 1-3.
const PHYLACTERY_MULT: float = 1.25  # GDD §9.3 "+25% to all unit stats and Bone, multiplicative"

# --- Automation (GDD §9.3) ---------------------------------------------------------------

## Automation ids in shop order.
const AUTOMATION_ORDER: Array[String] = ["auto_equip", "auto_level", "auto_shop", "auto_reckon", "formation_memory"]  # GDD §9.3
## Automation rows bought with Phylacteries (kept through Lichdom). Keys:
##   name — shown name.
##   desc — one-line effect text.
##   cost — Phylacteries (in hand) to buy it. Range 1-50.
## Each acts between fights through the run-layer calls a player uses (Automation.after_fight()).
## Merging is always automatic (Shop.buy -> Merge.resolve), so GDD §9.3's
## auto-merge is replaced by auto-equip (DECISIONS L3).
const AUTOMATION: Dictionary = {
	"auto_equip": {"name": "Auto-equip", "desc": "Equips found sigils (an evolution sigil on its 3-star class)", "cost": 1},  # DECISIONS L3; cost TUNING
	"auto_level": {"name": "Auto-level", "desc": "Spends Bone on the cheapest class level of the board, above a reserve", "cost": 1},  # GDD §9.3; cost TUNING
	"auto_shop": {"name": "Auto-shop", "desc": "Buys copies of classes already on the board, above the reserve", "cost": 2},  # GDD §9.3; cost TUNING
	"auto_reckon": {"name": "Auto-Reckon", "desc": "Reckons at a chosen wave, or when Soul Ash per hour peaks", "cost": 2},  # GDD §9.3; cost TUNING
	"formation_memory": {"name": "Formation memory", "desc": "Saves up to 3 boards and restores the chosen one after a reset", "cost": 1},  # GDD §9.3; cost TUNING
}
## Boards formation memory can hold. Range 1-10.
const FORMATION_SLOTS: int = 3  # GDD §9.3 "saves up to 3 boards"
## Auto-Reckon "at the peak": Reckon once Soul Ash per sim hour this descent has
## fallen this fraction below its best value. Range 0.01-0.9.
const AUTO_RECKON_DROP: float = 0.1  # TUNING (not in GDD) DECISIONS L4
## Auto-Reckon "at the peak" never fires before this many sim hours in the descent (early noise). Range 0-10.
const AUTO_RECKON_MIN_H: float = 0.5  # TUNING (not in GDD) DECISIONS L4

# --- Masteries (GDD §9.4) ----------------------------------------------------------------

## Class level reached in ONE descent for mastery levels 1, 2, 3. Range 1-1000, ascending.
const MASTERY_LEVELS: Array[int] = [25, 50, 100]  # GDD §9.4
## HP and damage added to that class's units per mastery level (x(1 + level * this)). Range 0-1.
const MASTERY_BONUS: float = 0.05  # TUNING (not in GDD) "a permanent small bonus"

# --- Last Claim (GDD §7.4) ---------------------------------------------------------------

## Soul Ash added per Last Claim wave of the best Last Claim record (x(1 + best * this)). Range 0-1.
const CLAIM_ASH_PER_WAVE: float = 0.02  # TUNING (not in GDD) GDD §7.4 "a bonus Soul Ash multiplier"

# --- MetaBot Lichdom policy (`--bot --descents=N --lichdom`) -----------------------------

## Automation the bot buys, in priority order (each as soon as it is affordable).
const BOT_AUTOMATION: Array[String] = ["auto_level", "auto_equip", "auto_shop", "auto_reckon", "formation_memory"]  # TUNING (not in GDD)
## Descents in a cycle without a new cycle best after which the bot takes the open Lichdom. Range 1-20.
const BOT_LICH_STALL: int = 2  # TUNING (not in GDD)
