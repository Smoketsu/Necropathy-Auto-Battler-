## Lichdom: the second prestige layer (GDD §9.1, §9.3; DECISIONS L1-L2). Opens
## once wave LichdomData.LICHDOM_WAVE (150, the end of Act V) has been won in
## this Lichdom cycle (MetaState.cycle_best()); pays
## P = floor(PHY_SCALE * (W / LICHDOM_WAVE)^PHY_EXP) Phylacteries, W = the
## cycle's best wave (so going further than 150 pays more). Each Phylactery
## EARNED is x PHYLACTERY_MULT unit HP, damage and Bone (MetaModifiers, the one
## path); the ones in hand buy automation (Automation.buy()).
## Resets everything a Reckoning resets (the descent) PLUS Soul Ash, the Ossuary,
## the Oath tier, the Reliquary pin and the relics past the base slots; keeps
## unlocks, owned relics, Commander / ultimate picks, evolutions known,
## masteries, automation, formation memory, the Last Claim record, trials,
## lifetime stats and the farm ring.
class_name Lichdom
extends RefCounted

## What a Lichdom resets (the UI's preview list).
const RESETS: Array[String] = ["The descent (wave, Bone, board, stars, class levels, Necromancer Level, sigils)",
		"Soul Ash", "Ossuary levels", "Oath tier", "Pinned sigil"]  # GDD §9.1
## What a Lichdom keeps (the UI's preview list).
const KEEPS: Array[String] = ["Unit and Commander unlocks", "Relics owned", "Masteries", "Automation and formation memory",
		"Achievements", "Last Claim record", "Lifetime stats"]  # GDD §9.1


## Phylacteries a Lichdom pays with cycle best wave `w` (0 below LICHDOM_WAVE).
static func phylacteries_for(w: int) -> int:
	if w < LichdomData.LICHDOM_WAVE:
		return 0
	return floori(LichdomData.PHY_SCALE * pow(float(w) / float(LichdomData.LICHDOM_WAVE), LichdomData.PHY_EXP) + 0.000001)


## True when `m` may take a Lichdom now.
static func can(m: MetaState) -> bool:
	return m != null and m.cycle_best() >= LichdomData.LICHDOM_WAVE


## The Lichdom button's preview for run `s`: {"open": bool, "phylacteries": paid now,
## "best": the cycle's best wave (this descent included), "next_wave": the next stage boss wave above it,
## "next_phylacteries": paid at that wave, "open_at": LICHDOM_WAVE, "total": Phylacteries earned so far,
## "mult_now" / "mult_after": unit and Bone multiplier now / after, "resets": RESETS, "keeps": KEEPS}.
static func preview(s: RunState) -> Dictionary:
	var m := s.meta.state
	var best := maxi(m.cycle_best() if m != null else 0, s.best_wave)
	var per := FormationData.WAVES_PER_STAGE
	var nxt := (best / per + 1) * per
	var p := phylacteries_for(best)
	var total := m.phylacteries_total if m != null else 0
	return {"open": can(m), "phylacteries": p, "best": best, "next_wave": nxt, "next_phylacteries": phylacteries_for(nxt),
			"open_at": LichdomData.LICHDOM_WAVE, "total": total,
			"mult_now": pow(LichdomData.PHYLACTERY_MULT, float(total)),
			"mult_after": pow(LichdomData.PHYLACTERY_MULT, float(total + p)), "resets": RESETS, "keeps": KEEPS}


## Takes a Lichdom from run `s` (refused = null when not open): pays the
## Phylacteries, resets the fields listed in RESETS and returns the new descent
## (seeded from the old seed and the Lichdom count). The caller drops `s` and saves.
static func lichdom(s: RunState) -> RunState:
	var m := s.meta.state
	if not can(m):
		return null
	var p := phylacteries_for(maxi(m.cycle_best(), s.best_wave))
	m.best_wave_ever = maxi(m.best_wave_ever, s.best_wave)
	m.phylacteries += p
	m.phylacteries_total += p
	m.lichdoms += 1
	m.cycle_best_wave = 0
	m.soul_ash = 0
	m.ossuary = {}
	m.oath = 0
	m.pinned_sigil = ""
	while m.relics.size() > RelicData.BASE_SLOTS:  # The Relic Altar is an Ossuary row.
		m.relics.pop_back()
	return RunState.new_run(absi([s.run_seed, m.lichdoms, "lichdom"].hash()) % 1000000007, s.meta)
