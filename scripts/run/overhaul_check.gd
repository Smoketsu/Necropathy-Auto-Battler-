## OverhaulCheck: the self-check of the auto battler overhaul (DECISIONS K1-K10;
## part of --run-check): wind-ups land or are cancelled, blows against bodies,
## the back-line leap, the Last Hour, boons (offers, unit / fight / run effects,
## saves from before them), win / loss streaks, Cursed Ground (CG1-CG5)
## placement (marks and neighbours, PM1-PM7) and the top-tier vows (KV1-KV7). Headless, no user://.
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
	_placement()
	_vows()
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


## Placement: the marks (one of each a stage, on their rows, moving with the stage), what each does on
## both sides, every neighbour row, the link beads and the unit moved in thought.
static func _placement() -> void:
	var seen := {}  # Mark layouts met.
	for sd in 30:
		var at := Placement.marks(sd, 11)
		_ok(at.size() == PlacementData.MARKS.size() and at == Placement.marks(sd, 20) and at != Placement.marks(sd, 10 + 11 * 30), "one of each mark, the whole stage")
		for cell: Vector2i in at:
			_ok((PlacementData.MARKS[at[cell]]["rows"] as Array).has(cell.y) and cell.x >= 0 and cell.x < BoardData.COLS, "mark %s on its rows" % at[cell])
		seen[str(at)] = true
	_ok(seen.size() > 20, "the marks differ from run to run")
	for id: String in PlacementData.MARKS:
		_ok(SpriteBank.has(String(PlacementData.MARKS[id]["sprite"])), "art of mark " + id)
	var c := Vector2i(3, 1)  # The marked cell.
	var e := func(kind: String, col := 3, row := 1) -> Dictionary: return {"kind": kind, "cell": Vector2i(col, row)}
	var put := func(mark: String, board: Array) -> Dictionary:  # Entry 0 after the marks and neighbours.
		Placement.apply({c: mark} if mark != "" else {}, board)
		return board[0]
	var x: Dictionary = put.call("consecrated", [e.call("ushabti_sentinel")])
	_ok(is_equal_approx(float(x["dmg_mult"]), 1.3) and is_equal_approx(float(x["hp_mult"]), 0.75), "Consecrated Ground")
	_ok(put.call("tomb", [e.call("ushabti_sentinel")]).size() == 2 and float(put.call("tomb", [e.call("grave_drone")])["reach_add"]) == 1.5, "the High Tomb serves shooters only")
	var foes: Array = [{"kind": "footman", "cell": c, "mult": 1.0}, {"kind": "alaric", "cell": c, "mult": 1.0}]
	Placement.apply_foes({c: "grave"}, foes)
	_ok(foes[0].has("raise") and not foes[1].has("raise"), "foes gain from their marks, bosses do not")
	var sim := BattleSim.new([put.call("grave", [e.call("ushabti_sentinel")])], [foes[0]], 5, 1)
	for u: BattleUnit in sim.units:
		CombatResolver.kill(sim, u, null)
		_ok(u.alive and is_equal_approx(u.hp, u.max_hp * 0.35), "the Open Grave raises %s once" % u.kind)
		CombatResolver.kill(sim, u, null)
		_ok(not u.alive, "and only once")
	sim.release()
	# Neighbours: beside, alone, counted at most "max" times, given to the others.
	for k: String in PlacementData.NEIGHBOURS:
		var row: Dictionary = PlacementData.NEIGHBOURS[k]
		_ok(UnitData.UNITS.has(k) and (row.has("self") or row.has("give")), "neighbour row " + k)
		for st: String in (row.get("self", {}) as Dictionary).keys() + (row.get("give", {}) as Dictionary).keys():
			_ok(LoadoutModifiers.STAT_AURAS.has(st) or st == "ward", "%s: stat %s" % [k, st])
		for v: float in (row.get("self", {}) as Dictionary).values() + (row.get("give", {}) as Dictionary).values():
			_ok(String(row["desc"]).contains(" %d%%" % roundi(absf(v) * 100.0)) or String(row["desc"]).contains("+%d%%" % roundi(v * 100.0)), "%s: its card names %d%%" % [k, roundi(v * 100.0)])
	_ok(is_equal_approx(float(put.call("", [e.call("warrior"), e.call("warrior", 2), e.call("warrior", 4), e.call("abomination", 3, 0)])["armour_add"]), 0.1), "a Warrior counts two at most")
	_ok(not put.call("", [e.call("warrior"), e.call("warrior", 2, 0), e.call("archer", 4)]).has("armour_add"), "not cornerwise, not an Archer")
	_ok(put.call("", [e.call("rogue"), e.call("archer", 5)]).has("dmg_mult") and not put.call("", [e.call("rogue"), e.call("archer", 4)]).has("dmg_mult"), "a Rogue wants nobody beside it")
	_ok(is_equal_approx(float(put.call("", [e.call("archer"), e.call("warder", 2), e.call("abomination", 4)])["dmg_mult"]), 0.9), "stench")
	var l := Placement.links([e.call("rogue"), e.call("mender", 2), e.call("ushabti_sentinel", 3, 2), e.call("ushabti_sentinel", 4, 2)])
	_ok(l[c][Vector2i(2, 1)] == [true, true] and l[Vector2i(2, 1)][c] == [true, true] and l[c][Vector2i(3, 2)] == [false, true] and not (l.get(Vector2i(3, 2), {}) as Dictionary).has(Vector2i(4, 2)), "link beads")
	# On a run: the preview of a move swaps, and the effects reach the fight.
	var s := RunState.new_run(33)
	s.necro_level = 4
	var a := int(s.add_unit("warrior", 1, 0.0, 0)["uid"])
	var b := int(s.add_unit("rogue", 1, 0.0, 1)["uid"])
	s.place(a, Vector2i(0, 3))
	s.place(b, Vector2i(6, 3))
	_ok(Placement.links_at(s, a, Vector2i(5, 3)) == [false, true] and Placement.links_at(s, a, Vector2i(6, 3)) == [false, false], "a move seen in advance")
	_ok(float(Descent.sim_board(s)[1]["dmg_mult"]) > 1.0, "the lone Rogue on the board")


## Top-tier vows: the rows, an evolved unit counting twice, the choice on a run (asked once, swapped, saved),
## and what the new effect keys do in a fight.
static func _vows() -> void:
	for id: String in SynergyData.KINSHIP_ORDER:
		var row: Dictionary = SynergyData.KINSHIPS[id]
		_ok((row["thresholds"] as Array).size() == (row["tiers"] as Array).size() + 1 and (row["vows"] as Dictionary).size() == 2, "%s: a tier row under each lower threshold, two vows at the top" % id)
		for v: Dictionary in (row["vows"] as Dictionary).values():
			_ok(ResourceLoader.exists("res://assets/sprites/icons/%s.png" % String(v["icon"])), "icon of vow " + String(v["name"]))
			for key: String in v["fx"]:
				var n := absf(float(v["fx"][key]))
				if ["dmg", "hp", "rite_gain", "heal_mult", "kill_dmg", "flesh_grow", "flesh_heal", "front_ward", "reassemble", "first_hit"].has(key):
					_ok(String(v["desc"]).contains("%d%%" % roundi(n * 100.0)), "%s: its card names %d%% (%s)" % [v["name"], roundi(n * 100.0), key])
				elif key == "guard":
					_ok(String(v["desc"]).contains("%d%%" % roundi(absf(n - 1.0) * 100.0)), "%s: its card names its guard" % v["name"])
	for k: String in UnitData.UNITS:
		var home := String(UnitData.UNITS[k]["kinship"])  # What boons and Commanders read.
		_ok(Synergies.kinships_of(k)[0] == home, "%s is listed under its home kinship" % k)
	# On a run: three Spirit classes, then the Mage evolves.
	var s := RunState.new_run(91)
	s.necro_level = 6
	var kinds := ["mage", "banshee", "frost_wraith"]
	for i in kinds.size():
		s.place(int(s.add_unit(kinds[i], 3, 0.0, i)["uid"]), Vector2i(i, 3))
	_ok(Vows.waiting(s) == "" and Vows.pick(s, "spirit", "open_veil") != "", "three Spirit classes: no vow yet")
	s.units[0]["evo"] = "lich"
	_ok(Vows.waiting(s) == "spirit" and int(Synergies.evaluate(Descent.sim_board(s))["kinships"]["spirit"]["count"]) == 4, "an evolved unit counts twice")
	_ok(Vows.pick(s, "spirit", "nonsense") != "" and Vows.pick(s, "bone", "bone_fury") != "" and Vows.pick(s, "spirit", "open_veil") == "" and Vows.waiting(s) == "", "the vow is kept")
	var a := Descent.begin(s)
	_ok(Vows.pick(s, "spirit", "half_seen") == "", "and swapped")
	var back := RunState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	_ok(back.vows == {"spirit": "half_seen"} and back.checksum() == s.checksum(), "the vow survives the save")
	var b := Descent.begin(back)
	_ok(is_equal_approx(a.units[1].rite_gain, b.units[1].rite_gain * 1.8) and is_equal_approx(a.units[1].syn_guard, b.units[1].syn_guard / 0.65 * 1.2), "each vow reaches the fight")
	a.release()
	b.release()
	s.units[0]["evo"] = ""
	_ok(Vows.open(s).is_empty() and s.vows.has("spirit"), "a lost tier keeps its vow for later")
	var old := s.to_dict()  # A save from before the vows.
	old.erase("vows")
	_ok(RunState.from_dict(old).vows.is_empty(), "a save without vows loads")
	# The effect keys, on boards at the top tier.
	var foes := FormationBuilder.build("", 10, 1)  # Sir Alaric and his guard.
	var line := func(k: Array) -> Array: return range(k.size()).map(func(i: int) -> Dictionary: return {"kind": k[i], "cell": Vector2i(i, 0)})
	var bones: Array = line.call(["warrior", "archer", "bone_hound", "bone_golem", "bonehorn", "powder_wraith"])
	var sim := BattleSim.new(bones, foes, 1, 10, "", {"bone": "never_rest"})
	var u: BattleUnit = sim.units[1]
	for i in 3:
		CombatResolver.kill(sim, u, null)
		_ok(u.alive == (i < 2), "Never Rest: stands up twice (%d)" % i)
	sim.release()
	var turned: Array = line.call(["ushabti_sentinel", "fallen_hero", "bound_oni", "blood_spawn"])
	sim = BattleSim.new(turned, foes, 1, 10, "", {"turncoats": "no_mercy"})
	var hero: BattleUnit = sim.units[1]
	var foe := SynergyCheck._foe(sim, false)
	var boss := SynergyCheck._foe(sim, true)
	foe.max_hp = 1.0e9
	foe.hp = foe.max_hp
	_ok(is_equal_approx(Synergies.first_mult(hero, foe), 2.5) and is_equal_approx(Synergies.first_mult(hero, boss), 1.75), "No Mercy: the first hit, half on a boss")
	CombatResolver.damage(sim, hero, foe, 1.0)
	_ok(Synergies.first_mult(hero, foe) == 1.0 and Synergies.first_mult(sim.units[0], foe) > 1.0 and not CombatResolver.has_status(sim, foe, "exposed"), "once each")
	sim.release()
	sim = BattleSim.new(turned, foes, 1, 10, "", {"turncoats": "sold_secrets"})
	foe = SynergyCheck._foe(sim, false)
	foe.hp = 1.0e9
	CombatResolver.damage(sim, sim.units[1], foe, 1.0)
	_ok(CombatResolver.has_status(sim, foe, "exposed") and Synergies.first_mult(sim.units[0], foe) == 1.0, "Sold Secrets: exposed, no extra damage")
	sim.release()
