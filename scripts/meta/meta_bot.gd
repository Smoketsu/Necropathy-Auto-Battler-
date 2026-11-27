## MetaBot: the multi-descent balance tool (GDD §12.2, milestone 3's exit):
## `-- --autotest --bot --descents=N [--seed=S] [--repeat=R]`. Starts from an
## empty MetaState (in memory; never touches user://), plays each descent with
## RunBot's turn policy, Reckons once the Reckoning is open and pushes have
## stalled for MetaData.BOT_STALL_FIGHTS fights (or at BOT_MAX_FIGHTS), spends
## the Soul Ash on the Ossuary (the cheapest affordable row of
## MetaData.BOT_OSSUARY, repeatedly), and starts again. Time is sim time: each
## fight's ticks plus the March On pause (deterministic; no wall clock).
## Prints one line per descent (best wave, fights and sim hours to reach it,
## Soul Ash earned, Soul Ash per sim hour, the wall, the time to reach the
## previous descent's best wave), a compact wave-vs-time curve per descent,
## the Ossuary bought, the Part I line (evolutions, sigils, ultimates; loadout
## flags as RunBot's: --commander= / --ultimate= / --relics=), and a checksum.
class_name MetaBot
extends RefCounted


## Plays `n` descents from seed `run_seed`; prints when `verbose`; returns the checksum.
static func play(run_seed: int, n: int, verbose: bool, opt: Dictionary = {}) -> int:
	var m := MetaState.new()
	RunBot.loadout_flags(m, opt)
	var mm := MetaModifiers.of(m)
	var s := RunState.new_run(run_seed, mm)
	var sums := PackedStringArray()  # Per-fight sim checksums.
	var prev_best := 0  # Best wave of the previous descent.
	var lich := opt.has("lichdom") or OS.get_cmdline_user_args().has("--lichdom")  # Learn Lichdom and automation.
	var cyc := {"descents": 0, "ticks": 0, "best": 0, "stall": 0, "n": 1}  # This Lichdom cycle (bot's own bookkeeping).
	for d in n:
		var upgrades := 0  # Upgrades since Farm mode began.
		var lost_at: Dictionary = {}  # Wave -> pushes lost there.
		var ticks := 0  # Sim ticks this descent (fights + pauses).
		var best_at_ticks := 0  # Ticks when the best wave was reached.
		var best_at_fight := 0
		var prev_at := -1  # Ticks when the previous descent's best was passed (-1 = never).
		var stall := 0  # Fights since the last new best wave.
		var curve := PackedStringArray()  # "h:wave" every BOT_CURVE_STEP_H sim hours.
		var step_ticks := roundi(MetaData.BOT_CURVE_STEP_H * 3600.0 * float(CombatData.TICK_RATE))
		var next_mark := step_ticks
		var start_wave := s.wave
		var f := 0
		var ults := 0  # Ultimates cast this descent.
		var fills := 0  # Soul meter fills this descent.
		while f < MetaData.BOT_MAX_FIGHTS:
			upgrades += RunBot.turn(s)
			if s.farm and upgrades >= ShopData.BOT_PUSH_UPGRADES:
				Descent.push(s)
				upgrades = 0
			var was_farm := s.farm
			var before := s.best_wave
			var sim := Descent.begin(s)
			sim.run()
			sums.append(str(sim.checksum()))
			var res := Descent.finish(s, sim)
			for a: String in res["auto"]:  # Automation's levels and buys count as the bot's upgrades (its push rule).
				if a.begins_with("auto_level") or a.begins_with("auto_shop"):
					upgrades += int(a.get_slice(":", 1))
			ults += int(res["ults"])
			fills += int(res["soul_fills"])
			f += 1
			ticks += sim.tick + roundi(MetaData.WAVE_PAUSE_S * float(CombatData.TICK_RATE))
			while ticks >= next_mark:
				curve.append("%s:%d" % [_h(next_mark), s.best_wave])
				next_mark += step_ticks
			if not bool(res["won"]):
				if not was_farm:
					lost_at[int(res["wave"])] = int(lost_at.get(int(res["wave"]), 0)) + 1
				upgrades = 0
			if s.best_wave > before:
				stall = 0
				best_at_ticks = ticks
				best_at_fight = f
				if prev_at < 0 and prev_best > 0 and s.best_wave >= prev_best:
					prev_at = ticks
			else:
				stall += 1
			if Prestige.can_reckon(s) and (stall >= MetaData.BOT_STALL_FIGHTS or Automation.wants_reckon(s)):
				break
		var wall := 0  # Wave with the most lost pushes.
		for w: int in lost_at:
			if int(lost_at[w]) > int(lost_at.get(wall, 0)) or (int(lost_at[w]) == int(lost_at.get(wall, 0)) and w > wall):
				wall = w
		var best := s.best_wave
		var ash := Prestige.ash_for(best, mm) if Prestige.can_reckon(s) else 0
		var hours := float(ticks) / float(CombatData.TICK_RATE) / 3600.0
		if verbose:
			print("descent %d: start=%d best_wave=%d at fight %d (%.2f h) fights=%d hours=%.2f soul_ash=%d ash_per_h=%.1f wall=wave %d (lost pushes %d) reached_prev_best=%s" % [
					d + 1, start_wave, best, best_at_fight, _hf(best_at_ticks), f, hours, ash, float(ash) / maxf(hours, 0.001),
					wall, int(lost_at.get(wall, 0)), (_h(prev_at) + "h") if prev_at >= 0 else "-"])
			print("descent %d curve: %s" % [d + 1, " ".join(curve)])
			print("descent %d %s" % [d + 1, RunBot.part1_line(s, ults, fills).trim_prefix("bot: ")])
		prev_best = best
		if lich:
			cyc["descents"] = int(cyc["descents"]) + 1
			cyc["ticks"] = int(cyc["ticks"]) + ticks
			cyc["stall"] = 0 if best > int(cyc["best"]) else int(cyc["stall"]) + 1
			cyc["best"] = maxi(int(cyc["best"]), best)
			if Lichdom.can(m) and int(cyc["stall"]) >= LichdomData.BOT_LICH_STALL:
				var p := int(Lichdom.preview(s)["phylacteries"])
				Automation.save_formation(m, s, 0)  # No-op until formation memory is owned.
				var ln := Lichdom.lichdom(s)
				var got := _automate(m)
				if verbose:
					print("lichdom %d: descents=%d hours=%.2f best_wave=%d phylacteries=+%d total=%d automation=%s" % [int(cyc["n"]),
							int(cyc["descents"]), _hf(int(cyc["ticks"])), int(cyc["best"]), p, m.phylacteries_total, ",".join(got) if not got.is_empty() else "-"])
				cyc = {"descents": 0, "ticks": 0, "best": 0, "stall": 0, "n": int(cyc["n"]) + 1}
				s = ln
				continue
		var next := Prestige.reckon(s)
		if next == null:
			break
		var bought := _spend(m)
		if verbose:
			print("descent %d ossuary: bought %s ash_left=%d levels=%s" % [d + 1, ",".join(bought) if not bought.is_empty() else "-",
					m.soul_ash, _levels(m)])
		s = next
	var sum := ("|".join(sums) + str(m.checksum())).hash()
	if verbose and lich:
		print("lichdom %d (open): descents=%d hours=%.2f best_wave=%d phylacteries_now=%d total=%d lichdoms=%d masteries=%d last_claim_best=%d" % [
				int(cyc["n"]), int(cyc["descents"]), _hf(int(cyc["ticks"])), int(cyc["best"]),
				int(Lichdom.preview(s)["phylacteries"]), m.phylacteries_total, m.lichdoms, Achievements.value(m, "masteries"), m.last_claim_best])
		print("achievements=%d/%d %s" % [Achievements.earned(m).size(), AchievementData.ORDER.size(), ",".join(Achievements.earned(m))])
	if verbose:
		print("meta: reckonings=%d soul_ash_total=%d best_wave_ever=%d bosses=%s" % [m.reckonings, m.soul_ash_total,
				m.best_wave_ever, str(m.bosses_cleared)])
		print("checksum=%d" % sum)
	return sum


## Spends `m`'s Soul Ash: repeatedly the cheapest affordable row of BOT_OSSUARY (list order breaks ties). Returns ids bought.
static func _spend(m: MetaState) -> PackedStringArray:
	var out := PackedStringArray()
	while true:
		var pick := ""
		for id: String in MetaData.BOT_OSSUARY:
			var c := Ossuary.cost(m, id)
			if c >= 0 and c <= m.soul_ash and (pick == "" or c < Ossuary.cost(m, pick)):
				pick = id
		if pick == "" or not Ossuary.buy(m, pick):
			break
		out.append(pick)
	return out


## Buys `m`'s automation in LichdomData.BOT_AUTOMATION order while affordable
## (each switched on; formation slot 0 chosen once it holds a board). Returns ids bought.
static func _automate(m: MetaState) -> PackedStringArray:
	var out := PackedStringArray()
	for id: String in LichdomData.BOT_AUTOMATION:
		if Automation.buy(m, id) == "":
			out.append(id)
	if Automation.owned(m, "formation_memory") and m.formation_slot < 0:
		Automation.pick_formation(m, 0)
	return out


## "id=level,..." of `m`'s Ossuary, sorted.
static func _levels(m: MetaState) -> String:
	var ks: Array = m.ossuary.keys()
	ks.sort()
	var parts := PackedStringArray()
	for k: String in ks:
		parts.append("%s=%d" % [k, m.level(k)])
	return ",".join(parts)


## Sim hours of `ticks` as text (one decimal).
static func _h(ticks: int) -> String:
	return "%.1f" % _hf(ticks)


## Sim hours of `ticks`.
static func _hf(ticks: int) -> float:
	return float(ticks) / float(CombatData.TICK_RATE) / 3600.0
