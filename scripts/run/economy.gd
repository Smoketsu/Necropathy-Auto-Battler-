## Economy: the growth curves and prices of GDD §6 as functions of the wave,
## the act or a level (numbers in EconomyData / ShopData). Pure functions,
## no state. Every Bone amount is a float holding a whole number (DECISIONS R2,
## amended O1): incomes are rounded, costs rounded up, both exact below 2^53
## (9e15) and approximate above, which an incremental game can afford. Every
## curve passes through cap(), the ONE clamp (EconomyData.NUM_CAP): numbers
## saturate there and never reach infinity / NaN (DECISIONS O2).
class_name Economy
extends RefCounted


## THE one clamp of every economy number (Bone, costs, growth curves): `x`
## capped at EconomyData.NUM_CAP, so a curve saturates instead of reaching
## infinity (inf - inf would be NaN in a fight); a NaN comes back as the cap too.
static func cap(x: float) -> float:
	return EconomyData.NUM_CAP if is_nan(x) else minf(x, EconomyData.NUM_CAP)


## A Bone amount `x` (a whole float >= 0) as JSON-safe save data, exact at any
## size: below 2^53 the number itself (JSON writes it like an int, so saves and
## checksums of ordinary values are what they were); from 2^53 on [m, e] with
## x = m * 2^e and m a 53-bit integer (Godot's JSON parser misreads very long
## integers, so a huge value travels as its exact bits). DECISIONS O3.
static func to_save(x: float) -> Variant:
	if x < EconomyData.EXACT_MAX:
		return x
	var e := int(floor(log(x) / log(2.0))) - 52  # Exponent that leaves a 53-bit mantissa.
	while x / pow(2.0, e) >= EconomyData.EXACT_MAX:
		e += 1
	while x / pow(2.0, e) < EconomyData.EXACT_MAX * 0.5:
		e -= 1
	return [x / pow(2.0, e), e]


## The Bone amount saved by to_save() (a number or [m, e]); anything else, or a
## negative value (an overflowed pre-O1 save), reads as 0.
static func from_save(v: Variant) -> float:
	if v is Array and (v as Array).size() == 2:
		return cap(float(v[0]) * pow(2.0, float(v[1])))
	if v is float or v is int:
		return cap(maxf(0.0, float(v)))
	return 0.0


## E(w) / E_0: the HP and damage multiplier of wave `wave`'s enemies (wave >= 1).
static func enemy_scale(wave: int) -> float:
	return cap(pow(EconomyData.ENEMY_GROWTH, float(maxi(wave, 1) - 1)))


## Act number (1-based) of wave `wave` for prices, read from Campaign.locate():
## the act's place in the campaign plus one campaign's worth of acts per lap,
## so a wrapped Act I lap still costs like the act it stands in for (DECISIONS I1).
static func act_of_wave(wave: int) -> int:
	var loc := Campaign.locate(wave)  # Where the wave sits.
	return int(loc["lap"]) * CampaignData.ACTS.size() + int(loc["act_index"]) + 1


## True when wave `wave` is a stage boss wave (10, 20, ...).
static func is_boss_wave(wave: int) -> bool:
	return Campaign.wave_kind(wave) == "boss"


## Price multiplier of act `act` (1-based): x1.35 per act after Act I.
static func act_price_scale(act: int) -> float:
	return pow(EconomyData.ACT_PRICE_SCALE, float(maxi(act, 1) - 1))


## `base` Bone scaled to act `act`, rounded up.
static func act_price(base: float, act: int) -> float:
	return cap(ceilf(base * act_price_scale(act) - 0.000001))


## B(w): Bone for a win at wave `wave` (at least 1); `mult` = the Soul Ash
## part of M_bone (MetaModifiers.bone_mult(), Grave Tithe; 1 = none).
static func bone_for_win(wave: int, mult: float = 1.0) -> float:
	return cap(maxf(1.0, roundf(EconomyData.BONE_BASE * pow(EconomyData.BONE_GROWTH, float(maxi(wave, 1) - 1)) * EconomyData.BONE_MULT * mult)))


## Bone for a win at `wave`; `first_boss_clear` = a stage boss beaten for the
## first time this descent (x10); `mult` as bone_for_win().
static func bone_reward(wave: int, first_boss_clear: bool, mult: float = 1.0) -> float:
	var b := bone_for_win(wave, mult)  # B(w).
	return cap(roundf(b * EconomyData.BOSS_FIRST_CLEAR_MULT)) if first_boss_clear else b


## Bone for a lost fight at `wave` when the best wave so far is `best_wave`:
## nothing once any wave is won, FIRST_WIN_MERCY x B(w) before that.
static func loss_reward(wave: int, best_wave: int) -> float:
	return 0.0 if best_wave > 0 else cap(roundf(bone_for_win(wave) * EconomyData.FIRST_WIN_MERCY))


## C(l): Bone to raise a class of tier `tier` from level `level` (>= 1) to level + 1.
## Not act-scaled: the curve already grows (DECISIONS R5).
static func class_level_cost(tier: int, level: int) -> float:
	return cap(ceilf(float(ShopData.TIER_COST[clampi(tier, 1, 5)]) * pow(EconomyData.LEVEL_COST_GROWTH, float(level)) - 0.000001))


## HP and damage multiplier of class level `level` (level 1 = x1).
static func class_level_mult(level: int) -> float:
	return cap(pow(EconomyData.LEVEL_STAT_GAIN, float(maxi(level, 1) - 1)))


## Bone to raise the Necromancer Level from `level` to level + 1 in act `act`; -1 at the top.
static func necro_level_cost(level: int, act: int) -> float:
	if level >= ShopData.NECRO_LEVEL_MAX:
		return -1.0
	return act_price(float(ShopData.NECRO_LEVEL_COST[clampi(level, 1, ShopData.NECRO_LEVEL_MAX) - 1]), act)

