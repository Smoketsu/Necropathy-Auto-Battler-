## Merge: three copies of the same class and star become one unit of the
## next star (GDD §3.3; x1.8 at 2 stars, x3.2 at 3, ShopData.STAR_MULT).
## Merges chain (a third 2-star made by a merge merges again). The survivor
## is the copy on the board when there is one (lowest uid), so its cell is
## kept; otherwise the lowest-uid bench copy. It pays the sum of what the
## three cost (the sell refund base). Deterministic: classes in sorted order,
## copies in uid order.
class_name Merge
extends RefCounted


## Merges everything that can merge in `s`; returns the uids that gained a star (in merge order).
static func resolve(s: RunState) -> Array:
	var out: Array = []
	var changed := true  # Another pass may chain.
	while changed:
		changed = false
		for stars in range(1, ShopData.STAR_MAX):
			var groups: Dictionary = {}  # Class -> its copies at this star, uid order.
			for u: Dictionary in s.units:
				if int(u["stars"]) == stars:
					if not groups.has(u["kind"]):
						groups[u["kind"]] = []
					groups[u["kind"]].append(u)
			var kinds: Array = groups.keys()
			kinds.sort()
			for k: String in kinds:
				var g: Array = groups[k]
				if g.size() < ShopData.MERGE_COPIES:
					continue
				var three := _pick_three(g)
				var keep: Dictionary = three[0]
				for i in range(1, three.size()):
					keep["paid"] = Economy.cap(float(keep["paid"]) + float(three[i]["paid"]))
					Sigils.release(s, three[i])  # Its sigils back to the inventory.
					s.units.erase(three[i])
				keep["stars"] = stars + 1
				_on_star_up(s, keep)
				out.append(int(keep["uid"]))
				changed = true
			if changed:
				break
	return out


## The three copies to merge from `g` (uid order): the survivor first (a
## board copy when any), then the next ones, board copies before bench ones.
static func _pick_three(g: Array) -> Array:
	var board := g.filter(func(u: Dictionary) -> bool: return int(u["slot"]) < 0)  # Copies on the board.
	var bench := g.filter(func(u: Dictionary) -> bool: return int(u["slot"]) >= 0)  # Copies on the bench.
	var order: Array = board + bench
	return order.slice(0, ShopData.MERGE_COPIES)


## Hook: unit `u` just reached a new star: evolution (GDD §3.3: a 3-star
## holding its paired sigil, Evolutions.check_all()).
static func _on_star_up(s: RunState, _u: Dictionary) -> void:
	Evolutions.check_all(s)
