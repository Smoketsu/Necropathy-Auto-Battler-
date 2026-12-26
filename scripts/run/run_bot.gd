## RunBot: a simple auto battler player for the run layer and its autotest
## (`-- --autotest --bot[=N]`, N = a fight budget, default ShopData.BOT_FIGHTS;
## a run ends at 0 lives long before it). Plays one run headless (no nodes,
## never touches user://) and prints a summary block: start / best wave,
## rounds, wins / losses, lives left after each loss (wave:lives), boss first
## clears (wave@round), Bone earned / spent, the board, minutes at 1x (each
## fight's sim time + MetaData.ROUND_PLAN_S), the Soul Ash the run's end pays
## (no meta save: neutral), a checksum.
## Policy per round (turn()): from round ShopData.BOT_RESERVE_FROM it banks
## BOT_RESERVE Bone for interest and spends only above it (filling the board
## may dip below it); raises the Necromancer Level when the units fill the
## Army Cap; buys copies of classes it owns, anything while the units are under
## the cap, and offers of a higher tier than the weakest fielded unit; sells the
## weakest bench unit when the bench is full; rerolls (at most BOT_MAX_REROLLS)
## while nothing helps and the Bone is above the reserve; buys the shop's sigil
## when rich; equips sigils (Policy); arranges the board (front roles in rows
## 0-1, the rest in rows 3-2, strongest centre out) by Army Cap cost.
## `--seed=N` sets the run seed, `--repeat=R` replays and fails unless identical.
## `--runs=N` plays N runs with the Ossuary in between instead (MetaBot).
## Loadout flags (locks bypassed; the ultimate auto-casts): `--commander=ID`,
## `--ultimate=ID`, `--relics=a,b`. `--paths=never|always|careful` sets when it
## takes Cursed Ground (Policy.path_mode; default careful) and every run prints
## what those fights did ("paths:" line). `--forge=off` = it never forges sigils.
## `--vows=0|1` = which of a top kinship tier's two vows it keeps.
## `--placement=blind` = it ignores marks and neighbours, `off` = the run has none. `--start-act=N` starts at act N (kit).
class_name RunBot
extends RefCounted


## Parses the flags, plays, prints, and returns the exit code.
static func run() -> int:
	var opt := {"seed": "1", "bot": str(ShopData.BOT_FIGHTS), "repeat": "1"}  # Flag -> value text.
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--") and a.contains("="):
			opt[a.substr(2, a.find("=") - 2)] = a.substr(a.find("=") + 1)
	var run_seed := int(opt["seed"])
	var budget := maxi(1, int(opt["bot"]))  # Fights at most.
	var started := Time.get_ticks_msec()  # Wall clock: reporting only, never gameplay.
	print("AUTOTEST BOT seed=%d" % run_seed)
	var first := 0  # Checksum of the first repeat.
	var ok := true
	for rep in maxi(1, int(opt["repeat"])):
		var sum := play(run_seed, budget, rep == 0, opt) if not opt.has("runs") else MetaBot.play(run_seed, maxi(1, int(opt["runs"])), rep == 0, opt)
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


## Plays one run (at most `budget` fights); prints the summary when `verbose`;
## returns its checksum. `opt` = the parsed flags (loadout flags read here).
static func play(run_seed: int, budget: int, verbose: bool, opt: Dictionary = {}) -> int:
	var m := MetaState.new()  # Only used with loadout flags (the baselines play without a meta save).
	var act := int(opt.get("start-act", "1"))
	var s := RunState.new_run(run_seed, MetaModifiers.of(m) if loadout_flags(m, opt) else null, act)
	var rl := play_run(s, budget)
	var sum := int(rl["checksum"])
	if verbose:
		print("bot: start=%d best_wave=%d wave=%d rounds=%d wins=%d losses=%d lives=%d over=%s minutes=%.1f" % [s.start_wave,
				s.best_wave, s.wave, s.fights, s.wins, s.losses, s.lives, s.over, float(rl["seconds"]) / 60.0])
		print("bot: losses_at=%s" % " ".join(rl["losses_at"]))
		print("bot: bone_earned=%.0f bone_spent=%.0f bone=%.0f necro_level=%d army_cap=%d rolls=%d boss_first_clears=%s" % [
				s.bone_earned, s.bone_spent, s.bone, s.necro_level, s.army_cap(), s.rolls, " ".join(rl["bosses"])])
		print("bot: board=%s" % board_text(s))
		print("bot: first_fight=%s soul_ash=%d" % [rl["first"], Prestige.ash_for(s.best_wave, s.meta)])
		print(part1_line(s, int(rl["ults"]), int(rl["fills"])))
		print("bot: paths=%s" % " ".join(rl["paths"]))
		print("bot: vows=%s" % " ".join(rl["vows"]))
		print("bot: placement marks_held=%d helps=%d hurts=%d raised=%d" % rl["place"])
		print("checksum=%d" % sum)
	return sum


## Plays run `s` to its end (or `budget` fights) with turn() before every fight. Returns
## {"checksum", "seconds" (sim s + ROUND_PLAN_S per round), "losses_at" (["wave:lives"]),
## "bosses" (["wave@round"]), "first" ("WIN" / "LOSS"), "paths"
## (["wave:curse or act:reward:W|L"]), "place" ([marks its units stood on, helping links, hurting links,
## undead raised by the Open Grave], summed over the fights), "vows" (["kinship:vow@first fight xfights"]), "ults", "fills", "sums" (per-fight checksums)}.
static func play_run(s: RunState, budget: int) -> Dictionary:
	var out := {"seconds": 0.0, "first": "", "ults": 0, "fills": 0}
	var sums := PackedStringArray()  # Per-fight sim checksums.
	var lost := PackedStringArray()  # "wave:lives left" of each loss.
	var bosses := PackedStringArray()  # "wave@round" of each boss first clear.
	var paths := PackedStringArray()  # "wave:curse:reward:W" (or L) of each Cursed Ground fought.
	var vowed := {}  # Kinship -> [first fight with its top tier on, fights with it on].
	var place := [0, 0, 0, 0]  # See "place" above.
	var f := 0
	while not s.over and f < budget:
		turn(s)
		var o := Paths.offer(s) if s.path == "cursed" else {}  # The curse it took on.
		var sim := Descent.begin(s)
		sim.run()
		_count_place(s, sim, place)
		for kid: String in Vows.open(s):
			vowed.get_or_add(kid, [f + 1, 0])[1] += 1
		sums.append(str(sim.checksum()))
		out["seconds"] = float(out["seconds"]) + float(sim.tick) / float(CombatData.TICK_RATE) + MetaData.ROUND_PLAN_S
		var res := Descent.finish(s, sim)
		if not o.is_empty():
			paths.append("%d:%s:%s:%s" % [int(res["wave"]), o["act"] if String(o["act"]) != "" else o["curse"], o["reward"], "W" if bool(res["won"]) else "L"])
		f += 1
		out["ults"] = int(out["ults"]) + int(res["ults"])
		out["fills"] = int(out["fills"]) + int(res["soul_fills"])
		if f == 1:
			out["first"] = "WIN" if bool(res["won"]) else "LOSS"
		if bool(res["first_boss"]):
			bosses.append("%d@%d" % [int(res["wave"]), f])
		if not bool(res["won"]):
			lost.append("%d:%d" % [int(res["wave"]), s.lives])
	out["losses_at"] = lost
	out["bosses"] = bosses
	out["paths"] = paths
	out["place"] = place
	out["vows"] = PackedStringArray(vowed.keys().map(func(k: String) -> String: return "%s:%s@%dx%d" % [k, s.vows[k], vowed[k][0], vowed[k][1]]))
	out["sums"] = sums
	out["checksum"] = ("|".join(sums) + str(s.checksum())).hash()
	return out


## Adds fight `sim` of `s` to the placement counters `place` (play_run() "place").
static func _count_place(s: RunState, sim: BattleSim, place: Array) -> void:
	var at := Placement.marks(s.run_seed, s.wave)
	for u: BattleUnit in sim.units:
		if u.side == BattleUnit.UNDEAD and at.has(u.cell) and Placement.suits(String(at[u.cell]), u.row):
			place[0] += 1
			place[3] += 1 if float(u.vars.get("raise", 1.0)) == 0.0 else 0
	var links := Placement.links(Placement.entries(s))
	for a: Vector2i in links:
		for b: Vector2i in links[a]:
			if a < b:  # Each pair once.
				place[1] += int(bool(links[a][b][0]))
				place[2] += int(bool(links[a][b][1]))


## "kind*stars" of `s`'s board, comma-separated.
static func board_text(s: RunState) -> String:
	var stars := PackedStringArray()
	for u: Dictionary in s.board_units():
		stars.append("%s*%d%s" % [u["kind"], u["stars"], "+" + String(u["evo"]) if String(u["evo"]) != "" else ""])
	return ",".join(stars)


## The Part I summary line of run `s` ("bot: evolutions=evo@fight ... sigils_found=N
## forged=N equipped=N inventory=N ults=N soul_fills=N").
static func part1_line(s: RunState, ults: int, fills: int) -> String:
	var held := Sigils.all_held(s).size()  # Every sigil the run holds.
	return "bot: evolutions=%s sigils_found=%d forged=%d equipped=%d inventory=%d ults=%d soul_fills=%d" % [
			" ".join(s.evolved) if not s.evolved.is_empty() else "-", s.sigils_found, s.sigils_forged, held - s.sigils.size(), s.sigils.size(), ults, fills]


## Bone the bot keeps in hand this round (interest; 0 in the first rounds).
static func reserve(s: RunState) -> float:
	return float(ShopData.BOT_RESERVE) if s.fights + 1 >= ShopData.BOT_RESERVE_FROM else 0.0


## One planning phase (see the header).
static func turn(s: RunState) -> void:
	while s.boon_picks > 0:
		if Boons.pick(s, Policy.boon(s)) != "" and not _sell_weakest(s, ""):  # Only a full bench refuses.
			break
	if Paths.waiting(s):
		Paths.pick(s, Policy.path(s))
	var keep := reserve(s)
	while s.units.size() >= s.army_cap() and s.necro_level_cost() >= 0.0 and s.bone - s.necro_level_cost() >= keep * 0.5:
		if not s.level_necro():
			break
	var rolls := 0
	while true:
		_buy(s, keep)
		if _useful_offer(s, keep) >= 0 or rolls >= ShopData.BOT_MAX_REROLLS or s.bone - Shop.reroll_cost(s) < keep:
			break
		Shop.reroll(s)
		rolls += 1
	if s.sigil_offer != "" and s.bone - Sigils.offer_price(s) >= keep and s.sigils.is_empty() \
			and (_free_slot_on_board(s) or (Policy.forge and not Policy.forge_unit(s, s.sigil_offer).is_empty())):
		Sigils.buy_offer(s)
	Policy.equip_sigils(s)
	_arrange(s)
	Policy.vows(s)


## Lowest tier among the fielded units (6 when none: anything is an upgrade).
static func _weakest_tier(s: RunState) -> int:
	var t := 6
	for u: Dictionary in s.fielded_units():
		t = mini(t, Shop.tier_of(String(u["kind"])))
	return t


## Index of the first offer worth buying with `keep` Bone kept (a class owned,
## anything while units are under the Army Cap, which may dip below `keep`, or a
## higher tier than the weakest fielded unit), or -1.
static func _useful_offer(s: RunState, keep: float) -> int:
	var low := _weakest_tier(s)
	for i in s.offers.size():
		var k := String(s.offers[i])
		if k == "" or Shop.price(s, k) > s.bone:
			continue
		if s.units.size() < s.army_cap():
			return i
		if s.bone - Shop.price(s, k) >= keep and (s.copies_owned(k) > 0 or Shop.tier_of(k) > low):
			return i
	return -1


## Buys every useful offer it can (selling the weakest bench unit for room).
static func _buy(s: RunState, keep: float) -> void:
	while true:
		var i := _useful_offer(s, keep)
		if i < 0:
			break
		if s.free_slot() < 0 and not _sell_weakest(s, String(s.offers[i])):
			break
		if not Shop.buy(s, i):
			break


## Sells the bench unit whose class has the fewest copies (not `keep`, and
## fewer copies than `keep`, ties: the lower tier); false when none qualifies.
static func _sell_weakest(s: RunState, keep: String) -> bool:
	var pick: Dictionary = {}
	for u: Dictionary in s.bench_units():
		var k := String(u["kind"])
		if k == keep or s.copies_owned(k) > s.copies_owned(keep) or (s.copies_owned(k) == s.copies_owned(keep) and Shop.tier_of(k) >= Shop.tier_of(keep)):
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


## Puts the strongest Army Cap units on the board: front roles in rows 0
## then 1, the rest in rows 3 then 2, each row filled centre out.
static func _arrange(s: RunState) -> void:
	var all: Array = s.units.duplicate()
	all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var sa := Policy.score(s, a)
		var sb := Policy.score(s, b)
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
	Policy.settle(s, target)  # Marks and neighbours.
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
