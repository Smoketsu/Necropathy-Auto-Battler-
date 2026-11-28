## SettingsScreen: the device options (Settings autoload) and the save tools:
## Volume, Reduce motion, Scientific numbers (GDD §10.3), 8x watch speed (only
## once Grim Haste is bought: MetaModifiers.watch_8x()), the save code
## (SaveBackup: Backup copies it, Restore asks first and reloads the Shell),
## and New game (wipes the save; asks first, Cancel focused).
class_name SettingsScreen
extends MenuScreen

## The Shell that opened it.
var shell: Shell = null
## Save-code status line.
var _status: Label = null


## The screen over `p_shell`.
static func make(p_shell: Shell) -> SettingsScreen:
	var m := SettingsScreen.new()
	m.shell = p_shell
	m.title_text = MenuData.SETTINGS_TITLE
	m.back.connect(p_shell.close_menu)
	return m


func _build(b: VBoxContainer) -> void:
	var vol := HSlider.new()
	vol.min_value = 0.0
	vol.max_value = 1.0
	vol.step = 0.05
	vol.value = Settings.volume
	vol.custom_minimum_size = Vector2(float(MenuScreen.lay("SLIDER_W")), MenuData.BACK_BUTTON.y)
	vol.value_changed.connect(func(v: float) -> void: Settings.set_option("volume", v))
	_row(b, "volume", vol)
	var mus := HSlider.new()  # Music volume (DECISIONS N2).
	mus.min_value = 0.0
	mus.max_value = 1.0
	mus.step = 0.05
	mus.value = Settings.music
	mus.custom_minimum_size = vol.custom_minimum_size
	mus.value_changed.connect(func(v: float) -> void: Settings.set_option("music", v))
	_row(b, "music", mus)
	_toggle(b, "reduce_motion")
	_toggle(b, "scientific")
	if shell.screen.s.meta != null and shell.screen.s.meta.watch_8x():
		_toggle(b, "watch_8x")
	_toggle(b, "auto_ult")
	b.add_child(UiTheme.divider())
	var codes := HBoxContainer.new()
	codes.add_theme_constant_override("separation", 10)
	button(codes, SaveBackupData.BACKUP, _backup)
	button(codes, SaveBackupData.RESTORE, _restore)
	_row(b, "save", codes)
	_status = UiTheme.tier_label(SaveBackupData.INFO, UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(_status)
	b.add_child(UiTheme.divider())
	var wipe := HBoxContainer.new()
	button(wipe, MenuData.NEW_GAME, _ask_new_game, "crimson")
	_row(b, "new_game", wipe)


## A labelled row holding `c`.
func _row(b: VBoxContainer, key: String, c: Control) -> void:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	var l := UiTheme.tier_label(String(MenuData.SETTINGS_ROWS[key]), UiTheme.Tier.NAME)
	l.custom_minimum_size.x = float(MenuScreen.lay("SETTINGS_LABEL_W"))
	h.add_child(l)
	h.add_child(c)
	b.add_child(h)


## An on / off row for Settings option `key`.
func _toggle(b: VBoxContainer, key: String) -> void:
	var t := CheckButton.new()
	t.button_pressed = bool(Settings.get(key))
	t.custom_minimum_size.y = MenuData.BACK_BUTTON.y
	t.toggled.connect(func(on: bool) -> void:
		Settings.set_option(key, on)
		shell.screen.refresh_all())
	_row(b, key, t)


func _backup() -> void:
	shell.save()
	var code := SaveBackup.export_code()
	if code == "":
		_status.text = SaveBackupData.NOTHING
		return
	SaveBackup.give_to_player(code)
	_status.text = SaveBackupData.COPIED if not OS.has_feature("web") else SaveBackupData.SHOWN
	if OS.has_feature("web"):
		await get_tree().create_timer(SaveBackupData.COPY_CHECK_DELAY).timeout
		if is_instance_valid(_status) and SaveBackup.copied_on_web() == 1:
			_status.text = SaveBackupData.COPIED


func _restore() -> void:
	var code := SaveBackup.ask_player()
	if SaveBackup.decode(code) == "":
		_status.text = SaveBackupData.INVALID
		return
	ConfirmDialog.ask(self, String(SaveBackupData.CONFIRM[0]), String(SaveBackupData.CONFIRM[1]), String(SaveBackupData.CONFIRM[2]),
			func() -> void:
				if SaveBackup.import_code(code) == OK and shell.reload():
					_status.text = SaveBackupData.RESTORED
				else:
					_status.text = SaveBackupData.FAILED)


func _ask_new_game() -> void:
	ConfirmDialog.ask(self, String(MenuData.NEW_GAME_ASK[0]), String(MenuData.NEW_GAME_ASK[1]), String(MenuData.NEW_GAME_ASK[2]),
			func() -> void:
				shell.new_game()
				shell.close_menu())
