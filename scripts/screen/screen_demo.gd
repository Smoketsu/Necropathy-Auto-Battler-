## ScreenDemo: plays a ScreenDemoData script on the main screen with REAL
## input events (mouse moves, presses and releases, key presses fed through
## Input.parse_input_event(), so they travel the viewport like a player's),
## and saves screenshots (`--screen-shots=DIR`). Started by
## `--screen-demo=<id>` (MainScreen). Meant for xvfb runs and for later
## agents testing the screen; a played game never creates it. Uses real time
## for waits; the fights stay seeded per wave as always.
class_name ScreenDemo
extends Node

## The screen it drives.
var screen: MainScreen = null
## ScreenDemoData.SCRIPTS id.
var script_id: String = ""
## Screenshot folder (--screen-shots=DIR; "" = shots skipped).
var _shots: String = ""
## Steps of the script.
var _steps: Array = []
## Index of the current step.
var _i: int = 0
## Seconds left in a "wait" step.
var _wait: float = 0.0
## Seconds the current step has been blocking (WAIT_CAP_S guard).
var _blocked: float = 0.0
## Pending drag: remaining mouse positions (the press is done, the release ends it).
var _drag: Array[Vector2] = []
## A pending press-release in the next frames: 0 = none, 2 = press now, 1 = release now.
var _click: int = 0
## Last mouse position sent (viewport px).
var _mouse: Vector2 = Vector2.ZERO
## Where the pending click lands (layout px).
var _click_at: Vector2 = Vector2.ZERO


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_steps = ScreenDemoData.SCRIPTS.get(script_id, [["quit"]])
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--screen-shots="):
			_shots = a.get_slice("=", 1)
			DirAccess.make_dir_recursive_absolute(_shots)
	print("DEMO %s: %d steps" % [script_id, _steps.size()])


func _process(delta: float) -> void:
	if screen == null or screen.s == null:
		return
	if not _drag.is_empty():
		var p: Vector2 = _drag.pop_front()
		_motion(p, true)
		if _drag.is_empty():
			_button(p, false)
		return
	if _click == 2:
		_button(_click_at, true)
		_click = 1
		return
	if _click == 1:
		_button(_click_at, false)
		_click = 0
		return
	if _i >= _steps.size():
		return
	var st: Array = _steps[_i]
	if _step(st, delta):
		_i += 1
		_blocked = 0.0
	else:
		if int(_blocked / ScreenDemoData.PROGRESS_S) != int((_blocked + delta) / ScreenDemoData.PROGRESS_S):
			print("DEMO waiting at step %d %s: wave=%d fights=%d fighting=%s idle=%s" % [_i, str(st),
					screen.s.wave, screen.s.fights, screen.fighting(), screen.idle()])
		_blocked += delta
		if _blocked > ScreenDemoData.WAIT_CAP_S:
			print("DEMO timeout at step %d %s" % [_i, str(st)])
			get_tree().quit(1)


## Runs step `st`; true when it is finished.
func _step(st: Array, delta: float) -> bool:
	var op := String(st[0])
	match op:
		"wait":
			if _wait <= 0.0:
				_wait = float(st[1])
			_wait -= delta
			if _wait > 0.0:
				return false
			_wait = 0.0
		"click":
			_click_at = _at(String(st[1]))
			_motion(_click_at, false)
			_click = 2
		"hover":
			_motion(_at(String(st[1])), false)
		"drag":
			var a := _at(String(st[1]))
			var b := _at(String(st[2]))
			_motion(a, false)
			_button(a, true)
			for k in ScreenDemoData.DRAG_STEPS:
				_drag.append(a.lerp(b, float(k + 1) / float(ScreenDemoData.DRAG_STEPS)))
		"key", "press":
			var keys: Array = ScreenData.ACTIONS[String(st[1])][0] if op == "key" else [int(st[1])]
			for pressed: bool in [true, false]:
				var ev := InputEventKey.new()
				ev.physical_keycode = int(keys[0]) as Key
				ev.keycode = ev.physical_keycode
				ev.pressed = pressed
				Input.parse_input_event(ev)
		"idle":
			return screen.idle()
		"fighting":
			return screen.fighting()
		"until_wave":
			return (screen.s.wave >= int(st[1]) or screen.s.over) and not screen.fighting()
		"until_over":
			return screen.s.over and not screen.fighting()
		"best_wave":
			screen.s.best_wave = maxi(screen.s.best_wave, int(st[1]))  # Screenshot shortcut only.
			screen.refresh_all()
		"buy":  # The open Ossuary buys one level of row `st[1]` (as its button would).
			var sh := screen.get_parent() as Shell
			if sh != null and sh.menu is OssuaryScreen:
				(sh.menu as OssuaryScreen).buy(String(st[1]))
		"wheel":  # Menus: `st[1]` wheel notches down (negative = up) over the middle of the screen.
			_motion(Vector2(640, 380), false)
			for _k in absi(int(st[1])):
				for pressed: bool in [true, false]:
					var wev := InputEventMouseButton.new()
					wev.position = _mouse
					wev.global_position = _mouse
					wev.button_index = MOUSE_BUTTON_WHEEL_DOWN if int(st[1]) > 0 else MOUSE_BUTTON_WHEEL_UP
					wev.pressed = pressed
					Input.parse_input_event(wev)
		"jump":
			_jump(int(st[1]), String(st[2]), int(st[3]))
		"loadout", "grant", "know", "unevolve", "bone", "relic", "meta_ash":
			_part1(op, st)
		"ever", "phyl", "mastery":
			_endgame(op, st)
		"trial":
			screen.act_trial(String(st[1]))
		"no_trial":
			return screen.trial_label() == ""
		"open", "close", "resize":
			_menus(op, st)
		"rects":  # Prints the rects (layout px) of the named targets: browser drivers tap there.
			for t: Variant in st.slice(1):
				var r := screen.target_rect(String(t))
				print("DEMO rect %s %d %d %d %d" % [String(t), int(r.position.x), int(r.position.y), int(r.size.x), int(r.size.y)])
		"bot":
			screen.bot = bool(st[1])
		"fast":
			screen.fast = bool(st[1])
		"fast_to":
			screen.fast = true
			screen.fast_stop = int(st[1])
		"march":
			if screen.s.march_on != bool(st[1]):
				screen.act_march()
		"shot":
			if _shots == "":  # No folder (the Web build): announce it and hold, so a browser driver can take the picture.
				if _wait <= 0.0:
					print("DEMO at %s" % String(st[1]))
					_wait = ScreenDemoData.WEB_SHOT_HOLD_S
				_wait -= delta
				if _wait > 0.0:
					return false
				_wait = 0.0
			if _shots != "":
				var path := _shots.path_join(String(st[1]) + ".png")
				get_viewport().get_texture().get_image().save_png(path)
				print("DEMO shot %s" % path)
		"quit":
			print("DEMO done: wave=%d best_wave=%d fights=%d" % [screen.s.wave, screen.s.best_wave, screen.s.fights])
			get_tree().quit(0)
	return true


## Screenshot shortcut (demos only, never a game rule): replaces the board with
## test board `board_id` (BoardData.TEST_BOARDS) at 3 stars, the first class
## with an evolution evolved, the Necromancer at the top level, and sets the
## next fight to wave `wave` (best wave = wave - 1). `level` is the old class
## level the scripts were written for (class levels are gone, DECISIONS Z5):
## the demo's scratch MetaState gets the Phylacteries worth the same power
## (1.08^(level-1) ~ 1.25^n), so a late fight still lasts on screen.
func _jump(wave: int, board_id: String, level: int) -> void:
	var s := screen.s
	s.units.clear()
	var evolved := false  # One evolved unit (the gold ring, cap cost 2).
	for e: Dictionary in BoardData.TEST_BOARDS[board_id]:
		var k := String(e["kind"])
		var u := s.add_unit(k, 3, 0, -1)
		u["cell"] = [(e["cell"] as Vector2i).x, (e["cell"] as Vector2i).y]
		var evos := Evolutions.of_class(k)
		if not evolved and not evos.is_empty() and not EvolutionData.EVOLUTIONS[evos[0]].has("partner"):
			u["evo"] = String(evos[0])
			evolved = true
	if s.meta.state != null:
		s.meta.state.phylacteries_total = roundi(float(maxi(level, 1) - 1) * log(1.08) / log(LichdomData.PHYLACTERY_MULT))
	s.necro_level = ShopData.NECRO_LEVEL_MAX
	s.wave = wave
	s.best_wave = wave - 1
	screen._changed()


## Part I screenshot shortcuts (demos only, never a game rule): "loadout" [commander, ultimate] sets the
## MetaState's picks, "grant" [sigil] adds one to the inventory, "know" [evolution] marks a recipe found,
## "unevolve" clears every evolution, "bone" [n] sets the Bone, "relic" [id] owns and equips a relic,
## "meta_ash" [n] sets the Soul Ash. Each refreshes the screen.
func _part1(op: String, st: Array) -> void:
	var s := screen.s
	var m := s.meta.state
	match op:
		"loadout":
			m.commander = String(st[1])
			m.ultimate = String(st[2])
		"grant":
			Sigils.grant(s, String(st[1]))
		"know":
			m.evolutions.append(String(st[1]))
		"unevolve":
			for u: Dictionary in s.units:
				u["evo"] = ""
		"bone":
			s.bone = float(st[1])
		"relic":
			m.owned.append(String(st[1]))
			m.relics.append(String(st[1]))
		"meta_ash":
			m.soul_ash = int(st[1])
	screen.refresh_all()


## Endgame screenshot shortcuts (demos only, never a game rule): "ever" [w] sets the lifetime best wave (opens a
## Lichdom), "phyl" [n] gives n Phylacteries earned, "mastery" [class, level] sets a class mastery. Each
## refreshes the screen.
func _endgame(op: String, st: Array) -> void:
	var m := screen.s.meta.state
	match op:
		"ever":
			m.best_wave_ever = maxi(m.best_wave_ever, int(st[1]))
		"phyl":
			m.phylacteries_total += int(st[1])
		"mastery":
			m.masteries[String(st[1])] = int(st[2])
	screen.refresh_all()


## Centre of target `t` in viewport px; "button:<text>" = a Button with that text in the open menu.
func _at(t: String) -> Vector2:
	if t.begins_with("button:"):
		var sh := screen.get_parent() as Shell
		var b: Button = null
		if sh != null and sh.menu != null and is_instance_valid(sh.menu):
			b = _find_button(sh.host, t.get_slice(":", 1))  # The open menu first (the rail has an Ossuary button too).
		if b == null:
			b = _find_button(get_tree().root, t.get_slice(":", 1))
		if b != null:
			return get_viewport().get_screen_transform() * b.get_global_rect().get_center()
	var r := screen.target_rect(t)
	if r.size == Vector2.ZERO:
		print("DEMO unknown target %s" % t)
	return get_viewport().get_screen_transform() * r.get_center()


## The first visible Button under `n` whose text is `text` (menus), or null.
static func _find_button(n: Node, text: String) -> Button:
	if n is Button and (n as Button).text == text and (n as Button).is_visible_in_tree():
		return n
	for c in n.get_children():
		var b := _find_button(c, text)
		if b != null:
			return b
	return null


func _motion(p: Vector2, held: bool) -> void:
	var ev := InputEventMouseMotion.new()
	ev.position = p
	ev.global_position = p
	ev.relative = p - _mouse  # Godot starts a drag from the summed relative motion.
	_mouse = p
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if held else 0
	Input.parse_input_event(ev)


func _button(p: Vector2, pressed: bool) -> void:
	var ev := InputEventMouseButton.new()
	ev.position = p
	ev.global_position = p
	ev.button_index = MOUSE_BUTTON_LEFT
	ev.pressed = pressed
	ev.button_mask = MOUSE_BUTTON_MASK_LEFT if pressed else 0
	Input.parse_input_event(ev)


## Menu and window steps (the portrait demo): ["open", id] opens a menu through the Shell (title, ossuary,
## loadout, trials, codex, settings, results: a results card of a made-up ended run, confirm: a confirm dialog), ["close"] closes
## it, ["resize", w, h] resizes the window (a rotation: the layout follows, Orientation).
func _menus(op: String, st: Array) -> void:
	var sh := screen.get_parent() as Shell
	if op == "resize":
		screen.get_tree().root.size = Vector2i(int(st[1]), int(st[2]))
		return
	if sh == null:
		return
	if op == "close":
		sh.close_menu()
		return
	match String(st[1]):
		"title":
			sh.open_title(false)
		"ossuary":
			sh.open_ossuary()
		"loadout":
			sh.open_loadout()
		"trials":
			sh.open_trials()
		"codex":
			sh.open_codex()
		"settings":
			sh.open_settings()
		"results":
			sh.close_menu()
			var fake := RunState.new()  # A made-up ended run (never the one on screen).
			fake.result = {"wave": 23, "start": 1, "rounds": 25, "bosses": 2, "ash": 31, "best_before": 19, "abandoned": false}
			sh._open(RunOverCard.make(sh, fake))
		"confirm":
			ConfirmDialog.ask(sh.host, String(MenuData.ABANDON_ASK[0]), String(MenuData.ABANDON_ASK[1]) % "12", String(MenuData.ABANDON_ASK[2]), func() -> void: pass)

