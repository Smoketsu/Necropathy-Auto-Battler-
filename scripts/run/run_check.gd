## RunCheck: the run layer's money-rule self-check (`-- --autotest --run-check`).
## Asserts: pool counts never go negative (buying stops at an empty pool),
## selling refunds 70%, nine copies merge into one 3-star on the board cell
## of the first, Army Cap refuses an extra unit, and a state survives
## to_dict -> JSON -> from_dict with the same checksum, and the campaign seams
## (act prices, boss waves, wave unlocks, stars on the sim board), and the
## late-game numbers (DECISIONS O1-O3: costs and Bone positive, finite and
## increasing past int64, saturating at the one clamp), and the later-class
## Bonds (SynergyCheck). Prints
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
	# Sell: 70% of what it cost, copies back to the pool.
	var a: Dictionary = s.units.filter(func(u: Dictionary) -> bool: return u["kind"] == "archer")[0]
	var before := s.bone
	var refund := Shop.sell(s, int(a["uid"]))
	_ok(refund == floorf(float(a["paid"]) * 0.7) and s.bone == before + refund, "sell refunds 70%")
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
	# Seams with the campaign: act prices follow Campaign.locate() (laps count
	# as the acts they stand in for), bosses where Campaign says, wave unlocks
	# in the shop, and stars reach the sim's board entries (Bonds need them).
	_ok(Economy.act_of_wave(30) == 1 and Economy.act_of_wave(31) == 2 and Economy.act_of_wave(61) == 3, "act_of_wave by Campaign")
	_ok(Economy.is_boss_wave(10) and Economy.is_boss_wave(40) and not Economy.is_boss_wave(5), "boss waves by Campaign")
	var u := RunState.new_run(9)
	_ok(not Shop.unlocked(u, "corpse_catapult") and Shop.unlocked(u, "warrior"), "wave unlocks closed at the start")
	u.best_wave = 27
	_ok(Shop.unlocked(u, "corpse_catapult"), "corpse_catapult open after wave 27")
	var b: Array = Descent.sim_board(s)
	_ok(not b.is_empty() and int(b[0]["stars"]) == int(s.board_units()[0]["stars"]), "stars on sim board entries")
	_big_numbers()
	_fails.append_array(Part1Check.run_checks())  # Evolutions, sigils, the ultimate cast.
	_fails.append_array(SynergyCheck.run_checks())  # The later-class Bonds (DECISIONS B1-B6).
	for f: String in _fails:
		print("RUN CHECK FAIL: " + f)
	print("RUN CHECK OK" if _fails.is_empty() else "RUN CHECK FAILED (%d)" % _fails.size())
	return 0 if _fails.is_empty() else 1


## Records `what` as failed unless `cond`.
static func _ok(cond: bool, what: String) -> void:
	if not cond:
		_fails.append(what)


## The late-game number probe (DECISIONS O1-O3; before the float Bone a tier-1
## class at level 320 cost -9.2e18 and a win at wave 460 with 40 Phylacteries
## paid 1 Bone): class-level costs, Bone per win and act prices are positive,
## finite and strictly increasing far past int64; the far end saturates at
## EconomyData.NUM_CAP; a huge hand buys, refunds and round-trips exactly.
static func _big_numbers() -> void:
	var phyl := pow(LichdomData.PHYLACTERY_MULT, 40.0)  # 40 Phylacteries.
	var prev := 0.0
	var mono := true
	for l in range(1, 1201):
		var c := Economy.class_level_cost(1, l)
		mono = mono and is_finite(c) and (c > prev if prev >= 100.0 else c >= prev and c > 0.0)  # Small costs may repeat (rounded up, R2).
		prev = c
	_ok(mono, "class level cost positive, finite, increasing to level 1200")
	prev = 0.0
	mono = true
	for w in range(1, 1501):
		var b := Economy.bone_for_win(w, phyl)
		mono = mono and is_finite(b) and (b > prev if prev >= 100.0 else b >= prev and b > 0.0)  # Small pays may repeat (rounded, R2).
		prev = b
	_ok(mono, "Bone per win (40 Phylacteries) positive, finite, increasing to wave 1500")
	_ok(Economy.class_level_cost(1, 320) > 9.2e18 and Economy.bone_for_win(460, phyl) > 9.2e18, "past int64: level 320 cost %s, wave 460 win %s"
			% [Economy.class_level_cost(1, 320), Economy.bone_for_win(460, phyl)])
	_ok(Economy.act_price(3.0, 200) > Economy.act_price(3.0, 199) and Economy.act_price(3.0, 199) > 9.2e18, "act prices past int64")
	for v: float in [Economy.class_level_cost(1, 100000), Economy.bone_reward(100000, true, phyl), Economy.enemy_scale(100000),
			Economy.class_level_mult(100000), Economy.act_price(3.0, 100000), Economy.cap(INF), Economy.cap(NAN)]:
		_ok(v == EconomyData.NUM_CAP, "the far end saturates at the cap (got %s)" % v)
	var s := RunState.new_run(11)
	s.bone = 1e25
	s.class_levels["warrior"] = 400
	var c400 := s.class_level_cost("warrior")
	_ok(s.level_class("warrior") and s.bone == 1e25 - c400 and s.class_level("warrior") == 401, "a huge hand levels a class")
	s.bone = s.class_level_cost("warrior")
	_ok(s.level_class("warrior") and s.bone == 0.0, "an exactly affordable cost is buyable")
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
	print("run check: big numbers: class L320 cost=%s wave460 win (40 Phylacteries)=%s cap=%s" % [
			NumFmt.short(Economy.class_level_cost(1, 320)), NumFmt.short(Economy.bone_for_win(460, phyl)), NumFmt.short(EconomyData.NUM_CAP)])
