## BattleSim: one wave's fight, stepped at a fixed CombatData.TICK_RATE
## (GDD §5, §12.1). Pure data and code, no nodes and no rendering: the
## autotest runs it headless with run(), the battle view steps it with
## step() and reads `units`, `shots` and (with record_events) `events`.
## Deterministic per seed: the only randomness is `rng`, seeded with
## run_seed ^ wave (GDD §5.1); the only clock is `tick`. Units are created
## in board order (undead first, then enemies) and every loop walks them by
## id, so the same board, enemies and seed always give the same result.
##
## Tick order: think (targets) -> steer (movement) -> separation passes
## (body-blocking) -> act (Rites, heals, wards, wind-ups and blows) -> enemy traits and
## boss kits (EnemyTrait.step) -> the act rule (ActRule.step) -> the skirmishers' leap (once) -> delayed effects due (later()) -> bleeds ->
## synergy regen -> shots fly and land -> spawned units join -> win / loss
## check (a side wiped out; Dawn at DAWN_TICKS = loss).
class_name BattleSim
extends RefCounted

## Seeded random source of this fight (crits, start-up cooldown stagger, Rites).
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Ticks stepped so far (0 before the first step).
var tick: int = 0
## Wave number this fight is (>= 1; informational, also part of the seed).
var wave: int = 1
## Every unit of both sides by id (dead ones stay, alive = false).
var units: Array[BattleUnit] = []
## Projectiles in flight (landed ones are dropped at the start of the next tick).
var shots: Array[BattleShot] = []
## True once the fight is over.
var done: bool = false
## Winning side once done: BattleUnit.UNDEAD or BattleUnit.ENEMY (a Dawn timeout counts as ENEMY). -1 while running.
var winner: int = -1
## True when Dawn ended the fight (a loss).
var timed_out: bool = false
## When true, the resolver and AI append view events to `events` (the
## battle view turns it on; headless runs leave it off for speed).
var record_events: bool = false
## Events of the last step() (cleared at its start). Each is a Dictionary
## with "type": "windup" {src, dst, ticks, style "melee" | "shot" | "blast"} (a basic
## attack starts; it makes contact exactly `ticks` ticks later) | "windup_cancel" {src} (broken: no
## blow) | "leap" {src, from, to, ticks} (a skirmisher vaults to the back line) |
## "melee" {src, dst} | "shot" {src, dst} | "hit" {src, dst,
## amount, crit, area, dot, counter (1 strong, 0 even, -1 resisted)} | "impact" {src, pos, splash} | "heal" {src, dst,
## amount} | "ward" {src, dst, amount} | "status" {src, dst, status} |
## "rite" {src, rite} | "death" {src, dst} | "telegraph" {src, shape "circle" |
## "line" | "cone", pos, to?, r (radius / half width px), half? (cone rad), ticks}
## | "lob" {src, from, to, ticks, sprite} | "dash" {src, from, to} | "fx" {src,
## id (effect strip), pos, size px} | "phase" {src, phase} | "spawn" {dst} |
## "reassemble" {dst} | "draw" {src, from, to} (an iai cut: The Draw, the Shogun) |
## "rule" {src, text} (an act rule announces itself: the escalation clock) |
## "shaft" {src, axis 0 | 1, from, to (px on its axis), w (px), warn (ticks), ticks (sweep; 0 = a still
## flash)} (Act X's Hallowed Light, a boss's Gate / Gaze). Unit fields are BattleUnit ids.
var events: Array[Dictionary] = []
## Spatial index of the living units, rebuilt every tick.
var grid: SpatialHash = SpatialHash.new(CombatData.HASH_CELL_PX)
## The undead board's synergies (Synergies.evaluate() result: kinships, bonds, counts).
var syn: Dictionary = {}
## Active Bond rows by id (Synergies.setup(); read by Synergies' hooks and Rites).
var bonds: Dictionary = {}
## Active Bond per-hit mark bonuses: Array of {cls, vs, mult} (Synergies.hit_mult()).
var syn_hits: Array = []
## The run's boon fight effects {key: value} (BoonData "fight"; {} = none), set by Descent.begin().
var boon: Dictionary = {}
## Last Rites (Ossuary, set by Descent.begin()): true until the first undead to
## fall this wave is spared at 1 HP (CombatResolver.kill()). Default off.
var last_rites: bool = false
## Act id of this fight (CampaignData.ACTS; from the wave in campaign order unless given).
var act: String = ""
## The act's shared rule for this fight (ActRule.for_fight(): a fresh instance of
## scripts/enemies/rules/<rule_id>.gd: Boarding, Bloodfeast, the escalation clock,
## The Draw); null for acts without one (Act I). GDD §5.2.
var rule: ActRule = null
## Enemies still to arrive (held boarders, called crews): the fight cannot be won while > 0.
var pending: int = 0
## --- Part I systems (Auras.configure(), from Descent.begin(); all neutral by default) ---
## Soul meter (0..UltimateData.SOUL_MAX): filled by the undead's kills (Auras.on_kill()).
var soul: float = 0.0
## Soul meter gain multiplier (Dark Tithe). x1+.
var soul_gain: float = 1.0
## Ultimate id cast when the meter is full (UltimateData; "" = none).
var ultimate: String = ""
## Ultimate power (War Drum's cost): scales every number of the cast. 0..1+.
var ult_power: float = 1.0
## Auto-cast policy: cast when full and at least this many foes (or a boss /
## miniboss) are alive; 0 = manual only (cast_ultimate()).
var auto_ult: int = 0
## Ultimates cast this wave (summary counter).
var ults_cast: int = 0
## Times the Soul meter filled this wave (summary counter).
var soul_fills: int = 0
## The Commander's aura {key: value} (CommanderData aura keys; {} = none).
var aura: Dictionary = {}
## The Commander id standing behind the back row ("" = none; a non-combatant the view draws).
var commander: String = ""
## Enemy deaths so far this wave (the Carrion Lord's Grave Harvest).
var enemy_deaths: int = 0
## Lich's Phylactery: HP fraction the first undead to fall revives at (0 = off / spent).
var revive_first: float = 0.0
## Grave Tide: tick its window ends (exclusive; 0 = off).
var tide_until: int = 0
## A cast queued by cast_ultimate(), applied at the start of the next tick.
var ult_queued: bool = false
## Delayed effects (telegraphed blows, landing boulders): Array of [due tick, Callable],
## in scheduling order; run by step() after the units act (later()).
var _later: Array = []
## Units waiting to join the fight (spawn()): Array of [side, kind, pos, mult]; added at the end of the tick.
var _spawns: Array = []
## Reused query buffer.
var _buf: Array = []


## Builds the fight: `board` (undead) and `enemy_board` are Arrays of board
## entries {kind, cell, mult?, stars?} (BoardData.TEST_BOARDS format; enemy kinds
## from EnemyData.KINDS); seeded with run_seed ^ wave. Optional meta keys
## (Descent.sim_board(), from MetaModifiers): hp_mult (x HP), dmg_mult (x
## damage), armour_add (+ armour fraction), rite_gain (Rite charge x; Spirit
## multiplies on top); Part I keys (Descent.sim_board()): evo (evolution id),
## rate_mult (interval x), speed_mult (move x), crit_add (+crit), area_guard
## (area damage ignored), ward_start (barrier it starts with, fraction of max HP: boons and the Barrier keyword), keywords (forged sigils: {id: level}), reach_add (+ tiles of reach) and raise (HP fraction it stands again at, once): marked ground (Placement), foes too; absent = neutral. The undead board's
## synergies are applied once here (Synergies.setup()). `p_act` = the act whose
## rule applies ("" = the wave's act in campaign order); the act rule may hold
## back part of the enemy board (ActRule.board()). `vows` = the top kinship tiers' choices
## ({kinship id: vow id}, RunState.vows; {} = each kinship's first vow).
func _init(board: Array, enemy_board: Array, run_seed: int, p_wave: int, p_act: String = "", vows: Dictionary = {}) -> void:
	wave = p_wave
	rng.seed = run_seed ^ p_wave
	act = p_act if p_act != "" else String(Campaign.locate(p_wave)["act"])
	rule = ActRule.for_fight(self, act)
	for e: Dictionary in board:
		_add_unit(BattleUnit.UNDEAD, e, Evolutions.row(e))  # The base row, or its evolution's (key "evo").
	if rule != null:
		enemy_board = rule.board(self, enemy_board)
	for e: Dictionary in enemy_board:
		_add_unit(BattleUnit.ENEMY, e, EnemyData.KINDS[e["kind"]])
	Synergies.setup(self, board, vows)
	if rule != null:
		rule.setup(self)


## Arena position (px) of cell `cell` (Vector2i(col, row), row 0 = front) on side `side`'s grid.
static func cell_pos(side: int, cell: Vector2i) -> Vector2:
	var front := BoardData.NO_MANS_LAND_PX * 0.5 + BoardData.CELL_PX * (float(cell.y) + 0.5)  # Distance from the centre line (px).
	var y := (float(cell.x) - float(BoardData.COLS - 1) * 0.5) * BoardData.CELL_PX  # Offset along the front (px).
	return BoardData.ARENA_CENTRE + Vector2(-front if side == BattleUnit.UNDEAD else front, y)


## Creates a unit of `side` from board entry `e` and data row `row` (at `at`
## arena px instead of its cell when given). Returns it.
func _add_unit(side: int, e: Dictionary, row: Dictionary, at: Variant = null) -> BattleUnit:
	var u := BattleUnit.new()
	var m := float(e.get("mult", 1.0))  # HP and damage multiplier.
	u.id = units.size()
	u.side = side
	u.kind = String(e["kind"])
	u.row = row
	u.role = String(row.get("role", "frontline"))
	u.undead = bool(row.get("undead", side == BattleUnit.UNDEAD))
	u.cell = e["cell"]
	u.max_hp = float(row["hp"]) * m * float(e.get("hp_mult", 1.0))
	u.hp = u.max_hp
	u.damage = float(row["damage"]) * m * float(e.get("dmg_mult", 1.0))
	u.heal_amount = float(row.get("heal", 0.0)) * m
	u.ward_amount = float(row.get("ward", 0.0)) * m
	u.interval = float(row["interval"]) * float(e.get("rate_mult", 1.0))
	u.reach = (float(row["range"]) + float(e.get("reach_add", 0.0)) - 1.0) * BoardData.TILE_PX + CombatData.MELEE_REACH_PX
	u.speed = float(row["speed"]) * float(e.get("speed_mult", 1.0))
	u.crit_add = float(e.get("crit_add", 0.0))
	u.area_guard = float(e.get("area_guard", 0.0))
	u.evo = String(e.get("evo", ""))
	u.keywords = e.get("keywords", {})
	if e.has("raise"):
		u.vars["raise"] = float(e["raise"])  # The Open Grave (Synergies.prevent_death()).
	u.radius = float(row["radius"])
	u.mass = float(row.get("mass", 1.0))
	u.armour = float(row.get("armour", 0.0)) + float(e.get("armour_add", 0.0))
	u.rite_gain = float(e.get("rite_gain", 1.0))
	u.stars = int(e.get("stars", 1))
	u.pos = cell_pos(side, u.cell) if at == null else at
	u.prev_pos = u.pos
	u.facing = 1 if side == BattleUnit.UNDEAD else -1
	var iv := roundi(u.interval * float(CombatData.TICK_RATE))  # Interval (ticks).
	u.cooldown = rng.randi_range(0, iv / 2)  # Staggered first blows.
	units.append(u)
	if e.has("ward_start"):
		CombatResolver.ward(self, null, u, u.max_hp * float(e["ward_start"]))
	u.kit = EnemyTrait.for_row(row)
	if u.kit != null:
		u.kit_args = row.get("kit_args", row.get("trait_args", {}))
		u.kit.setup(self, u)
	return u


## Runs `fn` (a Callable taking no arguments) `seconds` from now, after the
## units act on that tick (telegraphed blows, landing boulders). Same-tick
## effects run in the order they were scheduled.
func later(seconds: float, fn: Callable) -> void:
	_later.append([tick + maxi(1, roundi(seconds * float(CombatData.TICK_RATE))), fn])


## Adds a unit of `kind` (EnemyData.KINDS for ENEMY, UnitData.UNITS for UNDEAD) of
## side `side` at arena px `pos` with HP / damage multiplier `mult`, at the end of
## this tick (so no loop over `units` changes under it). Emits "spawn".
## `life_s` > 0: it crumbles after that many seconds (Grave Tide's Risen).
## Returns the id (index in `units`) the unit will have once it joins.
func spawn(side: int, kind: String, pos: Vector2, mult: float, life_s: float = 0.0) -> int:
	_spawns.append([side, kind, pos, mult, life_s])
	return units.size() + _spawns.size() - 1


## Runs the delayed effects due by now (see later()).
func _run_later() -> void:
	if _later.is_empty():
		return
	var due: Array = []  # Callables due, in order.
	var keep: Array = []  # Not due yet.
	for item: Array in _later:
		if int(item[0]) <= tick:
			due.append(item[1])
		else:
			keep.append(item)
	_later = keep
	for fn: Callable in due:
		fn.call()


## Adds the units queued by spawn().
func _flush_spawns() -> void:
	for s: Array in _spawns:
		var side := int(s[0])  # Its side.
		var row: Dictionary = EnemyData.KINDS[s[1]] if side == BattleUnit.ENEMY else UnitData.UNITS[s[1]]
		var u := _add_unit(side, {"kind": s[1], "cell": Vector2i(-1, -1), "mult": s[3]}, row, (s[2] as Vector2).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end))
		if float(s[4]) > 0.0:
			u.expires = tick + maxi(1, roundi(float(s[4]) * float(CombatData.TICK_RATE)))
		if record_events:
			emit({"type": "spawn", "src": -1, "dst": u.id})
	_spawns.clear()


## Steps until the fight is over (headless).
func run() -> void:
	while not done:
		step()


## Advances the fight by one tick (see the header for the order).
func step() -> void:
	if done:
		return
	tick += 1
	events.clear()
	Auras.step(self)  # Queued / auto ultimate casts and expiring Risen, at the tick boundary.
	for i in range(shots.size() - 1, -1, -1):
		if not shots[i].alive:
			shots.remove_at(i)
	for u: BattleUnit in units:
		if u.alive:
			u.prev_pos = u.pos
	_rebuild_grid()
	for u: BattleUnit in units:
		if u.alive:
			UnitAI.think(self, u)
	for u: BattleUnit in units:
		if u.alive:
			UnitAI.steer(self, u)
	for p in CombatData.SEPARATION_PASSES:
		_rebuild_grid()
		_separate()
	_rebuild_grid()
	for u: BattleUnit in units:
		if u.alive:
			UnitAI.act(self, u)
	for u: BattleUnit in units:
		if u.alive and u.kit != null:
			u.kit.step(self, u)
	if rule != null:
		rule.step(self)
	if tick == RoleData.LEAP_TICK:
		for u: BattleUnit in units:
			if u.alive:
				UnitAI.leap(self, u)
	if tick == CombatData.LAST_HOUR_TICK and record_events:
		emit({"type": "rule", "src": -1, "text": "The Last Hour"})
	_run_later()
	CombatResolver.step_dots(self)
	Synergies.step(self)
	_step_shots()
	_flush_spawns()
	_check_end()


## Re-inserts every living unit into `grid`.
func _rebuild_grid() -> void:
	grid.clear()
	for u: BattleUnit in units:
		if u.alive:
			grid.insert(u, u.pos)


## Pushes overlapping bodies apart, lighter bodies further (mass; a unit
## fighting in reach weighs ANCHOR_MASS_MULT more, so a busy front line holds
## and enemies must go through it), then clamps everyone to the arena.
func _separate() -> void:
	for u: BattleUnit in units:
		if not u.alive:
			continue
		grid.query(u.pos, CombatData.BODY_QUERY_PX, _buf)
		for o: BattleUnit in _buf:
			if o.id <= u.id or not o.alive:
				continue
			var d := o.pos - u.pos  # u -> o.
			var dist := d.length()  # Centre distance (px).
			var overlap := u.radius + o.radius - dist  # Overlap (px).
			if overlap <= 0.0:
				continue
			var n := d / dist if dist > 0.001 else Vector2(1.0 if o.side == BattleUnit.ENEMY else -1.0, 0.0)  # Push axis.
			var mu := u.mass * (CombatData.ANCHOR_MASS_MULT if u.engaged else 1.0)  # u's weight.
			var mo := o.mass * (CombatData.ANCHOR_MASS_MULT if o.engaged else 1.0)  # o's weight.
			u.pos -= n * overlap * mo / (mu + mo)
			o.pos += n * overlap * mu / (mu + mo)
	var r := BoardData.ARENA_RECT  # Playable area.
	for u: BattleUnit in units:
		if u.alive:
			u.pos = u.pos.clamp(r.position, r.end)


## Fires a projectile from `src` at `dst` dealing `dmg` (a blast when
## `splash` > 0 px). Its damage is reserved on `dst` until it lands.
func fire(src: BattleUnit, dst: BattleUnit, dmg: float, splash: float) -> void:
	var s := BattleShot.new()
	s.src = src
	s.dst = dst
	s.pos = src.pos
	s.prev_pos = src.pos
	s.aim = dst.pos
	s.speed = float(src.row.get("shot_speed", 300.0))
	s.damage = dmg
	s.splash = splash
	s.sprite = String(src.row.get("shot", ""))
	s.reserved = dmg
	dst.incoming += dmg
	shots.append(s)
	if record_events:
		emit({"type": "shot", "src": src.id, "dst": dst.id})


## Moves every shot; lands it when it reaches its target (or the target's
## last position): damage through the resolver, a blast on every foe of the
## shooter within its splash.
func _step_shots() -> void:
	for s: BattleShot in shots:
		if not s.alive:
			continue
		s.prev_pos = s.pos
		if s.dst.alive:
			s.aim = s.dst.pos
		var to := s.aim - s.pos  # Toward the aim point.
		var reach := s.speed * CombatData.DT + (s.dst.radius if s.dst.alive else 0.0)  # Landing distance this tick (px).
		if to.length() > reach:
			s.pos += to.normalized() * s.speed * CombatData.DT
			continue
		s.pos = s.aim
		s.alive = false
		s.dst.incoming = maxf(0.0, s.dst.incoming - s.reserved)
		if s.splash > 0.0:
			if record_events:
				emit({"type": "impact", "src": s.src.id, "pos": s.pos, "splash": s.splash})
			for e: BattleUnit in foes_near(s.src.side, s.pos, s.splash):
				CombatResolver.damage(self, s.src, e, s.damage, true)
		elif s.dst.alive:
			CombatResolver.damage(self, s.src, s.dst, s.damage)


## Queues a cast of the ultimate for the start of the next tick (the one
## deterministic way to cast: same tick in, same fight out). False when there
## is no ultimate, the meter is not full, a cast is already queued or the fight is over.
func cast_ultimate() -> bool:
	if done or ultimate == "" or ult_queued or soul < UltimateData.SOUL_MAX:
		return false
	ult_queued = true
	return true


## Overtime damage multiplier of side `side` (-1 = no attacker): 1 until the Last Hour, then
## + CombatData.LAST_HOUR_DMG_S per second of it. Dawn Denied (boon) keeps it from the enemy.
func last_hour_mult(side: int) -> float:
	if side == BattleUnit.ENEMY and boon.has("last_hour"):
		return 1.0
	return 1.0 + CombatData.LAST_HOUR_DMG_S * CombatData.DT * float(maxi(0, tick - CombatData.LAST_HOUR_TICK))


## Ends the fight when a side has no living unit, or at Dawn (a loss). A unit
## counts for its HOME side (a charmed one for the side it returns to) and a
## lifted one (CombatResolver.lift()) still counts, so no rule empties a side
## with a unit that is only away for a moment.
func _check_end() -> void:
	var alive := [0, 0]  # Living units per home side.
	for u: BattleUnit in units:
		if u.alive or u.vars.has("lifted"):
			alive[int(u.vars.get("charm_home", u.side))] += 1
	if alive[BattleUnit.ENEMY] == 0 and pending <= 0:
		done = true
		winner = BattleUnit.UNDEAD
	elif alive[BattleUnit.UNDEAD] == 0:
		done = true
		winner = BattleUnit.ENEMY
	elif tick >= CombatData.DAWN_TICKS:
		done = true
		timed_out = true
		winner = BattleUnit.ENEMY
	if done:
		release()


## Breaks the reference cycles a finished fight would keep alive (RefCounted
## has no cycle collector): units targeting each other, bleeds naming their
## source, and delayed effects whose closures hold the sim and its units.
## Called by the sim itself when the fight ends; call it on a sim dropped
## before its end (the battle view does on exit).
func release() -> void:
	for u: BattleUnit in units:
		u.target = null
		u.swing = null
		u.dots.clear()
	_later.clear()
	_spawns.clear()


## Living units NOT of side `side` within `r` px of `p` (by id order).
func foes_near(side: int, p: Vector2, r: float) -> Array[BattleUnit]:
	return _near(p, r, side, false)


## Living units of side `side` within `r` px of `p` (by id order).
func allies_near(side: int, p: Vector2, r: float) -> Array[BattleUnit]:
	return _near(p, r, side, true)


## Living units within `r` px of `p`, of side `side` (`same`) or not, sorted by id.
func _near(p: Vector2, r: float, side: int, same: bool) -> Array[BattleUnit]:
	var out: Array[BattleUnit] = []
	grid.query(p, r, _buf)
	for u: BattleUnit in _buf:
		if u.alive and (u.side == side) == same:
			out.append(u)
	out.sort_custom(func(a: BattleUnit, b: BattleUnit) -> bool: return a.id < b.id)
	return out


## Appends view event `ev` (callers check record_events first; see `events`).
func emit(ev: Dictionary) -> void:
	events.append(ev)


## Living units of side `side`.
func survivors(side: int) -> int:
	var n := 0
	for u: BattleUnit in units:
		if u.alive and u.side == side:
			n += 1
	return n


## Total damage dealt by side `side` (after armour and barriers).
func dealt_by(side: int) -> float:
	var d := 0.0
	for u: BattleUnit in units:
		if u.side == side:
			d += u.dealt
	return d


## A hash of the whole final state (tick, winner, every unit's life, HP,
## barrier, Rite meter and position, rounded) for determinism checks.
func checksum() -> int:
	var parts := PackedStringArray([str(tick), str(winner)])  # State as text.
	for u: BattleUnit in units:
		parts.append("%d:%d:%d:%d:%d:%d:%d" % [u.id, int(u.alive), roundi(u.hp * 1000.0), roundi(u.barrier * 1000.0),
				roundi(u.rite * 1000.0), roundi(u.pos.x * 100.0), roundi(u.pos.y * 100.0)])
	return "|".join(parts).hash()
