## Placement: where a unit stands matters (PlacementData; DECISIONS PM1-PM7).
## Static functions, the one reader of the marks and the neighbour rows:
##   marks()      the stage's marked cells, pure per (run seed, stage), so
##                nothing is saved and both armies read the same ones;
##   apply()      the undead board's marks and neighbours, onto board entries
##                (Descent.sim_board());
##   apply_foes() the foes' marks (Descent.enemy_board());
##   links() / links_at()   who helps or hurts whom, for the board's beads.
## Only units that fight count as neighbours (RunState.fielded_units()).
class_name Placement
extends RefCounted

## False = no marks and no neighbour effects at all (the autotest's --placement=off, to measure them).
static var enabled: bool = true


## The marked cells of wave `wave`'s stage in run `run_seed`: {cell (Vector2i): PlacementData.MARKS id}.
static func marks(run_seed: int, wave: int) -> Dictionary:
	var out := {}
	if not enabled:
		return out
	var rng := RandomNumberGenerator.new()  # The marks' own random source.
	rng.seed = [run_seed, (maxi(wave, 1) - 1) / FormationData.WAVES_PER_STAGE, "marks"].hash()
	for id: String in PlacementData.MARKS:
		var rows: Array = PlacementData.MARKS[id]["rows"]
		var cell := Vector2i(-1, -1)  # Its cell (drawn again while taken).
		while cell.x < 0 or out.has(cell):
			cell = Vector2i(rng.randi_range(0, BoardData.COLS - 1), int(rows[rng.randi_range(0, rows.size() - 1)]))
		out[cell] = id
	return out


## True when mark `id` does something for unit row `row` (UnitData / EnemyData).
static func suits(id: String, row: Dictionary) -> bool:
	return (PlacementData.MARKS[id].get("attacks", [row.get("attack", "melee")]) as Array).has(row.get("attack", "melee")) \
			and not PlacementData.NO_MARK_RANKS.has(String(row.get("rank", "")))


## Applies the marks `at` (marks()) and the neighbour rows to undead board entries `board`.
static func apply(at: Dictionary, board: Array) -> void:
	if not enabled:
		return
	var by_cell := {}  # Cell -> entry.
	for e: Dictionary in board:
		by_cell[e["cell"]] = e
		_mark(at, e, Evolutions.row(e))
	for e: Dictionary in board:
		var row: Dictionary = PlacementData.NEIGHBOURS.get(e["kind"], {})
		if row.is_empty():
			continue
		var near := _beside(by_cell, e["cell"])
		for i in _count(row, near):
			_add(e, row.get("self", {}))
		for o: Dictionary in near:
			_add(o, row.get("give", {}))


## Applies the marks `at` to enemy board entries `board` (never a miniboss or boss), and the foes' answer to placement (FOE_MULT).
static func apply_foes(at: Dictionary, board: Array) -> void:
	if not enabled:
		return
	for e: Dictionary in board:
		e["mult"] = float(e.get("mult", 1.0)) * PlacementData.FOE_MULT
		_mark(at, e, EnemyData.KINDS[e["kind"]])


## Gives entry `e` (data row `row`) the mark under it, if one suits it.
static func _mark(at: Dictionary, e: Dictionary, row: Dictionary) -> void:
	var id := String(at.get(e["cell"], ""))
	if id == "" or not suits(id, row):
		return
	var m: Dictionary = PlacementData.MARKS[id]
	_add(e, m.get("stats", {}))
	if m.has("reach"):
		e["reach_add"] = float(m["reach"])
	if m.has("raise"):
		e["raise"] = float(m["raise"])


## The entries of `by_cell` standing beside `cell`.
static func _beside(by_cell: Dictionary, cell: Vector2i) -> Array:
	var out: Array = []
	for d: Vector2i in PlacementData.BESIDE:
		if by_cell.has(cell + d):
			out.append(by_cell[cell + d])
	return out


## True when neighbour entry `o` is one that row `row` counts (its "who").
static func _counts(row: Dictionary, o: Dictionary) -> bool:
	var who: Dictionary = row.get("who", {})
	for k: String in who:
		if String(UnitData.UNITS[o["kind"]].get(k, "")) != String(who[k]):
			return false
	return true


## How many times row `row`'s "self" applies with the entries `near` beside it.
static func _count(row: Dictionary, near: Array) -> int:
	if bool(row.get("alone", false)):
		return 1 if near.is_empty() else 0
	return mini(int(row.get("max", 0)), near.filter(func(o: Dictionary) -> bool: return _counts(row, o)).size())


## Adds `stats` (STAT_AURAS keys and "ward") to entry `e`.
static func _add(e: Dictionary, stats: Dictionary) -> void:
	for k: String in stats:
		if k == "ward":
			e["ward_start"] = float(e.get("ward_start", 0.0)) + float(stats[k])
		else:
			LoadoutModifiers.add_stat(e, k, float(stats[k]))


## Who affects whom on `board` (entries with "kind" and "cell"): {cell: {cell beside it:
## [helps (bool), hurts (bool)]}}, both ways round. A class that wants to be alone is hurt by anyone beside it.
static func links(board: Array) -> Dictionary:
	var out := {}
	if not enabled:
		return out
	var by_cell := {}  # Cell -> entry.
	for e: Dictionary in board:
		by_cell[e["cell"]] = e
	for e: Dictionary in board:
		var row: Dictionary = PlacementData.NEIGHBOURS.get(e["kind"], {})
		if row.is_empty():
			continue
		for o: Dictionary in _beside(by_cell, e["cell"]):
			var alone := bool(row.get("alone", false))
			var give: Array = (row.get("give", {}) as Dictionary).values()
			var good := (not alone and row.has("self") and _counts(row, o)) or give.any(func(v: float) -> bool: return v > 0.0)
			var bad := alone or give.any(func(v: float) -> bool: return v < 0.0)
			for pair: Array in [[e["cell"], o["cell"]], [o["cell"], e["cell"]]]:
				var row_out: Dictionary = out.get_or_add(pair[0], {})
				var was: Array = row_out.get(pair[1], [false, false])
				if good or bad:
					row_out[pair[1]] = [bool(was[0]) or good, bool(was[1]) or bad]
	return out


## `s`'s fighting units as the light entries links() reads; `uid` >= 0: with that unit moved
## to `cell` (whoever stands there takes its old place, or leaves for the bench).
static func entries(s: RunState, uid: int = -1, cell: Vector2i = Vector2i(-1, -1)) -> Array:
	var out: Array = []
	var mover := s.unit(uid) if uid >= 0 else {}
	for u: Dictionary in s.fielded_units():
		if int(u["uid"]) == uid:
			continue
		var at := RunState.cell_of(u)
		if at == cell and not mover.is_empty():
			if int(mover["slot"]) >= 0:
				continue
			at = RunState.cell_of(mover)
		out.append({"kind": String(u["kind"]), "cell": at})
	if not mover.is_empty():
		out.append({"kind": String(mover["kind"]), "cell": cell})
	return out


## What unit `uid` of `s` would meet on `cell`: [someone helps (bool), someone hurts (bool)].
static func links_at(s: RunState, uid: int, cell: Vector2i) -> Array:
	var out := [false, false]
	for l: Array in (links(entries(s, uid, cell)).get(cell, {}) as Dictionary).values():
		out = [bool(out[0]) or bool(l[0]), bool(out[1]) or bool(l[1])]
	return out
