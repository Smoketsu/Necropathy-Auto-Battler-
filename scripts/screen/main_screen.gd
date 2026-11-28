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
## Prestige II (DECISIONS X1-X8): act_lichdom() / act_claim() / act_trial(id)
## / act_skip(); Skip animations resolves farm waves through FarmSkip inside a
## per-frame time budget the screen measures (also while the window is
## minimised or the Web page hidden), automation's actions after a fight show
## as soul-teal banners, Auto-Reckon is asked for between fights
## (auto_reckon_requested; the Shell Reckons), a newly earned achievement shows
## as a gold "Feat" banner (Achievements.newly()), and an Oath trial's waves
## play on this board (trial_done carries the result to the Shell).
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
## Emitted after a change worth saving at once outside a fight result: a sigil equipped / taken off /
## bought / pinned (an evolution is permanent and discovers its recipe; DECISIONS W4). The Shell saves.
signal save_requested
## Emitted by act_lichdom() when a Lichdom is open: the Shell shows the confirm dialog.
signal lichdom_requested
## Emitted (deferred, between fights) when Automation.wants_reckon(s): the Shell Reckons at once and announces it.
signal auto_reckon_requested
## Emitted when an Oath trial played on the board ends: `result` as Trials.play() returns it ({id, won, waves_won, waves, checksum}).
signal trial_done(id: String, result: Dictionary)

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
## The Commander box in the right rail (portrait, Soul meter, Cast / Auto).
var commander: CommanderPanel = null
## The sigil panel (the class panel's second tab: a unit's slots, the shop sigil, the inventory).
var sigils: SigilPanel = null
## Sigil id picked in the inventory for tap-then-tap equipping ("" = none).
var sel_sigil: String = ""
## Act-rule banner texts already shown this fight (each once per fight).
var _rule_seen: Dictionary = {}
## --autoplay=N (or the Web page's ?ot_flags=--autoplay=N): RunBot plays the REAL save fast until the next fight
## is wave N, then hands the screen back (a browser test of a long descent; saves stay on). 0 = off.
var autoplay_to: int = 0
## Announcements received from the battle view (the screen check counts them).
var _announced: int = 0
## The phone's thumb column (null off a phone; hidden when the spare width is too small, and in portrait).
var rail: TouchRail = null
## True while laid out for portrait (Orientation.is_portrait(); DECISIONS P1-P8).
var portrait: bool = false
## The portrait bottom tab bar (hidden in landscape).
var tabs: PortraitTabs = null
## Portrait: the open drawer's tab id (ScreenData.P_TABS; "" = closed).
var drawer_tab: String = ""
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
## The bot fights asked for (--screen-check=N); _check_target stays out of reach until the bot part starts,
## so fights played by the scripted checks (Shell's included) never end the check early.
var _check_goal: int = ScreenData.CHECK_FIGHTS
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
## Skip animations: the skipper farming now (null = not skipping).
var _skip: FarmSkip = null
## Skip animations: farm waves resolved and Bone they paid since skipping began (the readout).
var _skip_waves: int = 0
## See _skip_waves (Bone, a whole float; DECISIONS O1).
var _skip_bone: float = 0.0
## Skip animations: real-time stamps (ms) of the recent resolved waves (the waves-per-second readout; UI only).
var _skip_times: PackedInt64Array = PackedInt64Array()
## Skip animations: real time (ms) of the last save / panel refresh while skipping.
var _skip_saved_ms: int = 0
## See _skip_saved_ms.
var _skip_ui_ms: int = 0
## True while the window is minimised or the Web page hidden (the Shell sets web_hidden): farm waves skip then.
var web_hidden: bool = false
## The Oath trial on the board ({} = none): {"id", "i": wave index, "won": waves won, "sums": per-wave checksums}.
var _trial: Dictionary = {}
## Achievements already earned (Achievements.earned()), to banner the new ones; reset when the MetaState changes.
var _feats: Array = []
## The MetaState _feats belongs to (a new game / load starts a new list without banners).
var _feats_meta: MetaState = null


## The launch flags: the command line, plus on the Web build the page's ?ot_flags=a,b (only --autoplay=N,
## --screen-demo=ID, --seed=N and --layout=portrait|landscape are read from it: browser test hooks).
static func launch_flags() -> PackedStringArray:
	var out := OS.get_cmdline_user_args()
	if OS.has_feature("web"):
		var q := String(JavaScriptBridge.eval("new URLSearchParams(location.search).get('ot_flags') || ''", true))
		for f: String in q.split(",", false):
			if f.begins_with("--autoplay=") or f.begins_with("--screen-demo=") or f.begins_with("--seed=") or f.begins_with("--layout="):
				out.append(f)
	return out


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
	for a: String in launch_flags():
		if a.begins_with("--autoplay="):
			autoplay_to = int(a.get_slice("=", 1))
			bot = true
			fast = true
		elif a == "--screen-check" or a.begins_with("--screen-check="):
			check = true
			if a.contains("="):
				_check_goal = maxi(1, int(a.get_slice("=", 1)))
			_check_target = 1 << 30
		elif a == "--screen-bot":
			bot = true
		elif a.begins_with("--screen-speed="):
			speed_index = clampi(int(a.get_slice("=", 1)), 0, BattleVfxData.WATCH_SPEEDS.size() - 1)
		elif a.begins_with("--layout="):
			Orientation.forced = a.get_slice("=", 1)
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
	commander = CommanderPanel.new()
	commander.build(self, boss.commander_box)
	sigils = classes.sigils
	board.view.announce.connect(_on_announce)
	tabs = PortraitTabs.new()
	tabs.visible = false
	add_child(tabs)
	tabs.build(self)
	panels = [top, kin, boss, board, shop, classes, commander, tabs]
	if TouchSupport.is_mobile():
		rail = TouchRail.new()
		rail.build(self)
		add_child(rail)
		panels.append(rail)
	detail = DetailCard.new()
	detail.z_index = ScreenData.DETAIL_Z  # Above the battle view's raised bars and effects.
	add_child(detail)
	get_viewport().size_changed.connect(_fit_layout)
	_fit_layout()
	if check:
		_run_check.call_deferred()


## Lays the screen out for the window: portrait (Orientation.is_portrait()) is
## _fit_portrait(); landscape centres the fixed 1280 x 720 layout in the
## visible area (a phone or a wide window is wider than 16:9); on a phone the
## TouchRail takes the spare width on the right when it fits (it hides otherwise).
func _fit_layout() -> void:
	var vp := get_viewport_rect().size  # Visible layout area.
	var was := portrait
	portrait = Orientation.is_portrait()
	top.set_portrait(portrait)
	tabs.visible = portrait
	if portrait:
		_fit_portrait(vp)
		return
	if was or shop.shop_row.get_parent() != shop:  # Back from portrait: the landscape rects and parents.
		_unplace(shop.shop_row)
		shop.add_child(shop.shop_row)
		shop.shop_row.custom_minimum_size = ScreenData.SHOP.size
		_rect(top, ScreenData.TOP)
		_rect(kin, ScreenData.LEFT)
		_rect(boss, ScreenData.RIGHT)
		_rect(shop, Rect2(ScreenData.BENCH.position, Vector2(ScreenData.BENCH.size.x, ScreenData.SHOP.end.y - ScreenData.BENCH.position.y)))
		_rect(classes, ScreenData.CLASSES)
		classes.set_portrait(false)
		shop.set_portrait(false)
		detail.prefer_vertical = false
		for c: Control in [kin, boss, classes, shop.shop_row]:
			c.visible = true
			c.z_index = 0
			_land_size(c)
		board.layout(ScreenData.CENTRE, false)
	size = ScreenData.LAYOUT
	var want := ScreenData.LAYOUT.x  # Width to centre.
	if rail != null:
		rail.visible = vp.x - ScreenData.LAYOUT.x >= ScreenData.TOUCH_RAIL_W + ScreenData.TOUCH_RAIL_GAP
		if rail.visible:
			want += ScreenData.TOUCH_RAIL_GAP + ScreenData.TOUCH_RAIL_W
			rail.position = Vector2(ScreenData.LAYOUT.x + ScreenData.TOUCH_RAIL_GAP, ScreenData.TOP.position.y)
			rail.size = Vector2(ScreenData.TOUCH_RAIL_W, ScreenData.SHOP.end.y - ScreenData.TOP.position.y)
	position = Vector2(floorf(maxf(0.0, vp.x - want) * 0.5), 0.0)


## The portrait layout (GDD §10.1; DECISIONS P1-P8) in visible area `vp`: a ScreenData.P_LAYOUT.x column,
## centred, as tall as the screen: top bar, the turned board, the bench, the tab bar; the open drawer
## (shop row, kinships, boss rail or class panel) above the bench, over the lower board.
func _fit_portrait(vp: Vector2) -> void:
	if rail != null:
		rail.visible = false
	var w := ScreenData.P_LAYOUT.x  # Column width.
	var h := maxf(ScreenData.P_LAYOUT.y, vp.y)  # Column height.
	size = Vector2(w, h)
	position = Vector2(floorf(maxf(0.0, vp.x - w) * 0.5), 0.0)
	var m := ScreenData.P_MARGIN
	var g := ScreenData.P_GAP
	var iw := w - 2.0 * m  # Inner width.
	var top_r := Rect2(m, m, iw, ScreenData.P_TOP_H)
	var tabs_r := Rect2(m, h - m - ScreenData.P_TABS_H, iw, ScreenData.P_TABS_H)
	var bench_r := Rect2(m, tabs_r.position.y - g - ScreenData.P_BENCH_H, iw, ScreenData.P_BENCH_H)
	var board_r := Rect2(m, top_r.end.y + g, iw, bench_r.position.y - g - top_r.end.y - g)
	_rect(top, top_r)
	_rect(tabs, tabs_r)
	if shop.shop_row.get_parent() == shop:
		shop.remove_child(shop.shop_row)
		add_child(shop.shop_row)
		move_child(shop.shop_row, tabs.get_index())  # Under the tab bar and the detail card, over the board.
	_rect(shop, bench_r)
	board.layout(board_r, true)
	for p: Control in [kin, boss, classes]:
		_touch_size(p)
	classes.set_portrait(true)
	shop.set_portrait(true)
	detail.prefer_vertical = true
	var drawers := {"shop": shop.shop_row, "kin": kin, "boss": boss, "classes": classes}  # Tab id -> its panel.
	for id: String in drawers:
		var dh := minf(float(ScreenData.P_DRAWER_H[id]), board_r.size.y)  # Drawer height.
		var c: Control = drawers[id]
		_rect(c, Rect2(m, bench_r.position.y - g - dh, iw, dh))
		c.visible = id == drawer_tab
		c.z_index = ScreenData.P_DRAWER_Z  # Over the board's raised bars and effects.


## Opens portrait drawer `id` (ScreenData.P_TABS), or closes it when it is the open one ("" closes). A
## layout action only: it never touches the run. Returns "" (the act_* convention).
func act_tab(id: String) -> String:
	drawer_tab = "" if id == drawer_tab else id
	if id == "classes" and drawer_tab == "classes" and classes.tab == "sigils":
		classes.show_tab("sigils")  # Seen: clears the sigil news.
	if portrait:
		_fit_portrait(get_viewport_rect().size)
	Sfx.play("ui_tick")
	tabs.refresh()
	return ""


## Portrait drawers: every framed (non-flat) Button under `n` at least ScreenData.P_BUTTON_H tall (touch
## targets of about 44 CSS px); its landscape height is kept in meta "land_h" and restored by _land_size().
## Rows rebuilt on refresh are caught by the next call (from _changed()).
static func _touch_size(n: Node) -> void:
	for c: Node in n.get_children():
		if c is Button and not (c as Button).flat and not (c is UnitSlot):
			var b := c as Button
			if not b.has_meta("land_h"):
				b.set_meta("land_h", b.custom_minimum_size.y)
			b.custom_minimum_size.y = maxf(float(b.get_meta("land_h")), ScreenData.P_BUTTON_H)
		_touch_size(c)


## Undoes _touch_size() under `n` (back to landscape).
static func _land_size(n: Node) -> void:
	for c: Node in n.get_children():
		if c is Button and c.has_meta("land_h"):
			(c as Button).custom_minimum_size.y = float(c.get_meta("land_h"))
			c.remove_meta("land_h")
		_land_size(c)


## Sets `c`'s position, minimum size and size to `r` (layout px).
static func _rect(c: Control, r: Rect2) -> void:
	c.position = r.position
	c.custom_minimum_size = r.size
	c.size = r.size


## Detaches `c` from its parent (no-op when it has none).
static func _unplace(c: Control) -> void:
	if c.get_parent() != null:
		c.get_parent().remove_child(c)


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
	if _skip != null and _skip.sim != null:
		_skip.sim.release()  # A replaced descent drops its skipper's half-run fight (never applied).
	_skip = null
	_trial = {}
	s = state
	var st := state.meta.state if state.meta != null else null
	if st != _feats_meta:
		_feats_meta = st
		_feats = Achievements.earned(st) if st != null else []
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
## "menu", "reckon", "ossuary", "lichdom", "claim", "skip", "cast", "auto", "tab:levels" / "tab:sigils", "ptab:ID" (portrait tab bar), "sigil:N" (Nth inventory
## chip), "held:N" (Nth slot of the selected unit), "sigil_buy", "pin", "unit:KIND" (first unit of a class).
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
		"reckon", "ossuary", "lichdom", "claim":
			c = boss.get(k + "_button")
		"skip":
			c = top.get("_skip")
		"cast", "auto":
			c = commander.get(k + "_button")
		"ptab":  # A portrait tab button (Shop / Kin / Boss / Army).
			c = tabs.buttons.get(arg)
		"tab":
			c = classes.tabs.get(arg)
		"sigil", "held":
			c = sigils.chip(k, int(arg))
		"sigil_buy", "pin":
			c = sigils.get(k.replace("sigil_", "") + "_button")
		"unit":  # The slot of the first owned unit of class `arg` (board or bench).
			for sl: UnitSlot in shop.slots + board.cells.values():
				var uid := sl.unit_uid()
				if uid >= 0 and String(s.unit(uid)["kind"]) == arg:
					c = sl
					break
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
	if rebuild and not fighting() and _hold <= 0.0 and _skip == null:
		_show_preview()
	_toast_feats()
	for p: Control in panels:
		p.call("refresh")
	if portrait:
		for p: Control in [kin, boss, classes]:
			_touch_size(p)


## Shows the next fight, unstepped, on the board (both formations).
func _show_preview() -> void:
	if _preview != null:
		_preview.release()
	_preview = Descent.begin(s)
	board.view.show_sim(_preview)


func _exit_tree() -> void:
	for sim: BattleSim in [_sim, _preview, _skip.sim if _skip != null else null]:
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
	if autoplay_to > 0 and s.wave >= autoplay_to and not fighting():
		autoplay_to = 0  # Hand the screen back: the player plays on from here.
		bot = false
		fast = false
		s.march_on = false
		_countdown = -1.0
		_changed(false)
	if _wants_skip():
		_skip_frame(ScreenData.SKIP_BUDGET_MS)
		return
	if _skip != null and not menu_open and not paused:  # Skip switched off, the page back, or Farm mode left: finish cleanly.
		_stop_skip()
	if paused or fighting():
		return
	var dt := 1.0e6 if check or fast else delta * speeds()[speed_index]  # Pause time passed (view s).
	if _hold > 0.0:
		_hold -= dt
		if _hold <= 0.0:
			if not _trial.is_empty():
				_start_trial_wave()
			else:
				_changed()
	if _countdown >= 0.0 and _trial.is_empty():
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
	if fighting() or not _trial.is_empty():
		return ""
	_stop_skip()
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
	if not auto_ult():
		_sim.auto_ult = 0  # Manual casting (Settings.auto_ult off): the documented input; Cast queues it.
	_rule_seen.clear()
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
	var evos := _evos()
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
	_announce_evos(evos)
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
	_stop_skip()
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
	_stop_skip()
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
	_stop_skip()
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
	_stop_skip()
	var pv := Prestige.preview(s)
	if not bool(pv["open"]):
		return _refuse(MenuData.RECKON_LOCKED % [int(pv["open_at"]), s.best_wave])
	reckon_requested.emit()
	return ""


## The fight on screen: the stepped one, else the next fight's preview (null before start()).
func current_sim() -> BattleSim:
	return _sim if _sim != null else _preview


## True when the ultimate is never cast by hand: farm mode, the bot, the checks and fast-forward.
func forced_auto() -> bool:
	return s != null and (s.farm or bot or check or fast)


## True when fights auto-cast the ultimate (the sim's default): forced, or the Auto setting.
func auto_ult() -> bool:
	return forced_auto() or Settings.auto_ult


## Casts the ultimate now (sim.cast_ultimate(): queued for the next tick).
func act_ult() -> String:
	if not fighting():
		return _refuse(String(ScreenData.PART1_WORDS["between"]))
	if _sim.ultimate == "":
		return _refuse(String(ScreenData.PART1_WORDS["no_ultimate"]))
	if not _sim.cast_ultimate():
		return _refuse(String(ScreenData.PART1_WORDS["not_full"]))
	Sfx.play("ui_confirm")
	_changed(false)
	return ""


## Auto-cast on / off (the device setting; applies to the running fight too). Refused while forced.
func act_auto_ult() -> String:
	if forced_auto():
		return ""
	Settings.set_option("auto_ult", not Settings.auto_ult)
	if _sim != null:
		_sim.auto_ult = UltimateData.AUTO_FOES if Settings.auto_ult else 0
	top.banner(String(ScreenData.PART1_WORDS["auto_on" if Settings.auto_ult else "auto_off"]), ScreenData.SOUL)
	Sfx.play("ui_tick")
	_changed(false)
	return ""


## A rule / ultimate announcement from the battle view (BattleView.announce): one top-bar banner per text per fight.
func _on_announce(text: String) -> void:
	_announced += 1
	if text == "" or _rule_seen.has(text) or check or fast:
		return
	_rule_seen[text] = true
	top.banner(text, ScreenData.RULE_COLOUR, ScreenData.RULE_BANNER_S)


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
# Sigils (GDD §8.2; every rule through Sigils)
# =====================================================================================

## uid -> evo of every owned unit (to see what an action evolved).
func _evos() -> Dictionary:
	var out := {}
	for u: Dictionary in s.units:
		out[int(u["uid"])] = String(u.get("evo", ""))
	return out


## The evolution moment for every unit whose evo changed since `before`: a gold banner with the new name, the
## gold flourish on its slot, the sound (DECISIONS W3).
func _announce_evos(before: Dictionary) -> void:
	for u: Dictionary in s.units:
		var uid := int(u["uid"])
		if String(u.get("evo", "")) != "" and String(before.get(uid, "")) == "":
			top.banner(String(ScreenData.PART1_WORDS["evolved"]) % String(Evolutions.row(u)["name"]), ScreenData.GOLD, ScreenData.BANNER_S * 1.5)
			Sfx.play("chest_open")
			for sl: UnitSlot in shop.slots + board.cells.values():
				if sl.unit_uid() == uid:
					sl.flourish()


## Picks inventory sigil `id` for tap-then-tap equipping (again: drops the pick).
func pick_sigil(id: String) -> void:
	sel_sigil = "" if sel_sigil == id else id
	selected = -1 if sel_sigil != "" else selected
	Sfx.play("ui_tick")
	_changed(false)


## Why equipping or unequipping on unit `uid` is refused now ("" = allowed): a board unit waits for the wave's end.
func _sigil_lock(uid: int) -> String:
	var u := s.unit(uid)
	if fighting() and not u.is_empty() and int(u["slot"]) < 0:
		return String(ScreenData.WORDS["locked_board"])
	return ""


## Equips inventory sigil `id` on unit `uid` (Sigils.equip(); evolves a matching 3-star class on the spot).
func act_equip(uid: int, id: String) -> String:
	_stop_skip()
	var r := _sigil_lock(uid)
	if r == "":
		var evos := _evos()
		r = Sigils.equip(s, uid, id)
		if r == "":
			hide_detail()  # Its card would show the old slots.
			sel_sigil = ""
			selected = uid if s.unit(uid).size() > 0 else -1
			if String(s.unit(uid).get("evo", "")) == String(evos.get(uid, "")):  # Evolved: its own banner says it all.
				top.banner(String(ScreenData.PART1_WORDS["equipped"]) % [String(SigilData.SIGILS[id]["name"]), String(Evolutions.row(s.unit(uid))["name"])], ScreenData.SOUL)
				Sfx.play("purchase")
			_changed()
			_announce_evos(evos)
			save_requested.emit()
			return ""
	_changed(false)
	return _refuse(r)


## Takes sigil `id` off unit `uid` back into the inventory (Sigils.unequip()).
func act_unequip(uid: int, id: String) -> String:
	_stop_skip()
	var r := _sigil_lock(uid)
	if r == "":
		r = Sigils.unequip(s, uid, id)
	if r != "":
		return _refuse(r)
	top.banner(String(ScreenData.PART1_WORDS["unequipped"]) % String(SigilData.SIGILS[id]["name"]), ScreenData.SOUL)
	Sfx.play("ui_tick")
	_changed()
	save_requested.emit()
	return ""


## A dragged sigil {"sigil", "from": holder uid or -1} landed on unit `uid` (-1 = the inventory).
func drop_sigil(data: Dictionary, uid: int) -> void:
	var id := String(data["sigil"])
	var from := int(data.get("from", -1))
	if from >= 0 and from != uid:
		if act_unequip(from, id) != "":
			return
	if uid >= 0 and uid != from:
		act_equip(uid, id)


## Buys the shop's sigil offer (Sigils.buy_offer()).
func act_buy_sigil() -> String:
	var r := Sigils.buy_offer(s)
	if r != "":
		return _refuse(r)
	Sfx.play("purchase")
	_changed(false)
	save_requested.emit()
	return ""


## Pins sigil `id` through the next Reckoning, or unpins it when it is the pinned one (Sigils.pin(); the Reliquary).
func act_pin(id: String) -> String:
	var m := s.meta.state if s.meta != null else null
	var r := Sigils.pin(s, "" if m != null and m.pinned_sigil == id else id)
	if r != "":
		return _refuse(r)
	if m != null and m.pinned_sigil != "":
		top.banner(String(ScreenData.PART1_WORDS["pinned"]), ScreenData.GOLD)
	Sfx.play("ui_tick")
	save_requested.emit()  # The pin lives on the MetaState: save it now.
	_changed(false)
	return ""


## Detail card of sigil `id` (held by `uid`, -1 = inventory / offer): its effect, global, pinned, and its
## evolution recipes once discovered (Evolutions.known(); never before).
func show_sigil_detail(id: String, rect: Rect2, _uid: int) -> void:
	if menu_open:  # A menu covers the screen: focus moving under it shows nothing.
		return
	if dragging >= 0 or not SigilData.SIGILS.has(id):
		return
	var row: Dictionary = SigilData.SIGILS[id]
	var lines: Array = [String(row["desc"])]
	if bool(row.get("global", false)):
		lines.append(String(ScreenData.PART1_WORDS["global"]))
	var m := s.meta.state if s.meta != null else null
	for evo: String in EvolutionData.EVOLUTIONS:
		var ev: Dictionary = EvolutionData.EVOLUTIONS[evo]
		if String(ev["sigil"]) == id and m != null and Evolutions.known(m, evo):
			lines.append(String(ScreenData.PART1_WORDS["evolves"]) % [String(UnitData.UNITS[ev["from"]]["name"]), String(ev["name"])])
	if m != null and m.pinned_sigil == id:
		lines.append(String(ScreenData.PART1_WORDS["pinned"]))
	detail.show_lines(String(row["name"]), ScreenData.GOLD, lines, rect)


# =====================================================================================
# Slots, drags, details
# =====================================================================================

## A slot was clicked / tapped / activated: select, deselect, or move the selection there.
func on_slot_pressed(slot: UnitSlot) -> void:
	var here := slot.unit_uid()
	if sel_sigil != "" and here >= 0:  # A picked sigil goes onto the tapped unit.
		act_equip(here, sel_sigil)
		return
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
	if portrait and drawer_tab != "":
		act_tab("")  # The drawer covers the lower board: a drag needs it (the tab bar is the sell zone).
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
	if menu_open:  # A menu covers the screen: focus moving under it shows nothing.
		return
	var u := s.unit(uid) if s != null else {}
	if u.is_empty() or dragging >= 0:
		hide_detail()
		return
	var lines := unit_lines(String(u["kind"]), int(u["stars"]), Descent.unit_mult(s, u), Evolutions.row(u))
	if s.sitting_out().has(uid):
		lines.append(String(ScreenData.WORDS["sits_out"]))
	var names := PackedStringArray()  # Its sigils' names.
	for g: String in u.get("sigils", []):
		names.append(String(SigilData.SIGILS[g]["name"]) if SigilData.SIGILS.has(g) else g)
	lines.append((String(ScreenData.PART1_WORDS["slots"]) % [names.size(), Sigils.slots(u)]) + (": " + ", ".join(names) if not names.is_empty() else ""))
	var m := s.meta.state if s.meta != null else null
	if String(u.get("evo", "")) == "" and m != null:
		for evo: String in Evolutions.of_class(String(u["kind"])):  # A recipe only once discovered (GDD §8.2).
			if Evolutions.known(m, evo):
				var ev: Dictionary = EvolutionData.EVOLUTIONS[evo]
				lines.append(String(ScreenData.PART1_WORDS["evolves"]) % [String(SigilData.SIGILS[ev["sigil"]]["name"]), String(ev["name"])])
	lines.append("Sell +%s" % NumFmt.short(Shop.sell_value(s, uid)))
	for h: Callable in unit_card_hooks:
		lines.append_array(h.call(uid))
	detail.show_lines(String(Evolutions.row(u)["name"]), ScreenData.GOLD, lines, rect)


## Detail card of shop offer `i`.
func show_offer_detail(i: int, rect: Rect2) -> void:
	if menu_open:  # A menu covers the screen: focus moving under it shows nothing.
		return
	var kind := String(s.offers[i]) if s != null and i < s.offers.size() else ""
	if kind == "" or dragging >= 0:
		hide_detail()
		return
	var lines := unit_lines(kind, 1, Descent.unit_mult(s, {"kind": kind, "stars": 1}))
	lines.append("Cost %s · %d left in the pool" % [NumFmt.short(Shop.price(s, kind)), Shop.pool_left(s, kind)])
	detail.show_lines(String(UnitData.UNITS[kind]["name"]), ScreenData.TIER_COLOURS[Shop.tier_of(kind)], lines, rect)


## Detail card of the Necromancer Level button: Army Cap and shop odds now and after.
func show_level_detail(rect: Rect2) -> void:
	if menu_open:  # A menu covers the screen: focus moving under it shows nothing.
		return
	var lines: Array = ["Army Cap %d" % s.army_cap(), "Odds %s" % _odds_text(s.necro_level)]
	if s.necro_level_cost() >= 0:
		lines.append("Next: Cap %d, odds %s" % [s.army_cap() + 1, _odds_text(s.necro_level + 1)])
	detail.show_lines("Necromancer Lv %d" % s.necro_level, ScreenData.GOLD, lines, rect)


## Detail card with free text (tracker hints): gold title when `on`.
func show_text_detail(title: String, on: bool, lines: Array, rect: Rect2) -> void:
	if menu_open:  # A menu covers the screen: focus moving under it shows nothing.
		return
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
	if _skip != null:
		return String(ScreenData.WORDS["skipping"]) % [skip_rate_text(), NumFmt.short(_skip_bone)]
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
	if not _trial.is_empty():
		_trial_wave_done(sim)
		return
	var open_before := _open_classes()
	var res := Descent.finish(s, sim)
	_sums.append(str(sim.checksum()))
	_sim = null
	var won := bool(res["won"])
	if bot and not won:
		_bot_ups = 0
	var pay := "  +%s Bone" % NumFmt.short(float(res["bone"])) if float(res["bone"]) > 0.0 else ""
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
	if not (res.get("sigils", []) as Array).is_empty():
		classes.sigil_news = classes.tab != "sigils"
	for g: String in res.get("sigils", []):  # Sigils dropped (Part I; equipped in the sigil panel).
		top.banner("%s: %s" % [String(ScreenData.WORDS["sigil"]), String(SigilData.SIGILS[g]["name"]) if SigilData.SIGILS.has(g) else g], ScreenData.GOLD)
	for k: String in _open_classes():
		if not open_before.has(k):
			top.banner("New: %s" % String(UnitData.UNITS[k]["name"]), ScreenData.SOUL)
			Sfx.play("chest_open")
	_announce_auto(res)
	if push_queued:
		push_queued = false
		Descent.push(s)
	fight_applied.emit(s)  # SAVE HOOK: the save system writes the state here.
	if not check and Automation.wants_reckon(s):
		auto_reckon_requested.emit.call_deferred()  # Between fights: the Shell Reckons (it replaces the run).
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
# Prestige II: Lichdom, the Last Claim, Skip animations, trials, feats (DECISIONS X1-X8)
# =====================================================================================

## Asks for a Lichdom (the Shell shows the confirm dialog); refused, with its reason, while closed.
func act_lichdom() -> String:
	_stop_skip()
	var pv := Lichdom.preview(s)
	if not bool(pv["open"]):
		return _refuse(MenuData.LICHDOM + ": " + MenuData.LICHDOM_LOCKED % [int(pv["open_at"]), int(pv["best"])])
	if not _trial.is_empty():
		return _refuse(String(ScreenData.WORDS["trial_busy"]))
	lichdom_requested.emit()
	return ""


## Enters the Last Claim (LastClaim.enter(): the next fight is its first wave); refused with the reason.
func act_claim() -> String:
	_stop_skip()
	if fighting():
		return _refuse(String(MenuData.VAULT_WORDS["busy"]))
	var why := LastClaim.enter(s)
	if why != "":
		return _refuse(why)
	top.banner(String(ScreenData.WORDS["claim_in"]), ScreenData.CRIMSON, ScreenData.BANNER_S * 1.5)
	Sfx.play("boss_arrive")
	save_requested.emit()
	_changed()
	return ""


## Skip animations on / off (the device setting Settings.skip_farm; farm waves only). Off: the fight in progress is finished at once.
func act_skip() -> String:
	Settings.set_option("skip_farm", not Settings.skip_farm)
	if not Settings.skip_farm:
		_stop_skip()
	top.banner(String(ScreenData.WORDS["skip_on" if Settings.skip_farm else "skip_off"]), ScreenData.SOUL)
	Sfx.play("ui_tick")
	_changed(false)
	return ""


## True while farm waves resolve without being drawn.
func skipping() -> bool:
	return _skip != null


## True when this frame should resolve farm waves through FarmSkip: farming, Skip on (or the window hidden),
## no watched fight, trial, pause, menu or bot.
func _wants_skip() -> bool:
	var hidden := web_hidden or DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED
	return s.farm and (Settings.skip_farm or hidden) and not fighting() and _trial.is_empty() and not paused \
			and not menu_open and not bot and _hold <= 0.0


## Resolves farm waves for at most `budget_ms` of this frame (FarmSkip.advance() in slices; the budget is the
## screen's own clock, the fights never see it). Saves and refreshes the panels at most every SKIP_SAVE_S.
func _skip_frame(budget_ms: float) -> void:
	if _skip == null:
		_skip = FarmSkip.of(s)
		_skip_waves = 0
		_skip_bone = 0.0
		_skip_times.clear()
		_countdown = -1.0
		if _preview != null:
			_preview.release()
			_preview = null
	var t0 := Time.get_ticks_usec()  # UI timing only (the budget).
	var done: Array = []
	while true:  # At least one slice per frame, then as many as the budget allows.
		done.append_array(_skip.advance(ScreenData.SKIP_SLICE_TICKS))
		if _skip.stopped != "" or float(Time.get_ticks_usec() - t0) >= budget_ms * 1000.0:
			break
	for res: Dictionary in done:
		_skip_result(res)
	var now := Time.get_ticks_msec()
	var stop := _skip.stopped
	if stop != "":
		_skip = null
		_end_skip()
		if stop == "reckon":
			auto_reckon_requested.emit.call_deferred()
		return
	if not done.is_empty() and now - _skip_saved_ms >= int(ScreenData.SKIP_SAVE_S * 1000.0):
		_skip_saved_ms = now
		fight_applied.emit(s)  # SAVE HOOK (throttled while skipping).
	if now - _skip_ui_ms >= 250:
		_skip_ui_ms = now
		_changed(false)


## One farm wave resolved while skipping: the readout counters; a sigil drop still gets its banner.
func _skip_result(res: Dictionary) -> void:
	_skip_waves += 1
	_skip_bone = Economy.cap(_skip_bone + float(res["bone"]))
	_skip_times.append(Time.get_ticks_msec())
	for g: String in res.get("sigils", []):
		top.banner("%s: %s" % [String(ScreenData.WORDS["sigil"]), String(SigilData.SIGILS[g]["name"]) if SigilData.SIGILS.has(g) else g], ScreenData.GOLD)


## The readout's waves per second over the last SKIP_RATE_S (one decimal).
func skip_rate_text() -> String:
	var now := Time.get_ticks_msec()
	var win := int(ScreenData.SKIP_RATE_S * 1000.0)
	var n := 0
	for t: int in _skip_times:
		if now - t <= win:
			n += 1
	while _skip_times.size() > 0 and now - _skip_times[0] > win:
		_skip_times.remove_at(0)
	return "%.1f" % (float(n) / ScreenData.SKIP_RATE_S)


## Stops skipping cleanly: the fight in progress is played out headless and applied (FarmSkip.stop()), then saved.
func _stop_skip() -> void:
	if _skip == null:
		return
	var fs := _skip
	_skip = null
	for res: Dictionary in fs.stop():
		_skip_result(res)
	_end_skip()


## After skipping ends: save, show the result, resume March On's pause, show the next fight.
func _end_skip() -> void:
	fight_applied.emit(s)
	if _skip_waves > 0:
		top.banner(String(ScreenData.WORDS["skipping"]) % [skip_rate_text(), NumFmt.short(_skip_bone)], ScreenData.SOUL)
	_countdown = CombatData.MARCH_ON_PAUSE_S if s.march_on and started else -1.0
	_changed()


## Banners for automation's actions after a watched fight (Descent.finish()["auto"]: "id:n").
func _announce_auto(res: Dictionary) -> void:
	if check or fast:
		return
	for a: String in res.get("auto", []):
		var id := a.get_slice(":", 0)
		if ScreenData.AUTO_WORDS.has(id):
			top.banner(String(ScreenData.AUTO_WORDS[id]) % int(a.get_slice(":", 1)), ScreenData.AUTO_COLOUR)


## A gold "Feat" banner for each achievement earned since the last look (Achievements.newly()).
func _toast_feats() -> void:
	var m := s.meta.state if s.meta != null else null
	if m == null or m != _feats_meta:
		return
	var now := Achievements.earned(m)
	for id: String in Achievements.newly(m, _feats):
		top.banner(String(ScreenData.WORDS["feat"]) % String(AchievementData.ACHIEVEMENTS[id]["name"]), ScreenData.GOLD, ScreenData.BANNER_S * 1.5)
		Sfx.play("chest_open")
	_feats = now


## Plays Oath trial `id` on the board (Trials.sim(), wave by wave; nothing of the descent changes). Refused mid-fight.
func act_trial(id: String) -> String:
	if not TrialData.TRIALS.has(id):
		return "Unknown"
	if fighting() or not _trial.is_empty():
		return _refuse(String(MenuData.VAULT_WORDS["busy"]))
	_stop_skip()
	_countdown = -1.0
	_trial = {"id": id, "i": 0, "won": 0, "sums": PackedStringArray()}
	_start_trial_wave()
	return ""


## The trial's label for the top bar ("" outside a trial).
func trial_label() -> String:
	if _trial.is_empty():
		return ""
	var t: Dictionary = TrialData.TRIALS[String(_trial["id"])]
	return String(ScreenData.WORDS["trial_label"]) % [String(t["name"]), mini(int(_trial["i"]) + 1, int(t["waves"])), int(t["waves"])]


## Starts the trial's next wave on the board (stepped with events, like a fight).
func _start_trial_wave() -> void:
	if _preview != null:
		_preview.release()
		_preview = null
	_hold = 0.0
	top.clear_banners()
	_sim = Trials.sim(String(_trial["id"]), int(_trial["i"]))
	_sim.record_events = true
	_rule_seen.clear()
	board.view.show_sim(_sim)
	board.view.running = not paused
	top.banner(trial_label(), ScreenData.GOLD)
	_changed(false)


## A trial wave ended: count it, then the next wave after the result hold, or the result (trial_done).
func _trial_wave_done(sim: BattleSim) -> void:
	var won := sim.winner == BattleUnit.UNDEAD
	var sums := _trial["sums"] as PackedStringArray  # A packed array is a value: append, then store it back.
	sums.append(str(sim.checksum()))
	_trial["sums"] = sums
	_trial["won"] = int(_trial["won"]) + (1 if won else 0)
	_trial["i"] = int(_trial["i"]) + 1
	_sim = null
	top.banner(String(ScreenData.WORDS["victory" if won else ("dawn" if sim.timed_out else "defeat")]), ScreenData.GOLD if won else ScreenData.CRIMSON)
	var id := String(_trial["id"])
	var n := int(TrialData.TRIALS[id]["waves"])
	if int(_trial["i"]) < n:
		if check:
			_start_trial_wave()
		else:
			_hold = ScreenData.RESULT_HOLD_S
		return
	var res := {"id": id, "won": int(_trial["won"]) == n, "waves_won": int(_trial["won"]), "waves": n,
			"checksum": "|".join(_trial["sums"] as PackedStringArray).hash()}
	_trial = {}
	_hold = ScreenData.RESULT_HOLD_S
	_changed(false)
	trial_done.emit(id, res)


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
	if event is InputEventScreenTouch and event.is_pressed() and detail != null and detail.visible:
		_hide_after_tap.call_deferred()  # Touch has no hover-out: a tap that shows no new card clears it.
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
	elif event.is_action_pressed("ot_ult"):
		act_ult()
	elif event.is_action_pressed("ui_cancel") and (selected >= 0 or sel_sigil != ""):
		selected = -1
		sel_sigil = ""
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


## After a tap (end of its frame): hides the detail card unless this frame showed it (the tap's own card).
func _hide_after_tap() -> void:
	if detail.shown_frame != Engine.get_process_frames():
		hide_detail()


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
	print("AUTOTEST SCREEN seed=%d fights=%d" % [_flag_seed, _check_goal])
	var nf := NumFmt.check()
	_expect(nf == "", "number format " + nf)
	bot = false
	_check_actions()  # Landscape (the window's layout headless).
	Orientation.forced = "portrait"  # The same actions and the bot descent through the portrait screen (DECISIONS P8).
	_fit_layout()
	_check_layouts()
	_check_actions()
	bot = true
	_sums.clear()
	_check_target = _check_goal
	_check_played = 0
	_bot_ups = 0
	start(RunState.new_run(_flag_seed))


## The portrait layout's invariants, every drawer, a round trip to landscape and back (DECISIONS P1-P8).
func _check_layouts() -> void:
	start(RunState.new_run(_flag_seed + 3000))
	var col := Rect2(Vector2.ZERO, size)  # The portrait column (screen-local).
	_expect(portrait and tabs.visible and size.x == ScreenData.P_LAYOUT.x and size.y >= ScreenData.P_LAYOUT.y, "portrait column")
	for c: Control in [top, board, shop, tabs]:
		_expect(col.encloses(Rect2(c.position, c.size)), "portrait: %s inside the column" % c.name)
		_expect(c.get_combined_minimum_size().x <= c.size.x + 0.5, "portrait: %s fits its width" % c.name)
	_expect(top.position.y + top.size.y <= board.position.y and board.position.y + board.size.y <= shop.position.y
			and shop.position.y + shop.size.y <= tabs.position.y, "portrait: top bar, board, bench, tabs in order %s %s %s %s" % [Rect2(top.position, top.size), Rect2(board.position, board.size), Rect2(shop.position, shop.size), Rect2(tabs.position, tabs.size)])
	_expect(shop.slots[ShopData.BENCH_SLOTS - 1].get_combined_minimum_size().x > 0.0 and shop.get_combined_minimum_size().x <= shop.size.x + 0.5, "portrait: the bench fits")
	var front: UnitSlot = board.cells[Vector2i(0, 0)]
	var back: UnitSlot = board.cells[Vector2i(BoardData.COLS - 1, BoardData.ROWS - 1)]
	_expect(front.position.y < back.position.y and front.position.x < back.position.x, "portrait: front row above the back row, columns left to right")
	_expect(board.view.to_view(BattleSim.cell_pos(BattleUnit.ENEMY, Vector2i(0, 0))).y < front.position.y, "portrait: the enemy grid above yours")
	for cell: Vector2i in board.cells:
		var u: UnitSlot = board.cells[cell]
		_expect(Rect2(Vector2.ZERO, board.size).encloses(Rect2(u.position, u.size)), "portrait: cell %s on the board" % str(cell))
	_expect(top._fight.custom_minimum_size.y >= ScreenData.P_BUTTON_H and (tabs.buttons["shop"] as Button).custom_minimum_size.y >= ScreenData.P_BUTTON_H, "portrait: touch-sized buttons")
	var panels_of := {"shop": shop.shop_row, "kin": kin, "boss": boss, "classes": classes}  # Tab id -> drawer panel.
	_expect(drawer_tab == "" and not kin.visible and not boss.visible and not classes.visible and not shop.shop_row.visible, "portrait: drawers closed")
	for id: String in ScreenData.P_TABS:
		act_tab(id)
		var p: Control = panels_of[id]
		_expect(drawer_tab == id and p.visible and col.encloses(Rect2(p.position, p.size)) and p.position.y + p.size.y <= shop.position.y, "portrait: %s drawer" % id)
		_expect(p.get_combined_minimum_size().x <= p.size.x + 0.5, "portrait: %s drawer fits its width" % id)
		for other: String in panels_of:
			_expect(other == id or not (panels_of[other] as Control).visible, "portrait: one drawer at a time (%s)" % id)
	_expect(target_rect("cast").size.y >= ScreenData.P_BUTTON_H or commander.get("cast_button") == null or not (commander.get("cast_button") as Control).is_visible_in_tree(), "portrait: Cast touch-sized")
	act_tab("classes")
	_expect(drawer_tab == "" and not classes.visible, "portrait: the open tab closes its drawer")
	act_tab("shop")
	_expect(act_buy(0) == "" and s.bench_units().size() == 1, "portrait: buy from the drawer")
	drag_started(int(s.bench_units()[0]["uid"]))
	_expect(drawer_tab == "", "portrait: a drag closes the drawer")
	tabs._drop_data(Vector2.ZERO, {"uid": dragging})
	dragging = -1
	_expect(s.units.is_empty(), "portrait: the tab bar sells a dropped unit")
	act_tab("kin")
	Orientation.forced = "landscape"
	_fit_layout()
	_expect(not portrait and not tabs.visible and shop.shop_row.get_parent() == shop and kin.visible and boss.visible and classes.visible
			and board.size == ScreenData.CENTRE.size and size == ScreenData.LAYOUT and kin.position == ScreenData.LEFT.position, "back to landscape")
	_expect(board.cells[Vector2i(0, 0)].position == board.view.to_view(BattleSim.cell_pos(BattleUnit.UNDEAD, Vector2i(0, 0))) - board.cells[Vector2i(0, 0)].size * 0.5
			and not board.view.turned, "landscape board unturned")
	Orientation.forced = "portrait"
	_fit_layout()
	_expect(portrait and kin.visible and not boss.visible, "portrait again keeps the open drawer")
	act_tab("kin")
	print("screen: layouts %s (portrait column %dx%d, board zoom %.2f)" % ["ok" if _fails.is_empty() else "FAIL", int(size.x), int(size.y), board.view.zoom])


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
	_check_part1()
	_check_skip()
	print("screen: actions %s (%d checks)" % ["ok" if _fails.is_empty() else "FAIL", _checks])


## A throwaway run with the default test board at `stars`, its classes at level `lv`, next fight wave `w`,
## on MetaState `m` (null = none).
func _check_run(w: int, m: MetaState, lv: int = 1) -> RunState:
	var r := RunState.new_run(_flag_seed + 2000, MetaModifiers.of(m) if m != null else null)
	r.units.clear()
	for e: Dictionary in BoardData.TEST_BOARDS["default"]:
		var u := r.add_unit(String(e["kind"]), 1, 0, -1)
		u["cell"] = [(e["cell"] as Vector2i).x, (e["cell"] as Vector2i).y]
		r.class_levels[String(e["kind"])] = lv
	r.wave = w
	r.best_wave = w - 1
	start(r)
	return r


## Part I panels (DECISIONS W1-W8): equip / unequip, evolve by sigil, the shop's sigil offer, the
## manual Cast at a fixed tick against a headless cast at the same tick, the rule banners, every boss name in the rail.
func _check_part1() -> void:
	var r := _check_run(1, null)
	var uid := int(r.units[0]["uid"])
	Sigils.grant(r, "necrotic_vigor")
	_expect(act_equip(uid, "necrotic_vigor") == "" and (r.unit(uid)["sigils"] as Array).has("necrotic_vigor") and r.sigils.is_empty(), "equip a sigil")
	_expect(act_unequip(uid, "necrotic_vigor") == "" and r.sigils.has("necrotic_vigor"), "unequip a sigil")
	pick_sigil("necrotic_vigor")
	on_slot_pressed(board.cells[RunState.cell_of(r.unit(uid))])
	_expect((r.unit(uid)["sigils"] as Array).has("necrotic_vigor") and sel_sigil == "", "tap a sigil, then a unit")
	_expect(act_equip(uid, "necrotic_vigor") != "", "equip refused when not held")
	var w := r.add_unit("warrior", 3, 0, 0)  # A 3-star Warrior on the bench.
	Sigils.grant(r, "dark_command")
	_expect(act_equip(int(w["uid"]), "dark_command") == "" and String(w["evo"]) == "death_knight", "evolve by sigil")
	Sigils.grant(r, "bound_souls")
	drop_sigil({"sigil": "bound_souls", "from": -1}, int(w["uid"]))
	_expect((w["sigils"] as Array).has("bound_souls"), "drag a sigil onto a unit")
	drop_sigil({"sigil": "bound_souls", "from": int(w["uid"])}, -1)
	_expect(r.sigils.has("bound_souls"), "drag a sigil back to the inventory")
	r.wave = (SigilData.SHOP_FROM_ACT - 1) * FormationData.WAVES_PER_STAGE * 3 + 1  # The first wave of Act IV.
	r.bone = 10000000
	Sigils.roll_offer(r)
	var n := r.sigils.size()
	_expect(r.sigil_offer != "" and act_buy_sigil() == "" and r.sigils.size() == n + 1 and r.sigil_offer == "", "buy the shop's sigil")
	_expect(act_buy_sigil() != "", "no second sigil from one offer")
	# Every act's boss name fits the rail (DECISIONS W1).
	for st: String in CampaignData.STAGES:
		r.wave = 1
		while String(Campaign.stage(r.wave)["boss"]) != String(CampaignData.STAGES[st]["boss"]) and r.wave < 1000:
			r.wave += FormationData.WAVES_PER_STAGE
		boss.refresh()
		_expect(boss.get_combined_minimum_size().x <= boss.size.x + 0.5, "boss rail fits: " + String(CampaignData.STAGES[st]["boss"]))
	# The manual Cast: the screen's path at a fixed tick == a headless cast at the same tick.
	var m := MetaState.new()
	m.ultimate = "dread_rally"
	var pick := [0, 0, -1]  # [wave, class level, cast tick]: the first probe fight whose meter fills mid-fight.
	for pw: int in ScreenData.CHECK_CAST_WAVES:
		for plv: int in ScreenData.CHECK_CAST_LEVELS:
			if pick[2] >= 0:
				break
			var probe := Descent.begin(_check_run(pw, m, plv))
			probe.auto_ult = 0
			while not probe.done and probe.soul < UltimateData.SOUL_MAX:
				probe.step()
			var full_at := probe.tick
			while not probe.done and probe.tick < full_at + ScreenData.CHECK_CAST_DELAY + 1:
				probe.step()
			if not probe.done:
				pick = [pw, plv, full_at + ScreenData.CHECK_CAST_DELAY]
			probe.release()
	var at := int(pick[2])
	var was := Settings.auto_ult
	Settings.auto_ult = false
	check = false  # The check forces auto-cast; this part plays the player's manual path.
	r = _check_run(int(pick[0]), m, int(pick[1]))
	act_fight()
	_expect(fighting() and _sim.auto_ult == 0, "manual casting when Auto is off")
	_expect(act_ult() != "", "Cast refused before the meter is full")
	while not _sim.done and _sim.tick < at:
		_sim.step()
	var why := act_ult()
	var cast_ok := why == "" and at >= 0
	if not cast_ok:
		print("screen: part1 cast refused: %s done=%s soul=%.0f" % [why, _sim.done, _sim.soul])
	_sim.run()
	var screen_sum := _sim.checksum()
	var ults := _sim.ults_cast
	_sim.release()
	_sim = null
	check = true
	Settings.auto_ult = was
	var ref := Descent.begin(_check_run(int(pick[0]), m, int(pick[1])))
	ref.auto_ult = 0
	while not ref.done and ref.tick < at:
		ref.step()
	ref.cast_ultimate()
	ref.run()
	_expect(cast_ok and ults == 1 and ref.ults_cast == 1 and screen_sum == ref.checksum(), "manual cast matches a headless cast at tick %d" % at)
	print("screen: part1 cast_tick=%d ults=%d checksum=%d ref=%d" % [at, ults, screen_sum, ref.checksum()])
	ref.release()
	# Act-rule banners: the view's rule events reach the screen (one banner per text per fight).
	_announced = 0
	_check_run(91, null, 1)
	act_fight()
	_sim.events = [{"type": "rule", "src": -1, "text": "Police"}, {"type": "draw", "src": -1, "from": Vector2.ZERO, "to": Vector2.ONE}]
	board.view._play_events()
	_sim.events = []
	_sim.release()
	_sim = null
	_expect(_announced == 2, "act rule announced (%d)" % _announced)


## Skip animations (DECISIONS X4): farm waves resolved by the screen's FarmSkip (a slice per call, then stopped
## mid-fight) give exactly the run of the same number of fights played the normal way (Fight, watched, applied).
func _check_skip() -> void:
	var a := _check_run(12, null, 6)
	a.farm = true
	a.wave = 8
	var snap := a.to_dict()  # Both runs start here.
	var was := Settings.skip_farm
	Settings.skip_farm = true
	_skip_frame(0.0)
	_expect(skipping() and String(ScreenData.WORDS["skipping"]).begins_with(idle_hint().get_slice(" ", 0)), "skipping shows its readout")
	var guard := 0
	while _skip_waves < ScreenData.CHECK_SKIP_FIGHTS and guard < 100000:
		_skip_frame(0.0)
		guard += 1
	_stop_skip()  # The fight in progress is played out and applied.
	var n := _skip_waves
	var skipped := s.checksum()
	Settings.skip_farm = was
	_expect(not skipping() and n >= ScreenData.CHECK_SKIP_FIGHTS, "skip stops cleanly (%d fights)" % n)
	var b := RunState.from_dict(snap)
	start(b)
	for i in n:
		_expect(act_fight() == "" and fighting(), "farm fight %d starts" % i)
		_sim.run()
		_on_fight_done()
	_expect(s.checksum() == skipped and b.fights == a.fights, "skipped farm waves == the same fights watched (%d)" % n)
	print("screen: skip fights=%d checksum=%d watched=%d" % [n, skipped, s.checksum()])


## The endgame through the screen, on the Shell's MetaState `m` (Shell.check_meta() calls it after a Lichdom):
## automation acting after a fight, the Last Claim's entry and its two-act wave, an Oath trial on the board.
## Returns the trial's result as the screen reported it.
func check_endgame(m: MetaState) -> Dictionary:
	# Automation acts after a fight (auto-level bought and on): the class levels rise, banners name it.
	var r := _check_run(6, m, 2)
	r.bone = 100000
	var lv0 := 0
	for k: String in r.class_levels:
		lv0 += int(r.class_levels[k])
	_expect(act_fight() == "", "fight with automation")
	_sim.run()
	_on_fight_done()
	var lv1 := 0
	for k: String in r.class_levels:
		lv1 += int(r.class_levels[k])
	_expect(lv1 > lv0, "auto-level acted after the fight (%d -> %d)" % [lv0, lv1])
	# The Last Claim: refused before, entered at the last built wave, a two-act wave on the board.
	var last := LastClaim.last_wave()
	r = _check_run(last + 1, m, 40)
	_expect(act_claim() != "" and r.claim_from == 0, "Last Claim refused before wave %d" % last)
	m.best_wave_ever = maxi(m.best_wave_ever, last)
	boss.refresh()
	_expect(boss.claim_button.visible and not boss.claim_button.disabled, "the Claim button opens")
	_expect(act_claim() == "" and r.claim_from == last + 1 and LastClaim.active(r), "enter the Last Claim")
	top.refresh()
	_expect(top._wave.text.begins_with(String(ScreenData.WORDS["claim_label"]).get_slice(" ·", 0)), "the label names the Last Claim")
	_expect(act_fight() == "" and _sim.act.contains("+"), "a Last Claim wave mixes two acts")
	_sim.run()
	_on_fight_done()
	_expect(m.last_claim_best >= 0 and int(LastClaim.info(r)["best"]) == m.last_claim_best, "the Last Claim record is kept")
	# An Oath trial on the board, wave by wave, against the headless play.
	var id := String(TrialData.ORDER[TrialData.ORDER.size() - 2])
	var got := {}
	var cb := func(tid: String, res: Dictionary) -> void:  # Lambdas capture by value: fill the shared Dictionary.
		got.merge(res, true)
		got["id"] = tid
	trial_done.connect(cb)
	_expect(act_trial(id) == "" and fighting() and trial_label() != "", "a trial starts on the board")
	_expect(act_fight() == "" and act_trial(id) != "", "no fight or second trial during a trial")
	var guard := 0
	while _sim != null and guard < 20:
		_sim.run()
		_on_fight_done()
		guard += 1
	trial_done.disconnect(cb)
	var ref := Trials.play(id)
	_expect(not got.is_empty() and int(got["checksum"]) == int(ref["checksum"]) and bool(got["won"]) == bool(ref["won"]), "trial on the board == Trials.play()")
	print("screen: trial %s won=%s waves=%d/%d checksum=%d" % [id, got.get("won", false), int(got.get("waves_won", 0)), int(got.get("waves", 0)), int(got.get("checksum", 0))])
	return got


## Prints the summary, compares with RunBot, quits.
func _finish_check() -> void:
	var sum := ("|".join(_sums) + str(s.checksum())).hash()
	var ref := RunBot.play(_flag_seed, _check_target, false)
	for f: String in _fails:
		print("screen: FAIL " + f)
	print("screen: fights=%d best_wave=%d wave=%d farm=%s bone=%.0f necro_level=%d bosses=%s" % [s.fights, s.best_wave,
			s.wave, s.farm, s.bone, s.necro_level, str(s.bosses_cleared)])
	print("screen: checksum=%d bot_checksum=%d matches_bot=%s" % [sum, ref, "yes" if sum == ref else "NO"])
	print("AUTOTEST DONE")
	get_tree().quit(0 if _fails.is_empty() and sum == ref else 1)
