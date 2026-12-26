## MainScreen: the game's one screen (GDD §10): owns a RunState and drives it
## only through the run layer API (Shop, RunState, Merge, Descent, Economy:
## every price, odd, cap, merge and payout comes from there). Layout from
## ScreenData; panels (scripts/screen/) each have build(screen) and refresh()
## and are listed in `panels`, refreshed after every change.
##
## Flow (a round, DECISIONS Z1-Z3): between fights the board shows the NEXT
## fight unstepped (both formations) and units can be moved, bought, sold and
## equipped (the planning phase); Fight commits the round (with March On, off
## by default, the pause starts it by itself), the board locks (the shop and
## bench keep working; board changes wait for the next round), the battle view
## steps the sim, and when it is done Descent.finish() applies it: the result,
## the Bone paid and any lives lost show as banners inside the top bar,
## `fight_applied` is emitted (the save hook) and the next round's planning
## begins at the next wave (won or lost: no fight is replayed). When the lives
## run out the run is over: `run_over` asks the Shell for the results card and
## Fight is refused. Pause freezes the fight, never the shop.
##
## Also: act_trial(id) plays an Oath trial's waves on this board (trial_done
## carries the result to the Shell), and a newly earned achievement shows as a
## gold "Feat" banner (Achievements.newly()).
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
## Emitted by act_menu() / act_ossuary(): the Shell opens the title / pause menu or the Ossuary.
signal menu_requested
## See menu_requested.
signal ossuary_requested
## Emitted (deferred, after the result hold) when the applied fight ended the run: the Shell shows the results card.
signal run_over
## Emitted after a change worth saving at once outside a fight result: a sigil equipped / taken off /
## bought / pinned (an evolution is permanent and discovers its recipe; DECISIONS W4). The Shell saves.
signal save_requested
## Emitted when a choice waits, a boon, the next fight's path or a kinship's vow (after a fight, or Fight pressed before choosing): the Shell opens its picker.
signal choice_requested
## Emitted when the player taps a top kinship's row (KinRail) to choose or swap its vow: the Shell opens VowScreen for `kid`.
signal vow_requested(kid: String)
## Emitted when an Oath trial played on the board ends: `result` as Trials.play() returns it ({id, won, waves_won, waves, checksum}).
signal trial_done(id: String, result: Dictionary)

## The run on screen (null until start()).
var s: RunState = null
## Uid of the selected unit (tap then tap), -1 = none.
var selected: int = -1
## Uid of the unit being dragged, -1 = none.
var dragging: int = -1
## True while paused (fight and pause timer frozen; shop works).
var paused: bool = false
## Index into speeds() (BattleVfxData.WATCH_SPEEDS, plus 8x once Grim Haste is bought).
var speed_index: int = 0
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
## is wave N (or the run ends), then hands the screen back (a browser test of a long run; saves stay on). 0 = off.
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
## What each side did in the last fight, for the Fight tab: undead rows [kind, name, stars, dealt, taken,
## healed], most damage first; then `last_foe` = [name, dealt] of the enemy that dealt most ([] = none yet).
var last_fight: Array = []
var last_foe: Array = []  # See last_fight.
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
## Sigil chips grow both ways, to stay square under a finger. Rows rebuilt on refresh are caught by the next
## call (from _changed(), and from ClassPanel.show_tab()).
static func _touch_size(n: Node) -> void:
	for c: Node in n.get_children():
		if c is Button and not (c as Button).flat and not (c is UnitSlot):
			var b := c as Button
			if not b.has_meta("land_h"):
				b.set_meta("land_h", b.custom_minimum_size.y)
			b.custom_minimum_size.y = maxf(float(b.get_meta("land_h")), ScreenData.P_BUTTON_H)
			if b is SigilPanel.SigilChip:
				b.custom_minimum_size.x = b.custom_minimum_size.y
		_touch_size(c)


## Undoes _touch_size() under `n` (back to landscape).
static func _land_size(n: Node) -> void:
	for c: Node in n.get_children():
		if c is Button and c.has_meta("land_h"):
			(c as Button).custom_minimum_size.y = float(c.get_meta("land_h"))
			if c is SigilPanel.SigilChip:
				(c as Button).custom_minimum_size.x = (c as Button).custom_minimum_size.y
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


## Shows run `state` (a fresh run, or a LOADED one: the save system hands
## its RunState here). Its first fight waits for Fight unless the bot plays.
func start(state: RunState) -> void:
	if _sim != null:
		_sim.release()
		_sim = null
	_trial = {}
	s = state
	var st := state.meta.state if state.meta != null else null
	if st != _feats_meta:
		_feats_meta = st
		_feats = Achievements.earned(st) if st != null else []
	last_fight = []
	last_foe = []
	selected = -1
	dragging = -1
	if top != null:
		top.clear_banners()  # A new run never shows the last one's "Run over".
	started = bot
	_hold = 0.0
	_countdown = 0.0 if bot else -1.0
	_changed()


## Global rect of a named control, for scripted input (ScreenDemo): "offer:N",
## "slot:N" (bench), "cell:C,R" (board), "reroll", "lock", "level", "fight",
## "speed", "march", "pause", "menu", "lives", "income", "ossuary", "cast",
## "auto", "tab:army" / "tab:sigils", "ptab:ID" (portrait tab bar), "sigil:N" (Nth inventory
## chip), "held:N" (Nth slot of the selected unit), "sigil_buy", "pin", "foe:N", "boon:N", "unit:KIND" (first unit of a class).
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
		"mark":  # The Nth marked cell of the stage.
			c = board.cells.get(Placement.marks(s.run_seed, s.wave).keys()[int(arg)])
		"reroll", "lock", "level":
			c = shop.get(k)
		"fight", "speed", "march", "pause", "menu", "lives", "income":
			c = top.get("_" + k)
		"ossuary":
			c = boss.get(k + "_button")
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
		"forge":
			c = sigils.forge_button
		"foe":  # The Nth foe of the next fight.
			var foes := _preview.units.filter(func(u: BattleUnit) -> bool: return u.side == BattleUnit.ENEMY) if _preview != null else []
			if int(arg) < foes.size():
				return Rect2(board.global_position + board.view.to_view((foes[int(arg)] as BattleUnit).pos), Vector2.ZERO)
		"kin":  # A kinship's row in the tracker.
			c = kin.row_button(arg)
		"boon":  # The Nth card of the open boon, path or vow picker.
			var cards := get_tree().root.find_children("*", "Button", true, false).filter(func(b: Node) -> bool: return b.has_meta("choice"))
			if int(arg) < cards.size():
				c = cards[int(arg)]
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
	if rebuild and not fighting() and _hold <= 0.0:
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
	board.view.set_marks(Placement.marks(s.run_seed, s.wave))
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
	if autoplay_to > 0 and (s.wave >= autoplay_to or s.over) and not fighting():
		autoplay_to = 0  # Hand the screen back: the player plays on from here.
		print("AUTOPLAY done wave=%d lives=%d over=%s" % [s.wave, s.lives, s.over])  # Browser tests wait for this line.
		bot = false
		fast = false
		s.march_on = false
		_countdown = -1.0
		_changed(false)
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
				if choice_waits() != "":
					choice_requested.emit()
	if _countdown >= 0.0 and _trial.is_empty() and not s.over:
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


## Commits the round: starts the next fight now. Refused once the run is over.
func act_fight() -> String:
	if fighting() or not _trial.is_empty():
		return ""
	if s.over:
		_countdown = -1.0
		return _refuse(String(ScreenData.WORDS["run_over"]))
	started = true
	if bot:
		_bot_turn()
	if choice_waits() != "":
		_countdown = CombatData.MARCH_ON_PAUSE_S if s.march_on else -1.0  # March On goes on after the pick.
		choice_requested.emit()
		return _refuse(String(ScreenData.WORDS[choice_waits()]))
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


## The choice Fight waits for: "boon", "path", "vow" or "" (none).
func choice_waits() -> String:
	return "boon" if s.boon_picks > 0 else ("path" if Paths.waiting(s) else ("vow" if Vows.waiting(s) != "" else ""))


## Takes path `id` for the next fight (Paths.pick()); the board then shows the foes it brings.
func act_path(id: String) -> String:
	var r := Paths.pick(s, id)
	if r != "":
		return _refuse(r)
	Sfx.play("boss_arrive" if id == "cursed" else "ui_confirm")
	if id == "cursed":
		top.banner(String(PathData.PATHS[id]["name"]), ScreenData.CRIMSON)
	_changed()
	save_requested.emit()
	return ""


## Opens the vow picker of kinship `kid` (its tracker row; only at its top tier, between fights).
func act_open_vow(kid: String) -> String:
	if not Vows.open(s).has(kid):  # Any other row's tap only shows its card.
		return ""
	if fighting():
		return _refuse(String(ScreenData.WORDS["vow_fight"]))
	hide_detail()
	vow_requested.emit(kid)
	return ""


## Keeps vow `id` for kinship `kid` (Vows.pick()).
func act_vow(kid: String, id: String) -> String:
	var r := String(ScreenData.WORDS["vow_fight"]) if fighting() else Vows.pick(s, kid, id)
	if r != "":
		return _refuse(r)
	Sfx.play("ui_confirm")
	top.banner(String(ScreenData.WORDS["vow_got"]) % [String(SynergyData.KINSHIPS[kid]["name"]), String(Vows.kept(s, kid)["name"])], ScreenData.GOLD)
	_changed()
	save_requested.emit()
	return ""


## Takes boon `id` from the offer (Boons.pick()).
func act_boon(id: String) -> String:
	var r := Boons.pick(s, id)
	if r != "":
		return _refuse(r)
	Sfx.play("chest_open")
	top.banner(String(ScreenData.WORDS["boon_got"]) % String(BoonData.BOONS[id]["name"]), ScreenData.GOLD)
	_changed()
	save_requested.emit()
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


## The fight on screen: the stepped one, else the next fight's preview (null before start()).
func current_sim() -> BattleSim:
	return _sim if _sim != null else _preview


## True when the ultimate is never cast by hand: the bot, the checks and fast-forward.
func forced_auto() -> bool:
	return s != null and (bot or check or fast)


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


## Picks inventory sigil `id` for tap-then-tap equipping (again: drops the pick). The selected
## unit stays selected, so the panel can offer to forge the two (Sigils.forge_with()).
func pick_sigil(id: String) -> void:
	sel_sigil = "" if sel_sigil == id else id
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
	return _apply_sigil(uid, id, "")


## Forges inventory sigil `id` into held sigil `with` of unit `uid` (Sigils.forge(); permanent; evolves like equipping).
func act_forge(uid: int, id: String, with: String) -> String:
	return _apply_sigil(uid, id, with)


## Equips sigil `id` on unit `uid`, or forges it into its held sigil `with` when given; banner, evolution moment, save.
func _apply_sigil(uid: int, id: String, with: String) -> String:
	var r := _sigil_lock(uid)
	if r == "":
		var evos := _evos()
		r = Sigils.equip(s, uid, id) if with == "" else Sigils.forge(s, uid, id, with)
		if r == "":
			hide_detail()  # Its card would show the old slots.
			sel_sigil = ""
			selected = uid if s.unit(uid).size() > 0 else -1
			if String(s.unit(uid).get("evo", "")) == String(evos.get(uid, "")):  # Evolved: its own banner says it all.
				if with == "":
					top.banner(String(ScreenData.PART1_WORDS["equipped"]) % [String(Sigils.row(id)["name"]), String(Evolutions.row(s.unit(uid))["name"])], ScreenData.SOUL)
				else:
					top.banner(String(ScreenData.PART1_WORDS["forged"]) % String(Sigils.row(Sigils.forged_id(id, with))["name"]), ScreenData.GOLD)
				Sfx.play("purchase")
			_changed()
			_announce_evos(evos)
			save_requested.emit()
			return ""
	_changed(false)
	return _refuse(r)


## Puts inventory sigil `id` on unit `uid`; with its slots full and a basic sigil held, selects
## both instead, so the panel's Forge row asks first (forging is permanent).
func equip_or_offer(uid: int, id: String) -> void:
	var u := s.unit(uid)
	if not u.is_empty() and s.sigils.has(id) and _sigil_lock(uid) == "" \
			and (u["sigils"] as Array).size() >= Sigils.slots(u) and Sigils.forge_with(u, id) != "":
		sel_sigil = id
		selected = uid
		top.banner(String(ScreenData.PART1_WORDS["full_forge"]), ScreenData.SOUL)
		Sfx.play("ui_tick")
		classes.show_tab("sigils")
		if portrait and drawer_tab != "classes":
			act_tab("classes")  # The phone layout keeps the panel in a drawer.
		_changed(false)
		return
	act_equip(uid, id)


## Takes sigil `id` off unit `uid` back into the inventory (Sigils.unequip()).
func act_unequip(uid: int, id: String) -> String:
	var r := _sigil_lock(uid)
	if r == "":
		r = Sigils.unequip(s, uid, id)
	if r != "":
		return _refuse(r)
	top.banner(String(ScreenData.PART1_WORDS["unequipped"]) % String(Sigils.row(id)["name"]), ScreenData.SOUL)
	Sfx.play("ui_tick")
	_changed()
	save_requested.emit()
	return ""


## A dragged sigil {"sigil", "from": holder uid or -1} landed on unit `uid` (-1 = the inventory), or on
## its held sigil `with` (forged into it).
func drop_sigil(data: Dictionary, uid: int, with: String = "") -> void:
	var id := String(data["sigil"])
	var from := int(data.get("from", -1))
	if from >= 0 and (from != uid or with != ""):
		if act_unequip(from, id) != "":
			return
	if with != "":
		act_forge(uid, id, with)
	elif uid >= 0 and uid != from:
		equip_or_offer(uid, id)


## Buys the shop's sigil offer (Sigils.buy_offer()).
func act_buy_sigil() -> String:
	var r := Sigils.buy_offer(s)
	if r != "":
		return _refuse(r)
	Sfx.play("purchase")
	_changed(false)
	save_requested.emit()
	return ""


## Pins sigil `id` into the next run, or unpins it when it is the pinned one (Sigils.pin(); the Reliquary).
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
	var row := Sigils.row(id)
	if dragging >= 0 or row.is_empty():
		return
	var lines: Array = [String(row["desc"])]
	var kw := Sigils.keywords([id])  # A forged sigil's keywords.
	for k: String in kw:
		lines.append(Sigils.keyword_line(k, int(kw[k])))
	if kw.is_empty():
		lines.append(String(ScreenData.PART1_WORDS["carries"]) % Sigils.keyword_line(String(row["keyword"]), 1))
	if bool(row.get("global", false)):
		lines.append(String(ScreenData.PART1_WORDS["global"]))
	var m := s.meta.state if s.meta != null else null
	for evo: String in EvolutionData.EVOLUTIONS:
		var ev: Dictionary = EvolutionData.EVOLUTIONS[evo]
		if Sigils.parts(id).has(String(ev["sigil"])) and m != null and Evolutions.known(m, evo):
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
	if sel_sigil != "":  # A picked sigil goes onto the tapped unit.
		if here >= 0:
			equip_or_offer(here, sel_sigil)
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


## Detail card of what is at `slot`: its unit, or the marked ground of an empty cell.
func show_slot_detail(slot: UnitSlot) -> void:
	var id := String(Placement.marks(s.run_seed, s.wave).get(slot.cell, "")) if s != null and slot.is_board() and not fighting() else ""
	if slot.unit_uid() >= 0 or id == "":
		show_unit_detail(slot.unit_uid(), slot.get_global_rect())
		return
	var m: Dictionary = PlacementData.MARKS[id]
	show_text_detail(String(m["name"]), true, [String(m["desc"]), String(ScreenData.WORDS["mark_both"])], slot.get_global_rect())


## The card line of the marked cell `cell` for a unit fighting with data row `row` ([] = no mark there).
func mark_lines(cell: Vector2i, row: Dictionary) -> Array:
	var id := String(Placement.marks(s.run_seed, s.wave).get(cell, ""))
	if id == "":
		return []
	var m: Dictionary = PlacementData.MARKS[id]
	return [String(ScreenData.WORDS["mark_unit"]) % [m["name"], m["desc"]] if Placement.suits(id, row) else String(ScreenData.WORDS["mark_none"]) % m["name"]]


## Detail card of owned unit `uid` beside `rect` (hidden for -1).
func show_unit_detail(uid: int, rect: Rect2) -> void:
	if menu_open:  # A menu covers the screen: focus moving under it shows nothing.
		return
	var u := s.unit(uid) if s != null else {}
	if u.is_empty() or dragging >= 0:
		hide_detail()
		return
	var lines := unit_lines(String(u["kind"]), int(u["stars"]), Descent.unit_mult(s, u), Evolutions.row(u))
	if int(u["slot"]) < 0:
		var links: Dictionary = board.links.get(RunState.cell_of(u), {})  # Its neighbours now.
		if not links.is_empty():
			lines.append(String(ScreenData.WORDS["link_hint"]))
		lines.append_array(mark_lines(RunState.cell_of(u), Evolutions.row(u)))
	if s.sitting_out().has(uid):
		lines.append(String(ScreenData.WORDS["sits_out"]))
	var names := PackedStringArray()  # Its sigils' names.
	for g: String in u.get("sigils", []):
		names.append(String(Sigils.row(g).get("name", g)))
	lines.append((String(ScreenData.PART1_WORDS["slots"]) % [names.size(), Sigils.slots(u)]) + (": " + ", ".join(names) if not names.is_empty() else ""))
	var kw := Sigils.keywords(u.get("sigils", []))  # Its forged sigils' keywords.
	for k: String in kw:
		lines.append(Sigils.keyword_line(k, int(kw[k])))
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
	var kn := " and ".join(Synergies.kinships_of(kind).map(func(k: String) -> String: return String(SynergyData.KINSHIPS[k]["name"])))  # "Bone and Turncoats".
	var lines: Array = [
		"%d-star · Tier %d · %s Bone" % [stars, Shop.tier_of(kind), NumFmt.short(Shop.price(s, kind))],
		"%s · %s" % [kn, String(row.get("role", "")).capitalize()],
		"HP %s · DMG %s every %.1f s" % [NumFmt.short(float(row["hp"]) * mult), NumFmt.short(float(row["damage"]) * mult), float(row["interval"])],
	]
	if float(row.get("heal", 0.0)) > 0.0:
		lines.append("Heals %s" % NumFmt.short(float(row["heal"]) * mult))
	if float(row.get("ward", 0.0)) > 0.0:
		lines.append("Wards %s" % NumFmt.short(float(row["ward"]) * mult))
	lines.append("Range %s · x%.2f from stars" % [str(row["range"]), mult])
	lines.append_array(counter_lines(row))
	if PlacementData.NEIGHBOURS.has(kind) and Placement.enabled:
		lines.append(String(PlacementData.NEIGHBOURS[kind]["desc"]))
	if String(row.get("role", "")) == "skirmisher" and String(row.get("attack", "")) == "melee":
		lines.append(String(ScreenData.WORDS["leaps"]))
	lines.append(String(ScreenData.RITE_TEXT.get(String(row.get("rite", "")), "")))
	return lines


## ["Blade blows, strong on Light", "Swift body: weak to Shot, resists Soul"] for unit row `row` (RoleData.COUNTERS).
static func counter_lines(row: Dictionary) -> Array:
	var w := ScreenData.WORDS
	var kind := CombatResolver.blow(row)  # "blade" | "shot" | "soul".
	var body := CombatResolver.guard(row)  # "heavy" | "swift" | "light".
	var blows := String(w["blows"]) % kind.capitalize()
	var takes := PackedStringArray()  # What its body is weak to / resists.
	for k: String in RoleData.COUNTERS:
		var v := int((RoleData.COUNTERS[k] as Dictionary).get(body, 0))
		if v != 0:
			takes.append(String(w["weak_to" if v > 0 else "resists"]) % k.capitalize())
	for g: String in RoleData.COUNTERS[kind]:
		if int(RoleData.COUNTERS[kind][g]) > 0:
			blows += String(w["strong_on"]) % g.capitalize()
	return [blows, String(w["body"]) % [body.capitalize(), ", ".join(takes)]]


## The scouting lines of the next fight: how many foes of each body, and the blow kind that gains most
## against them ("" without a preview).
func scout() -> String:
	if _preview == null:
		return ""
	var n := {}  # Guard -> foes.
	for u: BattleUnit in _preview.units:
		if u.side == BattleUnit.ENEMY:
			var g := CombatResolver.guard(u.row)
			n[g] = int(n.get(g, 0)) + 1
	var parts := PackedStringArray()
	for g: String in ["heavy", "swift", "light"]:
		if n.has(g):
			parts.append("%d %s" % [int(n[g]), g.capitalize()])
	var best := ""  # The blow kind with the most foes it beats (less those that resist it).
	var best_v := 0
	for kind: String in RoleData.COUNTERS:
		var v := 0
		for g: String in RoleData.COUNTERS[kind]:
			v += int(RoleData.COUNTERS[kind][g]) * int(n.get(g, 0))
		if v > best_v:
			best_v = v
			best = kind
	var out := String(ScreenData.WORDS["scout"]) % "\n".join(parts)
	return out if best == "" else out + "\n" + String(ScreenData.WORDS["scout_best"]) % best.capitalize()


## The living foe of the next fight nearest to `at` (arena px), within FOE_PICK_PX; null = none (or a fight is on).
func foe_at(at: Vector2) -> BattleUnit:
	var best: BattleUnit = null
	var d := ScreenData.FOE_PICK_PX  # Nearest distance so far.
	if _preview == null:
		return null
	for u: BattleUnit in _preview.units:
		if u.side == BattleUnit.ENEMY and u.pos.distance_to(at) < d:
			d = u.pos.distance_to(at)
			best = u
	return best


## Detail card of foe `u` of the next fight: its numbers and what beats it.
func show_foe_detail(u: BattleUnit, rect: Rect2) -> void:
	var lines: Array = [String(u.row.get("role", "")).capitalize(),
			"HP %s · DMG %s every %.1f s" % [NumFmt.short(u.max_hp), NumFmt.short(u.damage), float(u.row["interval"])],
]
	lines.append_array(counter_lines(u.row))
	lines.append_array(mark_lines(u.cell, u.row))
	show_text_detail(String(u.row["name"]), false, lines, rect)


## Reads what every unit did in the finished `sim` into last_fight / last_foe (call before it is released).
func _recap(sim: BattleSim) -> void:
	last_fight = []
	last_foe = []
	for u: BattleUnit in sim.units:
		if int(u.vars.get("charm_home", u.side)) == BattleUnit.UNDEAD:
			last_fight.append([u.kind, String(u.row["name"]), u.stars, u.dealt, u.taken, u.healed])
		elif u.dealt > 0.0 and (last_foe.is_empty() or u.dealt > float(last_foe[1])):
			last_foe = [String(u.row["name"]), u.dealt]
	last_fight.sort_custom(func(a: Array, b: Array) -> bool: return float(a[3]) > float(b[3]))


## The resting text of the top bar's banner slot.
func idle_hint() -> String:
	if s == null or fighting():
		return ""
	if s.over:
		return String(ScreenData.WORDS["over_hint"])
	if choice_waits() != "":
		return String(ScreenData.WORDS[choice_waits() + "_hint"])
	if paused:
		return String(ScreenData.WORDS["resume"])
	if s.board_units().is_empty():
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
	_recap(sim)
	var res := Descent.finish(s, sim)
	_sums.append(str(sim.checksum()))
	_sim = null
	if check and bool(res["over"]) and _check_target == _check_goal:
		_check_played = _check_target - 1  # The bot part's run ended: the check is done after this fight.
	var won := bool(res["won"])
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
	var lost := int(res["lives_lost"])
	if lost > 0:
		top.banner(String(ScreenData.WORDS["life_lost" if lost == 1 else "lives_lost"]) % lost, ScreenData.CRIMSON)
	elif won and Economy.is_act_end(int(res["wave"])) and s.lives > 0:
		top.banner(String(ScreenData.WORDS["life_back"]), ScreenData.SOUL)
	if String(res["path_reward"]) != "":
		top.banner(String(ScreenData.WORDS["path_paid"]) % String(PathData.REWARDS[res["path_reward"]]["name"]), ScreenData.GOLD)
	if not (res.get("sigils", []) as Array).is_empty():
		classes.sigil_news = classes.tab != "sigils"
	for g: String in res.get("sigils", []):  # Sigils dropped (Part I; equipped in the sigil panel).
		top.banner("%s: %s" % [String(ScreenData.WORDS["sigil"]), String(Sigils.row(g).get("name", g))], ScreenData.GOLD)
	for k: String in _open_classes():
		if not open_before.has(k):
			top.banner("New: %s" % String(UnitData.UNITS[k]["name"]), ScreenData.SOUL)
			Sfx.play("chest_open")
	if bool(res["over"]):
		top.banner(String(ScreenData.WORDS["run_over"]), ScreenData.CRIMSON, ScreenData.BANNER_S * 2.0)
	fight_applied.emit(s)  # SAVE HOOK: the save system writes the state here.
	if bool(res["over"]) and not check:
		run_over.emit.call_deferred()  # The Shell shows the results card.
	_hold = ScreenData.RESULT_HOLD_S
	_countdown = CombatData.MARCH_ON_PAUSE_S if (s.march_on or bot) and started and not s.over else -1.0  # The bot marches on by itself.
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


## The bot's turn before a fight (exactly RunBot.play_run()'s loop body).
func _bot_turn() -> void:
	RunBot.turn(s)


# =====================================================================================
# Trials and feats
# =====================================================================================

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


## Plays Oath trial `id` on the board (Trials.sim(), wave by wave; nothing of the run changes). Refused mid-fight.
func act_trial(id: String) -> String:
	if not TrialData.TRIALS.has(id):
		return "Unknown"
	if fighting() or not _trial.is_empty():
		return _refuse(String(MenuData.VAULT_WORDS["busy"]))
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
	board.view.set_marks({})  # A trial's board is fixed: no marks.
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


## Scripted actions on a throwaway run, then a bot run to its end.
func _run_check() -> void:
	print("AUTOTEST SCREEN seed=%d fights=%d" % [_flag_seed, _check_goal])
	var nf := NumFmt.check()
	_expect(nf == "", "number format " + nf)
	bot = false
	_check_actions()  # Landscape (the window's layout headless).
	Orientation.forced = "portrait"  # The same actions and the bot run through the portrait screen (DECISIONS P8).
	_fit_layout()
	_check_layouts()
	_check_actions()
	bot = true
	_sums.clear()
	_check_target = _check_goal
	_check_played = 0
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
	s.sigils.append(SigilData.ORDER[0])  # One sigil for the inventory row, taken back below.
	classes.show_tab("sigils")
	var chip := classes.sigils.chip("sigil", 0)  # Its chip, full size at once (a later jump makes the next tap miss).
	_expect(chip != null and minf(chip.custom_minimum_size.x, chip.custom_minimum_size.y) >= ScreenData.P_BUTTON_H, "portrait: touch-sized sigil chips as the tab opens")
	s.sigils.erase(SigilData.ORDER[0])
	classes.show_tab("army")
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
	s.bone = 20.0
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
	_expect(top._lives.text == String(ScreenData.WORDS["lives"]) % [s.lives, s.max_lives()] and top._income.text.begins_with("+"), "lives and income in the top bar")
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
	for cell: Vector2i in Placement.marks(s.run_seed, s.wave):
		hide_detail()
		show_slot_detail(board.cells[cell])
		_expect(detail.visible, "a card on the marked cell %s" % str(cell))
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
	_check_round()
	print("screen: actions %s (%d checks)" % ["ok" if _fails.is_empty() else "FAIL", _checks])


## A throwaway run with the default test board at `stars` stars, next fight wave `w`, on MetaState `m` (null = none).
func _check_run(w: int, m: MetaState, stars: int = 1) -> RunState:
	var r := RunState.new_run(_flag_seed + 2000, MetaModifiers.of(m) if m != null else null)
	r.units.clear()
	for e: Dictionary in BoardData.TEST_BOARDS["default"]:
		var u := r.add_unit(String(e["kind"]), stars, 0, -1)
		u["cell"] = [(e["cell"] as Vector2i).x, (e["cell"] as Vector2i).y]
	r.wave = w
	r.best_wave = w - 1
	start(r)
	return r


## One round through the screen (DECISIONS Z1): a lost fight costs a life and the next fight is the next
## wave; the run's last life ends it, Fight is refused after.
func _check_round() -> void:
	var r := _check_run(40, null)
	var lives := r.lives
	_expect(act_fight() == "" and fighting(), "a round's fight starts")
	_sim.run()
	_sim.winner = BattleUnit.ENEMY
	_on_fight_done()
	_expect(r.wave == 41 and r.lives == lives - ShopData.LIFE_LOSS_BOSS and r.losses == 1, "a lost boss fight costs %d lives and moves on" % ShopData.LIFE_LOSS_BOSS)
	_expect(r.boon_picks == 1 and act_fight() == String(ScreenData.WORDS["boon"]) and not fighting(), "Fight waits for the boon pick")
	_expect(act_boon("nonsense") != "" and act_boon(String(r.boon_offer[0])) == "" and r.boons.size() == 1, "pick a boon")
	act_tab("classes")
	classes.show_tab("recap")
	_expect(last_fight.size() >= 1 and classes._recap.get_child_count() >= last_fight.size(), "the Fight tab lists the last fight")
	classes.show_tab("army")
	act_tab("classes")
	_hold = 0.0
	_changed()
	_expect(scout() != "" and foe_at(_preview.units[-1].pos) != null, "scouting the next fight")
	r.wave = 38  # Cursed Ground's wave of the stage.
	_changed()
	_expect(act_fight() == String(ScreenData.WORDS["path"]) and not fighting() and idle_hint() == String(ScreenData.WORDS["path_hint"]), "Fight waits for the path")
	var calm := _preview.units[-1].max_hp  # The last foe's HP on the normal wave.
	_expect(act_path("nonsense") != "" and act_path("cursed") == "" and _preview.units[-1].max_hp > calm and board._phase.text.begins_with("Cursed Ground"), "Cursed Ground shows on the board")
	r.units.clear()  # Spirit at its top tier: Fight waits for its vow, the row swaps it.
	for i in 3:
		r.add_unit(["mage", "banshee", "frost_wraith"][i], 3, 0, -1)["cell"] = [i, 3]
	r.units[0]["evo"] = "lich"
	r.necro_level = maxi(r.necro_level, 6)  # Room for all three (the evolved one costs 2).
	_changed()
	_expect(act_fight() == String(ScreenData.WORDS["vow"]) and not fighting() and idle_hint() == String(ScreenData.WORDS["vow_hint"]), "Fight waits for the vow")
	_expect(act_vow("bone", "bone_fury") != "" and act_vow("spirit", "open_veil") == "" and act_vow("spirit", "half_seen") == "" and r.vows["spirit"] == "half_seen", "choose and swap a vow")
	_expect(kin.row_button("spirit").custom_minimum_size.y >= (ScreenData.P_BUTTON_H if portrait else ScreenData.RAIL_BOND_ROW_H) and kin.row_button("bone").flat, "the vow's row is a full-size button")
	r.lives = 1
	_expect(act_fight() == "", "the last life's fight")
	_expect(act_vow("spirit", "open_veil") != "" and r.vows["spirit"] == "half_seen", "no swap during a fight")
	_sim.run()
	_sim.winner = BattleUnit.ENEMY
	_on_fight_done()
	_expect(r.over and r.lives == 0 and idle_hint() == String(ScreenData.WORDS["over_hint"]), "the run is over at 0 lives")
	_expect(act_fight() == String(ScreenData.WORDS["run_over"]) and not fighting(), "Fight refused once the run is over")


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
	# Forging: a full unit asks first, Forge joins the two, a forged sigil takes no third.
	var a := r.add_unit("archer", 1, 0, 1)
	var au := int(a["uid"])
	r.sigils = ["necrotic_vigor", "bound_souls", "overclock"]
	act_equip(au, "necrotic_vigor")
	pick_sigil("bound_souls")
	on_slot_pressed(shop.slots[1])
	_expect(sel_sigil == "bound_souls" and selected == au and sigils.forge_button.visible, "a full unit offers the forge")
	sigils.forge_button.pressed.emit()
	_expect(a["sigils"] == ["necrotic_vigor+bound_souls"] and r.sigils == ["overclock"] and not sigils.forge_button.visible, "forge two sigils")
	_expect(act_equip(au, "overclock") != "" and act_forge(au, "overclock", "necrotic_vigor+bound_souls") != "", "a forged sigil takes no third")
	show_sigil_detail("necrotic_vigor+bound_souls", Rect2(), au)
	hide_detail()
	r.sigils = ["bound_souls"]
	r.wave = (SigilData.SHOP_FROM_ACT - 1) * FormationData.WAVES_PER_STAGE * 3 + 1  # The first wave the shop sells sigils.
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
	var pick := [0, 0, -1]  # [wave, stars, cast tick]: the first probe fight whose meter fills mid-fight.
	for pw: int in ScreenData.CHECK_CAST_WAVES:
		for plv: int in ScreenData.CHECK_CAST_STARS:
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


## The endgame through the screen, on the Shell's MetaState `m` (Shell._check_endgame() calls it after a
## Lichdom): a wave past 450 mixes two acts with nothing to enter and keeps the record; an Oath trial on the
## board. Returns the trial's result as the screen reported it.
func check_endgame(m: MetaState) -> Dictionary:
	var last := LastClaim.last_wave()
	var r := _check_run(last + 1, m, 3)
	top.refresh()
	_expect(top._wave.text.begins_with(String(ScreenData.WORDS["claim_label"]).get_slice(" ·", 0)), "past wave %d the label names the Last Claim" % last)
	_expect(act_fight() == "" and _sim.act.contains("+"), "a wave past %d mixes two acts" % last)
	_sim.run()
	_sim.winner = BattleUnit.UNDEAD
	_on_fight_done()
	_expect(r.wave == last + 2 and m.last_claim_best >= 1, "the record past %d is kept (%d)" % [last, m.last_claim_best])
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
	var ref := RunBot.play(_flag_seed, s.fights, false)
	for f: String in _fails:
		print("screen: FAIL " + f)
	print("screen: fights=%d best_wave=%d wave=%d lives=%d over=%s bone=%.0f necro_level=%d bosses=%s" % [s.fights, s.best_wave,
			s.wave, s.lives, s.over, s.bone, s.necro_level, str(s.bosses_cleared)])
	print("screen: checksum=%d bot_checksum=%d matches_bot=%s" % [sum, ref, "yes" if sum == ref else "NO"])
	print("AUTOTEST DONE")
	get_tree().quit(0 if _fails.is_empty() and sum == ref else 1)
