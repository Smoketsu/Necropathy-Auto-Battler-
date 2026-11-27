## CommanderPanel: the right rail's Commander box (GDD §8.1, §10.1; it fills
## BossRail.commander_box): the descent's Commander portrait and name (hover
## or tap: his perk, aura and the ultimate's text), the Soul meter (sim.soul /
## UltimateData.SOUL_MAX of the fight on screen, or the next fight's start
## between waves: Black Banner), the ultimate's name and state, Cast (calls
## MainScreen.act_ult() -> sim.cast_ultimate()) and Auto (the device setting
## Settings.auto_ult; farm, the bot and the checks always auto-cast). Picks
## happen between descents (LoadoutScreen); without one it says where to pick.
## Reads the run's MetaState through screen.s.meta.state; never writes sim state.
class_name CommanderPanel
extends VBoxContainer

## The owning screen.
var screen: MainScreen = null
## Commander portrait.
var _portrait: SpritePortrait = null
## Commander name (or "No Commander").
var _name: Label = null
## Ultimate line ("Dread Rally", "Dread Rally ready", "No ultimate").
var _ult: Label = null
## The Soul meter.
var _bar: ProgressBar = null
## Cast button (gold when the meter is full).
var cast_button: Button = null
## Auto toggle (soul-teal when on).
var auto_button: Button = null
## The flat button over portrait + name (hover / focus / tap shows the detail card).
var _who: Button = null
## Fill style of the meter (recoloured when full).
var _fill: StyleBoxFlat = null
## Last full state drawn (restyles only on change).
var _was_full: bool = false


## Builds the box for `scr` inside `parent` (BossRail.commander_box).
func build(scr: MainScreen, parent: Control) -> void:
	screen = scr
	add_theme_constant_override("separation", 2)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	parent.add_child(self)
	_who = Button.new()
	_who.flat = true
	_who.focus_mode = Control.FOCUS_ALL
	_who.custom_minimum_size.y = ScreenData.COMMANDER_BOX.y
	_who.mouse_entered.connect(_hint)
	_who.focus_entered.connect(_hint)
	_who.pressed.connect(_hint)
	_who.mouse_exited.connect(scr.hide_detail)
	_who.focus_exited.connect(scr.hide_detail)
	add_child(_who)
	var h := HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 4)
	_who.add_child(h)
	_portrait = SpritePortrait.make("", ScreenData.COMMANDER_BOX)
	h.add_child(_portrait)
	_name = UiTheme.tier_label("", UiTheme.Tier.BODY, ScreenData.GOLD)
	_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name.max_lines_visible = 2
	h.add_child(_name)
	_ult = UiTheme.tier_label("", UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	_ult.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ult.clip_text = true
	add_child(_ult)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size.y = ScreenData.SOUL_BAR_H
	_bar.max_value = UltimateData.SOUL_MAX
	_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bar.add_theme_stylebox_override("background", UiTheme.style("bar"))
	_fill = UiTheme.box(ScreenData.SOUL_FILL, ScreenData.SOUL_FILL.lightened(0.3), 1)
	_fill.set_content_margin_all(0)
	_fill.set_corner_radius_all(3)
	_bar.add_theme_stylebox_override("fill", _fill)
	add_child(_bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	add_child(row)
	cast_button = TouchButton.new()
	cast_button.text = String(ScreenData.PART1_WORDS["cast"])
	cast_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cast_button.custom_minimum_size.y = ScreenData.ULT_BUTTON_H
	cast_button.focus_mode = Control.FOCUS_ALL
	cast_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	cast_button.pressed.connect(scr.act_ult)
	row.add_child(cast_button)
	InputHints.attach(cast_button, "ot_ult", true, ScreenData.CHIP_INSET)
	auto_button = TouchButton.new()
	auto_button.text = String(ScreenData.PART1_WORDS["auto"])
	auto_button.custom_minimum_size = Vector2(ScreenData.AUTO_BUTTON_W, ScreenData.ULT_BUTTON_H)
	auto_button.focus_mode = Control.FOCUS_ALL
	auto_button.pressed.connect(scr.act_auto_ult)
	row.add_child(auto_button)


## The MetaState of the run on screen (null for a meta-less run: checks, demos).
func _meta() -> MetaState:
	return screen.s.meta.state if screen.s != null and screen.s.meta != null else null


## Re-reads the picks and the meter.
func refresh() -> void:
	var m := _meta()
	var cid := m.commander if m != null else ""
	var uid := m.ultimate if m != null else ""
	if cid != "" and CommanderData.COMMANDERS.has(cid):
		_portrait.set_key(String(CommanderData.COMMANDERS[cid]["sprite"]))
		_name.text = String(CommanderData.COMMANDERS[cid]["name"])
		_name.add_theme_color_override("font_color", ScreenData.GOLD)
	else:
		_portrait.set_key("")
		_name.text = String(ScreenData.PART1_WORDS["no_commander"])
		_name.add_theme_color_override("font_color", ScreenData.DIM)
	var has_ult := uid != "" and UltimateData.ULTIMATES.has(uid)
	_bar.visible = has_ult
	cast_button.get_parent().visible = has_ult
	var on := screen.auto_ult()
	auto_button.text = String(ScreenData.PART1_WORDS["auto"])
	UiTheme.style_button(auto_button, "button", "soul" if on else "")
	auto_button.disabled = screen.forced_auto()
	_was_full = not _was_full  # Force the meter restyle.
	_update_meter()


func _process(_delta: float) -> void:
	if screen != null and screen.s != null and screen.fighting():
		_update_meter()


## The meter, the ultimate line and Cast from the fight on screen.
func _update_meter() -> void:
	var m := _meta()
	var uid := m.ultimate if m != null else ""
	if uid == "" or not UltimateData.ULTIMATES.has(uid):
		_ult.text = String(ScreenData.PART1_WORDS["no_ultimate"] if m == null or m.commander != "" else ScreenData.PART1_WORDS["pick_hint"])
		_ult.add_theme_color_override("font_color", ScreenData.DIM)
		return
	var sim := screen.current_sim()
	var soul := sim.soul if sim != null else 0.0
	_bar.value = soul
	var full := soul >= UltimateData.SOUL_MAX
	var nm := String(UltimateData.ULTIMATES[uid]["name"])
	var queued := sim != null and sim.ult_queued
	if full == _was_full and _ult.text != "":
		cast_button.disabled = not (full and screen.fighting()) or queued
		return
	_was_full = full
	_ult.text = String(ScreenData.PART1_WORDS["ready"]) % nm if full else nm
	_ult.add_theme_color_override("font_color", ScreenData.SOUL if full else UiTheme.TEXT)
	_fill.bg_color = ScreenData.SOUL_FULL if full else ScreenData.SOUL_FILL
	_bar.queue_redraw()
	cast_button.disabled = not (full and screen.fighting()) or queued
	UiTheme.style_button(cast_button, "button", "gold" if full else "")


## Detail card: the Commander's perk and aura, the ultimate and the cast mode.
func _hint() -> void:
	var m := _meta()
	var lines: Array = []
	var title := String(ScreenData.PART1_WORDS["no_commander"])
	if m != null and CommanderData.COMMANDERS.has(m.commander):
		var c: Dictionary = CommanderData.COMMANDERS[m.commander]
		title = String(c["name"])
		lines.append("%s: %s" % [String(c["perk"]), String(c["desc"])])
	else:
		lines.append(String(ScreenData.PART1_WORDS["pick_hint"]))
	if m != null and UltimateData.ULTIMATES.has(m.ultimate):
		var u: Dictionary = UltimateData.ULTIMATES[m.ultimate]
		lines.append("%s: %s" % [String(u["name"]), String(u["desc"])])
		lines.append(String(ScreenData.PART1_WORDS["auto_on" if screen.auto_ult() else "auto_off"]))
	screen.show_text_detail(title, m != null and m.commander != "", lines, _who.get_global_rect())
