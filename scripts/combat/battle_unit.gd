## BattleUnit: one fighter in a BattleSim, undead or enemy (both armies are
## this one type with a `side`; GDD §12.1). A plain object, no node: the sim
## runs headless and the battle view only reads these fields. Built once per
## wave by BattleSim from a UnitData / EnemyData row and never reused within
## the wave, so a stored reference stays valid; check `alive` before using it.
## Every change to hp / barrier / statuses / rite goes through CombatResolver
## or Rites, never written directly by other code.
class_name BattleUnit
extends RefCounted

## Side id of the player's undead army.
const UNDEAD: int = 0
## Side id of the enemy army.
const ENEMY: int = 1

# --- Identity --------------------------------------------------------------------------

## Index in BattleSim.units (0..n-1; undead first, then enemies). Fixed for the wave.
var id: int = 0
## UNDEAD or ENEMY.
var side: int = UNDEAD
## Row id (UnitData.UNITS or EnemyData.KINDS key).
var kind: String = ""
## The data row (read-only).
var row: Dictionary = {}
## Row "role" (GDD §3.2), cached.
var role: String = ""
## True for undead bodies (the Purifier's bonus applies); undead side by default.
var undead: bool = true
## Placement cell on its own grid (Vector2i(col, row), row 0 = front).
var cell: Vector2i = Vector2i.ZERO

# --- Effective stats (row x entry "mult"; fixed for the wave) -----------------------------

## Max HP (HP).
var max_hp: float = 1.0
## Damage per hit (HP).
var damage: float = 0.0
## Basic action interval (s).
var interval: float = 1.0
## Edge-to-edge reach (px).
var reach: float = 8.0
## Move speed (px/s).
var speed: float = 0.0
## Body radius (px).
var radius: float = 10.0
## Push weight (row "mass").
var mass: float = 1.0
## Armour fraction (0..CombatData.ARMOUR_CAP).
var armour: float = 0.0
## HP healed per heal action (0 = not a healer).
var heal_amount: float = 0.0
## Barrier HP per ward action (0 = not a warder).
var ward_amount: float = 0.0

# --- State ---------------------------------------------------------------------------------

## False once killed (stays in BattleSim.units, ignored by everything).
var alive: bool = true
## Current HP (0..max_hp).
var hp: float = 1.0
## Barrier HP absorbed before HP (0 = none; the stronger barrier wins, no stacking).
var barrier: float = 0.0
## Arena position (px) now.
var pos: Vector2 = Vector2.ZERO
## Arena position (px) at the start of the last tick (the view interpolates).
var prev_pos: Vector2 = Vector2.ZERO
## Current target (an enemy-side unit, or null). Check `alive`.
var target: BattleUnit = null
## Ticks the current target has been held (target commitment).
var target_hold: int = 0
## Damage already in flight toward this unit (shots fired, not landed; overkill reservation).
var incoming: float = 0.0
## Ticks until the next basic action may start (0 = ready).
var cooldown: int = 0
## Tick its basic attack makes contact (0 = not winding up; UnitAI owns it).
var windup_until: int = 0
## The foe that wind-up is aimed at (fixed once it starts; null when not winding up).
var swing: BattleUnit = null
## Blows landed in a row on `focus_id` (0..RoleData.FOCUS_MAX; ranged attack speed).
var focus: int = 0
## Unit id those blows went to (-1 = none yet).
var focus_id: int = -1
## Rite meter (0..CombatData.RITE_MAX).
var rite: float = 0.0
## Status id -> [until tick (exclusive), power 0..1] (CombatResolver owns it).
var statuses: Dictionary = {}
## Tick of the last damage taken (-1000000 = never; Warders ward recently hit allies).
var hit_tick: int = -1000000
## True while it stood within reach of its target this tick (body-block anchor).
var engaged: bool = false
## +1 facing right, -1 facing left (for the view; set when it moves or attacks).
var facing: int = 1
## Tick of its last basic action or Rite (-1 = none; the view starts lunges from it).
var act_tick: int = -1
## Bleeds on it: Array of [until tick (exclusive), damage per second, source BattleUnit or null] (CombatResolver owns it).
var dots: Array = []
## Boss pose shown until `pose_until` (BossPoseData: 0 walk, 1 windup / cast, 2 special, 3 strike). Visual only: the sim never reads it.
var pose: int = 0
## Tick the current pose ends (exclusive).
var pose_until: int = 0
## Its enemy trait or boss kit (EnemyTrait; null = none). Shared instance, from the row's "trait" / "kit".
var kit: EnemyTrait = null
## The row's "trait_args" / "kit_args" for `kit`.
var kit_args: Dictionary = {}
## Per-unit state of its Rite, trait, kit and synergies (keys documented where they are written:
## Synergies, BossKit, the Rite and trait files). Fresh every wave.
var vars: Dictionary = {}
## Board stars (1..3; GDD §3.3). Bonds need BOND_STARS on both classes. Enemies 1.
var stars: int = 1
## Evolution id (EvolutionData; "" = none). The view draws the gold rim; the row is already the evolved one.
var evo: String = ""
## Extra crit chance from sigils (0..0.3; added in CombatResolver.damage()).
var crit_add: float = 0.0
## Fraction of area damage it ignores (Unholy Resilience; 0..0.9).
var area_guard: float = 0.0
## Forged sigils' keywords: SigilData.KEYWORDS id -> level (1-4); {} = none.
var keywords: Dictionary = {}
## Tick it crumbles at (Grave Tide's Risen; 0 = never).
var expires: int = 0

# --- Synergy factors (Synergies.setup(); 1.0 = none) -------------------------------------

## Damage dealt multiplier (kinship damage, Champions' kills, Flesh growth, the Menagerie).
var syn_dmg: float = 1.0
## Basic action interval multiplier (< 1 = faster; March of the Deathless, the Unholy Host).
var syn_rate: float = 1.0
## Damage taken multiplier (the Unholy Host).
var syn_guard: float = 1.0
## Healing done multiplier (Clergy).
var heal_mult: float = 1.0
## Rite charge multiplier (Spirit).
var rite_gain: float = 1.0

# --- Stats for the summary -----------------------------------------------------------------

## Damage dealt to enemy units (after armour and barriers).
var dealt: float = 0.0
## The share of `dealt` that came from Bond mark bonuses (Synergies.hit_mult()); reporting
## only (the autotest's lift measure), never read by the fight.
var mark_dealt: float = 0.0
## Damage taken (after armour and barriers).
var taken: float = 0.0
## HP restored to allies.
var healed: float = 0.0
## Kills scored.
var kills: int = 0
## Rites cast.
var rites_cast: int = 0
