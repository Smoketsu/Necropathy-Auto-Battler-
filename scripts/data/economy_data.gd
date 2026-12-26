## EconomyData: every tunable number of a run's Bone economy and the enemy
## growth curve (GDD §6, revised by owner decision: a standard auto battler
## economy, DECISIONS Z3-Z5). Logic lives in run/economy.gd; this file holds
## data only. Bone is a float holding a small whole number (DECISIONS O1 kept:
## the float representation and the one clamp stay).
class_name EconomyData
extends RefCounted

## THE one clamp of every economy number (Bone, costs, the enemy growth curve;
## Economy.cap()): values saturate here, far below the double's 1.8e308, so the
## few multipliers stacked on top (stars, Phylacteries, masteries, difficulty)
## stay finite and no sum or fight reaches infinity / NaN. Units: Bone (or a
## unitless multiplier). Range 1e100-1e305.
const NUM_CAP: float = 1e300  # TUNING (not in GDD) DECISIONS O2
## 2^53: the largest whole number a double holds exactly. Bone below it is saved
## as a plain number, from it on as exact mantissa / exponent bits
## (Economy.to_save()). Units: Bone. Fixed by IEEE 754.
const EXACT_MAX: float = 9007199254740992.0  # TUNING (not in GDD) DECISIONS O3

## Per-wave growth of enemy HP and damage (E(w) = E0 * ENEMY_GROWTH^(w-1)).
## Every act's kinds and bosses were tuned on this curve. Unitless. Range 1.02-1.12.
const ENEMY_GROWTH: float = 1.07  # TUNING (not in GDD) DECISIONS Z4

## The early ramp (DECISIONS Z4): wave 1's enemies are x this of the curve; the factor rises linearly to 1 at
## ENEMY_RAMP_WAVES (a run's board starts small and grows; class levels no longer carry it). Unitless. Range 0.2-1.
const ENEMY_START_MULT: float = 0.5  # TUNING (not in GDD) DECISIONS Z4
## See ENEMY_START_MULT: the wave from which the curve applies in full. Range 1-450.
const ENEMY_RAMP_WAVES: int = 50  # TUNING (not in GDD) DECISIONS Z4

## Base Bone paid after every fight (won or lost), for the next planning phase. Units: Bone. Range 1-20.
const ROUND_BONE: int = 5  # TUNING (not in GDD) DECISIONS Z3 (an auto battler's flat round income)
## The base steps up by 1 every this many rounds played in the run. Units: rounds. Range 1-100.
const ROUND_BONE_STEP: int = 10  # TUNING (not in GDD) DECISIONS Z3 ("a base that steps up slowly by stage")
## Most the step-up adds to the base. Units: Bone. Range 0-20.
const ROUND_BONE_STEP_MAX: int = 3  # TUNING (not in GDD) DECISIONS Z3
## Bone added for a won fight. Units: Bone. Range 0-10.
const WIN_BONE: int = 1  # TUNING (not in GDD) DECISIONS Z3
## Bone added for a won stage boss fight (instead of WIN_BONE). Units: Bone. Range 0-20.
const BOSS_WIN_BONE: int = 3  # TUNING (not in GDD) DECISIONS Z3
## Fights won or lost in a row (this one included) -> Bone added: [streak length, Bone] rows,
## the longest one reached counts. Range 1-20 / 0-10.
const WIN_STREAK: Array = [[3, 1], [6, 2]]  # TUNING (not in GDD) DECISIONS K9
## See WIN_STREAK: losing in a row pays for the comeback.
const LOSS_STREAK: Array = [[2, 2], [3, 4]]  # TUNING (not in GDD) DECISIONS K9
## Interest: +1 Bone per this many Bone held when the fight ends. Units: Bone. Range 1-100.
const INTEREST_PER: int = 10  # TUNING (not in GDD) DECISIONS Z3
## Most interest one round pays. Units: Bone. Range 0-20.
const INTEREST_MAX: int = 5  # TUNING (not in GDD) DECISIONS Z3
