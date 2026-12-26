## RunCheck: the run layer's money-rule self-check (`-- --autotest --run-check`).
## Asserts: pool counts never go negative (buying stops at an empty pool),
## selling refunds in full, nine copies merge into one 3-star on the board cell
## of the first, Army Cap refuses an extra unit, and a state survives
## to_dict -> JSON -> from_dict with the same checksum; the round rules
## (DECISIONS Z1-Z6: no fight is ever replayed, a loss costs a life and a boss
## loss two, an act's final boss gives one back, capped, the round's pay is
## base + win bonus + interest and equals the preview, the run ends at 0 lives
## and pays once, the start-act kit, waves past 450 mix two acts); the campaign
## seams (boss waves, wave unlocks, stars on the sim board); the one clamp
## (DECISIONS O1-O3); the overhaul (OverhaulCheck); and the later-class Bonds (SynergyCheck). Prints
## "RUN CHECK OK" or each failure; exit code 0 = ok. Headless, no user://.
class_name RunCheck
extends RefCounted

## Failures found (text lines).
static var _fails: PackedStringArray = []


## Runs every check; returns the exit code.
static func run() -> int:
	_fails.clear()
	var s := RunState.new_run(7)
	s.bone = 100000
	# Merge: nine warriors (the first placed on the board) -> one 3-star on its cell.
	for i in 9:
		s.offers[0] = "warrior"
		_ok(Shop.buy(s, 0), "buy warrior %d" % i)
		if i == 0:
			_ok(s.place(int(s.units[0]["uid"]), Vector2i(3, 0)), "place first warrior")
	var w := s.units.filter(func(u: Dictionary) -> bool: return u["kind"] == "warrior")
	_ok(w.size() == 1 and int(w[0]["stars"]) == 3, "9 copies -> one 3-star (got %s)" % str(w))
	_ok(w.size() == 1 and int(w[0]["slot"]) < 0 and RunState.cell_of(w[0]) == Vector2i(3, 0), "3-star kept the board cell")
	_ok(w.size() == 1 and float(w[0]["paid"]) == 9.0 * Shop.price(s, "warrior"), "3-star paid = 9 copies")
	_ok(is_equal_approx(Descent.unit_mult(s, w[0]), ShopData.STAR_MULT[3]), "3-star mult")
	# Pool: buy archers until the pool is empty; it never goes negative.
	var bought := 0
	for i in 40:
		s.offers[1] = "archer"
		if s.free_slot() < 0:
			for u: Dictionary in s.bench_units():
				if int(u["stars"]) == 3:
					s.place(int(u["uid"]), Vector2i(i % BoardData.COLS, 1 + i / BoardData.COLS))
		if Shop.buy(s, 1):
			bought += 1
		_ok(Shop.pool_left(s, "archer") >= 0, "archer pool >= 0")
	_ok(bought == ShopData.POOL_SIZE[1] and Shop.pool_left(s, "archer") == 0, "bought the whole pool (%d)" % bought)
	# Sell: the full price back, copies back to the pool.
	var a: Dictionary = s.units.filter(func(u: Dictionary) -> bool: return u["kind"] == "archer")[0]
	var before := s.bone
	var refund := Shop.sell(s, int(a["uid"]))
	_ok(refund == floorf(float(a["paid"]) * ShopData.SELL_REFUND) and refund > 0.0 and s.bone == before + refund, "sell refunds")
	_ok(Shop.pool_left(s, "archer") == int(pow(3, int(a["stars"]) - 1)), "sold copies back in the pool")
	# Army Cap: level 1 = 3 units on the board.
	var t := RunState.new_run(8)
	t.bone = 1000
	for i in 4:
		t.offers[0] = ["warrior", "archer", "mage", "mender"][i]
		Shop.buy(t, 0)
	var placed := 0
	for i in 4:
		if t.place(int(t.units[i]["uid"]), Vector2i(i, 0)):
			placed += 1
	_ok(placed == 3 and t.board_units().size() == t.army_cap(), "Army Cap 3 at level 1")
	# Round trip through JSON keeps the checksum (and a fight after it).
	Descent.play(t)
	var copy := RunState.from_dict(JSON.parse_string(JSON.stringify(t.to_dict())))
	_ok(copy.checksum() == t.checksum(), "JSON round trip checksum")
	Descent.play(t)
	Descent.play(copy)
	_ok(copy.checksum() == t.checksum(), "same play after the round trip")
	# Seams with the campaign: acts follow Campaign.locate(), bosses where Campaign says, wave unlocks
	# in the shop, and stars reach the sim's board entries (Bonds need them).
	_ok(Economy.act_of_wave(30) == 1 and Economy.act_of_wave(31) == 2 and Economy.act_of_wave(61) == 3, "act_of_wave by Campaign")
	_ok(Economy.is_act_end(30) and Economy.is_act_end(450) and not Economy.is_act_end(20), "act ends")
	_ok(Economy.is_boss_wave(10) and Economy.is_boss_wave(40) and not Economy.is_boss_wave(5), "boss waves by Campaign")
	var u := RunState.new_run(9)
	_ok(not Shop.unlocked(u, "corpse_catapult") and Shop.unlocked(u, "warrior"), "wave unlocks closed at the start")
	u.best_wave = 27
	_ok(Shop.unlocked(u, "corpse_catapult"), "corpse_catapult open after wave 27")
	var b: Array = Descent.sim_board(s)
	_ok(not b.is_empty() and int(b[0]["stars"]) == int(s.board_units()[0]["stars"]), "stars on sim board entries")
	_rounds()
	_big_numbers()
	_fails.append_array(Part1Check.run_checks())  # Evolutions, sigils, the ultimate cast.
	_fails.append_array(SynergyCheck.run_checks())  # The later-class Bonds (DECISIONS B1-B6).
	_fails.append_array(OverhaulCheck.run_checks())  # Combat 2.0, boons, streaks, Cursed Ground, placement (DECISIONS K1-K10, CG1-CG5, PM1-PM7).
	for f: String in _fails:
		print("RUN CHECK FAIL: " + f)
	print("RUN CHECK OK" if _fails.is_empty() else "RUN CHECK FAILED (%d)" % _fails.size())
	return 0 if _fails.is_empty() else 1


## Records `what` as failed unless `cond`.
static func _ok(cond: bool, what: String) -> void:
	if not cond:
		_fails.append(what)


## A fight of `s`'s next wave forced to `won` (the sim runs, its winner is then set), applied.
static func _forced(s: RunState, won: bool) -> Dictionary:
	var sim := Descent.begin(s)
	sim.run()
	sim.winner = BattleUnit.UNDEAD if won else BattleUnit.ENEMY
	return Descent.finish(s, sim)


## The round rules (DECISIONS Z1-Z6).
static func _rounds() -> void:
	var s := RunState.new_run(21)
	_ok(s.lives == ShopData.START_LIVES and s.wave == 1 and s.start_wave == 1 and s.bone == ShopData.START_BONE and not s.march_on, "a fresh run")
	s.offers[0] = "warrior"
	Shop.buy(s, 0)
	s.place(int(s.units[0]["uid"]), Vector2i(3, 0))
	# Interest and the round's pay.
	_ok(Economy.interest(9.0) == 0 and Economy.interest(10.0) == 1 and Economy.interest(49.0) == 4 and Economy.interest(1000.0) == EconomyData.INTEREST_MAX, "interest +1 per 10, capped")
	_ok(Economy.base_income(1) == EconomyData.ROUND_BONE and Economy.base_income(1 + EconomyData.ROUND_BONE_STEP) == EconomyData.ROUND_BONE + 1
			and Economy.base_income(100000) == EconomyData.ROUND_BONE + EconomyData.ROUND_BONE_STEP_MAX, "base income steps up, capped")
	s.bone = 37.0
	var pv := s.income_preview(false)
	var r := _forced(s, false)
	_ok(not bool(r["won"]) and float(r["bone"]) == float(pv["total"]) and int(pv["interest"]) == 3 and int(pv["win"]) == 0
			and s.bone == 37.0 + float(pv["total"]), "a loss pays base + interest = the preview (%s)" % str(pv))
	_ok(s.wave == 2 and s.lives == ShopData.START_LIVES - ShopData.LIFE_LOSS and int(r["lives_lost"]) == ShopData.LIFE_LOSS, "a loss costs a life and moves on (never replayed)")
	pv = s.income_preview(true)
	r = _forced(s, true)
	_ok(bool(r["won"]) and float(r["bone"]) == float(pv["total"]) and int(pv["win"]) == EconomyData.WIN_BONE and s.wave == 3 and s.best_wave == 2, "a win pays the bonus and moves on")
	# A boss loss costs more; an act's final boss gives a life back, never above the start.
	s.wave = 10
	r = _forced(s, false)
	_ok(s.wave == 11 and int(r["lives_lost"]) == ShopData.LIFE_LOSS_BOSS and s.lives == ShopData.START_LIVES - ShopData.LIFE_LOSS - ShopData.LIFE_LOSS_BOSS, "a boss loss costs %d lives and the boss is not fought again" % ShopData.LIFE_LOSS_BOSS)
	s.wave = 30
	var lv := s.lives
	r = _forced(s, true)
	_ok(s.lives == mini(lv + ShopData.ACT_CLEAR_LIVES, s.max_lives()) and bool(r["first_boss"]) and s.bosses_cleared.has(30), "an act's final boss gives a life back")
	s.wave = 60
	s.lives = s.max_lives()
	_forced(s, true)
	_ok(s.lives == s.max_lives(), "lives never rise above the start")
	# The run ends at 0 lives and pays once.
	var m := MetaState.new()
	var e := RunState.new_run(22, MetaModifiers.of(m))
	e.offers[0] = "warrior"
	Shop.buy(e, 0)
	e.place(int(e.units[0]["uid"]), Vector2i(3, 0))
	e.best_wave = 40
	e.lives = 1
	e.wave = 41
	r = _forced(e, false)
	var ash := Prestige.ash_for(40, e.meta)
	_ok(bool(r["over"]) and e.over and e.lives == 0 and m.soul_ash == ash and ash > 0 and m.runs == 1 and int(e.result["ash"]) == ash
			and int(e.result["wave"]) == 40 and m.best_wave_ever == 40 and int(e.result["best_before"]) == 0, "the run ends at 0 lives and pays %d Soul Ash" % ash)
	Prestige.end_run(e)
	_ok(m.soul_ash == ash and m.runs == 1, "an ended run never pays twice")
	var back := RunState.from_dict(JSON.parse_string(JSON.stringify(e.to_dict())))
	_ok(back.over and int(back.result["ash"]) == ash and back.checksum() == e.checksum(), "an ended run's card survives the save")
	var ab := RunState.new_run(23, MetaModifiers.of(m))
	ab.best_wave = 12
	var card := Prestige.end_run(ab, true)
	_ok(ab.over and bool(card["abandoned"]) and m.soul_ash == ash + Prestige.ash_for(12, ab.meta) and m.runs == 2, "abandoning pays by the same rule")
	# Start acts and the kit.
	_ok(Prestige.start_acts(m) == [1], "only Act I before Seraphine falls")
	m.bosses_cleared.append("seraphine")
	_ok(Prestige.start_acts(m) == [1, 2], "Act II opens once Seraphine falls")
	var k := Prestige.next_run(m, e, 2)
	_ok(k.start_wave == 31 and k.wave == 31 and k.best_wave == 30 and k.necro_level == ShopData.KIT_NECRO_LEVEL and k.bone == ShopData.KIT_BONE
			and k.free_rolls == ShopData.KIT_FREE_ROLLS and k.lives == k.max_lives() and k.units.is_empty(), "the start-act kit")
	_ok(Prestige.next_run(m, e, 5).start_wave == 1, "a closed start act falls back to Act I")
	_ok(k.record_before == 40, "the next run remembers the record it has to beat")
	_ok(Prestige.next_run(m, e, 2).run_seed == k.run_seed and k.run_seed != e.run_seed, "the next run's seed is deterministic")
	# Past the last built wave: two acts per wave, no mode to enter.
	var c := RunState.new_run(24)
	c.wave = LastClaim.last_wave() + 1
	_ok(LastClaim.active(c) and LastClaim.act_key(c).contains("+") and not LastClaim.is_claim_wave(LastClaim.last_wave()), "waves past %d mix two acts" % LastClaim.last_wave())


## The one clamp (DECISIONS O1-O3): the enemy curve saturates far out, Bone saturates
## at EconomyData.NUM_CAP, a huge hand round-trips exactly.
static func _big_numbers() -> void:
	for v: float in [Economy.enemy_scale(100000), Economy.cap(INF), Economy.cap(NAN)]:
		_ok(v == EconomyData.NUM_CAP, "the far end saturates at the cap (got %s)" % v)
	_ok(is_finite(Economy.enemy_scale(450)) and Economy.enemy_scale(451) > Economy.enemy_scale(450), "the enemy curve grows")
	var s := RunState.new_run(11)
	s.bone = 1e25
	s.gain(1e300)
	s.gain(1e300)
	_ok(s.bone == EconomyData.NUM_CAP and is_finite(s.bone_earned), "Bone saturates at the cap")
	s.bone = 1.2345678901234567e25
	var copy := RunState.from_dict(JSON.parse_string(JSON.stringify(s.to_dict())))
	_ok(copy.bone == s.bone and copy.checksum() == s.checksum(), "huge Bone round-trips through JSON exactly")
	var r := RandomNumberGenerator.new()  # Fixed seed: many sizes round-trip bit-exactly through to_save().
	r.seed = 3
	var exact := true
	for i in 2000:
		var v := floorf(pow(10.0, r.randf_range(0.0, 299.0)) * r.randf_range(1.0, 9.9))
		exact = exact and Economy.from_save(JSON.parse_string(JSON.stringify([Economy.to_save(v)]))[0]) == v
	_ok(exact, "to_save / from_save exact from 1 to 1e300")
