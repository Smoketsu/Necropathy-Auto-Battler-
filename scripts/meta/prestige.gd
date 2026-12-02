## Prestige: the end of a run (GDD §9.1, revised by owner decision: the
## Reckoning as a voluntary mid-run reset is gone; DECISIONS Z7). A run ends
## when its lives run out (Descent.finish()) or when the player abandons it
## (confirmed from the menu); either way end_run() pays
## SA = floor(SA_SCALE * (W / SA_WAVE_DIV)^SA_EXP * M) Soul Ash, W = the
## highest wave won in the run (so starting deeper is faster, never worse) and
## M = MetaModifiers.ash_mult() (difficulty, Oath, Ash Harvest, the Last Claim
## record), into the MetaState, and leaves the run "over" with its results card
## (s.result) until the player starts the next one (next_run(), from an act
## start_acts() allows). The MetaState keeps everything else.
class_name Prestige
extends RefCounted


## Soul Ash a run that won up to wave `w` pays under modifiers `mm` (0 before any win).
static func ash_for(w: int, mm: MetaModifiers) -> int:
	if w < 1:
		return 0
	return floori(MetaData.SA_SCALE * pow(float(w) / MetaData.SA_WAVE_DIV, MetaData.SA_EXP) * mm.ash_mult() + 0.000001)


## Ends run `s` (lives out, or abandoned when `abandoned`): pays its Soul Ash into its
## MetaState (none without one), counts the run, records the best wave, and stores and
## returns the results card {"wave", "start", "rounds", "bosses", "ash", "best_before",
## "abandoned"}. A run already over returns its card unchanged (never pays twice).
static func end_run(s: RunState, abandoned: bool = false) -> Dictionary:
	if s.over:
		return s.result
	var m := s.meta.state
	var ash := ash_for(s.best_wave, s.meta)
	var before := m.best_wave_ever if m != null else 0
	if m != null:
		m.soul_ash += ash
		m.soul_ash_total += ash
		m.best_wave_ever = maxi(m.best_wave_ever, s.best_wave)
		m.runs += 1
	s.over = true
	s.lives = 0 if not abandoned else s.lives
	s.result = {"wave": s.best_wave, "start": s.start_wave, "rounds": s.fights, "bosses": s.bosses_cleared.size(),
			"ash": ash, "best_before": before, "abandoned": abandoned}
	return s.result


## The acts a new run may start at for meta save `m` (1-based, ascending): Act I always, and every
## act whose previous act's final boss was ever beaten (DECISIONS Z6).
static func start_acts(m: MetaState) -> Array[int]:
	var out: Array[int] = [1]
	if m == null:
		return out
	for i in range(1, CampaignData.ACTS.size()):
		var stages: Array = CampaignData.ACTS[i - 1]["stages"]
		var final_boss := String(CampaignData.STAGES[stages[stages.size() - 1]]["boss"])  # The previous act's final boss.
		if m.bosses_cleared.has(final_boss):
			out.append(i + 1)
	return out


## The next run after ended run `old` (or none: `old` null), on meta save `m`, from act `start_act`
## (clamped to start_acts(); Act I when not allowed): seeded from the old seed and the run count, with
## the Reliquary's pinned sigil carried over. `p_seed` > 0 forces the seed (a fresh save's first run).
static func next_run(m: MetaState, old: RunState, start_act: int = 1, p_seed: int = 0) -> RunState:
	var act := start_act if start_acts(m).has(start_act) else 1
	var sd := p_seed
	if sd <= 0:
		sd = absi([old.run_seed if old != null else 1, m.runs if m != null else 0, "run"].hash()) % 1000000007
	var n := RunState.new_run(sd, MetaModifiers.of(m), act)
	if old != null:
		Sigils.carry(old, n)  # Sigils are lost, except the one pinned by the Reliquary.
	return n
