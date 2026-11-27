## Ossuary: buying and refunding the Soul Ash upgrades of OssuaryData (GDD
## §9.2) on a MetaState. Prices grow per level (cost x cost_growth^level,
## rounded up); refund_all() returns every Soul Ash spent (recomputed from the
## levels, so nothing extra is stored). Rows marked "built": false are listed
## by the data but never offered or bought. Effects reach a run only through
## MetaModifiers.
class_name Ossuary
extends RefCounted


## Built row ids of tree `tree`, in screen order.
static func rows(tree: String) -> Array[String]:
	var out: Array[String] = []
	for id: String in OssuaryData.ROWS:
		if String(OssuaryData.ROWS[id]["tree"]) == tree and bool(OssuaryData.ROWS[id]["built"]):
			out.append(id)
	return out


## Soul Ash price of level `level` (>= 1) of row `id`.
static func price(id: String, level: int) -> int:
	var row: Dictionary = OssuaryData.ROWS[id]
	return ceili(float(row["cost"]) * pow(float(row["cost_growth"]), float(level - 1)) - 0.000001)


## Soul Ash for `m`'s next level of `id`, or -1 at the top / not built.
static func cost(m: MetaState, id: String) -> int:
	var row: Dictionary = OssuaryData.ROWS[id]
	if not bool(row["built"]) or m.level(id) >= int(row["max_level"]):
		return -1
	return price(id, m.level(id) + 1)


## Buys one level of `id`. False at the top, not built, or unaffordable.
static func buy(m: MetaState, id: String) -> bool:
	var c := cost(m, id)
	if c < 0 or m.soul_ash < c:
		return false
	m.soul_ash -= c
	m.ossuary[id] = m.level(id) + 1
	return true


## Soul Ash spent on `m`'s current levels.
static func spent(m: MetaState) -> int:
	var t := 0
	for id: String in m.ossuary:
		for l in range(1, m.level(id) + 1):
			t += price(id, l)
	return t


## Refunds every level (and drops the Oath tier to 0); returns the Soul Ash given back.
static func refund_all(m: MetaState) -> int:
	var back := spent(m)
	m.soul_ash += back
	m.ossuary.clear()
	m.oath = 0
	return back


## Sets the Oath tier for the next descents (0..the Profane Oath level). False when out of range.
static func set_oath(m: MetaState, tier: int) -> bool:
	if tier < 0 or tier > m.level("profane_oath"):
		return false
	m.oath = tier
	return true


## Sets the difficulty for the next descents. False for an unknown id.
static func set_difficulty(m: MetaState, id: String) -> bool:
	if not MetaData.DIFFICULTIES.has(id):
		return false
	m.difficulty = id
	return true
