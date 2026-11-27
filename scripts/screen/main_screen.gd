## MainScreen: the game's one screen (GDD §10): owns a RunState and drives it
## only through the run layer API (Shop, RunState, Merge, Descent, Economy:
## every price, odd, cap, merge and payout comes from there). Layout from
## ScreenData; panels (scripts/screen/) each have build(screen) and refresh()
## and are listed in `panels`, refreshed after every change.
##
## Flow: between fights the board shows the NEXT fight unstepped (both
## formations) and units can be moved; Fight (or March On's 2 s pause) starts
## the wave, the board locks (the shop, bench and levels keep working; board
## changes wait for the next wave), the battle view steps the sim, and when it
## is done Descent.finish() applies it, the result shows as a banner inside
## the top bar, `fight_applied` is emitted (the save hook) and the pause
## begins again. A fresh run's first wave waits for Fight. Pause freezes the
## fight and the pause timer, never the shop.
##
## Every player action is an act_*() method returning "" (done) or the short
## reason it was refused (also shown in the top bar with the "denied" sound),
## so mouse, touch, keys, pad, the screen bot and the screen check share one
## path. Flags: --screen-bot (RunBot plays the visible screen),
## --screen-speed=0..2, --seed=N; under --autotest, --screen-check[=N] runs the
## headless screen check (scripted actions, then N bot fights whose result
## must equal RunBot's; MainScreen.check_run()).
class_name MainScreen
extends Control

## Emitted after every applied fight with the state to save (the save hook:
## the Shell connects here and writes the save; nothing is written by the screen itself).
signal fight_applied(state: RunState)
## Emitted by act_menu() / act_ossuary() / act_reckon(): the Shell opens the
## title / pause menu, the Ossuary, or the Reckon confirm dialog.
signal menu_requested
## See menu_requested.
signal ossuary_requested
## See menu_requested.
signal reckon_requested

## The descent on screen (null until start()).
var s: RunState = null
## Uid of the selected unit (tap then tap), -1 = none.
var selected: int = -1
## Uid of the unit being dragged, -1 = none.
var dragging: int = -1
## True while paused (fight and pause timer frozen; shop works).
var paused: bool = false
## Index into speeds() (BattleVfxData.WATCH_SPEEDS, plus 8x once Grim Haste is bought).
var speed_index: int = 0
## True when Push was pressed during a fight (applied after it).
var push_queued: bool = false
## True under --screen-check (headless, turbo, no waits).
var check: bool = false
## True when RunBot plays each turn before a fight (--screen-bot, the check).
var bot: bool = false
## True to fast-forward like the check (turbo fights, no waits) on a visible screen (the demo's "fast").
var fast: bool = false
## > 0: fast-forward stops before the first fight of this wave or later (the demo's "fast_to").
var fast_stop: int = 0
## True once the first fight was started (March On only runs after that).
var started: bool = false
## Panels refreshed after every change.
var panels: Array[Control] = []
## The panels (see their scripts).
var top: TopBar = null
## See top.
var kin: KinRail = null
## See top.
var boss: BossRail = null
## See top.
var board: BoardPanel = null
## See top.
var shop: ShopPanel = null
## See top.
var classes: ClassPanel = null
## See top.
var detail: DetailCard = null
## The phone's thumb column (null off a phone; hidden when the spare width is too small).
var rail: TouchRail = null
## The fight being stepped (null between fights).
var _sim: BattleSim = null
## The preview sim shown between fights (never stepped; released when replaced).
var _preview: BattleSim = null
## March On pause left (view s; < 0 = not counting).
var _countdown: float = -1.0
## Result hold left (view s): the finished fight stays on screen until it ends.
var _hold: float = 0.0
## Upgrades the bot bought since Farm mode began (RunBot.play's counter).
var _bot_ups: int = 0
## Sim checksum of every fight (the screen check compares them with RunBot's).
var _sums: PackedStringArray = PackedStringArray()
## Screen check: fights to play, fights played, checks run, failures.
var _check_target: int = ScreenData.CHECK_FIGHTS
## See _check_target.
var _check_played: int = 0
## See _check_target.
var _checks: int = 0
## See _check_target.
var _fails: PackedStringArray = PackedStringArray()
## Seconds the pad's sell button has been held (< 0 = not held).
var _sell_hold: float = -1.0
## Run seed from --seed (check / bot runs).
var _flag_seed: int = 1
## True while a menu covers the screen (Shell.set_menu): hotkeys off, the fight paused.
var menu_open: bool = false
## Whether the fight was paused before the menu opened (restored on close).
var _paused_before_menu: bool = false
## HOOK (sigils, Commanders): callables `func(uid: int) -> Array` whose lines are
## appended to an owned unit's detail card (a sigil equipped on it, a Commander
## aura). Empty until those systems register here; nothing else reads it.
var unit_card_hooks: Array[Callable] = []


## The seed of a launched run: --seed=N when given (bot / check runs), else the clock (a played run).
static func launch_seed() -> int:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--seed="):
			return int(a.get_slice("=", 1))
	return int(Time.get_unix_time_from_system()) & 0x7fffffff  # A played run only; each fight stays seeded per wave.


func _ready() -> void:
	theme = UiTheme.get_theme()
	size = ScreenData.LAYOUT
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add_actions()
	for a: String in OS.get_cmdline_user_args():
		if a == "--screen-check" or a.begins_with("--screen-check="):
			check = true
			if a.contains("="):
				_check_target = maxi(1, int(a.get_slice("=", 1)))
		elif a == "--screen-bot":
			bot = true
		elif a.begins_with("--screen-speed="):
			speed_index = clampi(int(a.get_slice("=", 1)), 0, BattleVfxData.WATCH_SPEEDS.size() - 1)
		elif a.begins_with("--seed="):
			_flag_seed = int(a.get_slice("=", 1))
		elif a.begins_with("--screen-demo="):
			var demo := ScreenDemo.new()
			demo.screen = self
			demo.script_id = a.get_slice("=", 1)
			add_child.call_deferred(demo)
	board = _place(BoardPanel.new(), ScreenData.CENTRE) as BoardPanel
	board.build(self)
	board.view.fight_done.connect(_on_fight_done)
	top = _place(TopBar.new(), ScreenData.TOP) as TopBar
	top.build(self)
	kin = _place(KinRail.new(), ScreenData.LEFT) as KinRail
	kin.build(self)
	boss = _place(BossRail.new(), ScreenData.RIGHT) as BossRail
	boss.build(self)
	shop = _place(ShopPanel.new(), Rect2(ScreenData.BENCH.position, Vector2(ScreenData.BENCH.size.x, ScreenData.SHOP.end.y - ScreenData.BENCH.position.y))) as ShopPanel
	shop.build(self)
	classes = _place(ClassPanel.new(), ScreenData.CLASSES) as ClassPanel
	classes.build(self)
	panels = [top, kin, boss, board, shop, classes]
	if TouchSupport.is_mobile():
		rail = TouchRail.new()
		rail.build(self)
		add_child(rail)
		panels.append(rail)
	get_viewport().size_changed.connect(_fit_layout)
	_fit_layout()
	detail = DetailCard.new()
	add_child(detail)
	if check:
		_run_check.call_deferred()


## Centres the fixed 1280 x 720 layout in the visible area (a phone or a wide
## window is wider than 16:9); on a phone the TouchRail takes the spare width
## on the right when it fits (it hides otherwise).
func _fit_layout() -> void:
	var vp := get_viewport_rect().size  # Visible layout area.
	var want := ScreenData.LAYOUT.x  # Width to centre.
	if rail != null:
		rail.visible = vp.x - ScreenData.LAYOUT.x >= ScreenData.TOUCH_RAIL_W + ScreenData.TOUCH_RAIL_GAP
		if rail.visible:
			want += ScreenData.TOUCH_RAIL_GAP + ScreenData.TOUCH_RAIL_W
			rail.position = Vector2(ScreenData.LAYOUT.x + ScreenData.TOUCH_RAIL_GAP, ScreenData.TOP.position.y)
			rail.size = Vector2(ScreenData.TOUCH_RAIL_W, ScreenData.SHOP.end.y - ScreenData.TOP.position.y)
	position = Vector2(floorf(maxf(0.0, vp.x - want) * 0.5), 0.0)


## Adds `c` at `r` (layout px) and returns it.
func _place(c: Control, r: Rect2) -> Control:
	c.position = r.position
	c.custom_minimum_size = r.size
	c.size = r.size
	add_child(c)
	return c


## Shows descent `state` (a fresh run, or a LOADED one: the save system hands
## its RunState here). Its first fight waits for Fight unless the bot plays.
func start(state: RunState) -> void:
	if _sim != null:
		_sim.release()
		_sim = null
	s = state
	selected = -1
	dragging = -1
	push_queued = false
	started = bot
	_hold = 0.0
	_countdown = 0.0 if bot else -1.0
	_changed()


## Global rect of a named control, for scripted input (ScreenDemo): "offer:N",
## "slot:N" (bench), "cell:C,R" (board), "class:N" (Nth class Level button),
## "reroll", "lock", "level", "fight", "speed", "march", "pause", "push",
## "menu", "reckon", "ossuary".
## Rect2() when unknown.
func target_rect(t: String) -> Rect2:
	var k := t.get_slice(":", 0)
	var arg := t.get_slice(":", 1)
	var c: Control = null
	match k:
		"offer":
			c = shop.offers[int(arg)]
		"slot":
			c = shop.slots[int(arg)]
		"cell":
			c = board.cells.get(Vector2i(int(arg.get_slice(",", 0)), int(arg.get_slice(",", 1))))
		"class":
			c = classes.level_button(int(arg))
		"reroll", "lock", "level":
			c = shop.get(k)
		"fight", "speed", "march", "pause", "push", "menu":
			c = top.get("_" + k)
		"reckon", "ossuary":
			c = boss.get(k + "_button")
	return c.get_global_rect() if c != null else Rect2()


## True between fights once the result hold is over (the next formation is shown).
func idle() -> bool:
	return not fighting() and _hold <= 0.0


## True while a fight is being stepped (the board is locked).
func fighting() -> bool:
	return _sim != null


## Refreshes every panel; rebuilds the preview when `rebuild` and between fights.
func _changed(rebuild: bool = true) -> void:
	if s == null:
		return
	if rebuild and not fighting() and _hold <= 0.0:
		_show_preview()
	for p: Control in panels:
		p.call("refresh")


## Shows the next fight, unstepped, on the board (both formations).
func _show_preview() -> void:
	if _preview != null:
		_preview.release()
	_preview = Descent.begin(s)
	board.view.show_sim(_preview)


func _exit_tree() -> void:
	for sim: BattleSim in [_sim, _preview]:
		if sim != null:
			sim.release()


func _process(delta: float) -> void:
	if s == null:
		return
	_tick_sell_hold(delta)
	var v := board.view
	speed_index = mini(speed_index, speeds().size() - 1)  # 8x can be switched off in Settings.
	v.speed = speeds()[speed_index]
	v.turbo = ScreenData.CHECK_TICKS_PER_FRAME if check or fast else 0
	v.running = fighting() and not paused
	if paused or fighting():
		return
	var dt := 1.0e6 if check or fast else delta * speeds()[speed_index]  # Pause time passed (view s).
	if _hold > 0.0:
		_hold -= dt
		if _hold <= 0.0:
			_changed()
	if _countdown >= 0.0:
		_countdown -= dt
		if _countdown < 0.0:
			_countdown = -1.0
			act_fight()


# =====================================================================================
# Actions (each returns "" when done, else the refusal reason)
# =====================================================================================

## Shows refusal `r` (top bar, "denied") and returns it.
func _refuse(r: String) -> String:
	top.refuse(r)
	Sfx.play("denied")
	return r


## Starts the next wave now.
func act_fight() -> String:
	if fighting():
		return ""
	started = true
	if bot:
		_bot_turn()
	if fast and fast_stop > 0 and s.wave >= fast_stop:
		fast = false
		fast_stop = 0
		board.view.turbo = 0  # This fight already plays at watch speed.
	if s.board_units().is_empty():
		_countdown = -1.0
		return _refuse(String(ScreenData.WORDS["empty_board"]))
	_countdown = -1.0
	_hold = 0.0
	top.clear_banners()  # Last wave's result lines must not stay up during this one.
	if _preview != null:
		_preview.release()
		_preview = null
	_sim = Descent.begin(s)
	_sim.record_events = true
	board.view.show_sim(_sim)
	board.view.running = not paused
	var kind := Campaign.wave_kind(s.wave)
	if kind == "boss" or kind == "miniboss":
		var lead := String(Campaign.stage(s.wave)[kind])
		top.banner(String(EnemyData.KINDS[lead]["name"]), ScreenData.CRIMSON)
		if kind == "boss":
			Sfx.play("boss_arrive")
	_changed(false)
	return ""


## Buys shop offer `i` (merges included).
func act_buy(i: int) -> String:
	if i < 0 or i >= s.offers.size():
		return ""
	var kind := String(s.offers[i])
	var before := {}  # uid -> stars before the buy (merge banners).
	for u: Dictionary in s.units:
		before[int(u["uid"])] = int(u["stars"])
	if not Shop.buy(s, i):
		if kind == "" or Shop.pool_left(s, kind) <= 0:
			return _refuse(String(ScreenData.WORDS["sold_out"]))
		return _refuse(String(ScreenData.WORDS["bench_full"]) if s.free_slot() < 0 else String(ScreenData.WORDS["no_bone"]))
	Sfx.play("purchase")
	for u: Dictionary in s.units:
		if before.has(int(u["uid"])) and int(u["stars"]) > int(before[int(u["uid"])]):
			top.banner("%s · %d stars" % [String(Evolutions.row(u)["name"]), int(u["stars"])], ScreenData.GOLD)
			Sfx.play("summon_rise")
	_changed()
	return ""


## Why moving unit `uid` to `target` ({"cell": Vector2i} | {"slot": int}) would be refused ("" = allowed).
func move_reason(uid: int, target: Dictionary) -> String:
	var u := s.unit(uid)
	if u.is_empty():
		return String(ScreenData.WORDS["sold"])
	var from_board := int(u["slot"]) < 0  # It stands on the board now.
	if fighting() and (from_board or target.has("cell")):
		return String(ScreenData.WORDS["locked_board"])
	if target.has("cell") and not s.fits(uid, target["cell"]):
		return String(ScreenData.WORDS["cap"])
	return ""


## Moves unit `uid` to `target` (a board cell or a bench slot; swaps with what stands there).
func act_move(uid: int, target: Dictionary) -> String:
	dragging = -1
	var r := move_reason(uid, target)
	if r != "":
		_changed(false)
		return _refuse(r)
	var ok := s.place(uid, target["cell"]) if target.has("cell") else s.to_bench(uid, int(target["slot"]))
	if not ok:
		return _refuse(String(ScreenData.WORDS["bench_full"]))
	selected = -1
	Sfx.play("summon_rise" if target.has("cell") else "ui_tick")
	_changed()
	return ""


## Sells unit `uid` (refund from Shop.sell_value()).
func act_sell(uid: int) -> String:
	dragging = -1
	var u := s.unit(uid)
	if u.is_empty():
		_changed(false)
		return ""
	if fighting() and int(u["slot"]) < 0:
		_changed(false)
		return _refuse(String(ScreenData.WORDS["locked_board"]))
	var name_s := String(Evolutions.row(u)["name"])
	var v := Shop.sell(s, uid)
	if selected == uid:
		selected = -1
	top.banner("%s %s  +%s" % [String(ScreenData.WORDS["sell"]), name_s, NumFmt.short(v)], ScreenData.SOUL)
	Sfx.play("ui_confirm")
	_changed()
	return ""


## Paid (or free) reroll.
func act_reroll() -> String:
	if not Shop.reroll(s):
		return _refuse(String(ScreenData.WORDS["no_bone"]))
	Sfx.play("ui_tick")
	_changed()
	return ""


## Locks / unlocks the offers.
func act_lock() -> String:
	Shop.toggle_lock(s)
	Sfx.play("ui_tick")
	_changed(false)
	return ""


## Buys one Necromancer Level.
func act_level_necro() -> String:
	if s.necro_level_cost() < 0:
		return _refuse(String(ScreenData.WORDS["top"]))
	if not s.level_necro():
		return _refuse(String(ScreenData.WORDS["no_bone"]))
	Sfx.play("level_up")
	top.banner("Necromancer Lv %d · Army %d" % [s.necro_level, s.army_cap()], ScreenData.GOLD)
	_changed(false)
	return ""


## Buys one level of class `kind`.
func act_level_class(kind: String) -> String:
	if not s.level_class(kind):
		return _refuse(String(ScreenData.WORDS["no_bone"]))
	Sfx.play("level_up")
	_changed()
	return ""


## Leaves Farm mode (after the fight when one is running).
func act_push() -> String:
	if not s.farm:
		return ""
	if fighting():
		push_queued = not push_queued
	else:
		Descent.push(s)
		top.banner(String(ScreenData.WORDS["pushing"]), ScreenData.GOLD)
	Sfx.play("ui_tick")
	_changed()
	return ""


## The watch speeds offered: 1x / 2x / 4x, and 8x when the meta allows it
## (MetaModifiers.watch_8x(), Grim Haste) and the Settings switch is on.
func speeds() -> Array[float]:
	var out: Array[float] = BattleVfxData.WATCH_SPEEDS.duplicate()
	if s != null and s.meta != null and s.meta.watch_8x() and Settings.watch_8x:
		out.append(ScreenData.WATCH_8X)
	return out


## Next watch speed (1x -> 2x -> 4x (-> 8x)).
func act_speed() -> String:
	speed_index = (speed_index + 1) % speeds().size()
	Sfx.play("ui_tick")
	_changed(false)
	return ""


## March On on / off (on: the next wave starts after the pause).
func act_march() -> String:
	s.march_on = not s.march_on
	if not s.march_on:
		_countdown = -1.0
	elif started and not fighting() and _countdown < 0.0:
		_countdown = CombatData.MARCH_ON_PAUSE_S
	Sfx.play("ui_tick")
	_changed(false)
	return ""


## Pause / resume.
func act_pause() -> String:
	paused = not paused
	Sfx.play("ui_tick")
	_changed(false)
	return ""


## Opens the title / pause menu (the Shell answers menu_requested).
func act_menu() -> String:
	menu_requested.emit()
	return ""


## Opens the Ossuary (the Shell answers ossuary_requested).
func act_ossuary() -> String:
	ossuary_requested.emit()
	return ""


## Asks to Reckon (the Shell shows the confirm dialog); refused while the Reckoning is closed.
func act_reckon() -> String:
	var pv := Prestige.preview(s)
	if not bool(pv["open"]):
		return _refuse(MenuData.RECKON_LOCKED % [int(pv["open_at"]), s.best_wave])
	reckon_requested.emit()
	return ""


## Refreshes every panel and the next-fight preview (the meta changed under the run: an Ossuary buy, a picker).
func refresh_all() -> void:
	_changed()


## A menu covers the screen (`on`) or left it: hotkeys stop, the fight and March On pause, and resume as they were.
func set_menu_open(on: bool) -> void:
	if on == menu_open:
		return
	menu_open = on
	if on:
		_paused_before_menu = paused
		paused = true
		hide_detail()
	else:
		paused = _paused_before_menu
	_changed(false)


# =====================================================================================
# Slots, drags, details
# =====================================================================================

## A slot was clicked / tapped / activated: select, deselect, or move the selection there.
func on_slot_pressed(slot: UnitSlot) -> void:
	var here := slot.unit_uid()
	if selected < 0:
		if here >= 0:
			selected = here
			Sfx.play("ui_tick")
	elif here == selected:
		selected = -1
	else:
		act_move(selected, slot.target())
		return
	_changed(false)


## A slot started dragging unit `uid` (the shop turns into the sell zone).
func drag_started(uid: int) -> void:
	dragging = uid
	selected = -1
	hide_detail()
	_changed(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END and dragging >= 0:
		dragging = -1
		_changed(false)


## Hides the detail card.
func hide_detail() -> void:
	if detail != null:
		detail.visible = false


## Detail card of owned unit `uid` beside `rect` (hidden for -1).
func show_unit_detail(uid: int, rect: Rect2) -> void:
	var u := s.unit(uid) if s != null else {}
	if u.is_empty() or dragging >= 0:
		hide_detail()
		return
	var lines := unit_lines(String(u["kind"]), int(u["stars"]), Descent.unit_mult(s, u), Evolutions.row(u))
	if s.sitting_out().has(uid):
		lines.append(String(ScreenData.WORDS["sits_out"]))
	if not (u.get("sigils", []) as Array).is_empty():
		var names := PackedStringArray()  # Its sigils' names.
		for g: String in u["sigils"]:
			names.append(String(SigilData.SIGILS[g]["name"]) if SigilData.SIGILS.has(g) else g)
		lines.append("Sigils: %s" % ", ".join(names))
	lines.append("Sell +%s" % NumFmt.short(Shop.sell_value(s, uid)))
	for h: Callable in unit_card_hooks:
		lines.append_array(h.call(uid))
	detail.show_lines(String(Evolutions.row(u)["name"]), ScreenData.GOLD, lines, rect)


## Detail card of shop offer `i`.
func show_offer_detail(i: int, rect: Rect2) -> void:
	var kind := String(s.offers[i]) if s != null and i < s.offers.size() else ""
	if kind == "" or dragging >= 0:
		hide_detail()
		return
	var lines := unit_lines(kind, 1, Descent.unit_mult(s, {"kind": kind, "stars": 1}))
	lines.append("Cost %s · %d left in the pool" % [NumFmt.short(Shop.price(s, kind)), Shop.pool_left(s, kind)])
	detail.show_lines(String(UnitData.UNITS[kind]["name"]), ScreenData.TIER_COLOURS[Shop.tier_of(kind)], lines, rect)


## Detail card of the Necromancer Level button: Army Cap and shop odds now and after.
func show_level_detail(rect: Rect2) -> void:
	var lines: Array = ["Army Cap %d" % s.army_cap(), "Odds %s" % _odds_text(s.necro_level)]
	if s.necro_level_cost() >= 0:
		lines.append("Next: Cap %d, odds %s" % [s.army_cap() + 1, _odds_text(s.necro_level + 1)])
	detail.show_lines("Necromancer Lv %d" % s.necro_level, ScreenData.GOLD, lines, rect)


## Detail card with free text (tracker hints): gold title when `on`.
func show_text_detail(title: String, on: bool, lines: Array, rect: Rect2) -> void:
	if dragging >= 0:
		return
	detail.show_lines(title, ScreenData.GOLD if on else UiTheme.TEXT, lines, rect)


## Tier odds at Necromancer Level `lv` as "75/25/0/0/0".
static func _odds_text(lv: int) -> String:
	var od := PackedStringArray()
	for p: Variant in ShopData.TIER_ODDS[clampi(lv, 1, ShopData.NECRO_LEVEL_MAX) - 1]:
		od.append(str(int(p)))
	return "/".join(od)


## The unit card's lines for class `kind` at `stars` with multiplier `mult`
## applied; `row` = the row it fights with (an evolved unit's Evolutions.row(); {} = the class row).
func unit_lines(kind: String, stars: int, mult: float, row: Dictionary = {}) -> Array:
	if row.is_empty():
		row = UnitData.UNITS[kind]
	var kn := String(row.get("kinship", ""))
	var lines: Array = [
		"%d-star · Lv %d · Tier %d" % [stars, s.class_level(kind), Shop.tier_of(kind)],
		"%s · %s" % [String(SynergyData.KINSHIPS[kn]["name"]) if SynergyData.KINSHIPS.has(kn) else kn, String(row.get("role", "")).capitalize()],
		"HP %s · DMG %s every %.1f s" % [NumFmt.short(float(row["hp"]) * mult), NumFmt.short(float(row["damage"]) * mult), float(row["interval"])],
	]
	if float(row.get("heal", 0.0)) > 0.0:
		lines.append("Heals %s" % NumFmt.short(float(row["heal"]) * mult))
	if float(row.get("ward", 0.0)) > 0.0:
		lines.append("Wards %s" % NumFmt.short(float(row["ward"]) * mult))
	lines.append("Range %s · x%.2f stars and level" % [str(row["range"]), mult])
	lines.append(String(ScreenData.RITE_TEXT.get(String(row.get("rite", "")), "")))
	return lines


## The resting text of the top bar's banner slot.
func idle_hint() -> String:
	if s == null or fighting():
		return ""
	if paused:
		return String(ScreenData.WORDS["resume"])
	if s.board_units().is_empty() or not started:
		return String(ScreenData.WORDS["place_hint"])
	return ""


# =====================================================================================
# Fight result
# =====================================================================================

## The stepped fight ended: apply it, announce it, offer the state for saving.
func _on_fight_done() -> void:
	var sim := _sim
	if sim == null:
		return
	var open_before := _open_classes()
	var res := Descent.finish(s, sim)
	_sums.append(str(sim.checksum()))
	_sim = null
	var won := bool(res["won"])
	if bot and not won:
		_bot_ups = 0
	var pay := "  +%s Bone" % NumFmt.short(int(res["bone"])) if int(res["bone"]) > 0 else ""
	if won and bool(res["first_boss"]):
		var b := String(Campaign.stage(int(res["wave"]))["boss"])
		top.banner("%s falls%s" % [String(EnemyData.KINDS[b]["name"]), pay], ScreenData.GOLD, ScreenData.BANNER_S * 1.5)
		Sfx.play("chest_open")
	elif won:
		top.banner(String(ScreenData.WORDS["victory"]) + pay, ScreenData.GOLD)
		Sfx.play("ui_confirm")
	else:
		top.banner(String(ScreenData.WORDS["dawn" if sim.timed_out else "defeat"]) + pay, ScreenData.CRIMSON)
		Sfx.play("player_death")
	for g: String in res.get("sigils", []):  # Sigils dropped (Part I; equipped elsewhere).
		top.banner("%s: %s" % [String(ScreenData.WORDS["sigil"]), String(SigilData.SIGILS[g]["name"]) if SigilData.SIGILS.has(g) else g], ScreenData.GOLD)
	for k: String in _open_classes():
		if not open_before.has(k):
			top.banner("New: %s" % String(UnitData.UNITS[k]["name"]), ScreenData.SOUL)
			Sfx.play("chest_open")
	if push_queued:
		push_queued = false
		Descent.push(s)
	fight_applied.emit(s)  # SAVE HOOK: the save system writes the state here.
	_hold = ScreenData.RESULT_HOLD_S
	_countdown = CombatData.MARCH_ON_PAUSE_S if s.march_on and started else -1.0
	if check:
		_check_played += 1
		if _check_played >= _check_target:
			_finish_check()
			return
	_changed()


## Classes the shop may offer now (unlock moments).
func _open_classes() -> Array:
	var out: Array = []
	for k: String in UnitData.UNITS:
		if Shop.unlocked(s, k):
			out.append(k)
	return out


## The bot's turn before a fight (exactly RunBot.play()'s loop body).
func _bot_turn() -> void:
	_bot_ups += RunBot.turn(s)
	if s.farm and _bot_ups >= ShopData.BOT_PUSH_UPGRADES:
		Descent.push(s)
		_bot_ups = 0


# =====================================================================================
# Input (GDD §10.2)
# =====================================================================================

## Adds ScreenData.ACTIONS to the InputMap (once).
func _add_actions() -> void:
	for a: String in ScreenData.ACTIONS:
		if InputMap.has_action(a):
			continue
		InputMap.add_action(a)
		var keys: Array = ScreenData.ACTIONS[a][0]
		for k: int in keys:
			var ev := InputEventKey.new()
			ev.physical_keycode = k as Key
			InputMap.action_add_event(a, ev)
		var pads: Array = ScreenData.ACTIONS[a][1]
		for b: int in pads:
			var jb := InputEventJoypadButton.new()
			jb.button_index = b as JoyButton
			InputMap.action_add_event(a, jb)


func _input(event: InputEvent) -> void:
	if s == null or check or menu_open or not (event is InputEventKey or event is InputEventJoypadButton):
		return
	var done := true  # The event was a hotkey (consumed).
	if event.is_action_released("ot_sell") and event is InputEventJoypadButton:
		if _sell_hold >= 0.0 and _sell_hold < ScreenData.SELL_HOLD_S:
			selected = -1  # A short press of B: cancel the selection.
			_changed(false)
		_sell_hold = -1.0
	elif not event.is_pressed() or event.is_echo():
		done = false
	elif event.is_action_pressed("ot_sell"):
		if event is InputEventJoypadButton:
			_sell_hold = 0.0
		else:
			var uid := _sell_target()
			if uid >= 0:
				act_sell(uid)
	elif event.is_action_pressed("ot_reroll"):
		act_reroll()
	elif event.is_action_pressed("ot_lock"):
		act_lock()
	elif event.is_action_pressed("ot_pause"):
		act_pause()
	elif event.is_action_pressed("ot_speed"):
		act_speed()
	elif event.is_action_pressed("ot_fight"):
		act_fight()
	elif event.is_action_pressed("ui_cancel") and selected >= 0:
		selected = -1
		_changed(false)
	elif event.is_action_pressed("ot_menu"):
		act_menu()
	else:
		done = false
		for i in ShopData.OFFERS:
			if event.is_action_pressed("ot_buy_%d" % (i + 1)):
				act_buy(i)
				done = true
	if done:
		get_viewport().set_input_as_handled()


## The unit S / held B sells: the selection, else the unit in the focused slot.
func _sell_target() -> int:
	if selected >= 0:
		return selected
	var f := get_viewport().gui_get_focus_owner()
	return (f as UnitSlot).unit_uid() if f is UnitSlot else -1


## Counts the pad's sell hold; sells once it reaches SELL_HOLD_S.
func _tick_sell_hold(delta: float) -> void:
	if _sell_hold < 0.0:
		return
	_sell_hold += delta
	if _sell_hold >= ScreenData.SELL_HOLD_S:
		_sell_hold = -1.0
		var uid := _sell_target()
		if uid >= 0:
			act_sell(uid)


# =====================================================================================
# Headless screen check (--autotest --screen-check[=N])
# =====================================================================================

## Records one check.
func _expect(ok: bool, what: String) -> void:
	_checks += 1
	if not ok:
		_fails.append(what)


## Scripted actions on a throwaway run, then the bot descent.
func _run_check() -> void:
	print("AUTOTEST SCREEN seed=%d fights=%d" % [_flag_seed, _check_target])
	var nf := NumFmt.check()
	_expect(nf == "", "number format " + nf)
	bot = false
	_check_actions()
	bot = true
	_sums.clear()
	_bot_ups = 0
	start(RunState.new_run(_flag_seed))


## The scripted actions (every act_*, taps, refusals, the board lock).
func _check_actions() -> void:
	start(RunState.new_run(_flag_seed + 1000))
	for attempt in 4:  # Two different classes (three equal offers would merge into one unit).
		for i in ShopData.OFFERS:
			var o := String(s.offers[i])
			if s.units.size() < 2 and o != "" and s.copies_owned(o) == 0 and Shop.price(s, o) <= s.bone:
				_expect(act_buy(i) == "", "buy offer %d" % i)
		if s.units.size() < 2:
			act_reroll()
	_expect(s.units.size() >= 2, "bought two units")
	var a := int(s.units[0]["uid"])
	_expect(act_move(a, {"cell": Vector2i(3, 0)}) == "" and int(s.unit(a)["slot"]) < 0, "move to the board")
	var b := int(s.bench_units()[0]["uid"])
	on_slot_pressed(shop.slots[int(s.unit(b)["slot"])])
	_expect(selected == b, "tap selects")
	on_slot_pressed(board.cells[Vector2i(2, 0)])
	_expect(int(s.unit(b)["slot"]) < 0 and selected == -1, "tap places")
	on_slot_pressed(board.cells[Vector2i(3, 0)])
	on_slot_pressed(board.cells[Vector2i(2, 0)])
	_expect(RunState.cell_of(s.unit(a)) == Vector2i(2, 0), "tap swaps")
	s.bone = 0
	_expect(act_reroll() == String(ScreenData.WORDS["no_bone"]), "reroll refused without Bone")
	_expect(act_level_necro() == String(ScreenData.WORDS["no_bone"]), "level refused without Bone")
	s.bone = 1000
	_expect(act_reroll() == "", "reroll")
	act_lock()
	_expect(s.locked, "lock")
	act_lock()
	_expect(not s.locked, "unlock")
	_expect(act_level_necro() == "" and s.necro_level == 2, "Necromancer Level")
	var k := String(s.unit(a)["kind"])
	_expect(act_level_class(k) == "" and s.class_level(k) == 2, "class level")
	var tries := 0  # Fill the bench (buy, reroll) to see the refusal.
	while s.free_slot() >= 0 and tries < 40:
		var bought := false
		for i in ShopData.OFFERS:
			if s.free_slot() >= 0 and String(s.offers[i]) != "" and act_buy(i) == "":
				bought = true
		if not bought:
			act_reroll()
		tries += 1
	_expect(s.units.any(func(u: Dictionary) -> bool: return int(u["stars"]) >= 2), "a merge to 2 stars")
	while s.board_cost() < s.army_cap() and not s.bench_units().is_empty():
		var free := Vector2i(-1, -1)  # A free board cell.
		for c in BoardData.COLS:
			if s.unit_at(Vector2i(c, 3)).is_empty():
				free = Vector2i(c, 3)
				break
		act_move(int(s.bench_units()[0]["uid"]), {"cell": free})
	var spare := s.bench_units()
	if not spare.is_empty():
		_expect(move_reason(int(spare[0]["uid"]), {"cell": Vector2i(6, 3)}) == String(ScreenData.WORDS["cap"]) or not s.unit_at(Vector2i(6, 3)).is_empty(), "Army Cap refusal")
	if s.free_slot() < 0:
		act_reroll()
		var idx := -1  # First offer still for sale.
		for i in ShopData.OFFERS:
			if String(s.offers[i]) != "":
				idx = i
				break
		if idx >= 0:
			_expect(act_buy(idx) == String(ScreenData.WORDS["bench_full"]), "buy refused on a full bench")
	show_unit_detail(a, Rect2(100, 100, 40, 40))
	show_offer_detail(0, Rect2(100, 100, 40, 40))
	show_level_detail(Rect2(100, 100, 40, 40))
	_expect(detail.visible, "detail card")
	hide_detail()
	var bone0 := s.bone
	var sold := int(s.bench_units()[0]["uid"])
	_expect(act_sell(sold) == "" and s.unit(sold).is_empty() and s.bone > bone0, "sell")
	_expect(act_fight() == "" and fighting(), "fight starts")
	var on_board := int(s.board_units()[0]["uid"])
	_expect(act_move(on_board, {"slot": 8}) == String(ScreenData.WORDS["locked_board"]), "board locked in a fight")
	_expect(act_sell(on_board) == String(ScreenData.WORDS["locked_board"]), "no selling the board in a fight")
	_expect(act_reroll() == "", "shop works in a fight")
	_sim.release()
	_sim = null
	print("screen: actions %s (%d checks)" % ["ok" if _fails.is_empty() else "FAIL", _checks])


## Prints the summary, compares with RunBot, quits.
func _finish_check() -> void:
	var sum := ("|".join(_sums) + str(s.checksum())).hash()
	var ref := RunBot.play(_flag_seed, _check_target, false)
	for f: String in _fails:
		print("screen: FAIL " + f)
	print("screen: fights=%d best_wave=%d wave=%d farm=%s bone=%d necro_level=%d bosses=%s" % [s.fights, s.best_wave,
			s.wave, s.farm, s.bone, s.necro_level, str(s.bosses_cleared)])
	print("screen: checksum=%d bot_checksum=%d matches_bot=%s" % [sum, ref, "yes" if sum == ref else "NO"])
	print("AUTOTEST DONE")
	get_tree().quit(0 if _fails.is_empty() and sum == ref else 1)
