## TitleMenu: the title screen at launch and the pause menu in play (one
## screen, two titles): Continue (on a fresh run with no Commander it
## opens the Loadout first; on an ended run, its results card), Ossuary,
## Trials, Codex, Settings, Abandon (a run in progress only: ends it now and
## pays its Soul Ash; asks first, Cancel focused), Quit (hidden on the Web
## build; asks first, Cancel focused). At launch it shows the game's name and
## the lifetime records (MetaState); as the pause menu, Back / Esc continue.
class_name TitleMenu
extends MenuScreen

## The Shell that opened it.
var shell: Shell = null
## True at launch (the title), false as the pause menu.
var at_launch: bool = false


## The menu over `p_shell` (`launch` = the title screen).
static func make(p_shell: Shell, launch: bool) -> TitleMenu:
	var m := TitleMenu.new()
	m.shell = p_shell
	m.at_launch = launch
	m.title_text = MenuData.GAME_TITLE if launch else MenuData.PAUSE_TITLE
	m.has_back = not launch
	m.hints = [["ui_accept", "Select"]] if launch else MenuData.DEFAULT_HINTS
	m.show_ash = true
	m.ash_value = p_shell.meta.soul_ash
	m.phyl_value = MenuScreen.phyl_of(p_shell.meta)
	m.back.connect(p_shell.close_menu)
	return m


func _build(b: VBoxContainer) -> void:
	if at_launch:
		var sub := UiTheme.tier_label(MenuData.GAME_SUBTITLE, UiTheme.Tier.NAME, UiTheme.TEXT_DIM)
		sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.add_child(sub)
	var m := shell.meta
	var st := UiTheme.tier_label(MenuData.TITLE_STATS % [maxi(m.best_wave_ever, shell.screen.s.best_wave), m.runs,
			NumFmt.short(m.soul_ash_total)], UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(st)
	for item: Array in MenuData.TITLE_ITEMS:
		var id := String(item[0])
		if id == "quit" and OS.has_feature("web"):
			continue
		if id == "abandon" and (shell.screen.s.over or shell.screen.s.fights == 0):
			continue
		var row := CenterContainer.new()
		b.add_child(row)
		var bt := TouchButton.new()
		bt.text = String(item[1])
		bt.custom_minimum_size = MenuData.TITLE_BUTTON
		bt.pressed.connect(_pick.bind(id))
		if id == "continue":
			UiTheme.style_button(bt, "button", "gold")
		row.add_child(bt)


## A menu item was pressed.
func _pick(id: String) -> void:
	match id:
		"continue":
			if shell.screen.s.over:
				shell.open_results()
			elif shell.wants_loadout():
				shell.open_loadout()
			else:
				shell.close_menu()
		"codex":
			shell.open_codex()
		"trials":
			shell.open_trials()
		"abandon":
			ConfirmDialog.ask(self, String(MenuData.ABANDON_ASK[0]), String(MenuData.ABANDON_ASK[1]) % NumFmt.short(Prestige.ash_for(shell.screen.s.best_wave, shell.screen.s.meta)),
					String(MenuData.ABANDON_ASK[2]), shell.abandon)
		"ossuary":
			shell.open_ossuary()
		"settings":
			shell.open_settings()
		"quit":
			ConfirmDialog.ask(self, String(MenuData.QUIT[0]), String(MenuData.QUIT[1]), String(MenuData.QUIT[2]),
					func() -> void:
						shell.save()
						get_tree().quit())
