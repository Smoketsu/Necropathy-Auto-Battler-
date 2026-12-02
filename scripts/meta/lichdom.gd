## Lichdom: the second prestige layer (GDD §9.1, §9.3, revised by owner
## decision: a rare, late reset between runs; DECISIONS Z8). Opens once wave
## LichdomData.LICHDOM_WAVE has been won in this Lichdom cycle
## (MetaState.cycle_best()); pays P = floor(PHY_SCALE * (W / LICHDOM_WAVE)^PHY_EXP)
## Phylacteries, W = the cycle's best wave (so going further pays more). Each
## Phylactery earned is x PHYLACTERY_MULT unit HP and damage for good
## (MetaModifiers, the one path); there is nothing to spend them on.
## Taken between runs only (no run in progress: the last one ended). Resets
## Soul Ash, the Ossuary, the Oath tier, the Reliquary pin and the relics past
## the base slots; keeps unlocks, owned relics, Commander / ultimate picks,
## evolutions known, masteries, the Last Claim record, trials and lifetime stats.
class_name Lichdom
extends RefCounted

## What a Lichdom resets (the UI's preview list).
const RESETS: Array[String] = ["Soul Ash", "Ossuary levels", "Oath tier", "Pinned sigil"]  # GDD §9.1
## What a Lichdom keeps (the UI's preview list).
const KEEPS: Array[String] = ["Unit and Commander unlocks", "Start acts", "Relics owned", "Masteries",
		"Achievements", "Last Claim record", "Lifetime stats"]  # GDD §9.1


## Phylacteries a Lichdom pays with cycle best wave `w` (0 below LICHDOM_WAVE).
static func phylacteries_for(w: int) -> int:
	if w < LichdomData.LICHDOM_WAVE:
		return 0
	return floori(LichdomData.PHY_SCALE * pow(float(w) / float(LichdomData.LICHDOM_WAVE), LichdomData.PHY_EXP) + 0.000001)


## True when `m` may take a Lichdom now (its cycle reached the opening wave).
static func can(m: MetaState) -> bool:
	return m != null and m.cycle_best() >= LichdomData.LICHDOM_WAVE


## The Lichdom button's preview for `m`: {"open": bool, "phylacteries": paid now,
## "best": the cycle's best wave, "open_at": LICHDOM_WAVE, "total": Phylacteries earned so far,
## "mult_now" / "mult_after": unit multiplier now / after, "resets": RESETS, "keeps": KEEPS}.
static func preview(m: MetaState) -> Dictionary:
	var best := m.cycle_best() if m != null else 0
	var p := phylacteries_for(best)
	var total := m.phylacteries_total if m != null else 0
	return {"open": can(m), "phylacteries": p, "best": best, "open_at": LichdomData.LICHDOM_WAVE, "total": total,
			"mult_now": pow(LichdomData.PHYLACTERY_MULT, float(total)),
			"mult_after": pow(LichdomData.PHYLACTERY_MULT, float(total + p)), "resets": RESETS, "keeps": KEEPS}


## Takes a Lichdom on `m` (false when not open): pays the Phylacteries and resets the fields listed
## in RESETS. The caller starts the next run and saves.
static func lichdom(m: MetaState) -> bool:
	if not can(m):
		return false
	var p := phylacteries_for(m.cycle_best())
	m.phylacteries_total += p
	m.lichdoms += 1
	m.cycle_best_wave = 0
	m.soul_ash = 0
	m.ossuary = {}
	m.oath = 0
	m.pinned_sigil = ""
	while m.relics.size() > RelicData.BASE_SLOTS:  # The Relic Altar is an Ossuary row.
		m.relics.pop_back()
	return true
