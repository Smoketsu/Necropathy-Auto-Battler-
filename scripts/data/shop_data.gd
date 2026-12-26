## ShopData: every tunable number of a run's shop, bench, board, lives,
## starting kit and Necromancer Level (GDD §2.1, §3.1, §3.3, §6.3, revised by
## owner decision: DECISIONS Z1-Z6), plus the run-layer bot's policy knobs. Logic lives in scripts/run/ (Shop, Merge, RunState, Descent,
## RunBot); this file holds data only.
class_name ShopData
extends RefCounted

## Offers shown per roll. Range 3-7.
const OFFERS: int = 5  # GDD §6.3
## Bench slots (units owned but not on the board). Range 5-12.
const BENCH_SLOTS: int = 9  # GDD §2.1
## Highest Necromancer Level. Range fixed.
const NECRO_LEVEL_MAX: int = 10  # GDD §6.3
## Army Cap = Necromancer Level + CAP_BONUS (3 at level 1, 12 at level 10).
const CAP_BONUS: int = 2  # GDD §6.3
## Bone a new run from Act I starts with (buys the first three tier-1 units). Range 0-50.
const START_BONE: int = 3  # TUNING (not in GDD) DECISIONS Z3
## Lives a run starts with (a run ends at 0). Range 1-20.
const START_LIVES: int = 4  # TUNING (not in GDD) DECISIONS Z1
## Lives a lost fight costs. Range 1-5.
const LIFE_LOSS: int = 1  # TUNING (not in GDD) DECISIONS Z1
## Lives a lost stage boss fight costs (instead of LIFE_LOSS). Range 1-5.
const LIFE_LOSS_BOSS: int = 2  # TUNING (not in GDD) DECISIONS Z1
## Lives an act's final boss gives back when beaten (never above the run's starting lives). Range 0-5.
const ACT_CLEAR_LIVES: int = 1  # TUNING (not in GDD) DECISIONS Z1

## Start-act kit (a run started past Act I; DECISIONS Z6): Necromancer Level it arrives at. Range 1-10.
const KIT_NECRO_LEVEL: int = 7  # TUNING (not in GDD) DECISIONS Z6
## Start-act kit: Bone it arrives with, spent in its first planning phase (a draft). Range 0-500.
const KIT_BONE: int = 70  # TUNING (not in GDD) DECISIONS Z6
## Start-act kit: free rerolls it arrives with. Range 0-20.
const KIT_FREE_ROLLS: int = 4  # TUNING (not in GDD) DECISIONS Z6

## Shop cost (Bone) by tier: index = tier (index 0 unused); flat through every act (DECISIONS Z3). Range 1-50.
const TIER_COST: Array[int] = [0, 1, 2, 3, 4, 5]  # TUNING (not in GDD) DECISIONS Z3
## Shared copies in a class's pool by tier: index = tier (index 0 unused). Range 1-40.
const POOL_SIZE: Array[int] = [0, 18, 15, 13, 11, 9]  # GDD §6.3 "18 (tier 1) down to 9 (tier 5)"; middle values TUNING
## Reroll cost (Bone, flat). Range 0-10.
const REROLL_COST: int = 2  # GDD §6.3
## Fraction of what a unit cost that selling it refunds. Range 0-1.
const SELL_REFUND: float = 1.0  # TUNING (not in GDD) DECISIONS Z3 (an auto battler refunds in full)

## Tier odds by Necromancer Level: index = level - 1 (levels 1..10), each a
## percentage per tier [t1, t2, t3, t4, t5] summing to 100.
const TIER_ODDS: Array = [
	[75, 25, 0, 0, 0], [75, 25, 0, 0, 0],
	[50, 35, 15, 0, 0], [50, 35, 15, 0, 0],
	[30, 35, 25, 10, 0], [30, 35, 25, 10, 0],
	[15, 25, 35, 20, 5], [15, 25, 35, 20, 5],
	[10, 15, 30, 30, 15], [10, 15, 30, 30, 15],
]  # GDD §6.3
## Bone to rise from Necromancer Level L to L + 1: index = L - 1 (flat through
## every act). The 10th entry is never paid: level 10 is the top (DECISIONS R3).
const NECRO_LEVEL_COST: Array[int] = [2, 4, 6, 8, 12, 16, 20, 26, 32, 0]  # TUNING (not in GDD) DECISIONS Z3

## HP and damage multiplier by star count: index = stars (index 0 unused).
const STAR_MULT: Array[float] = [0.0, 1.0, 1.8, 3.2]  # GDD §3.3
## Copies merged into one unit of the next star. Range fixed.
const MERGE_COPIES: int = 3  # GDD §3.3
## Highest star count a merge reaches. Range fixed.
const STAR_MAX: int = 3  # GDD §3.3

## Board columns in the order units are placed by the bot (centre out).
const BOT_COL_ORDER: Array[int] = [3, 2, 4, 1, 5, 0, 6]  # TUNING (not in GDD)
## Roles the bot puts in the front rows (0 then 1); every other role fills the back rows (3 then 2).
const BOT_FRONT_ROLES: Array[String] = ["frontline", "skirmisher"]  # TUNING (not in GDD)
## Bone the bot banks for interest from this round on (it spends only above it). Range 0-100.
const BOT_RESERVE: int = 20  # TUNING (not in GDD)
## Round of the run from which the bot banks BOT_RESERVE (before it, it spends everything). Range 1-50.
const BOT_RESERVE_FROM: int = 4  # TUNING (not in GDD)
## Most rerolls the bot makes in one planning phase. Range 0-50.
const BOT_MAX_REROLLS: int = 6  # TUNING (not in GDD)
## Default fight budget of `--bot` (a run ends at 0 lives first, nearly always). Range 1-100000.
const BOT_FIGHTS: int = 1000  # TUNING (not in GDD)
## The bot's board-selection score of an evolved unit, x its plain score (it takes 2 Army Cap). Range 1-3.
const BOT_EVO_SCORE: float = 1.6  # TUNING (not in GDD)
## What the bot thinks a boon without unit stats is worth (Policy.boon(); share of the board x stat sum). Range 0-1.
const BOT_BOON_FLAT: float = 0.1  # TUNING (not in GDD)
## Lives the bot wants before it takes Cursed Ground (Policy.path()). Range 1-10.
const BOT_CURSE_LIVES: int = 3  # TUNING (not in GDD)
## What the bot thinks placement effects are worth (Policy.settle()), next to +100% HP or damage = 1:
## +100% Rite charge (0-1).
const BOT_RITE_WORTH: float = 0.3  # TUNING (not in GDD)
## Rising again at 100% HP (0-1).
const BOT_RAISE_WORTH: float = 0.7  # TUNING (not in GDD)
## One more tile of reach (0-1).
const BOT_REACH_WORTH: float = 0.05  # TUNING (not in GDD)
