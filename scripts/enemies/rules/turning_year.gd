## The Turning Year (Act XV, the Turning Year; Necropathy's SeasonCycle,
## Gravewatch's rules/wild/turning_year.gd; DECISIONS A15-1): the seasons turn
## during the fight. The fight starts in season (wave_in_stage - 1) % 4 and turns
## every turn_s seconds (turn_full_s in waves 6-9, the rule at full strength;
## divided by the stage's "season" "speed": the World-Tree turns twice as fast);
## a stage "season" "hold" >= 0 keeps that season all fight (the Fae Court's
## endless Summer). A kit may force a season for a while (force_season(): the
## Winter Prince's winter, the Green Mother's Turning). Each season has one effect:
##   Spring — every thicket_every_s a thicket roots `thickets` undead (status
##            "rooted", re-applied while it holds) until allies standing within
##            free_r_tiles have worked free_s seconds on it (or thicket_max_s ends).
##   Summer — every enemy is hasted (status "rally" at summer_power).
##   Autumn — every sprout_every-th fodder / elite enemy killed rises after
##            sprout_s as an Autumn Sprout (sprout_kind) where it fell.
##   Winter — every undead is chilled (status "chill" at winter_power).
## Picks use no randomness (thicket targets by id from sim.tick). The Green
## Mother's Last Claim lends this rule another act's rule for a while (claim()):
## its hit / on_dealt / on_kill hooks are forwarded to it from here (its kit
## steps it). Emits "rule" {text} on each turn and "fx" {id, pos, size} bursts
## (season_fx) and drift pieces for the view.
## rule_args: see ACT "rule_args" in scripts/data/acts/wild_act_data.gd.
## Counters: "turns", "thickets", "freed", "sprouts", "claims".
extends ActRule

## Season now (0 Spring, 1 Summer, 2 Autumn, 3 Winter; -1 before the first is named).
var season: int = -1
## Tick the next natural turn happens.
var next_turn: int = 0
## Ticks per season this fight.
var per_ticks: int = 200
## Season a kit forces (-1 = none) and the tick it ends.
var forced: int = -1
## See forced.
var forced_until: int = 0
## Tick of the next thicket (Spring).
var next_thicket: int = 0
## Live thickets: Array of {u: BattleUnit, end: int (tick it withers), work: float (s of cutting done)}.
var thickets: Array = []
## Fodder / elite kills seen in Autumn (picks every sprout_every-th).
var autumn_kills: int = 0
## Thickets planted this fight (picks the next target).
var planted: int = 0
## The other act's rule the Green Mother's Last Claim lends (null = none).
var borrowed: ActRule = null


func setup(sim: BattleSim) -> void:
	var st: Dictionary = Campaign.stage(sim.wave, act).get("season", {})  # The stage's overrides.
	var secs := float(args.get("turn_full_s" if full_strength() else "turn_s", 10.0)) / maxf(0.1, float(st.get("speed", 1.0)))  # s per season.
	per_ticks = BossKit.ticks(secs)
	next_turn = BossKit.ticks(float(args.get("first_s", 0.5)))


## The season the stage holds (-1 = none).
func _hold(sim: BattleSim) -> int:
	return int(Campaign.stage(sim.wave, act).get("season", {}).get("hold", -1))


## Forces season `s` for `seconds` (a kit's: the Winter Prince, the Green Mother). It turns at once.
func force_season(sim: BattleSim, s: int, seconds: float) -> void:
	forced = posmod(s, 4)
	forced_until = sim.tick + BossKit.ticks(seconds)
	_turn(sim, forced)


## Lends `r` (another act's rule, or null to end the loan) to this fight: the Last Claim.
func claim(r: ActRule) -> void:
	borrowed = r
	if r != null:
		count("claims", 1.0)


func step(sim: BattleSim) -> void:
	if forced >= 0 and sim.tick >= forced_until:
		forced = -1
		next_turn = sim.tick  # Back to the year's own course at once.
	if forced < 0 and sim.tick >= next_turn:
		next_turn = sim.tick + per_ticks
		var hold := _hold(sim)  # The stage's season, if any.
		var s := hold
		if s < 0:
			s = posmod(wave_in_stage - 1, 4) if season < 0 else (season + 1) % 4
		if s != season or season < 0:
			_turn(sim, s)
	match season:
		0:
			_spring(sim)
		1:
			_refresh(sim, BattleUnit.ENEMY, "rally", "summer_power")
		3:
			_refresh(sim, BattleUnit.UNDEAD, "chill", "winter_power")
	if season != 0 and not thickets.is_empty():  # Spring has passed: the thickets fall away.
		thickets.clear()
	_drift(sim)


## Season `s` begins: the banner and a burst across the field.
func _turn(sim: BattleSim, s: int) -> void:
	season = s
	count("turns", 1.0)
	next_thicket = sim.tick + BossKit.ticks(1.0)
	if not sim.record_events:
		return
	var names: Array = args.get("season_names", [])
	var lines: Array = args.get("season_lines", [])
	sim.emit({"type": "rule", "src": -1, "text": "%s: %s" % [String(names[s]), String(lines[s])]})
	var r := BoardData.ARENA_RECT  # The arena.
	for i in 3:
		sim.emit({"type": "fx", "src": -1, "id": String(args["season_fx"][s]),
				"pos": Vector2(r.position.x + r.size.x * (0.2 + 0.3 * float(i)), r.get_center().y), "size": float(args.get("fx_size", 150.0))})


## Re-applies `status` at power args[power_key] (full strength: power_key + "_full") on every unit of `side`.
func _refresh(sim: BattleSim, side: int, status: String, power_key: String) -> void:
	if sim.tick % maxi(1, int(args.get("refresh_ticks", 10))) != 0:
		return
	var p := float(args.get(power_key + "_full" if full_strength() else power_key, 0.5))  # Power 0..1.
	for u: BattleUnit in sim.units:
		if u.alive and u.side == side:
			CombatResolver.apply_status(sim, null, u, status, float(args.get("hold_s", 0.7)), p)


## Spring: plants new thickets, keeps the old ones rooting, lets allies cut them.
func _spring(sim: BattleSim) -> void:
	if sim.tick >= next_thicket:
		next_thicket = sim.tick + BossKit.ticks(float(args.get("thicket_every_s", 3.0)))
		var pool: Array[BattleUnit] = []  # Undead not yet in a thicket, by id.
		for u: BattleUnit in sim.units:
			if u.alive and u.side == BattleUnit.UNDEAD and not _held(u):
				pool.append(u)
		var n := int(args.get("thickets_full" if full_strength() else "thickets", 1))  # Thickets this time.
		for i in mini(n, pool.size()):
			var u := pool[(planted * 7 + sim.tick + i * 3) % pool.size()]  # A pick from the tick, no randomness.
			if _held(u):
				continue
			planted += 1
			thickets.append({"u": u, "end": sim.tick + BossKit.ticks(float(args.get("thicket_max_s", 6.0))), "work": 0.0})
			count("thickets", 1.0)
			if sim.record_events:
				sim.emit({"type": "fx", "src": -1, "id": "wild_bury", "pos": u.pos, "size": u.radius * 4.0})
	var reach := float(args.get("free_r_tiles", 1.6)) * BoardData.TILE_PX  # Cutting reach (px).
	var refresh := sim.tick % maxi(1, int(args.get("refresh_ticks", 10))) == 0  # Re-apply this tick.
	for i in range(thickets.size() - 1, -1, -1):
		var t: Dictionary = thickets[i]
		var u: BattleUnit = t["u"]
		if not u.alive or u.side != BattleUnit.UNDEAD or sim.tick >= int(t["end"]):
			thickets.remove_at(i)
			continue
		for a: BattleUnit in sim.allies_near(BattleUnit.UNDEAD, u.pos, reach):
			if a != u and not CombatResolver.stopped(sim, a):
				t["work"] = float(t["work"]) + CombatData.DT
		if float(t["work"]) >= float(args.get("free_s", 1.5)):
			thickets.remove_at(i)
			count("freed", 1.0)
			if sim.record_events:
				sim.emit({"type": "fx", "src": -1, "id": "wild_thicket_burn", "pos": u.pos, "size": u.radius * 4.0})
			continue
		if refresh:
			CombatResolver.apply_status(sim, null, u, "rooted", float(args.get("hold_s", 0.7)))


## True when `u` is already held by a thicket.
func _held(u: BattleUnit) -> bool:
	for t: Dictionary in thickets:
		if t["u"] == u:
			return true
	return false


## Autumn / Winter: a drifting piece of leaves / snow now and then (view only, positions from the tick).
func _drift(sim: BattleSim) -> void:
	if not sim.record_events or (season != 2 and season != 3):
		return
	var every := BossKit.ticks(float(args.get("drift_s", 1.5)))  # Ticks between pieces.
	if sim.tick % every != 0:
		return
	var k := sim.tick / every  # Piece index.
	var r := BoardData.ARENA_RECT  # The arena.
	var at := Vector2(r.position.x + r.size.x * fposmod(float(k) * 0.37, 1.0), r.position.y + r.size.y * fposmod(float(k) * 0.61, 1.0))  # A spread point.
	sim.emit({"type": "fx", "src": -1, "id": String(args["season_fx"][season]), "pos": at, "size": float(args.get("fx_size", 150.0))})


func hit(sim: BattleSim, src: BattleUnit, dst: BattleUnit, amount: float) -> float:
	return borrowed.hit(sim, src, dst, amount) if borrowed != null else amount


func on_dealt(sim: BattleSim, src: BattleUnit, dst: BattleUnit, amount: float, dot: bool) -> void:
	if borrowed != null:
		borrowed.on_dealt(sim, src, dst, amount, dot)


func on_kill(sim: BattleSim, src: BattleUnit, dst: BattleUnit, area: bool) -> void:
	if borrowed != null:
		borrowed.on_kill(sim, src, dst, area)
	if season != 2 or dst.side != BattleUnit.ENEMY or dst.expires > 0:
		return
	var rank := String(dst.row.get("rank", "fodder"))  # Bosses, minibosses and sprouts never sprout.
	if rank == "boss" or rank == "miniboss" or dst.kind == String(args.get("sprout_kind", "wild_sprout")):
		return
	autumn_kills += 1
	if autumn_kills % maxi(1, int(args.get("sprout_every_full" if full_strength() else "sprout_every", 3))) != 0:
		return
	var at := dst.pos  # Where it fell.
	var mult := dst.damage / maxf(0.01, float(dst.row["damage"]))  # The wave's growth.
	var wait := float(args.get("sprout_s", 1.0))  # It shows this long (s).
	sim.pending += 1
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": -1, "shape": "circle", "pos": at, "r": 10.0, "ticks": BossKit.ticks(wait)})
	sim.later(wait, func() -> void:
		sim.pending -= 1
		if sim.done:
			return
		sim.spawn(BattleUnit.ENEMY, String(args.get("sprout_kind", "wild_sprout")), at, mult)
		count("sprouts", 1.0))


func report() -> Dictionary:
	var out := stats.duplicate()
	if borrowed != null:
		out.merge(borrowed.report())
	return out
