## SpatialHash: uniform-grid spatial index for "who is near this point"
## queries (copied from Necropathy's scripts/core/spatial_hash.gd; GDD §12.1).
## The only change: items are BattleUnits (plain sim objects with `pos`), not
## Node2Ds, so the battle sim runs with no nodes at all.
##
## Usage pattern: BattleSim clears and re-inserts every living unit once per
## tick (cheap: O(n) dictionary appends), then any system runs radius queries
## in O(cells touched + items in them). Query results come back in insertion
## order, which is the sim's fixed unit order, so they are deterministic.
## Bucket arrays are reused between ticks (cleared, not reallocated).
class_name SpatialHash
extends RefCounted

## Width/height of one grid cell in px. Should be ~2x the typical query radius.
var cell_size: float = 64.0
## 1 / cell_size, cached to turn divisions into multiplications.
var _inv_cell: float = 1.0 / 64.0
## Vector2i cell coordinate -> Array of items in that cell.
var _cells: Dictionary = {}
## Number of items inserted since the last clear (debug / stats).
var count: int = 0


func _init(p_cell_size: float = 64.0) -> void:
	cell_size = p_cell_size
	_inv_cell = 1.0 / p_cell_size


## Empties every bucket (keeps the arrays for reuse).
func clear() -> void:
	for bucket: Array in _cells.values():
		bucket.clear()
	count = 0


## Adds `item` at world position `pos`.
func insert(item: BattleUnit, pos: Vector2) -> void:
	var key := Vector2i(floori(pos.x * _inv_cell), floori(pos.y * _inv_cell))  # Cell of the item.
	var bucket: Variant = _cells.get(key)  # Its bucket, or null.
	if bucket == null:
		_cells[key] = [item]
	else:
		(bucket as Array).append(item)
	count += 1


## Fills `out` (cleared first) with every item whose `pos` lies within
## `radius` of `center`. The caller owns `out` so it can be reused. Cells are
## scanned row by row, so the order only depends on positions (deterministic).
func query(center: Vector2, radius: float, out: Array) -> void:
	out.clear()
	var min_x := floori((center.x - radius) * _inv_cell)  # Cell span scanned.
	var max_x := floori((center.x + radius) * _inv_cell)
	var min_y := floori((center.y - radius) * _inv_cell)
	var max_y := floori((center.y + radius) * _inv_cell)
	var r2 := radius * radius  # Squared radius.
	for cy in range(min_y, max_y + 1):
		for cx in range(min_x, max_x + 1):
			var bucket: Variant = _cells.get(Vector2i(cx, cy))  # Items in this cell.
			if bucket == null:
				continue
			for item: BattleUnit in bucket:
				if item.pos.distance_squared_to(center) <= r2:
					out.append(item)
