## MetaBot: the multi-run balance tool (GDD §12.2, revised by owner decision:
## DECISIONS Z12): `-- --autotest --bot --runs=N [--seed=S] [--repeat=R] [--lichdom]`.
## Starts from an empty MetaState (in memory; never touches user://), plays
## each run to its end with RunBot's policy, spends the Soul Ash on the
## Ossuary (the cheapest affordable row of MetaData.BOT_OSSUARY, repeatedly),
## starts the next run at the deepest open act whose first wave is at least
## MetaData.BOT_START_BACK waves below the cycle's best (start_act()), and with
## --lichdom takes the open Lichdom after LichdomData.BOT_LICH_STALL runs
## without a new cycle best. Time is real time at 1x estimated from sim time:
## each fight's ticks plus MetaData.ROUND_PLAN_S per round (deterministic).
## Prints one line per run (start wave, wave reached, rounds, minutes, Soul
## Ash, bosses first cleared, lives lost), what it bought, the Lichdoms, a
## progression curve (best wave ever after each run, cumulative hours) and a
## checksum. Loadout flags as RunBot's (--commander= / --ultimate= / --relics=).
class_name MetaBot
extends RefCounted


## Plays `n` runs from seed `run_seed`; prints when `verbose`; returns the checksum.
static func play(run_seed: int, n: int, verbose: bool, opt: Dictionary = {}) -> int:
	var m := MetaState.new()
	RunBot.loadout_flags(m, opt)
	var lich := opt.has("lichdom") or OS.get_cmdline_user_args().has("--lichdom")
	var s := Prestige.next_run(m, null, 1, run_seed)
	var sums := PackedStringArray()  # Per-run checksums.
	var hours := 0.0  # Real hours at 1x so far.
	var curve := PackedStringArray()  # "run:best wave ever".
	var cyc := {"runs": 0, "hours": 0.0, "stall": 0, "best": 0, "n": 1}  # This Lichdom cycle (the bot's bookkeeping).
	for r in n:
		var start := s.start_wave
		var ash0 := m.soul_ash_total
		var rl := RunBot.play_run(s, 100000)
		sums.append(str(int(rl["checksum"])))
		var mins := float(rl["seconds"]) / 60.0
		hours += mins / 60.0
		var bought := _spend(m)
		if verbose:
			print("run %d: start=%d wave=%d rounds=%d minutes=%.1f soul_ash=%d bosses=%s losses=%s" % [r + 1, start, s.best_wave,
					s.fights, mins, m.soul_ash_total - ash0, " ".join(rl["bosses"]) if not (rl["bosses"] as PackedStringArray).is_empty() else "-",
					" ".join(rl["losses_at"])])
			print("run %d buys: %s ash_left=%d levels=%s" % [r + 1, ",".join(bought) if not bought.is_empty() else "-", m.soul_ash, _levels(m)])
			print("run %d paths=%s" % [r + 1, " ".join(rl["paths"])])
			print("run %d vows=%s" % [r + 1, " ".join(rl["vows"])])
			print("run %d %s board=%s" % [r + 1, RunBot.part1_line(s, int(rl["ults"]), int(rl["fills"])).trim_prefix("bot: "), RunBot.board_text(s)])
		curve.append("%d:%d" % [r + 1, m.best_wave_ever])
		cyc["runs"] = int(cyc["runs"]) + 1
		cyc["hours"] = float(cyc["hours"]) + mins / 60.0
		cyc["stall"] = 0 if s.best_wave > int(cyc["best"]) else int(cyc["stall"]) + 1
		cyc["best"] = maxi(int(cyc["best"]), s.best_wave)
		if lich and Lichdom.can(m) and int(cyc["stall"]) >= LichdomData.BOT_LICH_STALL:
			var p := int(Lichdom.preview(m)["phylacteries"])
			Lichdom.lichdom(m)
			if verbose:
				print("lichdom %d: after run %d runs=%d hours=%.1f best_wave=%d phylacteries=+%d total=%d" % [int(cyc["n"]), r + 1,
						int(cyc["runs"]), float(cyc["hours"]), int(cyc["best"]), p, m.phylacteries_total])
			cyc = {"runs": 0, "hours": 0.0, "stall": 0, "best": 0, "n": int(cyc["n"]) + 1}
		s = Prestige.next_run(m, s, start_act(m))
	var sum := ("|".join(sums) + str(m.checksum())).hash()
	if verbose:
		print("curve: %s" % " ".join(curve))
		print("meta: runs=%d hours=%.1f soul_ash_total=%d best_wave_ever=%d lichdoms=%d phylacteries=%d masteries=%d last_claim_best=%d bosses=%d" % [
				m.runs, hours, m.soul_ash_total, m.best_wave_ever, m.lichdoms, m.phylacteries_total, Achievements.value(m, "masteries"),
				m.last_claim_best, m.bosses_cleared.size()])
		print("achievements=%d/%d" % [Achievements.earned(m).size(), AchievementData.ORDER.size()])
		print("checksum=%d" % sum)
	return sum


## The act the bot starts its next run at: the deepest open act (Prestige.start_acts()) whose first
## wave is at least MetaData.BOT_START_BACK waves below its reference wave (Act I otherwise): the
## cycle's best, or right after a Lichdom BOT_LICH_START_FRAC of the best ever (the Phylacteries carry it).
static func start_act(m: MetaState) -> int:
	var ref := maxi(m.cycle_best(), roundi(float(m.best_wave_ever) * MetaData.BOT_LICH_START_FRAC))
	var pick := 1
	for a: int in Prestige.start_acts(m):
		if (a - 1) * FormationData.WAVES_PER_STAGE * 3 + 1 <= ref - MetaData.BOT_START_BACK:
			pick = a
	return pick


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


## "id=level,..." of `m`'s Ossuary, sorted.
static func _levels(m: MetaState) -> String:
	var ks: Array = m.ossuary.keys()
	ks.sort()
	var parts := PackedStringArray()
	for k: String in ks:
		parts.append("%s=%d" % [k, m.level(k)])
	return ",".join(parts)
