## RoleData: what makes the six roles fight differently, and the counter table
## (docs/ROADMAP.md "Combat 2.0"; DECISIONS K1-K7). Both armies follow it.
## Data only: UnitAI (targeting, focus, the leap), Rites (charge) and
## CombatResolver (counters, lifesteal) read it.
class_name RoleData
extends RefCounted

## Role id (UnitData row "role") -> its fighting rules. Row keys, all required:
##   guard     — what kind of body it is, "heavy" | "swift" | "light" (COUNTERS).
##   rite_hit  — Rite charge per basic action (0..100; the meter is CombatData.RITE_MAX).
##   rite_s    — Rite charge per second, whatever it does (0..20).
##   rite_hurt — Rite charge per 1% of its max HP lost (0..3).
##   aggro     — added to the targeting score of foes looking at it (-1..1;
##               positive = drawn to it first).
##   lifesteal — fraction (0..1) of the damage it lands that heals it (not on DoTs).
##   focus     — attack speed gained per blow in a row on the same target
##               (fraction, 0..0.5; at most FOCUS_MAX blows count).
const ROLES: Dictionary = {
	"frontline": {"guard": "heavy", "rite_hit": 5.0, "rite_s": 0.0, "rite_hurt": 1.5, "aggro": 0.15, "lifesteal": 0.0, "focus": 0.0},  # TUNING (not in GDD)
	"skirmisher": {"guard": "swift", "rite_hit": 10.0, "rite_s": 0.0, "rite_hurt": 0.5, "aggro": -0.15, "lifesteal": 0.1, "focus": 0.0},  # TUNING (not in GDD)
	"ranged": {"guard": "light", "rite_hit": 10.0, "rite_s": 0.0, "rite_hurt": 0.5, "aggro": 0.0, "lifesteal": 0.0, "focus": 0.06},  # TUNING (not in GDD)
	"caster": {"guard": "light", "rite_hit": 7.0, "rite_s": 2.0, "rite_hurt": 0.25, "aggro": 0.0, "lifesteal": 0.0, "focus": 0.0},  # TUNING (not in GDD)
	"support": {"guard": "light", "rite_hit": 7.0, "rite_s": 2.0, "rite_hurt": 0.25, "aggro": 0.0, "lifesteal": 0.0, "focus": 0.0},  # TUNING (not in GDD)
	"siege": {"guard": "heavy", "rite_hit": 10.0, "rite_s": 0.0, "rite_hurt": 0.5, "aggro": 0.0, "lifesteal": 0.0, "focus": 0.0},  # TUNING (not in GDD)
}
## Blows in a row on one target that count for "focus". Range 1-20.
const FOCUS_MAX: int = 5  # TUNING (not in GDD)

## Roles whose blows are soul magic whatever their attack style; every other
## role's are "blade" (attack "melee") or "shot" (a projectile).
const SOUL_ROLES: Array[String] = ["caster", "support"]  # TUNING (not in GDD)
## Blow kind -> {guard: 1 strong | -1 resisted}; a missing guard is 0 (even).
const COUNTERS: Dictionary = {
	"blade": {"light": 1},  # TUNING (not in GDD)
	"shot": {"swift": 1, "heavy": -1},  # TUNING (not in GDD)
	"soul": {"heavy": 1, "swift": -1},  # TUNING (not in GDD)
}
## Damage multiplier of a strong blow. Range 1-2.
const STRONG_MULT: float = 1.3  # TUNING (not in GDD)
## Damage multiplier of a resisted blow. Range 0.5-1.
const RESIST_MULT: float = 0.75  # TUNING (not in GDD)

## Tick the leap starts at (skirmishers placed behind the front row). 0.5 s.
const LEAP_TICK: int = 10  # TUNING (not in GDD)
## Seconds the leap is in the air. Range 0.1-1.
const LEAP_S: float = 0.4  # TUNING (not in GDD)
## Radius (tiles) of a leaper's landing stun (boon Meteoric Dead) and of a fallen
## unit's burst (boon Volatile Bones). Range 0.5-4.
const BURST_TILES: float = 1.5  # TUNING (not in GDD)
## How much a px off the leaper's own lane counts against a px of depth when it
## picks its prey (0 = always the deepest foe). Range 0-3.
const LEAP_LANE_WEIGHT: float = 0.5  # TUNING (not in GDD)
