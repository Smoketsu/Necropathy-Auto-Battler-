## Shell: the app around the main screen. It owns the MetaState, loads the
## save at start (SaveGame.load_save(); nothing under --autotest), hands the
## RunState to MainScreen.start(), and saves after every applied fight
## (MainScreen.fight_applied), after every Ossuary / picker change, on quit, on
## focus loss and when the Web page is hidden. It answers the screen's menu /
## Ossuary requests and its run_over signal (the RunOverCard), and owns the
## menus (TitleMenu, OssuaryScreen, SettingsScreen, RunOverCard, TrialsScreen,
## LoadoutScreen, CodexScreen, BoonScreen, PathScreen, VowScreen, the Abandon / Lichdom ConfirmDialogs); at most
## one is open, and while it is the screen is paused (set_menu_open()).
##
## A run (DECISIONS Z1-Z7): it ends at 0 lives (Descent.finish() pays its Soul
## Ash) or when abandoned from the pause menu (abandon()); the run stays on
## screen "over" with its results card until the player starts the next one
## (new_run(): Prestige.next_run() from MetaState.start_act). "Between runs"
## (`between`): from a new run until its first fight. Only then may the start
## act, difficulty, Oath and Loadout change (they live in MetaState), and
## leaving the Ossuary rebuilds the still untouched run so start-of-run rows
## bought there (Chosen Vanguard, Grave Wards) and the start act apply to it
## (DECISIONS V2). A Lichdom is taken between runs, in the Ossuary. Every rule
## goes through the meta API (Prestige, Ossuary, Lichdom, SaveGame); the Shell
## computes nothing.
## Under --screen-check it first runs its own checks (check_meta(); the save /
## load part only with --meta-save, on a scratch file it deletes).
class_name Shell
extends Control

## The meta save (Soul Ash, Ossuary, records).
var meta: MetaState = null
## The main screen.
var screen: MainScreen = null
## True between runs (see the header).
var between: bool = false
## The open menu (null = none).
var menu: Control = null
## The Web page's visibilitychange callback (kept alive: JavaScriptBridge holds only a weak link).
var _js_hide: JavaScriptObject = null
## True when the launch flags drive the screen (check, demo, bot): no title menu, no save read or written.
var _scripted: bool = false
## Won Oath trials not yet claimed this session: trial id -> its result (Trials.play()'s shape).
var trial_pending: Dictionary = {}
## Full-screen parent of every menu and dialog, on a CanvasLayer above the main
## screen (the battle view draws its bars and effects with raised z_index).
var host: Control = null


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	theme = UiTheme.get_theme()
	UiMotion.install()
	TouchSupport.install(self)
	Orientation.install(get_tree())  # Portrait or landscape design size, live on rotation (DECISIONS P1).
	var args := MainScreen.launch_flags()  # The Web page's ?ot_flags= demos count too.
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
			between = false  # The run has begun: the pickers lock (DECISIONS V2, W2).
		save())
	screen.save_requested.connect(save)
	screen.menu_requested.connect(open_title.bind(false))
	screen.ossuary_requested.connect(open_ossuary)
	screen.run_over.connect(open_results)
	screen.choice_requested.connect(open_choice)
	screen.vow_requested.connect(open_vow)
	screen.trial_done.connect(_on_trial_done)
	if screen.check:
		check_meta()
	var d := {} if _scripted else SaveGame.load_save()  # {} = no save (or the autotest, or a scripted demo / bot run).
	meta = d.get("meta", MetaState.new()) as MetaState
	var run: RunState = d.get("run") as RunState
	if run == null:
		run = Prestige.next_run(meta, null, meta.start_act, MainScreen.launch_seed())
	between = run.fights == 0 and not run.over
	screen.start(run)
	if not d.is_empty():
		print("RUN loaded wave=%d lives=%d fights=%d over=%s" % [run.wave, run.lives, run.fights, run.over])  # Browser tests read it.
	_watch_page()
	if _scripted:
		return
	if bool(d.get("from_backup", false)):
		screen.top.banner(MenuData.BACKUP_LOADED, ScreenData.CRIMSON, ScreenData.BANNER_S * 2.0)
	if run.over:
		open_results()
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
			if not m is BoonScreen and screen.idle():
				open_choice()


## Closes the open menu (with its motion).
func close_menu() -> void:
	if menu != null and is_instance_valid(menu) and not UiMotion.is_closing(menu):
		UiMotion.close(menu, menu.queue_free)


## The title menu at launch (`at_launch`) or the pause menu (Menu button / Esc).
func open_title(at_launch: bool) -> void:
	_open(TitleMenu.make(self, at_launch))


## The Ossuary (from the title menu, the rail, or the results card).
func open_ossuary() -> void:
	_open(OssuaryScreen.make(self))


## The Settings screen.
func open_settings() -> void:
	_open(SettingsScreen.make(self))


## The Loadout (Commander, ultimate, relics; `from_ossuary`: Back returns there).
func open_loadout(from_ossuary: bool = false) -> void:
	_open(LoadoutScreen.make(self, from_ossuary))


## The Oath trials.
func open_trials() -> void:
	_open(TrialsScreen.make(self))


## The results card of the ended run on screen.
func open_results() -> void:
	if screen.s.over:
		_open(RunOverCard.make(self, screen.s))


## The picker of the choice that waits, a boon, the next fight's path or a top kinship's vow (not for the bot or a check).
func open_choice() -> void:
	if screen.s == null or screen.s.over or screen.forced_auto():
		return
	if screen.s.boon_picks > 0:
		_open(BoonScreen.make(self))
	elif Paths.waiting(screen.s):
		_open(PathScreen.make(self))
	elif Vows.waiting(screen.s) != "":
		open_vow(Vows.waiting(screen.s))


## The vows of kinship `kid` (its first pick, or a swap from its row in the tracker).
func open_vow(kid: String) -> void:
	_open(VowScreen.make_for(self, kid))


## The Codex (units, evolutions, Commanders, lifetime records).
func open_codex() -> void:
	_open(CodexScreen.make(self))


## True on a fresh run with no Commander picked yet (Continue opens the Loadout first; DECISIONS W2).
func wants_loadout() -> bool:
	return between and screen.s.fights == 0 and meta.commander == "" and not _scripted


## Leaving the Ossuary between runs: rebuild the untouched run (same seed, the start act and the
## start-of-run rows bought there; the sigil it carried stays), then leave "between".
func descend() -> void:
	rebuild()
	between = false
	save()


## Rebuilds the untouched run on screen from MetaState.start_act (between runs only; same seed and carried sigils).
func rebuild() -> void:
	var old := screen.s
	if not between or old.fights > 0 or old.over:
		return
	var s := RunState.new_run(old.run_seed, MetaModifiers.of(meta), meta.start_act if Prestige.start_acts(meta).has(meta.start_act) else 1)
	s.sigils = old.sigils.duplicate()
	screen.start(s)


## Picks the act the next runs start at (between runs, an open act only); rebuilds the run. False when refused.
func pick_start_act(act: int) -> bool:
	if not between or not Prestige.start_acts(meta).has(act):
		return false
	meta.start_act = act
	rebuild()
	save()
	return true


## The Ossuary or a picker changed the meta: save, refresh the screen.
func meta_changed() -> void:
	save()
	screen.refresh_all()


# =====================================================================================
# The run's end, the next run, Lichdom, new game, restore
# =====================================================================================

## Abandons the run on screen (the pause menu, confirmed there): it ends now and pays (Prestige.end_run()), then the results card.
func abandon() -> void:
	if screen.s.over:
		return
	Prestige.end_run(screen.s, true)
	save()
	screen.refresh_all()
	open_results()


## Starts the next run after the ended one (Prestige.next_run() from MetaState.start_act); between runs until its first fight.
func new_run() -> void:
	var s := Prestige.next_run(meta, screen.s, meta.start_act)
	screen.start(s)
	between = true
	save()


## The Lichdom confirm dialog (Cancel focused): Phylacteries now, the multiplier before / after, what resets, what stays.
## Between runs only (the Ossuary's Lichdom button).
func ask_lichdom() -> void:
	var pv := Lichdom.preview(meta)
	if not bool(pv["open"]) or not between:
		return
	if Settings.autotest:  # No dialog under the autotest (as the Ossuary's Refund all): the check takes it at once.
		lichdom()
		return
	var body := MenuData.LICHDOM_BODY % [int(pv["phylacteries"]), mult_text(float(pv["mult_now"])), mult_text(float(pv["mult_after"])),
			", ".join(pv["resets"] as Array), ", ".join(pv["keeps"] as Array)]
	ConfirmDialog.ask(host, String(MenuData.LICHDOM_ASK[0]), body, String(MenuData.LICHDOM_ASK[1]), lichdom)


## A multiplier as text: two decimals below 100, short suffixes above (NumFmt).
static func mult_text(v: float) -> String:
	return "%.2f" % v if v < 100.0 else NumFmt.short(v)


## Takes the Lichdom now (Lichdom.lichdom()), rebuilds the untouched run on the reset meta, saves, announces it.
func lichdom() -> void:
	var p := int(Lichdom.preview(meta)["phylacteries"])
	if not between or not Lichdom.lichdom(meta):
		return
	rebuild()
	save()
	screen.top.banner(MenuData.LICHED % p, ScreenData.GOLD, ScreenData.BANNER_S * 2.0)
	Sfx.play("chest_open")
	if menu is OssuaryScreen:
		(menu as OssuaryScreen).refresh()


## An Oath trial ended on the board: a first win asks to Claim (Later keeps it pending); anything else is a banner.
func _on_trial_done(id: String, res: Dictionary) -> void:
	var nm := String(TrialData.TRIALS[id]["name"])
	var t: Array = MenuData.TRIAL_RESULT
	if not bool(res["won"]) or meta.trials_won.has(id):
		screen.top.banner("%s · %s %d/%d" % [nm, String(t[0] if bool(res["won"]) else t[1]), int(res["waves_won"]), int(res["waves"])],
				ScreenData.GOLD if bool(res["won"]) else ScreenData.CRIMSON, ScreenData.BANNER_S * 1.5)
		return
	trial_pending[id] = res
	if Settings.autotest:
		return  # No dialog under the autotest: the check claims through claim_trial().
	var body := String(t[2]) % [int(res["waves_won"]), int(res["waves"]), TrialsScreen.reward_text(TrialData.TRIALS[id]["reward"])]
	var d := ConfirmDialog.ask(host, String(t[0]), body, String(t[3]), claim_trial.bind(id), false, String(t[4]))
	screen.set_menu_open(true)
	d.closed.connect(func(_ok: bool) -> void: screen.set_menu_open(false))


## Claims pending trial `id` (Trials.claim(): the reward once), saves and announces it.
func claim_trial(id: String) -> void:
	if not trial_pending.has(id):
		return
	var txt := Trials.claim(meta, id, trial_pending[id])
	trial_pending.erase(id)
	meta_changed()
	if txt != "":
		screen.top.banner(txt, ScreenData.GOLD, ScreenData.BANNER_S * 1.5)
		Sfx.play("chest_open")


## New game (Settings, confirmed there): a fresh MetaState and run, saved over the old.
func new_game() -> void:
	meta = MetaState.new()
	screen.start(Prestige.next_run(meta, null, 1, MainScreen.launch_seed()))
	between = true
	save()


## Reloads meta and run from the save file (after a save-code restore). False when it does not load.
func reload() -> bool:
	var d := SaveGame.load_save()
	if d.is_empty():
		return false
	meta = d["meta"] as MetaState
	var run: RunState = d["run"] as RunState
	if run == null:
		run = Prestige.next_run(meta, null, meta.start_act, MainScreen.launch_seed())
	between = run.fights == 0 and not run.over
	screen.start(run)
	return true


# =====================================================================================
# Headless checks (--autotest --screen-check): a run to its end, the results card, the Ossuary, save / load
# =====================================================================================

## The meta actions through the Shell's own paths, on a scratch save path;
## results go into the screen check's tally (its exit code).
func check_meta() -> void:
	var main_path := SaveGame.path
	var back_path := SaveGame.backup_path
	SaveGame.path = "user://screen_check_save.json"
	SaveGame.backup_path = "user://screen_check_save.bak.json"
	meta = MetaState.new()
	var s := Prestige.next_run(meta, null, 1, 7)
	screen.start(s)
	between = true
	screen._expect(not screen.top._lives.text.is_empty() and screen.top._lives.text.contains(str(ShopData.START_LIVES)), "the top bar shows the lives")
	# A run played to its end through the screen: lives fall, the results card opens, the Soul Ash is paid.
	screen.bot = true
	var guard := 0
	while not s.over and guard < 400:
		screen.act_fight()
		if screen._sim != null:
			screen._sim.run()
			screen._on_fight_done()
		guard += 1
	screen.bot = false
	screen._expect(s.over and s.lives == 0 and meta.runs == 1 and meta.soul_ash == int(s.result["ash"]) and int(s.result["ash"]) > 0,
			"a run plays to 0 lives and pays %d Soul Ash (wave %d, %d rounds)" % [int(s.result.get("ash", 0)), s.best_wave, s.fights])
	screen._expect(s.fights == s.wins + s.losses and s.wave == s.start_wave + s.fights, "every fight moved on to the next wave (no replays)")
	open_results()  # The screen asks for it with a deferred run_over outside the check.
	screen._expect(menu is RunOverCard, "the results card opens when the run ends")
	screen._expect(screen.act_fight() != "" or not screen.fighting(), "no fight after the run ended")
	var best1 := s.best_wave
	# Ossuary from the card: the next run is made between runs, buy, pick, Descend.
	(menu as RunOverCard).ossuary()
	screen._expect(menu is OssuaryScreen and between and screen.s != s and screen.s.wave == 1 and not screen.s.over, "Ossuary from the card: a new run between runs")
	var oss := menu as OssuaryScreen
	var ash0 := meta.soul_ash
	screen._expect(oss.buy("sharpened_bones") and meta.level("sharpened_bones") == 1 and meta.soul_ash < ash0, "ossuary buy")
	screen._expect(oss.pick_difficulty("lich") and meta.difficulty == "lich", "difficulty picker between runs")
	screen._expect(not pick_start_act(2) and meta.start_act == 1, "a closed start act is refused")
	meta.bosses_cleared.append("seraphine")
	oss.refresh()
	screen._expect(oss.pick_start(2) and meta.start_act == 2 and screen.s.start_wave == 31 and screen.s.necro_level == ShopData.KIT_NECRO_LEVEL, "the start-act picker rebuilds the run with its kit")
	screen._expect(oss.pick_start(1) and screen.s.start_wave == 1, "back to Act I")
	oss.pick_difficulty("necromancer")
	oss.refund()  # Under the autotest the confirm dialog is skipped (UiMotion off; see OssuaryScreen.refund()).
	screen._expect(meta.level("sharpened_bones") == 0 and meta.soul_ash == ash0, "ossuary refund all")
	screen._expect(oss.buy("sharpened_bones"), "buy again for the next run")
	# The Loadout between runs (DECISIONS W2): pick a Commander and an ultimate, buy and slot a relic.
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
	screen._expect(not between and not probe.pick_difficulty("initiate"), "pickers locked in a run")
	probe.free()
	menu.queue_free()
	menu = null
	screen.set_menu_open(false)
	# The second run plays stronger (Sharpened Bones bought); then abandon it from the pause menu.
	var s2 := screen.s
	screen.bot = true
	for i in 6:
		screen.act_fight()
		if screen._sim != null:
			screen._sim.run()
			screen._on_fight_done()
	screen.bot = false
	var ash1 := meta.soul_ash
	var want := Prestige.ash_for(s2.best_wave, s2.meta)
	abandon()
	screen._expect(s2.over and bool(s2.result["abandoned"]) and meta.soul_ash == ash1 + want and meta.runs == 2 and menu is RunOverCard, "abandon pays %d and shows the card" % want)
	(menu as RunOverCard).descend()
	screen._expect(menu == null or UiMotion.is_closing(menu), "Descend closes the card")
	screen._expect(screen.s != s2 and not screen.s.over and between, "Descend starts the next run")
	print("screen: run 1 wave %d, run 2 abandoned at wave %d" % [best1, s2.best_wave])
	_check_endgame()
	if not SaveGame.can_write():  # user:// stays untouched under the autotest unless --meta-save.
		print("screen: save / load checks skipped (pass --meta-save)")
		SaveGame.path = main_path
		SaveGame.backup_path = back_path
		print("screen: meta actions %s" % ("ok" if screen._fails.is_empty() else "FAIL"))
		return
	# Save mid-run, load: the same round, the same lives.
	var r := screen.s
	screen.bot = true
	for i in 3:
		screen.act_fight()
		if screen._sim != null:
			screen._sim.run()
			screen._on_fight_done()
	screen.bot = false
	r.lives = maxi(1, r.lives - 1)
	var err := SaveGame.write(meta, r, SaveGame.now())
	var d := SaveGame.read(SaveGame.now())
	var lr := d.get("run") as RunState
	screen._expect(err == OK and lr != null and lr.wave == r.wave and lr.lives == r.lives and lr.checksum() == r.checksum()
			and (d["meta"] as MetaState).checksum() == meta.checksum(), "save then load resumes the same round and lives")
	var code := SaveBackup.export_code()
	screen._expect(code.begins_with(SaveBackupData.CODE_PREFIX) and SaveBackup.decode(code) != "", "save code round trip")
	screen._expect(SaveBackup.decode("nonsense") == "", "bad save code refused")
	for p: String in [SaveGame.path, SaveGame.backup_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	SaveGame.path = main_path
	SaveGame.backup_path = back_path
	print("screen: meta actions %s" % ("ok" if screen._fails.is_empty() else "FAIL"))


## The endgame through the Shell's own paths: a Lichdom from the Ossuary between runs (no dialog under the
## autotest), a newly earned feat's banner, waves past 450 and a trial on the board (MainScreen.check_endgame()),
## the trial's claim.
func _check_endgame() -> void:
	open_ossuary()
	var oss := menu as OssuaryScreen
	screen._expect(not oss.has_lichdom(), "no Lichdom button before wave %d" % LichdomData.LICHDOM_WAVE)
	meta.best_wave_ever = maxi(meta.best_wave_ever, LichdomData.LICHDOM_WAVE)
	oss.refresh()
	var want := int(Lichdom.preview(meta)["phylacteries"])
	screen._expect(oss.has_lichdom() and between, "the Ossuary offers the Lichdom between runs")
	ask_lichdom()
	screen._expect(meta.lichdoms == 1 and meta.phylacteries_total == want and meta.ossuary.is_empty(), "Lichdom pays %d Phylacteries" % want)
	screen._expect(screen._feats.has("first_lichdom") or screen.top._queue.any(func(q: Array) -> bool: return String(q[0]).contains(String(AchievementData.ACHIEVEMENTS["first_lichdom"]["name"]))),
			"a newly earned feat is announced")
	close_menu()
	menu.queue_free()
	menu = null
	screen.set_menu_open(false)
	var res := screen.check_endgame(meta)
	var id := String(res.get("id", ""))
	if bool(res.get("won", false)):
		screen._expect(trial_pending.has(id), "a won trial waits for its claim")
		claim_trial(id)
		screen._expect(meta.trials_won.has(id) and not trial_pending.has(id), "claim the trial's reward")
	print("screen: endgame lichdoms=%d phylacteries=%d claim_best=%d trials=%s" % [meta.lichdoms, meta.phylacteries_total,
			meta.last_claim_best, str(meta.trials_won)])
