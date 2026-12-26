## CombatData: every tunable number of the battle simulation that is not a
## unit row: the tick rate and Dawn timer, steering and body-blocking, the
## targeting weights (Necropathy GDD §4.9 / §27 scoring), the Rite meter
## (GDD §5.3), crits and the status table. Logic lives in scripts/combat/;
## this file holds data only.
class_name CombatData
extends RefCounted

# --- Clock ---------------------------------------------------------------------------

## Simulation ticks per second (fixed step). Fixed: changing it changes every result.
const TICK_RATE: int = 20  # GDD §5.1 "fixed 20 ticks/s"
## Seconds per tick (1 / TICK_RATE).
const DT: float = 1.0 / float(TICK_RATE)  # GDD §5.1
## Ticks before Dawn: a wave still running then is a loss. 45 s x 20.
const DAWN_TICKS: int = 900  # GDD §2.1 "45 s Dawn timer expires (a timeout is a loss)"
## Tick the Last Hour begins at (overtime): from here both armies hit harder every
## second and heal less, so a stalled fight breaks before Dawn. 25 s x 20.
const LAST_HOUR_TICK: int = 500  # TUNING (not in GDD) DECISIONS K6
## Damage added per second of the Last Hour (fraction; both armies). Range 0-0.5.
const LAST_HOUR_DMG_S: float = 0.1  # TUNING (not in GDD)
## Healing multiplier in the Last Hour (both armies). Range 0-1.
const LAST_HOUR_HEAL: float = 0.5  # TUNING (not in GDD)
## Pause (s) between a finished wave and the next one with March On. Range 0-10.
const MARCH_ON_PAUSE_S: float = 2.0  # GDD §2.1 "the next wave starts after a 2 s pause"

# --- Reach and steering ----------------------------------------------------------------

## Edge-to-edge reach (px) of a 1-tile (melee) unit; each further tile of
## range adds BoardData.TILE_PX (reach = (range - 1) * TILE_PX + this). Range 2-16.
const MELEE_REACH_PX: float = 8.0  # TUNING (not in GDD) DECISIONS D7
## Melee units walk until the gap is this fraction of their reach (then attack
## while within the full reach: no jitter at the boundary). Range 0.2-0.9.
const APPROACH_MELEE: float = 0.5  # TUNING (not in GDD)
## Ranged units (range > 1 tile) walk until the gap is this fraction of their reach. Range 0.5-1.0.
const APPROACH_RANGED: float = 0.9  # TUNING (not in GDD)
## Body-blocking: a unit standing and fighting (target in reach) weighs this
## many times its row "mass" when bodies push apart, so a busy front line is
## not shoved aside ("undead don't dodge"). Range 1-20.
const ANCHOR_MASS_MULT: float = 6.0  # TUNING (not in GDD) GDD §5.1 "Frontline units body-block"
## Overlap resolution passes per tick. Range 1-4.
const SEPARATION_PASSES: int = 2  # TUNING (not in GDD)
## Spatial hash cell size (px), about twice the usual neighbour query radius.
const HASH_CELL_PX: float = 64.0  # TUNING (not in GDD)
## Radius (px) of the neighbour query used for body overlap (>= twice the largest unit radius).
const BODY_QUERY_PX: float = 40.0  # TUNING (not in GDD)

# --- Targeting (Necropathy GDD §4.9 / §27) ----------------------------------------------

## score = W_DIST * closeness + W_ROLE * class preference + W_FINISH * missing HP
##         - W_OVERKILL * (already doomed by shots in flight). Terms are 0..1.
## Weight of closeness (1 - distance / TARGET_NORM_PX). Range 0-3.
const W_DIST: float = 1.0  # TUNING (not in GDD) Necropathy UnitData distance weight
## Weight of the unit row's "prefers" bonus for the target's role. Range 0-3.
const W_ROLE: float = 1.0  # TUNING (not in GDD)
## Weight of the target's missing HP fraction (finish the wounded). Range 0-2.
const W_FINISH: float = 0.3  # TUNING (not in GDD)
## Penalty for a target whose HP is already covered by damage in flight (overkill reservation). Range 0-5.
const W_OVERKILL: float = 2.0  # TUNING (not in GDD) GDD §5.1 "overkill reservation"
## Distance (px) at which closeness reaches 0. Range 200-1400.
const TARGET_NORM_PX: float = 700.0  # TUNING (not in GDD)
## Ticks a unit keeps its target before it may switch (target commitment). 1 s.
const COMMIT_TICKS: int = 20  # TUNING (not in GDD) Necropathy TARGET_COMMIT_TIME 1 s
## A committed unit switches only to a target scoring at least this much better. Range 0-1.
const SWITCH_MARGIN: float = 0.25  # TUNING (not in GDD) Necropathy SWITCH_MARGIN

## Score for a foe already in reach (nobody walks past a foe it can hit). Range 0-2.
const W_REACH: float = 0.3  # TUNING (not in GDD)
## Score for a foe its blows are strong against, taken off for one that resists them. Range 0-1.
const W_COUNTER: float = 0.2  # TUNING (not in GDD) DECISIONS K2

# --- Wind-up (DECISIONS K1) ---------------------------------------------------------------

## Fraction of the attack interval spent winding up before the blow lands. Range 0-0.6.
const WINDUP_FRAC: float = 0.3  # TUNING (not in GDD)
## Shortest wind-up (ticks). Range 1-10.
const WINDUP_MIN_TICKS: int = 2  # TUNING (not in GDD)
## Longest wind-up (ticks): a slow giant still answers. Range 2-20.
const WINDUP_MAX_TICKS: int = 10  # TUNING (not in GDD)

# --- Support actions ---------------------------------------------------------------------

## A healer only heals an ally missing at least this fraction of its heal amount. Range 0-1.
const HEAL_MIN_MISSING: float = 0.5  # TUNING (not in GDD)
## A Warder wards an ally hit within this many ticks, or a frontline unit in melee. 3 s.
const WARD_HIT_WINDOW: int = 60  # TUNING (not in GDD) Necropathy ALLY_WARD_HIT_WINDOW
## Allies still holding this fraction of a ward's barrier are skipped. Range 0-1.
const WARD_REFRESH: float = 0.5  # TUNING (not in GDD) Necropathy ALLY_WARD_REFRESH_FRACTION
## Ward target score = missing barrier fraction + missing HP fraction + this for
## a frontline ally (front first). Range 0-2.
const WARD_W_FRONTLINE: float = 0.5  # TUNING (not in GDD) Necropathy ALLY_WARD_W_ROLE

# --- Rites (GDD §5.3) -----------------------------------------------------------------------

## Rite meter value at which the unit casts its Rite.
const RITE_MAX: float = 100.0  # GDD §5.3 "At 100 it casts"
# How fast each role fills it: RoleData.ROLES (rite_hit, rite_s, rite_hurt).

# --- Damage --------------------------------------------------------------------------------

## Chance (0..1) that a damaging hit crits, before the row's own "crit" bonus. Rolled on the sim RNG.
const BASE_CRIT: float = 0.05  # TUNING (not in GDD) GDD §5.1 "crits ... work the same as in the main game"
## Damage multiplier of a crit. Range 1-3.
const CRIT_MULT: float = 1.5  # TUNING (not in GDD)
## Highest armour fraction any unit can reach (0..1).
const ARMOUR_CAP: float = 0.9  # TUNING (not in GDD) Necropathy enemy armor range 0..0.9
## Smallest attack interval (s) after every speed effect.
const MIN_INTERVAL_S: float = 0.25  # TUNING (not in GDD)

# --- Statuses ------------------------------------------------------------------------------

## Status id -> effect while it lasts (CombatResolver.apply_status() starts or
## refreshes one; every read goes through CombatResolver.status_mult()).
## Row keys, every one optional (missing = no effect):
##   stops    — bool: the unit neither moves nor acts (stun, freeze).
##   move     — float: move speed multiplier (per power 1.0; see below).
##   attack   — float: attack interval multiplier (> 1 = slower).
##   dmg_out  — float: damage dealt multiplier.
##   dmg_in   — float: damage taken multiplier.
##   boss_half — bool: half duration on a "boss" rank unit (GDD §4.1 "half on bosses").
##   buff     — bool: helpful; the Constructs' status guard ignores only the others.
## A row with no effect key is a pure MARK, read by Bonds through
## CombatResolver.has_status() / Synergies.hit_mult().
## A status carries a `power` 0..1 when applied: the multiplier used is
## lerp(1, value, power), so one row serves weak and strong versions.
const STATUSES: Dictionary = {
	"stun": {"stops": true, "boss_half": true},  # TUNING (not in GDD)
	"chill": {"move": 0.6, "attack": 1.35},  # TUNING (not in GDD) Frost Wraith chill
	"freeze": {"stops": true, "boss_half": true},  # TUNING (not in GDD) Deep Freeze: a chilled foe frozen solid
	"weaken": {"dmg_out": 0.75},  # TUNING (not in GDD) Banshee Dirge
	"stagger": {"move": 0.5, "attack": 1.25, "boss_half": true},  # TUNING (not in GDD) Abomination stomp (Flesh Rampart / Killing Field mark)
	"mark": {},  # TUNING (not in GDD) Volley of the Fallen: mage blasts mark, archers punish (Synergies.hit_mult)
	"swooped": {},  # TUNING (not in GDD) Gargoyle dive mark (Death from Above / The Wild Hunt)
	"pinned": {},  # TUNING (not in GDD) a MARK: Pinned Down (Iron Revenant shells; Archers punish)
	"held": {},  # TUNING (not in GDD) a MARK: Anchor and Stone / Broken Guard (a stun by the Spawn / Oni + 3 s)
	"bleeding": {},  # TUNING (not in GDD) a MARK: Blood in the Water (a Rogue's bleed + 3 s; Blood Spawn punish)
	"bleed": {},  # TUNING (not in GDD) the look of a bleed DoT (CombatResolver.bleed() owns the damage)
	"frenzy": {"attack": 0.7, "move": 1.25, "buff": true},  # TUNING (not in GDD) Pack Hunt / Baying of the Damned
	"haste": {"attack": 0.55, "move": 1.3, "buff": true},  # TUNING (not in GDD) the Haste keyword of a forged sigil (SigilData.KEYWORDS)
	"rally": {"attack": 0.85, "move": 1.3, "buff": true},  # TUNING (not in GDD) Banner Bearer aura (Necropathy speed_mult 1.3)
	"sun_ward": {"dmg_in": 0.8, "buff": true},  # TUNING (not in GDD) Sun Paladin aura: 20% less damage taken (Necropathy ward 0.8)
	"shieldwall": {"dmg_in": 0.5, "move": 0.5, "buff": true},  # TUNING (not in GDD) Marshal Vael's Shieldwall (Necropathy 0.5 gets through)
	"cover": {"dmg_in": 0.6, "buff": true},  # TUNING (not in GDD) Don Marrow's Last Stand behind his limo (Gravewatch cover_mult 0.6)
	"power_armour": {"dmg_in": 0.75, "buff": true},  # TUNING (not in GDD) General Harrow's Hammer (Gravewatch +4 flat armour)
	"dread_rally": {"dmg_out": 1.4, "attack": 0.714, "buff": true},  # GDD §8.1 Dread Rally: +40% damage and attack speed
	"decree": {"dmg_in": 0.5, "buff": true},  # TUNING (not in GDD) Necropathy Sovereign's Decree: 50% less damage taken
	"exposed": {"dmg_in": 1.3},  # TUNING (not in GDD) Necropathy Eclipse: +30% damage taken after the darkness
	"eclipse_slow": {"move": 0.4},  # TUNING (not in GDD) Necropathy Eclipse on bosses: slowed 60% (never frozen)
	"windup": {"stops": true, "buff": true},  # TUNING (not in GDD) a boss / miniboss winding up or dashing (BossKit): no walking, no blows
	"berserk": {"dmg_out": 1.35, "move": 1.2, "attack": 0.9, "buff": true},  # TUNING (not in GDD) Act VI Berserkergang (Gravewatch berserk damage x1.35, speed x1.25)
	"holmgang": {"dmg_out": 1.3, "buff": true},  # TUNING (not in GDD) Sigrun's duel: her blows on the chosen foe (she takes x duel_mult from the rest)
	"charmed": {},  # TUNING (not in GDD) a MARK: the unit fights for the other side while it lasts (CombatResolver.charm(): Temptation, the Succubus, Lilith, Moloch)
	"rooted": {"move": 0.0, "boss_half": true},  # TUNING (not in GDD) Act XV thickets and roots (the Turning Year's Spring, the Treant, the World-Root Warden): no walking, blows still land
	"buried": {"stops": true, "boss_half": true},  # TUNING (not in GDD) Act XV the Green Mother's Burial: held fast in the earth (Gravewatch burial_time 3 s)
}

# --- DoTs (bleed) ------------------------------------------------------------------------------

## Ticks between two bleed damage pulses (CombatResolver.step_dots()). 0.5 s.
const DOT_PULSE_TICKS: int = 10  # TUNING (not in GDD)
