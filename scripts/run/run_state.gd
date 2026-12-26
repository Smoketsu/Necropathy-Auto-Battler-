## RunState: one run's whole state as plain data (GDD §2, §3.3, §6), no
## nodes. Everything is ints, floats (Bone amounts, DECISIONS O1), strings, Arrays
## and Dictionaries, so to_dict() / from_dict() round-trip through JSON for the
## save system (Godot writes a whole float as its exact decimal integer, so a
## Bone value round-trips exactly at any size and small ones read like ints).
## A run is endless (DECISIONS Z1): every fight, won or lost, moves on to the
## next wave; a loss costs lives and the run ends at 0 (Prestige.end_run()).
## The board / bench moves, lives and Necromancer Levels live here; buying and
## selling in Shop, merging in Merge, fighting in Descent.
##
## A unit is a Dictionary:
##   uid   — int, unique in this run (never reused).
##   kind  — UnitData.UNITS id.
##   stars — 1..ShopData.STAR_MAX.
##   paid  — Bone paid for every copy merged into it (the sell refund base; float, whole, >= 0).
##   cell  — [col, row] on the board (row 0 = front), or [] when on the bench.
##   slot  — bench slot 0..BENCH_SLOTS-1, or -1 when on the board.
##   evo   — EvolutionData id once evolved ("" = not evolved; kind stays the base class).
##   sigils — SigilData ids it holds (at most Sigils.slots(u)).
class_name RunState
extends RefCounted

## Run seed (deterministic stream of every fight, formation and shop roll).
var run_seed: int = 1
## Wave the next fight plays (>= 1; always the wave after the last one fought).
var wave: int = 1
## Highest wave won in this run (start_wave - 1 before the first win).
var best_wave: int = 0
## First wave of this run (1 = from Act I; the first wave of the start act otherwise; DECISIONS Z6).
var start_wave: int = 1
## Lives left (0 = the run is over; DECISIONS Z1). Range 0..max_lives().
var lives: int = ShopData.START_LIVES
## The best wave ever when this run began (MetaState.best_wave_ever; 0 without a meta): the results card's "New record".
var record_before: int = 0
## True once the run has ended (lives out or abandoned) and paid its Soul Ash (Prestige.end_run()).
var over: bool = false
## The ended run's results card (Prestige.end_run(); {} while it runs): wave (best won), start, rounds,
## bosses (first clears this run), ash (Soul Ash paid), best_before (best wave ever before it), abandoned (bool).
var result: Dictionary = {}
## Run currency (Bone; a float holding a whole number, 0..EconomyData.NUM_CAP; DECISIONS O1).
var bone: float = ShopData.START_BONE
## Necromancer Level 1..ShopData.NECRO_LEVEL_MAX (Army Cap = level + CAP_BONUS).
var necro_level: int = 1
## Owned units (rows documented in the header), in uid order.
var units: Array = []
## Next uid to hand out (>= 1).
var next_uid: int = 1
## Current shop offers: ShopData.OFFERS class ids, "" = bought / empty.
var offers: Array = []
## True while the offers are locked (kept through waves until unlocked; DECISIONS R6).
var locked: bool = false
## Free rerolls in hand (one per boss first clear, the start-act kit's; GDD §6.3).
var free_rolls: int = 0
## Shop rolls made so far (each roll's RNG is seeded from run_seed and this count).
var rolls: int = 0
## March On: the view auto-starts the next fight after the pause (off by default: a round waits for Fight; DECISIONS Z2).
var march_on: bool = false
## Boss waves beaten in this run (a first clear gives a free reroll and its sigil).
var bosses_cleared: Array = []
## Fights played in this run (= rounds).
var fights: int = 0
## Fights won / lost.
var wins: int = 0
var losses: int = 0  # Fights lost (a Dawn timeout counts).
## Bone earned from fights (lifetime of the run; float, 0..EconomyData.NUM_CAP).
var bone_earned: float = 0.0
## Bone spent (shop, rerolls, levels; sells are not netted out; float, 0..EconomyData.NUM_CAP).
var bone_spent: float = 0.0
## Fights in a row won (> 0) or lost (< 0); 0 before the first (Economy.next_streak()).
var streak: int = 0
## Boons owned, in the order picked (BoonData ids; Boons).
var boons: Array = []
## Boon picks waiting (>= 0) and the ids on offer for the first of them ([] = none waiting).
var boon_picks: int = 0
var boon_offer: Array = []  # See boon_picks.
## Path taken for the next fight ("" = not chosen or none offered, "normal", "cursed"; Paths).
var path: String = ""
## The vows kept for top kinship tiers: {kinship id: vow id (SynergyData.KINSHIPS "vows")}. Kept while
## the tier is lost, changed freely between fights (Vows; DECISIONS KV1-KV3).
var vows: Dictionary = {}
## Sigil inventory: SigilData ids not held by any unit (repeats allowed; GDD §8.2).
var sigils: Array = []
## The shop's sigil offer this roll (SigilData id, "" = none; Sigils.roll_offer()).
var sigil_offer: String = ""
## Miniboss waves already cleared in this run (one sigil each).
var minis_cleared: Array = []
## Sigils found this run (drops and purchases; for the summary).
var sigils_found: int = 0
## Sigils forged this run (Sigils.forge(); for the summary).
var sigils_forged: int = 0
## Evolutions made this run, "evo@fight" (fight = the next fight's number when it happened).
var evolved: Array = []
## The meta layer's modifiers (the one path for Ossuary / difficulty / Oath
## effects). Not saved with the run: SaveGame re-attaches it on load. Neutral by default.
var meta: MetaModifiers = MetaModifiers.new()


## A fresh run for run seed `p_seed` under meta modifiers `mm` (null =
## neutral), starting at act `start_act` (1 = Act I; Prestige.start_acts() says
## which may be picked), with its first (free) shop roll. A start past Act I
## arrives with the kit (DECISIONS Z6: Necromancer Level, Bone to draft with,
## free rerolls); Chosen Vanguard adds a 2-star unit, Deathlord's Seal a 1-star
## of every open tier-1 class.
static func new_run(p_seed: int, mm: MetaModifiers = null, start_act: int = 1) -> RunState:
	var s := RunState.new()
	s.run_seed = p_seed
	if mm != null:
		s.meta = mm
	s.record_before = s.meta.state.best_wave_ever if s.meta.state != null else 0
	var act := clampi(start_act, 1, CampaignData.ACTS.size())
	s.start_wave = (act - 1) * FormationData.WAVES_PER_STAGE * 3 + 1
	s.wave = s.start_wave
	s.best_wave = s.start_wave - 1
	s.lives = s.max_lives()
	if act > 1:
		s.necro_level = ShopData.KIT_NECRO_LEVEL
		s.bone = float(ShopData.KIT_BONE)
		s.free_rolls += ShopData.KIT_FREE_ROLLS
	if s.meta.vanguard():
		var k := MetaData.VANGUARD_KIND
		s.add_unit(k, 2, ShopData.MERGE_COPIES * Shop.price(s, k), 0)
	if s.meta.loadout.relic("tier1_start") > 0.0:  # Deathlord's Seal: a 1-star of every open tier-1 class.
		var ks: Array = UnitData.UNITS.keys()
		ks.sort()
		for k: String in ks:
			if Shop.tier_of(k) == 1 and Unlocks.open(s, k) and s.free_slot() >= 0:
				s.add_unit(k, 1, Shop.price(s, k), s.free_slot())
		Merge.resolve(s)
	Shop.roll(s)
	if act > 1:
		Boons.grant(s, BoonData.KIT_PICKS)
	return s


## Lives a run starts with and never rises above (ShopData.START_LIVES + Grave Wards + boons).
func max_lives() -> int:
	return ShopData.START_LIVES + meta.extra_lives() + Boons.run_value(self, "lives")


## The Bone the next fight will pay when `won` (Economy.round_pay() with the Bone in hand now):
## {"base", "win", "interest", "bonus", "streak", "total"}. Descent.finish() pays exactly this.
func income_preview(won: bool) -> Dictionary:
	return Economy.round_pay(fights + 1, won, wave, bone, meta.round_bonus() + Boons.run_value(self, "bone"), meta.loadout.bone_mult(),
			Economy.next_streak(streak, won), Boons.run_value(self, "interest"))


## Army Cap: board cost allowed (an evolved unit costs 2; Ossuary, relics, Grave Dominion add).
func army_cap() -> int:
	return necro_level + ShopData.CAP_BONUS + meta.army_cap_bonus() + meta.loadout.army_cap_bonus() + Sigils.cap_bonus(self) + Boons.run_value(self, "cap")


## Army Cap the board's units take (Evolutions.cap_cost() each).
func board_cost() -> int:
	var n := 0
	for u: Dictionary in board_units():
		n += Evolutions.cap_cost(u)
	return n


## Board units that fight: uid order while their cost fits the Army Cap (the
## rest sit out, e.g. after an evolution on a full board or losing a Grave Dominion).
func fielded_units() -> Array:
	var out: Array = []
	var used := 0
	for u: Dictionary in board_units():
		used += Evolutions.cap_cost(u)
		if used <= army_cap():
			out.append(u)
	return out


## Uids of board units sitting out this fight (see fielded_units()).
func sitting_out() -> Array:
	var f := fielded_units()
	var out: Array = []
	for u: Dictionary in board_units():
		if not f.has(u):
			out.append(int(u["uid"]))
	return out


## Act (1-based) of the next fight.
func act() -> int:
	return Economy.act_of_wave(wave)


## The unit with uid `uid`, or {} when there is none.
func unit(uid: int) -> Dictionary:
	for u: Dictionary in units:
		if int(u["uid"]) == uid:
			return u
	return {}


## Units on the board, in uid order.
func board_units() -> Array:
	return units.filter(func(u: Dictionary) -> bool: return int(u["slot"]) < 0)


## Units on the bench, in uid order.
func bench_units() -> Array:
	return units.filter(func(u: Dictionary) -> bool: return int(u["slot"]) >= 0)


## The unit on board cell `cell`, or {}.
func unit_at(cell: Vector2i) -> Dictionary:
	for u: Dictionary in units:
		if int(u["slot"]) < 0 and Vector2i(int(u["cell"][0]), int(u["cell"][1])) == cell:
			return u
	return {}


## The unit in bench slot `slot`, or {}.
func unit_in_slot(slot: int) -> Dictionary:
	for u: Dictionary in units:
		if int(u["slot"]) == slot:
			return u
	return {}


## The lowest free bench slot, or -1 when the bench is full.
func free_slot() -> int:
	for i in ShopData.BENCH_SLOTS:
		if unit_in_slot(i).is_empty():
			return i
	return -1


## Board cell of unit `u` (Vector2i; only meaningful when it is on the board).
static func cell_of(u: Dictionary) -> Vector2i:
	return Vector2i(int(u["cell"][0]), int(u["cell"][1]))


## Moves unit `uid` to board cell `cell`, swapping with a unit already there.
## Refused (false) for a bad uid / cell, or when it comes from the bench onto
## an empty cell and the board is at Army Cap.
func place(uid: int, cell: Vector2i) -> bool:
	var u := unit(uid)
	if u.is_empty() or cell.x < 0 or cell.y < 0 or cell.x >= BoardData.COLS or cell.y >= BoardData.ROWS:
		return false
	var other := unit_at(cell)  # Unit already on the target cell.
	if other == u:
		return true
	if not fits(uid, cell):
		return false
	if not other.is_empty():
		other["slot"] = u["slot"]
		other["cell"] = u["cell"]
	u["slot"] = -1
	u["cell"] = [cell.x, cell.y]
	return true


## True when moving unit `uid` onto `cell` keeps the board's cost within the
## Army Cap (a board unit moving or a swap that does not raise the cost always
## fits). The one cap test: place() and the main screen's move_reason() ask it.
func fits(uid: int, cell: Vector2i) -> bool:
	var u := unit(uid)
	if u.is_empty() or int(u["slot"]) < 0:
		return true
	var other := unit_at(cell)  # Unit swapped back to the bench.
	return board_cost() - (0 if other.is_empty() else Evolutions.cap_cost(other)) + Evolutions.cap_cost(u) <= army_cap()


## Moves unit `uid` to bench slot `slot` (-1 = the lowest free slot), swapping
## with a unit already there (a board unit swapped in takes the cell). False
## when the bench is full or the uid / slot is bad.
func to_bench(uid: int, slot: int = -1) -> bool:
	var u := unit(uid)
	if u.is_empty():
		return false
	if slot < 0:
		if int(u["slot"]) >= 0:
			return true
		slot = free_slot()
	if slot < 0 or slot >= ShopData.BENCH_SLOTS:
		return false
	var other := unit_in_slot(slot)  # Unit already in the slot.
	if other == u:
		return true
	if not other.is_empty():
		other["slot"] = u["slot"]
		other["cell"] = u["cell"]
	u["slot"] = slot
	u["cell"] = []
	return true


## Bone to raise the Necromancer Level, or -1 at the top.
func necro_level_cost() -> float:
	return Economy.necro_level_cost(necro_level)


## Buys one Necromancer Level (+1 Army Cap, better shop odds). False at the top or unaffordable.
func level_necro() -> bool:
	var c := necro_level_cost()  # Its price.
	if c < 0 or not spend(c):
		return false
	necro_level += 1
	return true


## Trait-independent stat preview of class `kind` at `stars` for the class
## panel: {"hp", "damage", "heal", "ward"} (row values x the star multiplier,
## before kinships / Bonds and the meta's factors).
func class_preview(kind: String, stars: int = 1) -> Dictionary:
	var row: Dictionary = UnitData.UNITS[kind]
	var out := {}
	for k: String in ["hp", "damage", "heal", "ward"]:
		out[k] = float(row.get(k, 0.0)) * ShopData.STAR_MULT[clampi(stars, 1, ShopData.STAR_MAX)]
	return out


## Takes `amount` Bone if there is enough (counted as spent). False otherwise.
## Costs and Bone are whole floats, so an exactly affordable cost passes `>=`.
func spend(amount: float) -> bool:
	if amount < 0.0 or bone < amount:
		return false
	bone -= amount
	bone_spent = Economy.cap(bone_spent + amount)
	return true


## Adds `amount` Bone (>= 0) to the hand, saturating at the one clamp
## (Economy.cap()); `earned` = counted in bone_earned (a fight's pay; a sell
## refund is not). The one way Bone comes in.
func gain(amount: float, earned: bool = true) -> void:
	bone = Economy.cap(bone + amount)
	if earned:
		bone_earned = Economy.cap(bone_earned + amount)


## Adds a new unit of `kind` at `stars` to bench slot `slot`; returns it.
func add_unit(kind: String, stars: int, paid: float, slot: int) -> Dictionary:
	var u := {"uid": next_uid, "kind": kind, "stars": stars, "paid": paid, "cell": [], "slot": slot, "evo": "", "sigils": []}
	next_uid += 1
	units.append(u)
	return u


## Copies of `kind` owned (a 2-star counts 3, a 3-star 9).
func copies_owned(kind: String) -> int:
	var n := 0
	for u: Dictionary in units:
		if String(u["kind"]) == kind:
			n += int(pow(ShopData.MERGE_COPIES, int(u["stars"]) - 1))
	return n


## The whole state as a JSON-safe Dictionary.
func to_dict() -> Dictionary:
	return {
		"run_seed": run_seed, "wave": wave, "best_wave": best_wave, "start_wave": start_wave, "lives": lives, "record_before": record_before,
		"over": over, "result": result.duplicate(), "bone": Economy.to_save(bone),
		"necro_level": necro_level, "units": _saved_units(), "next_uid": next_uid,
		"offers": offers.duplicate(), "locked": locked,
		"free_rolls": free_rolls, "rolls": rolls, "march_on": march_on,
		"bosses_cleared": bosses_cleared.duplicate(), "fights": fights, "wins": wins, "losses": losses,
		"bone_earned": Economy.to_save(bone_earned), "bone_spent": Economy.to_save(bone_spent),
		"sigils": sigils.duplicate(), "sigil_offer": sigil_offer, "minis_cleared": minis_cleared.duplicate(),
		"sigils_found": sigils_found, "sigils_forged": sigils_forged, "evolved": evolved.duplicate(),
		"streak": streak, "boons": boons.duplicate(), "boon_picks": boon_picks, "boon_offer": boon_offer.duplicate(), "path": path, "vows": vows.duplicate(),
	}


## A deep copy of the units with each "paid" as save data (Economy.to_save()).
func _saved_units() -> Array:
	var out := units.duplicate(true)
	for u: Dictionary in out:
		u["paid"] = Economy.to_save(float(u["paid"]))
	return out


## A state rebuilt from to_dict() output (also after a JSON round trip,
## which turns ints into floats: every number is converted back).
static func from_dict(d: Dictionary) -> RunState:
	var s := RunState.new()
	for k: String in ["run_seed", "wave", "best_wave", "necro_level", "next_uid", "free_rolls",
			"rolls", "fights", "wins", "losses", "start_wave", "lives"]:
		s.set(k, int(d[k]))
	s.over = bool(d["over"])
	s.record_before = int(d.get("record_before", 0))
	s.result = (d.get("result", {}) as Dictionary).duplicate(true)
	for k: String in ["bone", "bone_earned", "bone_spent"]:  # Bone amounts stay floats (DECISIONS O1).
		s.set(k, Economy.from_save(d[k]))
	s.locked = bool(d["locked"])
	s.march_on = bool(d["march_on"])
	for u: Dictionary in d["units"]:
		var cell: Array = u["cell"]  # [] or [col, row].
		s.units.append({"uid": int(u["uid"]), "kind": String(u["kind"]), "stars": int(u["stars"]),
				"paid": Economy.from_save(u["paid"]), "cell": [] if cell.is_empty() else [int(cell[0]), int(cell[1])],
				"slot": int(u["slot"]), "evo": String(u.get("evo", "")), "sigils": []})
		for x in u.get("sigils", []):
			(s.units[-1]["sigils"] as Array).append(String(x))
	for o in d["offers"]:
		s.offers.append(String(o))
	for b in d["bosses_cleared"]:
		s.bosses_cleared.append(int(b))
	for x in d.get("sigils", []):
		s.sigils.append(String(x))
	s.sigil_offer = String(d.get("sigil_offer", ""))
	for x in d.get("minis_cleared", []):
		s.minis_cleared.append(int(x))
	s.sigils_found = int(d.get("sigils_found", 0))
	s.sigils_forged = int(d.get("sigils_forged", 0))
	s.streak = int(d.get("streak", 0))  # Absent in a save from before the boons (DECISIONS K8).
	s.boon_picks = int(d.get("boon_picks", 0))
	s.path = String(d.get("path", ""))  # Absent in a save from before Cursed Ground (DECISIONS CG1).
	s.vows = (d.get("vows", {}) as Dictionary).duplicate()  # Absent in a save from before the vows (DECISIONS KV3).
	for x in d.get("boons", []):
		s.boons.append(String(x))
	for x in d.get("boon_offer", []):
		s.boon_offer.append(String(x))
	for x in d.get("evolved", []):
		s.evolved.append(String(x))
	return s


## Checksum of the whole state (determinism and save checks): the hash of its
## JSON text, where Godot writes a whole float as its exact decimal integer (so
## Bone below 2^53 hashes exactly as the old int did, and a huge value as its
## exact digits: stable on a repeat and across machines; DECISIONS O3).
func checksum() -> int:
	return JSON.stringify(to_dict(), "", true).hash()
