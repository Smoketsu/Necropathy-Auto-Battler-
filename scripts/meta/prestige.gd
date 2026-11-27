## Prestige: the Reckoning (GDD §9.1). Opens at MetaData.RECKON_WAVE (best
## wave this descent); pays SA = floor(SA_SCALE * (W / SA_WAVE_DIV)^SA_EXP * M)
## with W the best wave this descent and M = MetaModifiers.ash_mult()
## (difficulty, Oath, Ash Harvest). A Reckoning replaces the RunState with a
## fresh descent (wave, Bone, board, bench, stars, class levels, Necromancer
## Level, shop: all reset) and keeps the MetaState. Lichdom is not built.
class_name Prestige
extends RefCounted


## True when run `s` may Reckon now.
static func can_reckon(s: RunState) -> bool:
	return s.best_wave >= MetaData.RECKON_WAVE


## Soul Ash a Reckoning would pay with best wave `w` under modifiers `mm` (0 below the opening wave).
static func ash_for(w: int, mm: MetaModifiers) -> int:
	if w < MetaData.RECKON_WAVE:
		return 0
	return floori(MetaData.SA_SCALE * pow(float(w) / MetaData.SA_WAVE_DIV, MetaData.SA_EXP) * mm.ash_mult() + 0.000001)


## The Reckon button's preview: {"open": bool, "ash": Soul Ash now,
## "next_wave": the end of the stage after the best wave, "next_ash": Soul Ash
## at that wave, "adds": next_ash - ash, "open_at": MetaData.RECKON_WAVE}.
static func preview(s: RunState) -> Dictionary:
	var per := FormationData.WAVES_PER_STAGE  # Waves per stage.
	var nxt := (s.best_wave / per + 1) * per  # Next stage boss wave above the best.
	var now := ash_for(s.best_wave, s.meta)
	var later := ash_for(nxt, s.meta)
	return {"open": can_reckon(s), "ash": now, "next_wave": nxt, "next_ash": later, "adds": later - now,
			"open_at": MetaData.RECKON_WAVE}


## Reckons run `s` (refused = null when not open): pays the Soul Ash into its
## MetaState, counts the Reckoning, and returns the new descent (seeded from
## the old seed and the Reckoning count). The caller drops `s`.
static func reckon(s: RunState) -> RunState:
	var m := s.meta.state
	if not can_reckon(s) or m == null:
		return null
	var ash := ash_for(s.best_wave, s.meta)
	m.soul_ash += ash
	m.soul_ash_total += ash
	m.best_wave_ever = maxi(m.best_wave_ever, s.best_wave)
	m.reckonings += 1
	var n := RunState.new_run(absi([s.run_seed, m.reckonings, "reckon"].hash()) % 1000000007, s.meta)
	Sigils.carry(s, n)  # Sigils are lost, except the one pinned by the Reliquary.
	return n
