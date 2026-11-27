## RunBot: a simple player for the run layer and its autotest
## (`-- --autotest --bot[=N]`, N = fights to play, default ShopData.BOT_FIGHTS).
## Plays one descent headless (no nodes, never touches user://) and prints a
## summary block: best wave, fights, Bone earned / spent, stars and levels,
## where it walled, the first fight's result, the fight of each first boss
## clear (wave@fight), a checksum. Policy per turn (between fights): raise the
## Necromancer Level when the army fills the cap, buy copies of classes it
## owns (or anything while the board has room), sell the weakest bench unit
## when the bench is full, reroll when rich and nothing helps, arrange the
## board (front roles in rows 0-1, the rest in rows 3-2, strongest centre
## out), spend what is left on the cheapest class level of the board, and
## push again once farming has paid for ShopData.BOT_PUSH_UPGRADES upgrades.
## `--seed=N` sets the run seed, `--repeat=R` replays and fails unless identical.
## `--descents=N` plays N descents with Reckonings and the Ossuary instead (MetaBot).
## Part I systems: the bot equips every sigil it finds (an evolution sigil on
## its matching 3-star class first, kept while it owns a 2-star of that class, otherwise
## on the strongest board unit with a free slot), buys the shop's sigil offer
## when rich with an empty inventory and a free board slot, and fields units by Army Cap cost (an evolved unit takes 2). It
## picks no Commander, ultimate or relic unless told: `--commander=ID`,
## `--ultimate=ID`, `--relics=a,b` (locks bypassed; the ultimate auto-casts).
## Extra summary line: evolutions made (evo@fight), sigils found and held,
## ultimates cast, Soul meter fills.
class_name RunBot
extends RefCounted


## Parses the flags, plays, prints, and returns the exit code.
static func run() -> int:
	var opt := {"seed": "1", "bot": str(ShopData.BOT_FIGHTS), "repeat": "1"}  # Flag -> value text.
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			opt[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	var run_seed := int(opt["seed"])
	var budget := maxi(1, int(opt["bot"]))  # Fights to play.
	var started := Time.get_ticks_msec()  # Wall clock: reporting only, never gameplay.
	print("AUTOTEST BOT seed=%d fights=%d" % [run_seed, budget])
	var first := 0  # Checksum of the first repeat.
	var ok := true
	for rep in maxi(1, int(opt["repeat"])):
		var sum := play(run_seed, budget, rep == 0, opt) if not opt.has("descents") else MetaBot.play(run_seed, maxi(1, int(opt["descents"])), rep == 0, opt)
		if rep == 0:
			first = sum
		elif sum != first:
			ok = false
			print("MISMATCH repeat=%d checksum=%d" % [rep, sum])
	print("repeats=%d identical=%s" % [maxi(1, int(opt["repeat"])), "yes" if ok else "NO"])
	print("AUTOTEST DONE ms=%d" % (Time.get_ticks_msec() - started))
	return 0 if ok else 1


## Applies the loadout flags of `opt` (commander, ultimate, relics) to meta
## save `m`, bypassing locks; returns true when any was given.
static func loadout_flags(m: MetaState, opt: Dictionary) -> bool:
	var any := false
	if opt.has("commander") and CommanderData.COMMANDERS.has(String(opt["commander"])):
		m.commander = String(opt["commander"])
		any = true
	if opt.has("ultimate") and UltimateData.ULTIMATES.has(String(opt["ultimate"])):
		m.ultimate = String(opt["ultimate"])
		any = true
	if opt.has("relics"):
		for id: String in String(opt["relics"]).split(",", false):
			if RelicData.RELICS.has(id):
				m.owned.append(id)
				m.relics.append(id)
				m.ossuary["relic_altar"] = 2  # Room for up to three.
				any = true
	return any


## Plays one descent of `budget` fights; prints the summary when `verbose`;
## returns its checksum. `opt` = the parsed flags (loadout flags read here).
static func play(run_seed: int, budget: int, verbose: bool, opt: Dictionary = {}) -> int:
	var m := MetaState.new()  # Only used with loadout flags (the baselines play without a meta save).
	var s := RunState.new_run(run_seed, MetaModifiers.of(m)) if loadout_flags(m, opt) else RunState.new_run(run_seed)
	var ults := 0  # Ultimates cast.
	var fills := 0  # Soul meter fills.
	var upgrades := 0  # Upgrades bought since Farm mode began.
	var lost_at: Dictionary = {}  # Wave -> pushes lost there.
	var sums := PackedStringArray()  # Per-fight sim checksums.
	var curve := PackedStringArray()  # Best wave every 50 fights.
	var pushes := 0  # Times the bot left Farm mode.
	var boss_at := PackedStringArray()  # "wave@fight" of each stage boss's first clear.
	var first_fight := ""  # Result of the descent's first fight ("WIN" / "LOSS").
	for f in budget:
		upgrades += turn(s)
		if s.farm and upgrades >= ShopData.BOT_PUSH_UPGRADES:
			Descent.push(s)
			upgrades = 0
			pushes += 1
		var was_farm := s.farm  # Fighting a farmed wave.
		var sim := Descent.begin(s)
		sim.run()
		sums.append(str(sim.checksum()))
		var res := Descent.finish(s, sim)
		ults += int(res["ults"])
		fills += int(res["soul_fills"])
		if f == 0:
			first_fight = "WIN" if bool(res["won"]) else "LOSS"
		if bool(res["first_boss"]):
			boss_at.append("%d@%d" % [int(res["wave"]), f + 1])
		if not bool(res["won"]):
			if not was_farm:
				lost_at[int(res["wave"])] = int(lost_at.get(int(res["wave"]), 0)) + 1
			upgrades = 0
		if (f + 1) % 50 == 0:
			curve.append("%d:%d" % [f + 1, s.best_wave])
	var sum := ("|".join(sums) + str(s.checksum())).hash()
	if verbose:
		var wall := 0  # Wave with the most lost pushes.
		for w: int in lost_at:
			if int(lost_at[w]) > int(lost_at.get(wall, 0)) or (int(lost_at[w]) == int(lost_at.get(wall, 0)) and w > wall):
				wall = w
		var stars := PackedStringArray()  # "kind*stars" of the board.
		for u: Dictionary in s.board_units():
			stars.append("%s*%d" % [u["kind"], u["stars"]])
		var lv := PackedStringArray()  # Class levels bought.
		var ks: Array = s.class_levels.keys()
		ks.sort()
		for k: String in ks:
			lv.append("%s=%d" % [k, s.class_levels[k]])
		print("bot: best_wave=%d wave=%d farm=%s fights=%d wins=%d losses=%d pushes=%d" % [s.best_wave, s.wave,
				s.farm, s.fights, s.wins, s.losses, pushes])
		print("bot: bone_earned=%d bone_spent=%d bone=%d necro_level=%d army_cap=%d rolls=%d bosses=%s" % [
				s.bone_earned, s.bone_spent, s.bone, s.necro_level, s.army_cap(), s.rolls, str(s.bosses_cleared)])
		print("bot: board=%s" % ",".join(stars))
		print("bot: class_levels=%s" % ",".join(lv))
		print("bot: first_fight=%s boss_first_clears=%s" % [first_fight, " ".join(boss_at)])
		print("bot: wall=wave %d (lost pushes there=%d) curve=%s" % [wall, int(lost_at.get(wall, 0)), " ".join(curve)])
		print(part1_line(s, ults, fills))
		print("checksum=%d" % sum)
	return sum


## The Part I summary line of run `s` ("bot: evolutions=evo@fight ... sigils_found=N
## equipped=N inventory=N ults=N soul_fills=N").
static func part1_line(s: RunState, ults: int, fills: int) -> String:
	var held := Sigils.all_held(s).size()  # Every sigil the run holds.
	return "bot: evolutions=%s sigils_found=%d equipped=%d inventory=%d ults=%d soul_fills=%d" % [
			" ".join(s.evolved) if not s.evolved.is_empty() else "-", s.sigils_found, held - s.sigils.size(), s.sigils.size(), ults, fills]


## One turn between fights; returns the upgrades bought (levels and merges).
static func turn(s: RunState) -> int:
	var ups := 0
	if s.units.size() >= s.army_cap() and s.level_necro():
		ups += 1
	for pass_i in 3:
		ups += _buy(s)
		if _useful_offer(s) >= 0 or s.bone < Shop.reroll_cost(s) + ShopData.BOT_REROLL_RESERVE:
			break
		Shop.reroll(s)
	if s.sigil_offer != "" and s.bone >= 2 * Sigils.offer_price(s) and s.sigils.is_empty() and _free_slot_on_board(s):
		Sigils.buy_offer(s)
	_equip(s)
	_arrange(s)
	while true:
		var best := ""  # Cheapest board class to level.
		for u: Dictionary in s.board_units():
			var k := String(u["kind"])
			if best == "" or s.class_level_cost(k) < s.class_level_cost(best) or (s.class_level_cost(k) == s.class_level_cost(best) and k < best):
				best = k
		if best == "" or not s.level_class(best):
			break
		ups += 1
	return ups


## Index of the first offer worth buying (a class owned, or anything while
## owned units are under Army Cap), or -1.
static func _useful_offer(s: RunState) -> int:
	for i in s.offers.size():
		var k := String(s.offers[i])
		if k != "" and Shop.price(s, k) <= s.bone and (s.copies_owned(k) > 0 or s.units.size() < s.army_cap()):
			return i
	return -1


## Buys every useful offer it can (selling the weakest bench unit for room); returns merges made.
static func _buy(s: RunState) -> int:
	var merges := 0
	while true:
		var i := _useful_offer(s)
		if i < 0:
			break
		if s.free_slot() < 0 and not _sell_weakest(s, String(s.offers[i])):
			break
		var before := s.units.size()
		if not Shop.buy(s, i):
			break
		if s.units.size() < before + 1:
			merges += 1
	return merges


## Sells the bench unit whose class has the fewest copies (not `keep`, and
## fewer copies than `keep`); false when none qualifies.
static func _sell_weakest(s: RunState, keep: String) -> bool:
	var pick: Dictionary = {}
	for u: Dictionary in s.bench_units():
		var k := String(u["kind"])
		if k == keep or s.copies_owned(k) >= s.copies_owned(keep):
			continue
		if pick.is_empty() or s.copies_owned(k) < s.copies_owned(String(pick["kind"])):
			pick = u
	if pick.is_empty():
		return false
	Shop.sell(s, int(pick["uid"]))
	return true


## True when a board unit has a free sigil slot (the bot buys a shop sigil only then, with an empty inventory).
static func _free_slot_on_board(s: RunState) -> bool:
	for u: Dictionary in s.board_units():
		if (u["sigils"] as Array).size() < Sigils.slots(u):
			return true
	return false


## Equips the inventory's sigils: an evolution sigil on a 3-star of its class
## with a free slot (kept in the inventory while the bot owns a 2-star of that
## class); any other on the strongest board unit with a free slot.
static func _equip(s: RunState) -> void:
	for id: String in s.sigils.duplicate():
		var from := ""  # Class this sigil evolves ("" = none).
		for ev: String in EvolutionData.EVOLUTIONS:
			if String(EvolutionData.EVOLUTIONS[ev]["sigil"]) == id:
				from = String(EvolutionData.EVOLUTIONS[ev]["from"])
		var pick: Dictionary = {}
		var keep := false  # Wait for a 3-star of `from`.
		for u: Dictionary in s.units:
			if from != "" and String(u["kind"]) == from and String(u["evo"]) == "" and int(u["stars"]) >= 2:
				keep = true
				if int(u["stars"]) >= EvolutionData.STARS and (u["sigils"] as Array).size() < Sigils.slots(u):
					pick = u
					break
		if pick.is_empty() and not keep:
			var best := -1.0
			for u: Dictionary in s.board_units():
				if (u["sigils"] as Array).size() < Sigils.slots(u) and _score(s, u) > best:
					best = _score(s, u)
					pick = u
		if not pick.is_empty():
			Sigils.equip(s, int(pick["uid"]), id)


## Strength score of unit `u` for board selection (an evolved unit x BOT_EVO_SCORE).
static func _score(s: RunState, u: Dictionary) -> float:
	return Descent.unit_mult(s, u) * float(ShopData.TIER_COST[Shop.tier_of(String(u["kind"]))]) * (ShopData.BOT_EVO_SCORE if String(u.get("evo", "")) != "" else 1.0)


## Puts the strongest Army Cap units on the board: front roles in rows 0
## then 1, the rest in rows 3 then 2, each row filled centre out.
static func _arrange(s: RunState) -> void:
	var all: Array = s.units.duplicate()
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sa := _score(s, a)
		var sb := _score(s, b)
		return sa > sb or (sa == sb and int(a["uid"]) < int(b["uid"])))
	var chosen: Array = []  # Strongest units whose Army Cap cost fits.
	var cost := 0
	for u: Dictionary in all:
		if cost + Evolutions.cap_cost(u) <= s.army_cap():
			chosen.append(u)
			cost += Evolutions.cap_cost(u)
	var front: Array = []
	var back: Array = []
	for u: Dictionary in chosen:
		if ShopData.BOT_FRONT_ROLES.has(String(UnitData.UNITS[u["kind"]].get("role", ""))):
			front.append(u)
		else:
			back.append(u)
	var target: Dictionary = {}  # uid -> cell.
	_assign(front, [0, 1, 2, 3], target)
	_assign(back, [3, 2, 1, 0], target)
	# Swap out board units that are not chosen, then fill the free cells.
	for u: Dictionary in s.board_units():
		if not target.has(int(u["uid"])):
			for c: Dictionary in chosen:
				if int(c["slot"]) >= 0:
					s.place(int(c["uid"]), RunState.cell_of(u))
					break
			if int(u["slot"]) < 0:
				s.to_bench(int(u["uid"]))
	for c: Dictionary in chosen:
		s.place(int(c["uid"]), target[int(c["uid"])])


## Gives each unit of `list` a cell in `rows` order (each row centre out), skipping cells already in `target`.
static func _assign(list: Array, rows: Array, target: Dictionary) -> void:
	var used: Array = target.values()
	var i := 0
	for r: int in rows:
		for c: int in ShopData.BOT_COL_ORDER:
			if i >= list.size():
				return
			var cell := Vector2i(c, r)
			if used.has(cell):
				continue
			target[int(list[i]["uid"])] = cell
			used.append(cell)
			i += 1
