## Automation (GDD §9.3): the Phylactery-bought helpers that turn the game
## idle. Each is a flag in MetaState.automation (bought = present, value =
## switched on) plus its settings (auto_reserve, auto_reckon_wave, formation
## memory slots), kept through Lichdom. They act between fights at ONE hook,
## after_fight() (called by Descent.finish(), so the screen, FarmSkip and the
## bots all pass it), and only through the run-layer calls a player uses
## (Policy: Sigils.equip, Shop.buy, RunState.level_class; RunState.place):
##   auto_equip        Policy.equip_sigils()           (replaces auto-merge: merging is always automatic, DECISIONS L3)
##   auto_level        Policy.level_cheapest(reserve)
##   auto_shop         Policy.buy_board_copies(reserve)
##   formation_memory  restore(): the chosen saved board's cells for the units owned
##   auto_reckon       wants_reckon(s): the caller (screen, bot) Reckons; a
##                     Reckoning replaces the RunState, so it is never done here.
## Without automation (every save before Lichdom) after_fight() does nothing.
class_name Automation
extends RefCounted


## True when `m` owns automation `id` and has it switched on.
static func on(m: MetaState, id: String) -> bool:
	return m != null and bool(m.automation.get(id, false))


## True when `m` owns automation `id`.
static func owned(m: MetaState, id: String) -> bool:
	return m != null and m.automation.has(id)


## Buys automation `id` with Phylacteries in hand (switched on); "" or the reason.
static func buy(m: MetaState, id: String) -> String:
	if not LichdomData.AUTOMATION.has(id):
		return "Unknown"
	if m.automation.has(id):
		return "Owned"
	var c := int(LichdomData.AUTOMATION[id]["cost"])
	if m.phylacteries < c:
		return "Need %d Phylacteries" % c
	m.phylacteries -= c
	m.automation[id] = true
	return ""


## Switches owned automation `id` on or off; "" or the reason.
static func set_on(m: MetaState, id: String, value: bool) -> String:
	if not m.automation.has(id):
		return "Not owned"
	m.automation[id] = value
	return ""


## Sets the Bone reserve of auto-level / auto-shop (>= 0).
static func set_reserve(m: MetaState, bone: float) -> void:
	m.auto_reserve = maxf(0.0, bone)


## Sets Auto-Reckon's wave (0 = at the Soul Ash per hour peak).
static func set_reckon_wave(m: MetaState, wave: int) -> void:
	m.auto_reckon_wave = maxi(0, wave)


## Saves run `s`'s board into formation slot `slot` (needs formation memory); "" or the reason.
static func save_formation(m: MetaState, s: RunState, slot: int) -> String:
	if not owned(m, "formation_memory"):
		return "Not owned"
	if slot < 0 or slot >= LichdomData.FORMATION_SLOTS:
		return "No such slot"
	while m.formations.size() < LichdomData.FORMATION_SLOTS:
		m.formations.append([])
	var board: Array = []
	for u: Dictionary in s.board_units():
		var c := RunState.cell_of(u)
		board.append([String(u["kind"]), c.x, c.y])
	m.formations[slot] = board
	return ""


## Picks the formation slot restored after a reset (-1 = none); "" or the reason.
static func pick_formation(m: MetaState, slot: int) -> String:
	if not owned(m, "formation_memory"):
		return "Not owned"
	if slot >= m.formations.size() or (slot >= 0 and (m.formations[slot] as Array).is_empty()):
		return "Empty slot"
	m.formation_slot = maxi(slot, -1)
	return ""


## Places run `s`'s owned units on the chosen memory board's cells (each
## remembered [kind, col, row] takes the strongest owned unit of that kind not
## yet placed; RunState.place() refuses past Army Cap). Returns the units moved.
static func restore(s: RunState) -> int:
	var m := s.meta.state
	if not on(m, "formation_memory") or m.formation_slot < 0 or m.formation_slot >= m.formations.size():
		return 0
	var used: Dictionary = {}  # uids already given a cell.
	var moved := 0
	for e: Array in m.formations[m.formation_slot]:
		var cell := Vector2i(int(e[1]), int(e[2]))
		var pick: Dictionary = {}
		for u: Dictionary in s.units:
			if String(u["kind"]) == String(e[0]) and not used.has(int(u["uid"])) and (pick.is_empty() or Policy.score(s, u) > Policy.score(s, pick)):
				pick = u
		if pick.is_empty():
			continue
		used[int(pick["uid"])] = true
		if int(pick["slot"]) >= 0 or RunState.cell_of(pick) != cell:  # Bench units have no cell.
			if s.place(int(pick["uid"]), cell):
				moved += 1
	return moved


## The one hook, after each fight of `s` (Descent.finish()): tracks the
## descent for Auto-Reckon, then runs the switched-on helpers in order (equip,
## shop, level, formation). Returns the actions taken (["auto_level:3", ...]; [] = none).
static func after_fight(s: RunState, sim: BattleSim) -> Array:
	var m := s.meta.state
	var out: Array = []
	if m == null or m.automation.is_empty():
		return out
	if on(m, "auto_reckon"):
		_track(s, sim.tick + roundi(MetaData.WAVE_PAUSE_S * float(CombatData.TICK_RATE)))
	var n := 0
	if on(m, "auto_equip"):
		n = Policy.equip_sigils(s)
		if n > 0:
			out.append("auto_equip:%d" % n)
	if on(m, "auto_shop"):
		n = Policy.buy_board_copies(s, m.auto_reserve)
		if n > 0:
			out.append("auto_shop:%d" % n)
	if on(m, "auto_level"):
		n = Policy.level_cheapest(s, m.auto_reserve)
		if n > 0:
			out.append("auto_level:%d" % n)
	n = restore(s)
	if n > 0:
		out.append("formation_memory:%d" % n)
	return out


## Auto-Reckon's tracking of `s`'s descent: sim ticks (reset when the run seed
## changes, i.e. a new descent) and the best Soul Ash per sim hour seen.
static func _track(s: RunState, ticks: int) -> void:
	var m := s.meta.state
	if m.auto_track.is_empty() or int(m.auto_track["seed"]) != s.run_seed:
		m.auto_track = {"seed": s.run_seed, "ticks": 0, "peak": 0.0}
	m.auto_track["ticks"] = int(m.auto_track["ticks"]) + ticks
	m.auto_track["peak"] = maxf(float(m.auto_track["peak"]), _rate(s))


## Soul Ash per sim hour of `s`'s descent so far (Reckon now / hours tracked; 0 before any).
static func _rate(s: RunState) -> float:
	var m := s.meta.state
	if m.auto_track.is_empty() or int(m.auto_track["seed"]) != s.run_seed:
		return 0.0
	var h := float(m.auto_track["ticks"]) / float(CombatData.TICK_RATE) / 3600.0
	return float(Prestige.ash_for(s.best_wave, s.meta)) / h if h > 0.0 else 0.0


## True when Auto-Reckon wants run `s` Reckoned now: owned, on, the Reckoning
## open, and either the chosen wave reached or (wave 0) Soul Ash per sim hour
## down LichdomData.AUTO_RECKON_DROP from its peak after AUTO_RECKON_MIN_H.
## The caller Reckons (Prestige.reckon()).
static func wants_reckon(s: RunState) -> bool:
	var m := s.meta.state
	if not on(m, "auto_reckon") or not Prestige.can_reckon(s):
		return false
	if m.auto_reckon_wave > 0:
		return s.best_wave >= m.auto_reckon_wave
	if m.auto_track.is_empty() or int(m.auto_track["seed"]) != s.run_seed:
		return false
	var h := float(m.auto_track["ticks"]) / float(CombatData.TICK_RATE) / 3600.0
	return h >= LichdomData.AUTO_RECKON_MIN_H and _rate(s) < float(m.auto_track["peak"]) * (1.0 - LichdomData.AUTO_RECKON_DROP)


## The automation shop for the UI: one row per AUTOMATION_ORDER id:
## {"id", "name", "desc", "cost", "owned": bool, "on": bool, "affordable": bool}.
static func shop_rows(m: MetaState) -> Array:
	var out: Array = []
	for id: String in LichdomData.AUTOMATION_ORDER:
		var row: Dictionary = LichdomData.AUTOMATION[id]
		out.append({"id": id, "name": row["name"], "desc": row["desc"], "cost": int(row["cost"]), "owned": owned(m, id),
				"on": on(m, id), "affordable": not owned(m, id) and m.phylacteries >= int(row["cost"])})
	return out
