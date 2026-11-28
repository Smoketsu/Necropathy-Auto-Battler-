## Offline: farm bookkeeping and the offline estimate (GDD §5.4). Every farm
## fight goes into MetaState.farm_ring (the last MetaData.FARM_RING) through
## record() (called by MetaModifiers.on_fight()). On load, estimate() turns the
## ring's average rate into Bone for the time away: estimated, never
## simulated, capped at MetaModifiers.offline_cap_s(). Sim time maps to real
## time at MetaData.REAL_S_PER_SIM_S (the 1x pace, DECISIONS M3) plus the
## March On pause per fight. Wall-clock time enters only as `away_s`, which
## SaveGame measures; nothing here reads a clock.
class_name Offline
extends RefCounted


## Records one farm fight of `ticks` sim ticks that paid `bone` Bone (`won`).
static func record(m: MetaState, ticks: int, bone: float, won: bool) -> void:
	m.farm_ring.append([ticks + roundi(MetaData.WAVE_PAUSE_S * float(CombatData.TICK_RATE)), bone, 1 if won else 0])
	while m.farm_ring.size() > MetaData.FARM_RING:
		m.farm_ring.pop_front()


## The ring's average: {"s_per_wave": real s per fight, "bone_per_wave": Bone
## per fight (losses count as 0), "win_rate": 0..1, "samples": fights}. An
## empty ring gives zeros (nothing is paid).
static func rate(m: MetaState) -> Dictionary:
	var n := m.farm_ring.size()
	if n == 0:
		return {"s_per_wave": 0.0, "bone_per_wave": 0.0, "win_rate": 0.0, "samples": 0}
	var ticks := 0
	var bone := 0.0  # Bone of the ring's fights (whole floats).
	var wins := 0
	for r: Array in m.farm_ring:
		ticks += int(r[0])
		bone += float(r[1])
		wins += int(r[2])
	return {"s_per_wave": float(ticks) / float(CombatData.TICK_RATE) * MetaData.REAL_S_PER_SIM_S / float(n),
			"bone_per_wave": bone / float(n), "win_rate": float(wins) / float(n), "samples": n}


## The results card for `away_s` real seconds away under modifiers `mm`:
## {"away_s", "counted_s" (after the cap), "capped": bool, "waves": fights
## farmed, "bone": Bone earned, "win_rate"}. Pure: nothing is paid.
static func estimate(mm: MetaModifiers, away_s: int) -> Dictionary:
	var cap := mm.offline_cap_s()  # Seconds that may pay.
	var counted := clampi(away_s, 0, cap)
	var r := rate(mm.state) if mm.state != null else rate(MetaState.new())
	var waves := 0
	if float(r["s_per_wave"]) > 0.0 and away_s >= MetaData.OFFLINE_MIN_S:
		waves = floori(float(counted) / float(r["s_per_wave"]))
	return {"away_s": maxi(away_s, 0), "counted_s": counted, "capped": away_s > cap, "waves": waves,
			"bone": Economy.cap(floorf(float(waves) * float(r["bone_per_wave"]))), "win_rate": float(r["win_rate"])}


## Pays the estimate for `away_s` into run `s` (Bone, counted as earned) and
## returns the results card (see estimate()). Called once on load.
static func collect(s: RunState, away_s: int) -> Dictionary:
	var card := estimate(s.meta, away_s)
	s.gain(float(card["bone"]))
	return card
