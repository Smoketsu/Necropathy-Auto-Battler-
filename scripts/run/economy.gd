## Economy: the run's Bone economy (a standard auto battler's: a base income
## every round, a win bonus, interest on banked Bone, flat prices; DECISIONS
## Z3) and the enemy growth curve (numbers in EconomyData / ShopData). Pure
## functions, no state. Every Bone amount is a float holding a whole number
## (DECISIONS O1 kept); every curve passes through cap(), the ONE clamp
## (EconomyData.NUM_CAP), so numbers saturate and never reach infinity / NaN.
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


## E(w) / E_0: the HP and damage multiplier of wave `wave`'s enemies (wave >= 1): the growth curve times
## the early ramp (ENEMY_START_MULT at wave 1, rising to 1 at ENEMY_RAMP_WAVES; DECISIONS Z4).
static func enemy_scale(wave: int) -> float:
	var w := maxi(wave, 1)
	var ramp := lerpf(EconomyData.ENEMY_START_MULT, 1.0, clampf(float(w - 1) / float(maxi(EconomyData.ENEMY_RAMP_WAVES - 1, 1)), 0.0, 1.0))
	return cap(pow(EconomyData.ENEMY_GROWTH, float(w - 1)) * ramp)


## Act number (1-based) of wave `wave`, read from Campaign.locate(): the act's
## place in the campaign plus one campaign's worth of acts per lap (the sigil
## shop's act gate reads it; prices are flat, DECISIONS Z3).
static func act_of_wave(wave: int) -> int:
	var loc := Campaign.locate(wave)  # Where the wave sits.
	return int(loc["lap"]) * CampaignData.ACTS.size() + int(loc["act_index"]) + 1


## True when wave `wave` is a stage boss wave (10, 20, ...).
static func is_boss_wave(wave: int) -> bool:
	return Campaign.wave_kind(wave) == "boss"


## True when wave `wave` is the last wave of an act (its final boss: 30, 60, ...).
static func is_act_end(wave: int) -> bool:
	return wave > 0 and wave % (FormationData.WAVES_PER_STAGE * 3) == 0


## The round's base Bone after `rounds` fights played in the run (ROUND_BONE, +1 every ROUND_BONE_STEP rounds, capped).
static func base_income(rounds: int) -> int:
	return EconomyData.ROUND_BONE + mini(maxi(rounds - 1, 0) / EconomyData.ROUND_BONE_STEP, EconomyData.ROUND_BONE_STEP_MAX)


## Interest on `held` Bone: +1 per INTEREST_PER, at most INTEREST_MAX + `extra` (Usury).
static func interest(held: float, extra: int = 0) -> int:
	return mini(floori(maxf(held, 0.0) / float(EconomyData.INTEREST_PER)), EconomyData.INTEREST_MAX + extra)


## The streak after a fight `won` on top of `streak` (> 0 wins in a row, < 0 losses in a row).
static func next_streak(streak: int, won: bool) -> int:
	return maxi(streak, 0) + 1 if won else mini(streak, 0) - 1


## Bone a streak of `streak` pays (EconomyData.WIN_STREAK / LOSS_STREAK).
static func streak_bone(streak: int) -> int:
	var b := 0
	for r: Array in EconomyData.WIN_STREAK if streak > 0 else EconomyData.LOSS_STREAK:
		if absi(streak) >= int(r[0]):
			b = int(r[1])
	return b


## The Bone a fight pays (DECISIONS Z3): {"base", "win", "interest", "bonus", "streak", "total"} for the
## run's `rounds`-th fight (1-based), `won`, at wave `wave`, with `held` Bone in hand when it
## ends; `flat` = the meta's flat bonus per round (Grave Tithe), `mult` = the Commander's Bone
## multiplier (the Gravecaller; 1 = none), applied to the total, rounded; `streak` = the streak
## after this fight (next_streak()); `more_interest` = Bone added to the interest cap (Usury).
static func round_pay(rounds: int, won: bool, wave: int, held: float, flat: int = 0, mult: float = 1.0, streak: int = 0, more_interest: int = 0) -> Dictionary:
	var base := base_income(rounds)
	var win := 0 if not won else (EconomyData.BOSS_WIN_BONE if is_boss_wave(wave) else EconomyData.WIN_BONE)
	var it := interest(held, more_interest)
	var st := streak_bone(streak)
	var raw := base + win + it + flat + st
	return {"base": base, "win": win, "interest": it, "bonus": flat, "streak": st, "total": cap(roundf(float(raw) * mult))}


## Bone to raise the Necromancer Level from `level` to level + 1; -1 at the top.
static func necro_level_cost(level: int) -> float:
	if level >= ShopData.NECRO_LEVEL_MAX:
		return -1.0
	return float(ShopData.NECRO_LEVEL_COST[clampi(level, 1, ShopData.NECRO_LEVEL_MAX) - 1])
