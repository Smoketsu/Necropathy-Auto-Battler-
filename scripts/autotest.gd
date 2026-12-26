## Autotest: the headless battle check (`-- --autotest`). Plays waves of the
## campaign against a fixed test board with BattleSim alone (no nodes, no
## rendering, never touches user://), prints one summary block and quits.
## Flags (after `--`):
##   --seed=N       run seed (default 1); wave w's fight is seeded N ^ w.
##   --waves=N      waves to play (default 10).
##   --wave-from=N  first wave (default 1): --wave-from=10 --waves=1 plays Sir Alaric.
##   --board=ID     BoardData.TEST_BOARDS id (default "default").
##   --act=ID       CampaignData.ACTS id (covenant / corsair / court / city /
##                  shogunate; "" = the campaign's own order, default).
##   --board-mult=X multiply every board entry's mult by X (default 1; stands in
##                  for the levels a run would have, to test the late bosses).
##   --bonds-off=L  Bond ids switched off (comma list, or "all"; Synergies.disabled):
##                  the on / off measure of docs/BALANCE.md "Later-class Bonds".
##   --repeat=R     play the whole set R times in this process and fail (exit 1)
##                  unless every repeat gives the same checksum (default 1).
## Each wave is played on its own (a loss does not stop the set), so a run
## always plays N waves. Summary lines: wins / losses, the checksum, the board's
## kinships and bonds, Rites by class, and one line per miniboss / boss fought
## (phases reached, specials cast, result), and the act rules' counters
## ("act rules: boarders=N blood_healed=X draw_cuts=N ..."; ActRule.report()). Exit code 0 = ok.
## Run layer: `--bot[=N]` plays a run with RunBot instead, `--run-check`
## runs the money-rule self-check (RunCheck), `--bot --runs=N` the
## multi-run bot (MetaBot), `--meta-check` the meta layer's self-check
## (MetaCheck; its file checks need `--meta-save`).
class_name Autotest
extends RefCounted


## Parses the flags, plays, prints, and returns the process exit code.
static func run() -> int:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--bonds-off="):  # Every mode (the battle check and the bots).
			Synergies.disabled.assign(a.substr(12).split(","))
		if a.begins_with("--paths="):
			Policy.path_mode = a.get_slice("=", 1)
		if a.begins_with("--vows="):  # 0 / 1 = the bot keeps the first / second vow of every top kinship tier.
			Policy.vow = clampi(int(a.get_slice("=", 1)), 0, 1)
		if a == "--forge=off":
			Policy.forge = false
		if a.begins_with("--placement="):  # off = the rules do not exist; blind = they do, the bot ignores them.
			Placement.enabled = a.get_slice("=", 1) != "off"
			Policy.placement = a.get_slice("=", 1) == "on"
	for a: String in OS.get_cmdline_user_args():
		if a == "--bot" or a.begins_with("--bot="):
			return RunBot.run()
		if a == "--run-check":
			return RunCheck.run()
		if a == "--meta-check":
			return MetaCheck.run()
	var opt := {"seed": "1", "waves": "10", "wave-from": "1", "board": "default", "act": "", "repeat": "1"}  # Flag -> value text.
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			opt[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	var run_seed := int(opt["seed"])  # Run seed.
	var waves := maxi(1, int(opt["waves"]))  # Waves per set.
	var first_wave := maxi(1, int(opt["wave-from"]))  # First wave.
	var board_id := String(opt["board"])  # Test board.
	var act := String(opt["act"])  # Enemy act ("" = campaign order).
	if not BoardData.TEST_BOARDS.has(board_id) or (act != "" and Campaign.act_row(act).is_empty()):
		push_error("autotest: unknown --board=%s or --act=%s" % [board_id, act])
		return 2
	var board: Array = BoardData.TEST_BOARDS[board_id]
	var bm := float(opt.get("board-mult", "1"))  # Extra board HP / damage multiplier (boss testing).
	if bm != 1.0:
		var scaled: Array = []  # The board with every mult x bm.
		for e: Dictionary in board:
			var c := e.duplicate()
			c["mult"] = float(e.get("mult", 1.0)) * bm
			scaled.append(c)
		board = scaled
	var started := Time.get_ticks_msec()  # Wall clock: reporting only, never gameplay.
	print("AUTOTEST board=%s seed=%d waves=%d-%d act=%s" % [board_id, run_seed, first_wave, first_wave + waves - 1, act if act != "" else "campaign"])
	var first := 0  # Checksum of the first repeat.
	var ok := true  # Every repeat matched.
	var rites := {}  # Class -> Rites cast (first repeat).
	var bosses := PackedStringArray()  # One line per miniboss / boss fight (first repeat).
	var rule_stats := {}  # Act rule counter -> total over the set (first repeat; ActRule.report()).
	var by_class := {}  # Undead class -> damage dealt over the set (first repeat; the Bond lift measure).
	var by_mark := {}  # Undead class -> the part of it from Bond mark bonuses (BattleUnit.mark_dealt).
	var fallen := {}  # Undead class -> board units of it dead at the end of their fights (Aegis's measure).
	for rep in maxi(1, int(opt["repeat"])):
		var sums := PackedStringArray()  # Per-wave checksums.
		var wins := 0
		var timeouts := 0
		var ticks := 0
		for w in range(first_wave, first_wave + waves):
			var enemies := FormationBuilder.build(act, w, run_seed)  # This wave's enemy board.
			var sim := BattleSim.new(board, enemies, run_seed, w, act)
			sim.run()
			sums.append(str(sim.checksum()))
			ticks += sim.tick
			if sim.winner == BattleUnit.UNDEAD:
				wins += 1
			if sim.timed_out:
				timeouts += 1
			if rep == 0:
				var result := "WIN" if sim.winner == BattleUnit.UNDEAD else ("TIMEOUT" if sim.timed_out else "LOSS")
				print("wave %d (%s): %s ticks=%d survivors=%d/%d enemies=%d dealt=%.1f/%.1f rites=%d" % [w,
						Campaign.label(w, act), result, sim.tick, sim.survivors(BattleUnit.UNDEAD), board.size(), enemies.size(),
						sim.dealt_by(BattleUnit.UNDEAD), sim.dealt_by(BattleUnit.ENEMY), _rites(sim)])
				if sim.rule != null:
					var rep_d := sim.rule.report()  # This fight's counters.
					for k: String in rep_d:
						rule_stats[k] = float(rule_stats.get(k, 0.0)) + float(rep_d[k])
				for u: BattleUnit in sim.units:
					if u.side == BattleUnit.UNDEAD and u.cell.x >= 0:
						by_class[u.kind] = float(by_class.get(u.kind, 0.0)) + u.dealt
						by_mark[u.kind] = float(by_mark.get(u.kind, 0.0)) + u.mark_dealt
						fallen[u.kind] = int(fallen.get(u.kind, 0)) + (0 if u.alive else 1)
					if u.side == BattleUnit.UNDEAD and u.rites_cast > 0:
						rites[u.kind] = int(rites.get(u.kind, 0)) + u.rites_cast
					if u.kit is BossKit:
						var casts: Dictionary = u.vars["casts"]
						var parts := PackedStringArray()
						for k: String in casts:
							parts.append("%s:%d" % [k, int(casts[k])])
						bosses.append("%s wave=%d phases=%d attacks=%s hp_left=%.0f%% result=%s" % [u.kind, w, int(u.vars["phase"]),
								",".join(parts) if not parts.is_empty() else "-", 100.0 * u.hp / u.max_hp, result])
		var sum := "|".join(sums).hash()  # This repeat's checksum.
		if rep == 0:
			first = sum
			print("summary: wins=%d losses=%d timeouts=%d ticks=%d" % [wins, waves - wins, timeouts, ticks])
			print("checksum=%d" % sum)
		elif sum != first:
			ok = false
			print("MISMATCH repeat=%d checksum=%d" % [rep, sum])
	print("synergies: %s" % _synergy_line(Synergies.evaluate(board)))
	var rparts := PackedStringArray()  # "class=n" of the Rites cast.
	var rkeys := rites.keys()
	rkeys.sort()
	for k: String in rkeys:
		rparts.append("%s=%d" % [k, int(rites[k])])
	var dparts := PackedStringArray()  # "class=damage" of the board's classes.
	var dkeys := by_class.keys()
	dkeys.sort()
	for k: String in dkeys:
		dparts.append("%s=%.0f" % [k, float(by_class[k])])
	print("dealt by class: %s" % " ".join(dparts))
	var mparts := PackedStringArray()  # "class=+lift%" of the classes a mark bonus helped.
	for k: String in dkeys:
		var md := float(by_mark[k])  # Damage from mark bonuses.
		if md > 0.0:
			mparts.append("%s=+%.1f%%" % [k, 100.0 * md / maxf(1.0, float(by_class[k]) - md)])
	var fparts := PackedStringArray()  # "class=n" of the board units that fell.
	for k: String in dkeys:
		fparts.append("%s=%d" % [k, int(fallen[k])])
	print("fallen by class: %s" % " ".join(fparts))
	print("mark bonus lift: %s" % (" ".join(mparts) if not mparts.is_empty() else "none"))
	print("rites by class: %s" % (" ".join(rparts) if not rparts.is_empty() else "none"))
	var aparts := PackedStringArray()  # "counter=n" of the act rules met.
	var akeys := rule_stats.keys()
	akeys.sort()
	for k: String in akeys:
		aparts.append("%s=%.0f" % [k, float(rule_stats[k])])
	print("act rules: %s" % (" ".join(aparts) if not aparts.is_empty() else "none"))
	for line: String in bosses:
		print("boss: %s" % line)
	print("repeats=%d identical=%s" % [maxi(1, int(opt["repeat"])), "yes" if ok else "NO"])
	print("AUTOTEST DONE ms=%d" % (Time.get_ticks_msec() - started))
	return 0 if ok else 1


## "kinships=bone:1(2) ... bonds=a,b" for a Synergies.evaluate() result
## (tier, then the distinct classes counted).
static func _synergy_line(syn: Dictionary) -> String:
	var kin := PackedStringArray()  # Active kinships.
	for id: String in syn["kinships"]:
		var k: Dictionary = syn["kinships"][id]
		if int(k["tier"]) > 0:
			kin.append("%s:%d(%d)" % [id, int(k["tier"]), int(k["count"])])
	var bonds: Array = syn["bonds"]
	return "kinships=%s bonds=%s" % [",".join(kin) if not kin.is_empty() else "none", ",".join(bonds) if not bonds.is_empty() else "none"]


## Rites cast by the undead side in `sim`.
static func _rites(sim: BattleSim) -> int:
	var n := 0
	for u: BattleUnit in sim.units:
		if u.side == BattleUnit.UNDEAD:
			n += u.rites_cast
	return n
