## OverhaulCheck: the self-check of the auto battler overhaul (DECISIONS K1-K10;
## part of --run-check): wind-ups land or are cancelled, blows against bodies,
## the back-line leap, the Last Hour, boons (offers, unit / fight / run effects,
## saves from before them), win / loss streaks and Cursed Ground (CG1-CG5). Headless, no user://.
class_name OverhaulCheck
extends RefCounted

## Failures found (text lines).
static var _fails: PackedStringArray = []


## Runs every check; returns the failures.
static func run_checks() -> PackedStringArray:
	_fails.clear()
	_combat()
	_boons()
	_streaks()
	_paths()
	return _fails


static func _ok(cond: bool, what: String) -> void:
	if not cond:
		_fails.append("overhaul: " + what)


## A fight of undead `board` ([[kind, col, row], ...]) against one tough foe `foe`, with boon effects `boon`.
static func _sim(board: Array, foe: String, boon: Dictionary = {}) -> BattleSim:
	var b: Array = []
	for r: Array in board:
		b.append({"kind": r[0], "cell": Vector2i(int(r[1]), int(r[2])), "mult": 1.0})
	var sim := BattleSim.new(b, [{"kind": foe, "cell": Vector2i(3, 2), "mult": 50.0}], 5, 1)
	sim.boon = boon
	return sim


## Wind-ups, counters, the leap, the Last Hour.
static func _combat() -> void:
	var sim := _sim([["warrior", 3, 0], ["rogue", 3, 2]], "archer")
	sim.record_events = true
	var rogue: BattleUnit = sim.units[1]
	sim.units[2].damage = 0.01  # The foe outlasts the count of blows.
	var x0 := rogue.pos.x  # Where the Rogue starts (px).
	var open := {}  # Unit id -> tick its wind-up began.
	var landed := 0  # Blows after a full wind-up.
	var early := 0  # Melee blows without one.
	while not sim.done and sim.tick < CombatData.LAST_HOUR_TICK - 1:
		sim.step()
		var rites := sim.events.filter(func(ev: Dictionary) -> bool: return String(ev["type"]) == "rite").map(func(ev: Dictionary) -> int: return int(ev["src"]))  # Casters this tick: a Rite's blow has no wind-up.
		for ev: Dictionary in sim.events:
			match String(ev["type"]):
				"windup":
					open[int(ev["src"])] = sim.tick + int(ev["ticks"])
				"windup_cancel":
					open.erase(int(ev["src"]))
				"melee":
					if int(open.get(int(ev["src"]), -1)) == sim.tick:
						landed += 1
					elif not rites.has(int(ev["src"])):
						early += 1
		if sim.tick == RoleData.LEAP_TICK + BossKit.ticks(RoleData.LEAP_S) + 1:
			_ok(absf(rogue.pos.x - x0) > BoardData.TILE_PX * 4.0, "a Rogue behind the front row leaps to the back line (%.0f px)" % absf(rogue.pos.x - x0))
	_ok(landed > 10 and early == 0, "every basic blow lands at the end of its wind-up (%d, %d early)" % [landed, early])
	_ok(sim.last_hour_mult(BattleUnit.UNDEAD) == 1.0, "no overtime before the Last Hour")
	sim.tick = CombatData.LAST_HOUR_TICK + 10 * CombatData.TICK_RATE
	_ok(is_equal_approx(sim.last_hour_mult(BattleUnit.ENEMY), 1.0 + 10.0 * CombatData.LAST_HOUR_DMG_S), "the Last Hour grows for both sides")
	sim.boon = {"last_hour": 1.0}
	_ok(sim.last_hour_mult(BattleUnit.ENEMY) == 1.0 and sim.last_hour_mult(BattleUnit.UNDEAD) > 1.0, "Dawn Denied keeps it from the foe")
	sim.release()
	for role: String in RoleData.ROLES:
		_ok(["heavy", "swift", "light"].has(String(RoleData.ROLES[role]["guard"])), "guard of " + role)
	_ok(CombatResolver.blow(UnitData.UNITS["warrior"]) == "blade" and CombatResolver.blow(UnitData.UNITS["archer"]) == "shot"
			and CombatResolver.blow(UnitData.UNITS["mage"]) == "soul", "blow kinds")
	# The counter in the resolver: the same blow, strong / even / resisted; a wind-up is cancelled by a kill.
	var c := _sim([["mage", 3, 0], ["warrior", 2, 0]], "footman")
	var foe: BattleUnit = c.units[2]
	foe.row = foe.row.duplicate()
	foe.armour = 0.0
	var got := {}  # Foe role -> damage of 10 from the Mage.
	c.units[0].row = c.units[0].row.duplicate()
	c.units[0].row["crit"] = 0.0
	for role: String in ["frontline", "skirmisher", "ranged"]:
		foe.row["role"] = role
		got[role] = CombatResolver.damage(c, c.units[0], foe, 10.0)
	_ok(is_equal_approx(float(got["frontline"]), float(got["ranged"]) * RoleData.STRONG_MULT) and is_equal_approx(float(got["skirmisher"]), float(got["ranged"]) * RoleData.RESIST_MULT),
			"soul blows: strong on heavy, resisted by swift (%s)" % str(got))
	c.boon = {"strong": 0.25}
	foe.row["role"] = "frontline"
	_ok(is_equal_approx(CombatResolver.damage(c, c.units[0], foe, 10.0), float(got["ranged"]) * (RoleData.STRONG_MULT + 0.25)), "Cruel Edge")
	c.boon = {"burst": 0.5}
	var hp0 := foe.hp
	foe.pos = c.units[1].pos + Vector2(10, 0)
	c.step()  # The neighbour lookup follows the move.
	hp0 = foe.hp
	c.units[1].windup_until = 99
	c.units[1].swing = foe
	CombatResolver.kill(c, c.units[1], foe)
	_ok(foe.hp < hp0 and c.units[1].windup_until == 0 and c.units[1].swing == null, "Volatile Bones bursts and a death cancels the wind-up")
	c.release()


## Boons: seeded unowned offers, one pick each, every row valid, effects on the board, the run and old saves.
static func _boons() -> void:
	for id: String in BoonData.BOONS:
		var row: Dictionary = BoonData.BOONS[id]
		_ok(ResourceLoader.exists("res://assets/sprites/icons/%s.png" % String(row["icon"])), "icon of " + id)
		for k: String in row.get("stats", {}).keys() + row.get("per_class", {}).keys():
			_ok(LoadoutModifiers.STAT_AURAS.has(k), "%s: stat %s" % [id, k])
	var s := RunState.new_run(31)
	s.offers[0] = "warrior"
	Shop.buy(s, 0)
	s.place(int(s.units[0]["uid"]), Vector2i(3, 0))
	s.wave = BoonData.EVERY
	RunCheck._forced(s, false)
	_ok(s.boon_picks == 1 and s.boon_offer.size() == BoonData.CHOICES, "a pick after wave %d, won or lost" % BoonData.EVERY)
	var copy := RunState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	_ok(copy.checksum() == s.checksum() and copy.boon_offer == s.boon_offer, "a waiting pick survives the save")
	var old := s.to_dict()  # A save from before the boons.
	for k: String in ["boons", "boon_picks", "boon_offer", "streak"]:
		old.erase(k)
	_ok(RunState.from_dict(old).boons.is_empty(), "a save without boons loads")
	_ok(Boons.pick(s, "nonsense") != "" and Boons.pick(s, String(s.boon_offer[0])) == "" and s.boons.size() == 1 and s.boon_picks == 0 and s.boon_offer.is_empty(), "one boon a pick")
	Boons.grant(s, 100)
	while s.boon_picks > 0 and s.boons.size() < 100:
		_ok(not s.boons.has(s.boon_offer[0]), "no boon twice")
		if s.free_slot() < 0:
			Shop.sell(s, int(s.bench_units()[0]["uid"]))
		Boons.pick(s, String(s.boon_offer[0]))
	_ok(s.boons.size() == BoonData.BOONS.size() and s.boon_picks == 0, "every boon once, then the picks end")
	_ok(s.units.any(func(u: Dictionary) -> bool: return int(u["stars"]) == 2 and Shop.tier_of(String(u["kind"])) <= 3), "Old Soldier brings a 2-star")
	# Effects one at a time.
	var t := RunState.new_run(32)
	t.offers[0] = "warrior"
	Shop.buy(t, 0)
	t.place(int(t.units[0]["uid"]), Vector2i(3, 0))
	var before: Dictionary = Descent.sim_board(t)[0]
	var cap := t.army_cap()
	var pay := int(t.income_preview(false)["total"])
	t.boons = ["iron_ribs", "held_line", "grave_dividend", "open_grave", "spare_skull"]
	var after: Dictionary = Descent.sim_board(t)[0]
	var sim := Descent.begin(t)
	_ok(sim.units[0].max_hp > float(UnitData.UNITS["warrior"]["hp"]) * 1.29 and not before.has("ward_start") and after.has("ward_start"), "Iron Ribs and Held Line on the board")
	_ok(sim.units[0].barrier > 0.0, "Held Line starts the fight with a barrier")
	sim.release()
	_ok(t.army_cap() > cap and int(t.income_preview(false)["total"]) > pay and t.max_lives() > ShopData.START_LIVES, "run boons: cap, Bone, lives")
	var m := MetaState.new()
	m.bosses_cleared.append("seraphine")
	_ok(Prestige.next_run(m, null, 2).boon_picks == BoonData.KIT_PICKS and Prestige.next_run(m, null, 1).boon_picks == 0, "a later start act brings its picks")


## Win and loss streaks: the count turns round at once, the pay follows the tables.
static func _streaks() -> void:
	_ok(Economy.next_streak(-4, true) == 1 and Economy.next_streak(3, false) == -1 and Economy.next_streak(3, true) == 4, "streak count")
	for r: Array in EconomyData.WIN_STREAK:
		_ok(Economy.streak_bone(int(r[0])) == int(r[1]) and Economy.streak_bone(int(r[0]) - 1) < int(r[1]), "win streak %d" % int(r[0]))
	for r: Array in EconomyData.LOSS_STREAK:
		_ok(Economy.streak_bone(-int(r[0])) == int(r[1]) and Economy.streak_bone(1 - int(r[0])) < int(r[1]), "loss streak %d" % int(r[0]))


## Cursed Ground: the choice waits on its one wave a stage and lasts one fight, both curses reach the
## fight, every reward pays once and only for a win, and it survives a save (old saves too).
static func _paths() -> void:
	for id: String in PathData.PATHS:
		_ok(ResourceLoader.exists("res://assets/sprites/icons/%s.png" % String(PathData.PATHS[id]["icon"])), "icon of path " + id)
	var seen := {}  # Curses and rewards met.
	for i in 40:
		var s := RunState.new_run(500 + i)
		s.offers[0] = "warrior"
		Shop.buy(s, 0)
		s.place(int(s.units[0]["uid"]), Vector2i(3, 0))
		s.wave = PathData.WAVE - 1
		_ok(not Paths.waiting(s) and Paths.pick(s, "cursed") != "", "no choice before its wave")
		s.wave = PathData.WAVE
		var o := Paths.offer(s)
		var plain := Descent.begin(s)  # The normal wave.
		_ok(Paths.waiting(s) and Paths.pick(s, "nonsense") != "" and Paths.pick(s, "cursed") == "" and not Paths.waiting(s) and Paths.pick(s, "normal") != "", "one choice, once")
		var back := RunState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
		_ok(back.path == "cursed" and back.checksum() == s.checksum() and Paths.offer(back) == o, "the choice survives the save")
		var sim := Descent.begin(s)
		var tough := String(o["curse"]) == "tough"
		var foe := sim.units.filter(func(u: BattleUnit) -> bool: return u.side == BattleUnit.ENEMY)[0] as BattleUnit
		_ok(is_equal_approx(foe.max_hp, plain.units[foe.id].max_hp * (PathData.TOUGH_MULT if tough else PathData.RULE_MULT)), "cursed foes are tougher")
		_ok((sim.rule == null) == tough and (tough or sim.act == "covenant+" + String(o["act"])), "a second act's rule joins (%s)" % sim.act)
		sim.release()
		plain.release()
		var had := [s.boon_picks, s.sigils.size(), s.bone + float(s.income_preview(i % 4 != 0)["total"])]  # Before: picks, sigils, Bone after the round's pay.
		var r := RunCheck._forced(s, i % 4 != 0)
		var row: Dictionary = PathData.REWARDS[o["reward"]] if i % 4 != 0 else {}  # A lost one pays nothing.
		_ok(s.path == "" and s.boon_picks == int(had[0]) + int(row.get("boons", 0)) and s.sigils.size() == int(had[1]) + int(row.get("sigils", 0))
				and s.bone == float(had[2]) + float(row.get("bone", 0)) and String(r["path_reward"]) == (String(o["reward"]) if i % 4 != 0 else ""), "a win pays %s, a loss nothing" % str(o["reward"]))
		seen[o["curse"]] = true
		seen[o["reward"]] = true
	_ok(seen.size() == PathData.CURSES.size() + PathData.REWARDS.size(), "every curse and reward turns up (%s)" % str(seen.keys()))
	var q := RunState.new_run(77)
	q.wave = PathData.WAVE
	q.boons = BoonData.BOONS.keys()
	for i in 20:
		q.run_seed = i
		_ok(String(Paths.offer(q)["reward"]) != "boon", "no boon reward once every boon is owned")
	q.wave = LastClaim.last_wave() + PathData.WAVE
	q.path = "cursed"
	_ok(String(Paths.offer(q)["curse"]) == "tough" and Paths.enemy_mult(q) == PathData.TOUGH_MULT, "past the campaign the curse is only tougher foes")
	var old := q.to_dict()  # A save from before Cursed Ground.
	old.erase("path")
	_ok(RunState.from_dict(old).path == "", "a save without a path loads")
