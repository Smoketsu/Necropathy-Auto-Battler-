## Part1Check: the self-checks of the Part I systems, appended to the run
## layer's `--run-check` (run_checks(): evolutions, sigils, Army Cap, save
## round trip, the ultimate cast tick) and the meta layer's `--meta-check`
## (meta_checks(): the Reliquary pin into the next run, each Commander aura
## and each relic changing exactly its stated number). Headless, no user://.
## Each returns the failures found (empty = all good).
class_name Part1Check
extends RefCounted

## Failures found by the current call.
static var _fails: PackedStringArray = []


## Run-layer checks.
static func run_checks() -> PackedStringArray:
	_fails = PackedStringArray()
	var s := RunState.new_run(21)
	s.bone = 100000
	s.necro_level = 10
	# Evolution: a 2-star Warrior holding Dark Command stays a Warrior; at 3 stars it evolves.
	var w := _buy(s, "warrior", 3)
	_ok(int(w["stars"]) == 2 and String(w["evo"]) == "", "3 warriors -> one 2-star")
	Sigils.grant(s, "dark_command")
	_ok(Sigils.equip(s, int(w["uid"]), "dark_command") == "" and String(w["evo"]) == "", "2-star + sigil: no evolution")
	w = _buy(s, "warrior", 6)
	_ok(String(w["evo"]) == "death_knight" and not (w["sigils"] as Array).has("dark_command"), "3-star + Dark Command -> Death Knight (sigil consumed)")
	# The wrong sigil does nothing; the right one evolves on equip.
	var a := _buy(s, "archer", 9)
	Sigils.grant(s, "necrotic_vigor")
	Sigils.equip(s, int(a["uid"]), "necrotic_vigor")
	_ok(String(a["evo"]) == "", "3-star + a global sigil: no evolution")
	Sigils.grant(s, "unholy_precision")
	_ok(Sigils.equip(s, int(a["uid"]), "unholy_precision") == "" and String(a["evo"]) == "gravebow", "3-star + Unholy Precision -> Gravebow on equip")
	Sigils.grant(s, "bound_souls")
	Sigils.grant(s, "bone_plating")
	_ok(Sigils.equip(s, int(a["uid"]), "bound_souls") == "" and Sigils.equip(s, int(a["uid"]), "bone_plating") == "Slots full", "2 sigil slots on a 3-star")
	# Mender 3-star + Warder 3-star + Dark Benediction -> the Profane Bishop (the Warder is consumed).
	var me := _buy(s, "mender", 9)
	Sigils.grant(s, "dark_benediction")
	Sigils.equip(s, int(me["uid"]), "dark_benediction")
	_ok(String(me["evo"]) == "", "Bishop waits for a 3-star Warder")
	_buy(s, "warder", 9)
	_ok(String(me["evo"]) == "profane_bishop" and s.copies_owned("warder") == 0, "Mender + Warder + Dark Benediction -> Profane Bishop")
	# Army Cap: an evolved unit takes 2.
	var t := RunState.new_run(22)
	t.bone = 100000
	var dk := _buy(t, "warrior", 9)
	Sigils.grant(t, "dark_command")
	Sigils.equip(t, int(dk["uid"]), "dark_command")
	var h := _buy(t, "archer", 1)
	var h2 := _buy(t, "mage", 1)
	_ok(t.army_cap() == 3 and t.place(int(dk["uid"]), Vector2i(3, 0)) and t.place(int(h["uid"]), Vector2i(3, 3)), "evolved unit + one more fit Army Cap 3")
	_ok(t.board_cost() == 3 and not t.place(int(h2["uid"]), Vector2i(2, 3)), "a third unit is refused (evolved costs 2)")
	# Sigil stats reach the sim board through the one composition point.
	var b: Array = Descent.sim_board(t)
	var e_dk: Dictionary = b[0] if String(b[0]["kind"]) == "warrior" else b[1]
	_ok(String(e_dk.get("evo", "")) == "death_knight" and not e_dk.has("rate_mult"), "evo on the board entry (consumed sigil gives nothing)")
	var sim := BattleSim.new(b, FormationBuilder.build("", 1, 1), 1, 1)
	var dku: BattleUnit = sim.units[0] if sim.units[0].kind == "warrior" else sim.units[1]
	_ok(dku.evo == "death_knight" and String(dku.row["sprite"]) == "summons/death_knight"
			and is_equal_approx(dku.max_hp, 60.0 * 1.5 * ShopData.STAR_MULT[3]), "the sim builds the Death Knight row (HP x1.5)")
	sim.release()
	Sigils.grant(t, "necrotic_vigor")
	Sigils.equip(t, int(h["uid"]), "necrotic_vigor")
	b = Descent.sim_board(t)
	var e_h: Dictionary = b[0] if String(b[0]["kind"]) == "archer" else b[1]
	_ok(is_equal_approx(float(e_h["hp_mult"]), 1.25), "Necrotic Vigor: +25% HP on the entry")
	# Save round trip keeps evolutions and sigils.
	var copy := RunState.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())))
	_ok(copy.checksum() == t.checksum() and String(copy.unit(int(dk["uid"]))["evo"]) == "death_knight"
			and (copy.unit(int(h["uid"]))["sigils"] as Array) == ["necrotic_vigor"], "evolution and sigils survive save / load")
	Descent.play(t)
	Descent.play(copy)
	_ok(copy.checksum() == t.checksum(), "same play after the round trip")
	# Selling gives the sigils back.
	Shop.sell(t, int(h["uid"]))
	_ok(t.sigils.has("necrotic_vigor"), "a sold unit's sigils return to the inventory")
	_forging()
	# The ultimate: a cast queued on the same tick gives the same fight.
	var sums: Array = []
	for i in 3:
		var u := BattleSim.new(BoardData.TEST_BOARDS["default"], FormationBuilder.build("", 8, 1), 1, 8)
		u.ultimate = "dread_rally"
		u.soul = UltimateData.SOUL_MAX
		for k in 40:
			u.step()
		if i < 2:
			_ok(u.cast_ultimate(), "cast_ultimate() queues on a full meter")
		u.run()
		sums.append(u.checksum())
		_ok(u.ults_cast == (1 if i < 2 else 0), "cast count %d" % i)
	_ok(sums[0] == sums[1] and sums[0] != sums[2], "same cast tick -> same checksum (and the cast changes the fight)")
	return _fails


## Forged sigils (DECISIONS SF1-SF6): every pair makes a sigil, stats add up, every evolution
## still triggers from a forged one, saves keep it, and each keyword does its one thing in a fight.
static func _forging() -> void:
	for a in SigilData.ORDER:
		for b in SigilData.ORDER:
			var id := Sigils.forged_id(a, b)
			_ok(id == Sigils.forged_id(b, a) and Sigils.row(id).has("icon") and SpriteBank.texture("icons/" + String(Sigils.row(id)["icon"])) != null, "forged row of %s + %s" % [a, b])
	_ok(Sigils.row("nope").is_empty() and Sigils.row("dark_command+nope").is_empty() and Sigils.forged_id("dark_command+bound_souls", "mournsong") == "", "unknown and forged sigils cannot be forged")
	# Every recipe, with its sigil hidden in a forged one: it evolves and gives the other half back.
	for evo: String in EvolutionData.EVOLUTIONS:
		var ev: Dictionary = EvolutionData.EVOLUTIONS[evo]
		var r := RunState.new_run(23)
		var u := r.add_unit(String(ev["from"]), 3, 0.0, 0)
		if String(ev.get("partner", "")) != "":
			r.add_unit(String(ev["partner"]), 3, 0.0, 1)
		r.sigils = ["grave_dominion", ev["sigil"]]
		Sigils.equip(r, int(u["uid"]), "grave_dominion")
		_ok(Sigils.forge(r, int(u["uid"]), String(ev["sigil"]), "grave_dominion") == "" and String(u["evo"]) == evo and u["sigils"] == ["grave_dominion"], "%s evolves from a forged sigil" % evo)
	# A 2-star forges, saves and reloads, then evolves on its third star.
	var s := RunState.new_run(24)
	s.bone = 100000
	s.necro_level = 10
	var w := _buy(s, "warrior", 3)
	s.sigils = ["dark_command", "necrotic_vigor", "bone_plating"]
	Sigils.equip(s, int(w["uid"]), "necrotic_vigor")
	_ok(Sigils.forge(s, int(w["uid"]), "dark_command", "necrotic_vigor") == "" and w["sigils"] == ["necrotic_vigor+dark_command"] and s.sigils == ["bone_plating"], "two sigils in one slot")
	_ok(Sigils.forge(s, int(w["uid"]), "bone_plating", "necrotic_vigor+dark_command") == "Already forged" and s.sigils == ["bone_plating"], "no third ingredient, nothing lost")
	s.place(int(w["uid"]), Vector2i(3, 0))
	var e: Dictionary = Descent.sim_board(s)[0]
	_ok(is_equal_approx(float(e["hp_mult"]), 1.25) and is_equal_approx(float(e["rate_mult"]), 0.87) and e["keywords"] == {"barrier": 1, "haste": 1}
			and is_equal_approx(float(e["ward_start"]), float(SigilData.KEYWORDS["barrier"]["per"])), "a forged sigil gives both stats and both keywords")
	var copy := RunState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	_ok(copy.checksum() == s.checksum() and copy.unit(int(w["uid"]))["sigils"] == w["sigils"], "a forged sigil survives save / load")
	w = _buy(s, "warrior", 6)
	_ok(String(w["evo"]) == "death_knight" and w["sigils"] == ["necrotic_vigor"], "a forged Dark Command still makes the Death Knight at 3 stars")
	# The keywords in a fight, one at a time (unit 0 a Warrior; unit 1 the first foe).
	var kd := SigilData.KEYWORDS
	var sim := BattleSim.new([{"kind": "warrior", "cell": Vector2i(3, 0), "keywords": {"bleed": 1}, "ward_start": 0.1}], FormationBuilder.build("", 4, 1), 1, 4)
	var me: BattleUnit = sim.units[0]
	var foe: BattleUnit = sim.units[1]
	foe.max_hp = 100000.0
	foe.hp = foe.max_hp
	_ok(is_equal_approx(me.barrier, me.max_hp * 0.1), "Barrier: starts with it")
	var dealt := CombatResolver.damage(sim, me, foe, 40.0)
	_ok(foe.dots.size() == 1 and is_equal_approx(float(foe.dots[0][1]) * float(kd["bleed"]["seconds"]), dealt * float(kd["bleed"]["per"])), "Bleed: its share of the blow")
	CombatResolver.damage(sim, me, foe, 40.0, false, true)
	_ok(foe.dots.size() == 1, "a bleed never bleeds again")
	me.keywords = {"chill": 1}
	CombatResolver.damage(sim, me, foe, 40.0)
	_ok(foe.dots.size() == 1 and is_equal_approx(float(foe.statuses["chill"][1]), float(kd["chill"]["per"])), "Chill: slows at its power")
	me.keywords = {"barrier": 1, "haste": 1}
	me.barrier = 0.0
	CombatResolver.keyword_rite(sim, me)
	_ok(is_equal_approx(me.barrier, me.max_hp * float(kd["barrier"]["per"])) and CombatResolver.status_mult(sim, me, "attack") < 1.0, "Barrier and Haste on a Rite")
	me.statuses.clear()
	CombatResolver.kill(sim, foe, me)
	_ok(CombatResolver.has_status(sim, me, "haste"), "Haste on a kill")
	sim.release()


## Meta-layer checks.
static func meta_checks() -> PackedStringArray:
	_fails = PackedStringArray()
	# A run's end: sigils are lost, except the one pinned by the Reliquary.
	for pinned in [false, true]:
		var m := MetaState.new()
		m.soul_ash = 1000
		var s := RunState.new_run(31, MetaModifiers.of(m))
		Sigils.grant(s, "dark_command")
		Sigils.grant(s, "necrotic_vigor")
		if pinned:
			_ok(Sigils.pin(s, "necrotic_vigor") != "", "pin refused without the Reliquary")
			Ossuary.buy(m, "reliquary")
			_ok(Sigils.pin(s, "necrotic_vigor") == "", "pin with the Reliquary")
		s.best_wave = 30
		Prestige.end_run(s)
		var n := Prestige.next_run(m, s, 1)
		_ok(n != null and n.sigils == (["necrotic_vigor"] if pinned else []), "the next run keeps only the pinned sigil (pinned=%s)" % pinned)
	# Commanders: each aura changes exactly its number.
	var gc := _loaded({"commander": "gravecaller"})
	var plain := RunState.new_run(41)
	_ok(_win_pay(gc) == float(Economy.round_pay(1, true, 4, 50.0, 0, 1.1)["total"]) and _win_pay(plain) == float(Economy.round_pay(1, true, 4, 50.0)["total"])
			and _win_pay(gc) > float(Economy.round_pay(1, true, 4, 50.0)["total"]), "Gravecaller: +10% Bone per round")
	var bw := _loaded({"commander": "barrow_warden"})
	_place_two(bw)
	var be: Array = Descent.sim_board(bw)
	_ok(is_equal_approx(float(be[0]["hp_mult"]), 1.2) and is_equal_approx(float(be[1]["hp_mult"]), 1.0), "Barrow Warden: front row +20% HP only")
	var sim := BattleSim.new([{"kind": "warrior", "cell": Vector2i(3, 0)}, {"kind": "archer", "cell": Vector2i(3, 3)},
			{"kind": "mender", "cell": Vector2i(2, 3)}, {"kind": "bone_hound", "cell": Vector2i(4, 0)}, {"kind": "rogue", "cell": Vector2i(1, 0)}],
			FormationBuilder.build("", 4, 1), 1, 4)
	sim.aura = {"reassemble": 1}
	Auras.setup(sim)
	_ok(int(sim.units[0].vars.get("reassemble_left", 0)) == 2, "Bone Oracle: one extra reassembly")
	sim.aura = {"clergy_ward": 0.5}
	sim.units[0].hp = 10.0
	var got := CombatResolver.heal(sim, sim.units[2], sim.units[0], 8.0)
	_ok(is_equal_approx(sim.units[0].barrier, got * 0.5), "Fallen Confessor: Clergy heals ward for half")
	sim.aura = {"kill_dmg": 0.01}
	sim.enemy_deaths = 3
	_ok(is_equal_approx(Auras.dmg_mult(sim, sim.units[0]), 1.03) and is_equal_approx(Auras.dmg_mult(sim, sim.units[5]), 1.0), "Carrion Lord: +1% damage per enemy death (undead only)")
	sim.aura = {"contagion": 30.0}
	sim.step()
	var foe := sim.units[5]
	CombatResolver.apply_status(sim, sim.units[0], foe, "weaken", 3.0)
	var spread := 0
	for u: BattleUnit in sim.units:
		if u.side == BattleUnit.ENEMY and u != foe and CombatResolver.has_status(sim, u, "weaken"):
			spread += 1
	_ok(spread == 1, "Plague Scholar: a status spreads to exactly one more foe")
	sim.aura = {"boss_dmg": 0.15}
	var boss_u: BattleUnit = null  # Any elite / miniboss / boss foe of the fight.
	var fod_u: BattleUnit = null  # Any fodder foe.
	for u: BattleUnit in sim.units:
		if u.side == BattleUnit.ENEMY:
			if String(u.row.get("rank", "")) == "fodder":
				fod_u = u
			else:
				boss_u = u
	_ok(fod_u == null or is_equal_approx(Auras.dmg_mult(sim, sim.units[0], fod_u), 1.0), "boss_dmg: nothing on fodder")
	_ok(boss_u == null or is_equal_approx(Auras.dmg_mult(sim, sim.units[0], boss_u), 1.15), "boss_dmg: +15% on an elite / boss")
	sim.aura = {"status_time": 0.25}
	CombatResolver.apply_status(sim, sim.units[0], fod_u, "weaken", 4.0)
	_ok(int(fod_u.statuses["weaken"][0]) - sim.tick == roundi(5.0 * float(CombatData.TICK_RATE)), "status_time: a 4 s status lasts 5 s")
	_ok(Auras.status_time(sim, null, fod_u, "weaken") == 1.0 and Auras.status_time(sim, sim.units[0], sim.units[1], "weaken") == 1.0,
			"status_time: only an undead's status on a foe")
	sim.release()
	_commander_rows()
	# Relics: each changes exactly its numbers.
	var hc := _loaded({"relics": "hollow_crown"})
	_ok(hc.army_cap() == 4 and is_equal_approx(hc.meta.loadout.hp_mult(false), 0.9), "Hollow Crown: +1 Army Cap, -10% HP")
	var wd := _loaded({"relics": "war_drum"})
	_ok(is_equal_approx(wd.meta.loadout.dmg_mult(), 1.12) and is_equal_approx(wd.meta.loadout.ult_power(), 0.9), "War Drum: +12% damage, -10% ultimate power")
	var bf := _loaded({"relics": "bone_flute"})
	_ok(is_equal_approx(bf.meta.loadout.rite_gain(), 1.15) and is_equal_approx(bf.meta.loadout.hp_mult(false), 0.9), "Bone Flute: +15% Rite, -10% HP")
	var ds := _loaded({"relics": "deathlords_seal"})
	var t1 := 0  # Open tier-1 classes.
	for k: String in UnitData.UNITS:
		if Shop.tier_of(k) == 1 and Unlocks.open(ds, k):
			t1 += 1
	_ok(ds.units.size() == t1 and is_equal_approx(ds.meta.loadout.hp_mult(false), 0.85), "Deathlord's Seal: a 1-star of each open tier-1 class, -15% HP")
	var gl := _loaded({"relics": "grave_lantern"})
	_ok(Sigils.after_win(gl, 10, true).size() == 2 and Sigils.after_win(RunState.new_run(1), 10, true).size() == 1, "Grave Lantern: +1 sigil per boss first clear")
	_ok(roundi(gl.meta.loadout.relic("shop_sigil_every")) == 2, "Grave Lantern: shop sigil every 2nd roll")
	var ph := _loaded({"relics": "lichs_phylactery"})
	var ps := Descent.begin(ph)
	_ok(is_equal_approx(ps.revive_first, 0.4) and is_equal_approx(ph.meta.loadout.hp_mult(false), 0.8), "Lich's Phylactery: revive at 40%, -20% HP")
	ps.release()
	var bb := _loaded({"relics": "black_banner"})
	var bs := Descent.begin(bb)
	_ok(is_equal_approx(bs.soul, UltimateData.SOUL_MAX * 0.5), "Black Banner: Soul meter starts half full")
	bs.release()
	var ab := _loaded({"relics": "bone_abacus"})
	ab.wave = 5
	var rolls := ab.free_rolls
	var asim := Descent.begin(ab)
	asim.winner = BattleUnit.UNDEAD
	Descent.finish(ab, asim)
	_ok(ab.free_rolls == rolls + 1, "Bone Abacus: a free reroll on wave 5")
	# Loadout picks and locks.
	var lm := MetaState.new()
	_ok(Loadout.pick_commander(lm, "bone_oracle") == "Reach wave 30" and Loadout.pick_commander(lm, "gravecaller") == "" and lm.commander == "gravecaller", "Commander locks")
	_ok(Loadout.pick_ultimate(lm, "grave_tide") != "" and Loadout.pick_ultimate(lm, "dread_rally") == "", "ultimate locks")
	lm.soul_ash = 100
	_ok(Loadout.buy(lm, "plague_scholar") == "" and Loadout.pick_commander(lm, "plague_scholar") == "", "Soul Ash buys the Plague Scholar")
	_ok(Loadout.equip_relic(lm, "war_drum") == "Not owned" and Loadout.buy(lm, "war_drum") == "" and Loadout.equip_relic(lm, "war_drum") == "", "a relic is bought, then equipped")
	_ok(Loadout.buy(lm, "black_banner") != "" and Loadout.equip_relic(lm, "war_drum") == "", "Soul Ash runs out; equipping twice is a no-op")
	return _fails


## Every CommanderData row: listed once in ORDER, its art and height exist,
## its unlock is a valid Unlocks.met() condition (a known boss kind), its
## aura has one known key, and a unit-stat aura changes exactly its entry key
## by its value on a matching class and nothing on another class.
static func _commander_rows() -> void:
	var known := ["bone", "reassemble", "clergy_ward", "kill_dmg", "contagion", "front_hp", "status_time", "boss_dmg"]  # Non-stat aura keys.
	_ok(CommanderData.ORDER.size() == CommanderData.COMMANDERS.size(), "Commanders: ORDER lists every row (%d)" % CommanderData.COMMANDERS.size())
	var base := {"hp_mult": 1.0, "dmg_mult": 1.0, "rite_gain": 1.0, "armour_add": 0.0}  # A neutral entry's stat keys.
	for id: String in CommanderData.ORDER:
		_ok(CommanderData.COMMANDERS.has(id), "Commander %s has a row" % id)
		if not CommanderData.COMMANDERS.has(id):
			continue
		var row: Dictionary = CommanderData.COMMANDERS[id]
		var spr := String(row["sprite"])
		_ok(ResourceLoader.exists("res://assets/sprites/%s.png" % spr) and ResourceLoader.exists("res://assets/sprites/%s_walk.png" % spr) and SpriteData.HEIGHTS.has(spr), "Commander %s: art and height" % id)
		var cond: Dictionary = row["unlock"]
		var valid := cond.is_empty() or (cond.size() == 1 and (cond.has("wave") or cond.has("ash") or (cond.has("boss") and EnemyData.KINDS.has(String(cond["boss"])))))
		_ok(valid and (cond.is_empty() or Unlocks.reason(cond) != ""), "Commander %s: valid unlock" % id)
		var a: Dictionary = row["aura"]
		var key := String(a.keys()[0]) if a.size() == 1 else ""
		_ok(known.has(key) or LoadoutModifiers.STAT_AURAS.has(key), "Commander %s: one known aura key" % id)
		if not LoadoutModifiers.STAT_AURAS.has(key):
			_ok(not row.has("for"), "Commander %s: 'for' only on unit-stat auras" % id)
			continue
		var m := MetaState.new()
		m.commander = id
		var lo := LoadoutModifiers.of(m)
		var scope: Dictionary = row.get("for", {})
		var hit := ""  # A class the aura reaches.
		var miss := ""  # A class it does not.
		for k: String in UnitData.UNITS:
			var match_all := true
			for sk: String in scope:
				match_all = match_all and String(UnitData.UNITS[k].get(sk, "")) == String(scope[sk])
			if match_all and hit == "":
				hit = k
			elif not match_all and miss == "":
				miss = k
		_ok(hit != "", "Commander %s: its 'for' names real units" % id)
		if hit == "":
			continue
		var e := base.duplicate()
		e["kind"] = hit
		lo.apply_aura(e)
		var how: Array = LoadoutModifiers.STAT_AURAS[key]
		var v := float(a[key])
		var want := {"mult": float(how[1]) * (1.0 + v), "add": float(how[1]) + v, "haste": float(how[1]) * (1.0 - v)}[String(how[2])] as float
		var only := true  # Every other key untouched.
		for k: String in e:
			if k != "kind" and k != String(how[0]) and e[k] != base.get(k):
				only = false
		_ok(only and is_equal_approx(float(e.get(String(how[0]), -1.0)), want), "Commander %s: %s changes exactly %s" % [id, key, how[0]])
		if miss != "":
			var e2 := base.duplicate()
			e2["kind"] = miss
			lo.apply_aura(e2)
			e2.erase("kind")
			_ok(e2 == base, "Commander %s: nothing on %s" % [id, miss])


## A fresh run (seed 41) under a meta save with `flags` applied as the bot's loadout flags.
static func _loaded(flags: Dictionary) -> RunState:
	var m := MetaState.new()
	RunBot.loadout_flags(m, flags)
	m.ossuary.erase("relic_altar")
	return RunState.new_run(41, MetaModifiers.of(m))


## Puts a Warrior on the front row and an Archer on the back row of `s`.
static func _place_two(s: RunState) -> void:
	s.bone = 1000
	var a := _buy(s, "warrior", 1)
	s.place(int(a["uid"]), Vector2i(3, 0))
	var b := _buy(s, "archer", 1)
	s.place(int(b["uid"]), Vector2i(3, 3))


## Bone paid by a forced win of wave 4 in `s`.
static func _win_pay(s: RunState) -> float:
	s.wave = 4
	s.bone = 50.0
	var sim := Descent.begin(s)
	sim.winner = BattleUnit.UNDEAD
	return float(Descent.finish(s, sim)["bone"])


## Buys `n` copies of `kind` in `s` (merging); returns the unit holding them (highest stars).
static func _buy(s: RunState, kind: String, n: int) -> Dictionary:
	for i in n:
		s.offers[0] = kind
		Shop.buy(s, 0)
	var best: Dictionary = {}
	for u: Dictionary in s.units:
		if String(u["kind"]) == kind and (best.is_empty() or int(u["stars"]) > int(best["stars"])):
			best = u
	return best


## Records `what` as failed unless `cond`.
static func _ok(cond: bool, what: String) -> void:
	if not cond:
		_fails.append(what)
