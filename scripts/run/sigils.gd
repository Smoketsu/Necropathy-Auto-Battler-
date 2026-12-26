## Sigils: the items units hold (GDD §8.2; SigilData). A RunState keeps an
## inventory (`s.sigils`, sigil ids) and every unit its held ones
## (`u["sigils"]`, at most slots(u): 1, 3-star units 2). Equipping checks the
## evolutions (Evolutions.check_all()); a unit that leaves (sold, merged away,
## consumed by an evolution) gives its sigils back to the inventory. Stat
## effects reach the sim only as board-entry keys (entry_mods(), composed in
## Descent.sim_board()). Sources: after_win() (each boss wave's first clear in
## the run, minibosses on the run's own seeded stream) and the shop's
## sigil offer (roll_offer() / buy_offer()). Sigils are lost on a
## run's end except the one pinned by the Reliquary (pin(), carry()).
## Forging (forge(), DECISIONS SF1-SF6): two basic sigils become one, whose id
## is "a+b" (their ids in SigilData.ORDER), so saves, drops and pins carry it
## like any other. It gives both stats plus both keywords, and still triggers
## the evolution of either ingredient (which gives the other one back).
## row() / parts() read any sigil id; nothing else splits one.
## Deterministic: every pick has its own RNG seeded from (run seed, wave or roll).
class_name Sigils
extends RefCounted


## Forged id -> its row() (built once).
static var _rows: Dictionary = {}


## The basic sigil ids in sigil `id`: itself, or a forged one's two.
static func parts(id: String) -> PackedStringArray:
	return id.split("+")


## The row of any sigil id: its SigilData.SIGILS row, or a forged one's
## {"name", "icon", "desc" (both ingredients' effects)}; {} when unknown.
static func row(id: String) -> Dictionary:
	if SigilData.SIGILS.has(id):
		return SigilData.SIGILS[id]
	if not _rows.has(id):
		var p := parts(id)
		if p.size() != 2 or not SigilData.SIGILS.has(p[0]) or not SigilData.SIGILS.has(p[1]):
			return {}
		var k: Array = [SigilData.SIGILS[p[0]]["keyword"], SigilData.SIGILS[p[1]]["keyword"]]  # Its keywords, in KEYWORDS order.
		var order: Array = SigilData.KEYWORDS.keys()
		k.sort_custom(func(a: String, b: String) -> bool: return order.find(a) < order.find(b))
		var r: Dictionary = (SigilData.FORGED["%s+%s" % k] as Dictionary).duplicate()
		r["desc"] = "%s, %s" % [SigilData.SIGILS[p[0]]["desc"], SigilData.SIGILS[p[1]]["desc"]]
		_rows[id] = r
	return _rows[id]


## Keyword levels of the sigils `ids`: {KEYWORDS id: level}. Only forged ones count.
static func keywords(ids: Array) -> Dictionary:
	var out := {}
	for id: String in ids:
		var p := parts(id)
		if p.size() == 2:
			for b in p:
				var k := String(SigilData.SIGILS[b]["keyword"])
				out[k] = int(out.get(k, 0)) + 1
	return out


## The shown line of keyword `k` at level `n`: "Bleed: blows bleed for 20% of their damage".
static func keyword_line(k: String, n: int) -> String:
	var r: Dictionary = SigilData.KEYWORDS[k]
	return "%s: %s" % [r["name"], String(r["desc"]) % roundi(minf(float(r["per"]) * float(n), 1.0) * float(r["full"]))]


## The id forged from basic sigils `a` and `b` in either order ("" when one is not basic).
static func forged_id(a: String, b: String) -> String:
	var i := SigilData.ORDER.find(a)
	var j := SigilData.ORDER.find(b)
	if i < 0 or j < 0:
		return ""
	return "%s+%s" % ([a, b] if i <= j else [b, a])


## The held sigil of unit `u` that inventory sigil `id` would be forged with: its first basic one ("" = none).
static func forge_with(u: Dictionary, id: String) -> String:
	for h: String in u.get("sigils", []):
		if forged_id(h, id) != "":
			return h
	return ""


## Forges inventory sigil `id` into held sigil `with` of unit `uid`, then
## evolves what may evolve. Permanent. "" or the refusal reason.
static func forge(s: RunState, uid: int, id: String, with: String) -> String:
	var u := s.unit(uid)
	if u.is_empty():
		return "No unit"
	if not s.sigils.has(id) or not (u["sigils"] as Array).has(with):
		return "Not held"
	var made := forged_id(id, with)
	if made == "":
		return "Already forged"
	s.sigils.erase(id)
	u["sigils"][(u["sigils"] as Array).find(with)] = made
	s.sigils_forged += 1
	Evolutions.check_all(s)
	return ""


## Sigil slots of unit `u` (by stars).
static func slots(u: Dictionary) -> int:
	return SigilData.SLOTS[clampi(int(u["stars"]), 1, SigilData.SLOTS.size() - 1)]


## Equips inventory sigil `id` on unit `uid`, then evolves what may evolve.
## Returns "" or the refusal reason.
static func equip(s: RunState, uid: int, id: String) -> String:
	var u := s.unit(uid)
	if u.is_empty():
		return "No unit"
	if not s.sigils.has(id):
		return "Not in the inventory"
	if (u["sigils"] as Array).size() >= slots(u):
		return "Slots full"
	s.sigils.erase(id)
	(u["sigils"] as Array).append(id)
	Evolutions.check_all(s)
	return ""


## Takes sigil `id` off unit `uid` back into the inventory. "" or the reason.
static func unequip(s: RunState, uid: int, id: String) -> String:
	var u := s.unit(uid)
	if u.is_empty() or not (u["sigils"] as Array).has(id):
		return "Not held"
	(u["sigils"] as Array).erase(id)
	s.sigils.append(id)
	return ""


## Unit `u` is leaving the run: its sigils go back to the inventory.
static func release(s: RunState, u: Dictionary) -> void:
	for id in u.get("sigils", []):
		s.sigils.append(String(id))
	u["sigils"] = []


## Adds sigil `id` to the inventory (a drop or a purchase).
static func grant(s: RunState, id: String) -> void:
	if not row(id).is_empty():
		s.sigils.append(id)
		s.sigils_found += 1


## The board-entry keys of unit `u`'s held sigils (see BattleSim._init()):
## {"hp_mult", "dmg_mult", "rite_gain", "armour_add", "rate_mult", "speed_mult",
## "crit_add", "area_guard", and with a forged sigil "keywords", "ward_start"}
## ({} when it holds none).
static func entry_mods(u: Dictionary) -> Dictionary:
	if (u.get("sigils", []) as Array).is_empty():
		return {}
	var t := {"hp": 0.0, "damage": 0.0, "rite": 0.0, "armour": 0.0, "rate": 1.0, "speed": 0.0, "crit": 0.0, "area": 0.0}
	var basics := "+".join(PackedStringArray(u["sigils"]))  # Every ingredient, joined like a forged id.
	for id: String in parts(basics):
		var st: Dictionary = SigilData.SIGILS[id]["stats"]
		for k: String in st:
			if k == "rate":
				t["rate"] = float(t["rate"]) * float(st[k])
			elif t.has(k):
				t[k] = float(t[k]) + float(st[k])
	var out := {"hp_mult": 1.0 + float(t["hp"]), "dmg_mult": 1.0 + float(t["damage"]), "rite_gain": 1.0 + float(t["rite"]),
			"armour_add": float(t["armour"]), "rate_mult": float(t["rate"]), "speed_mult": 1.0 + float(t["speed"]),
			"crit_add": float(t["crit"]), "area_guard": minf(float(t["area"]), 0.9)}
	var kw := keywords(u["sigils"])  # Forged keywords {id: level}.
	if not kw.is_empty():
		out["keywords"] = kw
		if kw.has("barrier"):
			out["ward_start"] = float(SigilData.KEYWORDS["barrier"]["per"]) * float(kw["barrier"])
	return out


## Army Cap from sigils held by any owned unit (Grave Dominion).
static func cap_bonus(s: RunState) -> int:
	var n := 0
	for u: Dictionary in s.units:
		for id in u.get("sigils", []):
			for b in parts(String(id)):
				n += int(SigilData.SIGILS[b]["stats"].get("cap", 0))
	return n


## A seeded pick from SigilData.ORDER for (run seed, wave `w`, salt `salt`).
static func _pick(s: RunState, w: int, salt: String) -> String:
	var rng := RandomNumberGenerator.new()
	rng.seed = [s.run_seed, w, "sigil", salt].hash()
	return SigilData.ORDER[rng.randi_range(0, SigilData.ORDER.size() - 1)]


## The sigil of boss wave `w`'s first clear: the boss row's "sigil" key, else
## SigilData.BOSS_SIGILS, on that boss kind's first clear in the run; a
## seeded pick for a later clear of the same kind (laps) or a boss with neither.
static func boss_sigil(s: RunState, w: int) -> String:
	var boss := String(Campaign.stage(w).get("boss", ""))
	var fixed := String(EnemyData.KINDS[boss].get("sigil", SigilData.BOSS_SIGILS.get(boss, ""))) if EnemyData.KINDS.has(boss) else ""
	var first := true  # This boss kind's first clear in the run.
	for b: int in s.bosses_cleared:
		if b != w and String(Campaign.stage(b).get("boss", "")) == boss:
			first = false
	return fixed if fixed != "" and first and SigilData.SIGILS.has(fixed) else _pick(s, w, "boss")


## Sigil drops after a won fight of wave `w` (Descent.finish(), after the
## boss bookkeeping): a boss wave's first clear gives its sigil (+ Grave
## Lantern's extras); a miniboss wave's first clear in the run drops one
## with SigilData.MINIBOSS_CHANCE. Returns the sigil ids granted.
static func after_win(s: RunState, w: int, first_boss: bool) -> Array:
	var got: Array = []
	if first_boss:
		got.append(boss_sigil(s, w))
		for i in roundi(s.meta.loadout.relic("boss_sigils")):
			got.append(_pick(s, w, "lantern%d" % i))
	elif Campaign.wave_kind(w) == "miniboss" and not s.minis_cleared.has(w):
		s.minis_cleared.append(w)
		var rng := RandomNumberGenerator.new()
		rng.seed = [s.run_seed, w, "sigil", "mini"].hash()
		if rng.randf() < SigilData.MINIBOSS_CHANCE:
			got.append(_pick(s, w, "minidrop"))
	for id: String in got:
		grant(s, id)
	return got


## Bone price of the shop's sigil offer (3 tier-5 copies; `_s` kept for the callers).
static func offer_price(_s: RunState) -> float:
	return ceilf(float(ShopData.TIER_COST[5]) * SigilData.SHOP_PRICE_TIERS)


## Sets the shop's sigil offer for this roll (Shop.roll(); "" before act SHOP_FROM_ACT,
## and only every N-th roll with Grave Lantern). Its own seeded RNG.
static func roll_offer(s: RunState) -> void:
	s.sigil_offer = ""
	if s.act() < SigilData.SHOP_FROM_ACT:
		return
	var every := maxi(1, roundi(s.meta.loadout.relic("shop_sigil_every")))
	if s.rolls % every != 0:
		return
	s.sigil_offer = _pick(s, s.rolls, "shop")


## Buys the shop's sigil offer into the inventory. "" or the refusal reason.
static func buy_offer(s: RunState) -> String:
	if s.sigil_offer == "":
		return "No sigil offered"
	if not s.spend(offer_price(s)):
		return "Not enough Bone"
	grant(s, s.sigil_offer)
	s.sigil_offer = ""
	return ""


## Every sigil id the run holds (inventory and on units), with repeats.
static func all_held(s: RunState) -> Array:
	var out: Array = s.sigils.duplicate()
	for u: Dictionary in s.units:
		out.append_array(u.get("sigils", []))
	return out


## Pins sigil `id` into the next run (needs the Reliquary and a
## sigil the run holds; "" unpins). "" or the refusal reason.
static func pin(s: RunState, id: String) -> String:
	var m := s.meta.state
	if m == null or not s.meta.reliquary():
		return "Needs the Reliquary"
	if id != "" and not all_held(s).has(id):
		return "Not held"
	m.pinned_sigil = id
	return ""


## Carries the pinned sigil from the ended run `old` into the next run `n` (Prestige.next_run()).
static func carry(old: RunState, n: RunState) -> void:
	var m := old.meta.state
	if m != null and old.meta.reliquary() and m.pinned_sigil != "" and all_held(old).has(m.pinned_sigil):
		n.sigils.append(m.pinned_sigil)
