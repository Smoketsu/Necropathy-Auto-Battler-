## LichdomData: every tunable number of the second prestige layer and the
## endgame (GDD §7.4, §9.1, §9.3, §9.4, revised by owner decision: automation
## is gone, Phylacteries are the multiplier only; DECISIONS Z8-Z10): Lichdom
## and its Phylacteries, masteries, the Last Claim and the MetaBot's Lichdom
## policy. Logic lives in scripts/meta/ (Lichdom, Masteries, LastClaim); this
## file holds data only.
class_name LichdomData
extends RefCounted

# --- Lichdom (GDD §9.1, §9.3) ------------------------------------------------------------

## Wave whose win (in this Lichdom cycle) opens a Lichdom. Range 1-450.
const LICHDOM_WAVE: int = 100  # TUNING (not in GDD) DECISIONS Z8 (was 150: the bot's first wall now sits past it, Act IV)
## Phylacteries a Lichdom pays: floor(PHY_SCALE * (W / LICHDOM_WAVE)^PHY_EXP),
## W = the best wave of this Lichdom cycle (0 below LICHDOM_WAVE). Range 0.1-50.
const PHY_SCALE: float = 6.0  # TUNING (not in GDD) DECISIONS Z8
## Exponent of the Phylactery formula (> 1 rewards going past the opening wave). Range 1-8.
const PHY_EXP: float = 1.5  # TUNING (not in GDD) DECISIONS Z8
## Unit HP and damage multiplier per Phylactery EARNED (x this^n, multiplicative). Range 1-3.
const PHYLACTERY_MULT: float = 1.25  # GDD §9.3 "+25% to all unit stats" (no longer Bone: DECISIONS Z8)

# --- Masteries (GDD §9.4) ----------------------------------------------------------------

## Lifetime kills by a class for mastery levels 1, 2, 3. Range 1-1000000, ascending.
const MASTERY_KILLS: Array[int] = [250, 1500, 6000]  # TUNING (not in GDD) DECISIONS Z10
## HP and damage added to that class's units per mastery level (x(1 + level * this)). Range 0-1.
const MASTERY_BONUS: float = 0.08  # TUNING (not in GDD) DECISIONS Z10 "a permanent small bonus"

# --- Last Claim (GDD §7.4) ---------------------------------------------------------------

## Soul Ash added per Last Claim wave of the best Last Claim record (x(1 + best * this)). Range 0-1.
const CLAIM_ASH_PER_WAVE: float = 0.02  # TUNING (not in GDD) GDD §7.4 "a bonus Soul Ash multiplier"

# --- MetaBot Lichdom policy (`--bot --runs=N --lichdom`) ---------------------------------

## Runs in a cycle without a new cycle best after which the bot takes the open Lichdom. Range 1-50.
const BOT_LICH_STALL: int = 3  # TUNING (not in GDD)
