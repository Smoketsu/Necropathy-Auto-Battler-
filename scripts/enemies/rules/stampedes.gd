## Stampedes (Act XIV, the Age of Titans; DECISIONS A14-1, picked from
## Necropathy's PrimevalRules / Gravewatch's rules/primeval/stampedes.gd for GDD
## §5.2's open row, for the owner to confirm): wild herds cross the field and
## trample BOTH armies. Every every_s seconds (every_full_s in waves 6-9, the
## rule at full strength; the first after first_s) `herds` lanes (`herds_full`
## in waves 6-9) are telegraphed for tele_s at their real size: a band lane_w_px
## wide right across the arena along one grid column (the column of the densest
## undead knot, then of the densest enemy knot). Then the herd runs in from the
## enemy edge at speed_px: every unit of either side its front passes takes
## hp_frac of its own max HP (x boss_mult on bosses and minibosses) as area
## damage with no attacker and a stun of stun_s. A HURT HERD TURNS BACK: every
## undead it tramples strikes it once (its damage x blow_mult) out of a pool of
## herd_hp x the wave's enemy growth; when the pool is spent the herd wheels
## round and runs back the way it came, over the enemy line again. herd() is
## shared with Old Ironbrow's herd call. The stage row's "herd" key names it:
## {"name": shown text, "sprite": the beasts' unit sprite}.
## rule_args: first_s, every_s, every_full_s, tele_s (s); herds, herds_full
## (count); lane_w_px, speed_px (px, px/s); hp_frac, boss_mult (0..1); stun_s
## (s); herd_hp (E_0 HP of the herd's pool); blow_mult (x an undead's damage).
extends ActRule

## Ticks between two "herd" view events (one segment of the run each).
const SEGMENT_TICKS: int = 4  # TUNING (not in GDD) 0.2 s at 20 ticks/s

## Tick of the next stampede.
var _next: int = 0
## Seconds between stampedes this fight.
var _every: float = 12.0
## Herds per stampede this fight.
var _n: int = 1
## The stage's herd row ({name, sprite}).
var _herd: Dictionary = {}


func setup(sim: BattleSim) -> void:
	_every = float(args.get("every_full_s", 9.0)) if full_strength() else float(args.get("every_s", 12.0))
	_n = int(args.get("herds_full", 2)) if full_strength() else int(args.get("herds", 1))
	_next = BossKit.ticks(float(args.get("first_s", 5.0)))
	_herd = Campaign.stage(sim.wave, act).get("herd", {})


func step(sim: BattleSim) -> void:
	if sim.tick != _next:
		return
	_next = sim.tick + BossKit.ticks(_every)
	var cols: Array[int] = []  # Grid columns the herds run along.
	for side: int in [BattleUnit.UNDEAD, BattleUnit.ENEMY]:
		var c := densest_column(sim, side)
		if c >= 0 and not cols.has(c) and cols.size() < _n:
			cols.append(c)
	if cols.is_empty():
		return
	if sim.record_events:
		sim.emit({"type": "rule", "src": -1, "text": String(_herd.get("name", "Stampede"))})
	for c: int in cols:
		herd(sim, column_y(c), args, String(_herd.get("sprite", "primeval/duckbill")), self)


## The grid column (0..BoardData.COLS-1) holding the most living units of side
## `side` (ties: the lower column); -1 when that side has none.
static func densest_column(sim: BattleSim, side: int) -> int:
	var counts: Array[int] = []  # Units per column.
	counts.resize(BoardData.COLS)
	for u: BattleUnit in sim.units:
		if u.alive and u.side == side:
			var c := clampi(roundi((u.pos.y - BoardData.ARENA_CENTRE.y) / BoardData.CELL_PX + float(BoardData.COLS - 1) * 0.5), 0, BoardData.COLS - 1)
			counts[c] += 1
	var best := -1  # Column picked.
	for c in BoardData.COLS:
		if counts[c] > 0 and (best < 0 or counts[c] > counts[best]):
			best = c
	return best


## Arena y (px) of grid column `c`'s centre line.
static func column_y(c: int) -> float:
	return BoardData.ARENA_CENTRE.y + (float(c) - float(BoardData.COLS - 1) * 0.5) * BoardData.CELL_PX


## Sends one herd along the lane at arena y `y`: telegraphed for a.tele_s, then
## it runs in from the enemy edge (see the header; `a` holds the rule_args keys).
## `sprite` = the beasts' look; `rule` (may be null) gets the counters
## "herds", "trampled_undead", "trampled_enemy", "turned".
static func herd(sim: BattleSim, y: float, a: Dictionary, sprite: String, rule: ActRule) -> void:
	var r := BoardData.ARENA_RECT  # The field.
	var tele := float(a.get("tele_s", 1.5))  # Warning (s).
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": -1, "shape": "line", "pos": Vector2(r.end.x, y), "to": Vector2(r.position.x, y),
				"r": float(a.get("lane_w_px", 40.0)) * 0.5, "ticks": BossKit.ticks(tele)})
	if rule != null:
		rule.count("herds", 1.0)
	var run := Run.new()  # The herd's run (sim.later() holds it; release() drops it with the fight).
	run.sim = sim
	run.y = y
	run.a = a
	run.sprite = sprite
	run.rule = rule
	run.x = r.end.x
	run.pool = float(a.get("herd_hp", 120.0)) * Economy.enemy_scale(sim.wave)
	sim.later(tele, func() -> void: run.step())  # The lambda holds the run (a method Callable alone would not keep it).


func report() -> Dictionary:
	return {"stampedes": int(stats.get("herds", 0.0)), "trampled_undead": int(stats.get("trampled_undead", 0.0)),
			"trampled_enemy": int(stats.get("trampled_enemy", 0.0)), "herds_turned": int(stats.get("turned", 0.0))}


## One herd's run along its lane, stepped once a tick by sim.later() (see herd()).
class Run:
	extends RefCounted
	## The fight.
	var sim: BattleSim = null
	## Lane centre (arena y, px).
	var y: float = 0.0
	## The rule_args keys (see the header).
	var a: Dictionary = {}
	## The beasts' unit sprite key.
	var sprite: String = ""
	## Counters' owner (may be null).
	var rule: ActRule = null
	## Front of the herd (arena x, px).
	var x: float = 0.0
	## Running direction: -1 toward the undead edge, +1 back toward the enemy edge.
	var dir: float = -1.0
	## Unit id -> true once trampled on this pass.
	var hit: Dictionary = {}
	## Hurt left before it turns back (HP).
	var pool: float = 0.0
	## True once it turned back.
	var turned: bool = false
	## Ticks run on this pass (paces the view segments).
	var n: int = 0

	## One tick of the run: move the front, trample what it passes, maybe turn.
	func step() -> void:
		var r := BoardData.ARENA_RECT  # The field.
		var half := float(a.get("lane_w_px", 40.0)) * 0.5  # Lane half width (px).
		var v := float(a.get("speed_px", 260.0)) * CombatData.DT  # px per tick.
		var nx := x + dir * v  # Front after this tick.
		if sim.record_events and n % SEGMENT_TICKS == 0:
			sim.emit({"type": "herd", "src": -1, "from": Vector2(x, y), "to": Vector2(x + dir * v * float(SEGMENT_TICKS), y),
					"ticks": SEGMENT_TICKS, "sprite": sprite})
		n += 1
		for u: BattleUnit in sim.units:
			if not u.alive or hit.has(u.id) or absf(u.pos.y - y) > half + u.radius:
				continue
			if u.pos.x < minf(x, nx) - u.radius or u.pos.x > maxf(x, nx) + u.radius:
				continue
			hit[u.id] = true
			var big := String(u.row.get("rank", "")) in ["boss", "miniboss"]  # The titans shrug it off.
			CombatResolver.damage(sim, null, u, u.max_hp * float(a.get("hp_frac", 0.12)) * (float(a.get("boss_mult", 0.25)) if big else 1.0), true)
			if not big:
				CombatResolver.apply_status(sim, null, u, "stun", float(a.get("stun_s", 0.6)))
			if rule != null:
				rule.count("trampled_undead" if u.side == BattleUnit.UNDEAD else "trampled_enemy", 1.0)
			if u.side == BattleUnit.UNDEAD and u.alive:
				pool -= u.damage * float(a.get("blow_mult", 1.0))
		if not turned and pool <= 0.0:
			turned = true  # Hurt: it wheels round and runs back over the enemy line.
			dir = 1.0
			hit.clear()
			n = 0
			if rule != null:
				rule.count("turned", 1.0)
		x = nx
		if x >= r.position.x - half and x <= r.end.x + half:
			var me := self  # Held by the lambda until it runs.
			sim.later(CombatData.DT, func() -> void: me.step())
