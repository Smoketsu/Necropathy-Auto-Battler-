## Shell: the app around the main screen (milestone 3 wiring). It owns the
## MetaState, loads the save at start (SaveGame.load_save(); nothing under
## --autotest), pays the offline estimate (Offline.collect()) and shows its
## card, hands the RunState to MainScreen.start(), and saves after every
## applied fight (MainScreen.fight_applied), after every Ossuary / picker
## change, on quit, on focus loss and when the Web page is hidden. It answers
## the screen's menu / Ossuary / Reckon requests and owns the menus (TitleMenu,
## OssuaryScreen, SettingsScreen, OfflineCard, the Reckon ConfirmDialog); at
## most one is open, and while it is the screen is paused (set_menu_open()).
##
## "Between descents" (`between`): from a fresh save, a New game or a
## Reckoning until the first fight or the Ossuary's Descend. Only then may
## the difficulty / Oath pickers change (they live in MetaState and the run
## reads them live), and closing the Ossuary rebuilds the still untouched
## descent so start-of-descent rows bought there (Head Start, Fate's Thread,
## Chosen Vanguard) apply to it (DECISIONS V2). Every rule goes through the
## meta API (Prestige, Ossuary, Offline, SaveGame); the Shell computes nothing.
## Under --screen-check it first runs its own checks (check_meta(); the save /
## load part only with --meta-save, on a scratch file it deletes).
class_name Shell
extends Control

## The meta save (Soul Ash, Ossuary, records).
var meta: MetaState = null
## The main screen.
var screen: MainScreen = null
## True between descents (see the header).
var between: bool = false
## The open menu (null = none).
var menu: Control = null
## The Web page's visibilitychange callback (kept alive: JavaScriptBridge holds only a weak link).
var _js_hide: JavaScriptObject = null
## True when the launch flags drive the screen (check, demo, bot): no title menu, no offline card, no save read or written.
var _scripted: bool = false
## Full-screen parent of every menu and dialog, on a CanvasLayer above the main
## screen (the battle view draws its bars and effects with raised z_index).
var host: Control = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UiTheme.get_theme()
	UiMotion.install()
	TouchSupport.install(self)
	var args := OS.get_cmdline_user_args()
	for a: String in args:
		if a.begins_with("--screen-"):
			_scripted = true
	screen = MainScreen.new()
	add_child(screen)
	var layer := CanvasLayer.new()  # Menus above everything the screen draws.
	layer.layer = MenuData.MENU_LAYER
	add_child(layer)
	host = Control.new()
	host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.theme = theme
	layer.add_child(host)
	screen.fight_applied.connect(func(_s: RunState) -> void:
		if screen.s.fights > 0:
			between = false  # The descent has begun: the pickers lock (DECISIONS V2, W2).
		save())
	screen.save_requested.connect(save)
	screen.menu_requested.connect(open_title.bind(false))
	screen.ossuary_requested.connect(open_ossuary)
	screen.reckon_requested.connect(ask_reckon)
	if screen.check:
		check_meta()
	var d := {} if _scripted else SaveGame.load_save()  # {} = no save (or the autotest, or a scripted demo / bot run).
	meta = d.get("meta", MetaState.new()) as MetaState
	var run: RunState = d.get("run") as RunState
	if run == null:
		run = RunState.new_run(MainScreen.launch_seed(), MetaModifiers.of(meta))
		between = true
	var card := Offline.collect(run, int(d.get("away_s", 0)))
	screen.start(run)
	_watch_page()
	if _scripted:
		return
	if int(card["waves"]) > 0 or bool(d.get("from_backup", false)):
		card["from_backup"] = bool(d.get("from_backup", false))
		_open(OfflineCard.make(self, card))
	else:
		open_title(true)
	save()


## Writes the save now (a no-op under the autotest without --meta-save).
func save() -> void:
	if meta != null and screen != null and screen.s != null and not _scripted:  # Checks, demos and bot runs play throwaway runs.
		SaveGame.save(meta, screen.s)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_WM_CLOSE_REQUEST, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			save()


## Web build: saves when the page is hidden (tab switch, phone lock, closing the tab).
func _watch_page() -> void:
	if not OS.has_feature("web"):
		return
	_js_hide = JavaScriptBridge.create_callback(func(_a: Array) -> void: save())
	var doc := JavaScriptBridge.get_interface("document")
	doc.addEventListener("visibilitychange", _js_hide)
	JavaScriptBridge.get_interface("window").addEventListener("pagehide", _js_hide)


# =====================================================================================
# Menus (at most one open; the screen pauses under it)
# =====================================================================================

## Opens `m` over the screen (closing any open menu first).
func _open(m: Control) -> void:
	if menu != null and is_instance_valid(menu):
		menu.queue_free()
	menu = m
	host.add_child(m)
	screen.set_menu_open(true)
	m.tree_exited.connect(_on_menu_gone.bind(m))


## A menu left the tree: the screen comes back unless another menu replaced it.
func _on_menu_gone(m: Control) -> void:
	if menu == m:
		menu = null
		if is_inside_tree():
			screen.set_menu_open(false)


## Closes the open menu (with its motion).
func close_menu() -> void:
	if menu != null and is_instance_valid(menu) and not UiMotion.is_closing(menu):
		UiMotion.close(menu, menu.queue_free)


## The title menu at launch (`at_launch`) or the pause menu (Menu button / Esc).
func open_title(at_launch: bool) -> void:
	_open(TitleMenu.make(self, at_launch))


## The Ossuary (from the title menu, the rail, or right after a Reckoning).
func open_ossuary() -> void:
	_open(OssuaryScreen.make(self))


## The Settings screen.
func open_settings() -> void:
	_open(SettingsScreen.make(self))


## The Loadout (Commander, ultimate, relics; `from_ossuary`: Back returns there).
func open_loadout(from_ossuary: bool = false) -> void:
	_open(LoadoutScreen.make(self, from_ossuary))


## The Codex (units, evolutions, Commanders, lifetime records).
func open_codex() -> void:
	_open(CodexScreen.make(self))


## True on a fresh descent with no Commander picked yet (Continue opens the Loadout first; DECISIONS W2).
func wants_loadout() -> bool:
	return between and screen.s.fights == 0 and meta.commander == "" and not _scripted


## Closing the Ossuary between descents: rebuild the untouched descent so rows
## bought there that act at the start (Head Start...) apply, then leave "between".
func descend() -> void:
	if between and screen.s.fights == 0:
		var s := RunState.new_run(screen.s.run_seed, MetaModifiers.of(meta))  # Same seed: nothing happened yet.
		screen.start(s)
	between = false
	save()


## The Ossuary or a picker changed the meta: save, refresh the screen.
func meta_changed() -> void:
	save()
	screen.refresh_all()


# =====================================================================================
# Reckoning, new game, restore
# =====================================================================================

## The Reckon confirm dialog (Cancel focused): what you get, what resets, what stays.
func ask_reckon() -> void:
	var pv := Prestige.preview(screen.s)
	if not bool(pv["open"]) or menu != null:
		return
	var d := ConfirmDialog.ask(host, String(MenuData.RECKON_ASK[0]), MenuData.RECKON_BODY % NumFmt.short(int(pv["ash"])),
			String(MenuData.RECKON_ASK[1]), reckon)
	screen.set_menu_open(true)
	d.closed.connect(func(ok: bool) -> void:
		if not ok:
			screen.set_menu_open(false))


## Reckons now (Prestige.reckon()), starts the new descent, opens the Ossuary between descents.
func reckon() -> void:
	var before := meta.soul_ash
	var s := Prestige.reckon(screen.s)
	if s == null:
		screen.set_menu_open(false)
		return
	screen.start(s)
	between = true
	save()
	screen.top.banner(MenuData.RECKONED % NumFmt.short(meta.soul_ash - before), ScreenData.GOLD, ScreenData.BANNER_S * 2.0)
	Sfx.play("chest_open")
	screen.set_menu_open(false)
	open_ossuary()


## New game (Settings, confirmed there): a fresh MetaState and descent, saved over the old.
func new_game() -> void:
	meta = MetaState.new()
	screen.start(RunState.new_run(MainScreen.launch_seed(), MetaModifiers.of(meta)))
	between = true
	save()


## Reloads meta and descent from the save file (after a save-code restore). False when it does not load.
func reload() -> bool:
	var d := SaveGame.load_save()
	if d.is_empty():
		return false
	meta = d["meta"] as MetaState
	var run: RunState = d["run"] as RunState
	between = run == null
	if run == null:
		run = RunState.new_run(MainScreen.launch_seed(), MetaModifiers.of(meta))
	screen.start(run)
	return true


# =====================================================================================
# Headless checks (--autotest --screen-check): Reckon, Ossuary buy / refund, save / load
# =====================================================================================

## The meta actions through the Shell's own paths, on a scratch save path;
## results go into the screen check's tally (its exit code).
func check_meta() -> void:
	var main_path := SaveGame.path
	var back_path := SaveGame.backup_path
	SaveGame.path = "user://screen_check_save.json"
	SaveGame.backup_path = "user://screen_check_save.bak.json"
	meta = MetaState.new()
	var s := RunState.new_run(7, MetaModifiers.of(meta))
	screen.start(s)
	screen._expect(screen.act_reckon() != "", "reckon refused before wave %d" % MetaData.RECKON_WAVE)
	s.best_wave = 40
	s.wave = 41
	screen.boss.refresh()
	screen._expect(not screen.boss.reckon_button.disabled, "reckon button opens at the best wave")
	var want := int(Prestige.preview(s)["ash"])
	reckon()
	screen._expect(meta.soul_ash == want and screen.s != s and screen.s.wave == 1, "reckon pays %d Soul Ash and starts a descent" % want)
	screen._expect(menu is OssuaryScreen and between, "the Ossuary opens between descents")
	var oss := menu as OssuaryScreen
	var ash0 := meta.soul_ash
	screen._expect(oss.buy("sharpened_bones") and meta.level("sharpened_bones") == 1 and meta.soul_ash < ash0, "ossuary buy")
	screen._expect(oss.pick_difficulty("lich") and meta.difficulty == "lich", "difficulty picker between descents")
	oss.refund()  # Under the autotest the confirm dialog is skipped (UiMotion off; see OssuaryScreen.refund()).
	screen._expect(meta.level("sharpened_bones") == 0 and meta.soul_ash == ash0, "ossuary refund all")
	# The Loadout between descents (DECISIONS W2): pick a Commander and an ultimate, buy and slot a relic.
	open_loadout(true)
	var lo := menu as LoadoutScreen
	screen._expect(lo.pick("gravecaller") == "" and meta.commander == "gravecaller", "pick a Commander")
	screen._expect(lo.pick("barrow_warden") != "" and meta.commander == "gravecaller", "a locked Commander is refused")
	lo.tab = "ultimate"
	screen._expect(lo.pick("dread_rally") == "" and meta.ultimate == "dread_rally", "pick an ultimate")
	lo.tab = "relics"
	meta.soul_ash += Loadout.price("bone_abacus")
	screen._expect(lo.buy("bone_abacus") == "" and meta.owned.has("bone_abacus"), "buy a relic")
	screen._expect(lo.toggle_relic("bone_abacus") == "" and meta.relics.has("bone_abacus"), "slot a relic")
	screen._expect(lo.toggle_relic("hollow_crown") != "", "an unowned relic is refused")
	screen.refresh_all()
	screen._expect(screen.commander._name.text == String(CommanderData.COMMANDERS["gravecaller"]["name"]), "the rail shows the Commander")
	open_ossuary()
	descend()
	var probe := OssuaryScreen.make(self)  # Never added: only its picker rule is asked.
	screen._expect(not between and not probe.pick_difficulty("initiate"), "pickers locked in a descent")
	probe.free()
	menu.queue_free()
	menu = null
	screen.set_menu_open(false)
	if not SaveGame.can_write():  # user:// stays untouched under the autotest unless --meta-save.
		print("screen: save / load checks skipped (pass --meta-save)")
		SaveGame.path = main_path
		SaveGame.backup_path = back_path
		print("screen: meta actions %s" % ("ok" if screen._fails.is_empty() else "FAIL"))
		return
	screen.s.bone = 123
	var err := SaveGame.write(meta, screen.s, SaveGame.now())
	var d := SaveGame.read(SaveGame.now())
	screen._expect(err == OK and not d.is_empty() and (d["run"] as RunState).bone == 123 and (d["meta"] as MetaState).difficulty == "lich",
			"save then load")
	var code := SaveBackup.export_code()
	screen._expect(code.begins_with(SaveBackupData.CODE_PREFIX) and SaveBackup.decode(code) != "", "save code round trip")
	screen._expect(SaveBackup.decode("nonsense") == "", "bad save code refused")
	for p: String in [SaveGame.path, SaveGame.backup_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	SaveGame.path = main_path
	SaveGame.backup_path = back_path
	print("screen: meta actions %s" % ("ok" if screen._fails.is_empty() else "FAIL"))
