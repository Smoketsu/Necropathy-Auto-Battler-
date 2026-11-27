## Autotest: the headless battle check (`-- --autotest`). Plays waves 1..N of
## an act against a fixed test board with BattleSim alone (no nodes, no
## rendering, never touches user://), prints one summary block and quits.
## Flags (after `--`):
##   --seed=N     run seed (default 1); wave w's fight is seeded N ^ w.
##   --waves=N    waves to play (default 10).
##   --board=ID   BoardData.TEST_BOARDS id (default "default").
##   --act=ID     EnemyData.ACTS id (default "covenant").
##   --repeat=R   play the whole set R times in this process and fail (exit 1)
##                unless every repeat gives the same checksum (default 1).
## Each wave is played on its own (a loss does not stop the set), so a run
## always plays N waves. Exit code 0 = ok.
## Run layer: `--bot[=N]` plays a descent with RunBot instead, `--run-check`
## runs the money-rule self-check (RunCheck).
class_name Autotest
extends RefCounted


## Parses the flags, plays, prints, and returns the process exit code.
static func run() -> int:
	for a: String in OS.get_cmdline_user_args():
		if a == "--bot" or a.begins_with("--bot="):
			return RunBot.run()
		if a == "--run-check":
			return RunCheck.run()
	var opt := {"seed": "1", "waves": "10", "board": "default", "act": "covenant", "repeat": "1"}  # Flag -> value text.
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			opt[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	var run_seed := int(opt["seed"])  # Run seed.
	var waves := maxi(1, int(opt["waves"]))  # Waves per set.
	var board_id := String(opt["board"])  # Test board.
	var act := String(opt["act"])  # Enemy act.
	if not BoardData.TEST_BOARDS.has(board_id) or not EnemyData.ACTS.has(act):
		push_error("autotest: unknown --board=%s or --act=%s" % [board_id, act])
		return 2
	var board: Array = BoardData.TEST_BOARDS[board_id]
	var started := Time.get_ticks_msec()  # Wall clock: reporting only, never gameplay.
	print("AUTOTEST board=%s seed=%d waves=%d act=%s" % [board_id, run_seed, waves, act])
	var first := 0  # Checksum of the first repeat.
	var ok := true  # Every repeat matched.
	for rep in maxi(1, int(opt["repeat"])):
		var sums := PackedStringArray()  # Per-wave checksums.
		var wins := 0
		var timeouts := 0
		var ticks := 0
		for w in range(1, waves + 1):
			var enemies := FormationBuilder.build(act, w, run_seed)  # This wave's enemy board.
			var sim := BattleSim.new(board, enemies, run_seed, w)
			sim.run()
			sums.append(str(sim.checksum()))
			ticks += sim.tick
			if sim.winner == BattleUnit.UNDEAD:
				wins += 1
			if sim.timed_out:
				timeouts += 1
			if rep == 0:
				print("wave %d: %s ticks=%d survivors=%d/%d enemies=%d dealt=%.1f/%.1f rites=%d" % [w,
						"WIN" if sim.winner == BattleUnit.UNDEAD else ("TIMEOUT" if sim.timed_out else "LOSS"),
						sim.tick, sim.survivors(BattleUnit.UNDEAD), board.size(), enemies.size(),
						sim.dealt_by(BattleUnit.UNDEAD), sim.dealt_by(BattleUnit.ENEMY), _rites(sim)])
		var sum := "|".join(sums).hash()  # This repeat's checksum.
		if rep == 0:
			first = sum
			print("summary: wins=%d losses=%d timeouts=%d ticks=%d" % [wins, waves - wins, timeouts, ticks])
			print("checksum=%d" % sum)
		elif sum != first:
			ok = false
			print("MISMATCH repeat=%d checksum=%d" % [rep, sum])
	print("repeats=%d identical=%s" % [maxi(1, int(opt["repeat"])), "yes" if ok else "NO"])
	print("AUTOTEST DONE ms=%d" % (Time.get_ticks_msec() - started))
	return 0 if ok else 1


## Rites cast by the undead side in `sim`.
static func _rites(sim: BattleSim) -> int:
	var n := 0
	for u: BattleUnit in sim.units:
		if u.side == BattleUnit.UNDEAD:
			n += u.rites_cast
	return n
