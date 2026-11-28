## MenuScreen: the shared frame of every menu screen (copied from Gravewatch's
## owner-approved menu overhaul and trimmed: no living graveyard, no skulls).
## Full screen, three bands:
##   * a header row: Back top-left (with its ui_cancel key chip), the screen
##     title in Jacquard on the kit's header band in the middle, and an
##     optional Soul Ash pill top-right (`show_ash`);
##   * the content: a centred ornate panel holding `box` (the column a
##     subclass fills in _build()) and, at its bottom, `nav` (Start / Refund...);
##     the panel shrinks to fit the space left (phones) instead of overflowing;
##   * a bottom hint strip of key / pad chips (`hints`, from the current
##     bindings and the last device; hidden on touch).
## Behind it a dim backdrop over the main screen (every screen of Ossuary
## Tactics opens over the run; `overlay` darker). Esc / pad B (ui_cancel) is Back;
## the opening motion is UiMotion's (instant under the autotest and Reduce
## motion). Purely visual; subclasses override _build(box) / _after_nav().
class_name MenuScreen
extends Control

## Emitted on Back (the button or ui_cancel).
signal back

## Screen title ("" = none).
var title_text: String = ""
## Kit accent of the panel and header ("violet", "gold", "crimson").
var accent: String = "violet"
## True: the darker backdrop (over a fight in progress).
var overlay: bool = false
## Soul Ash shown in the header pill (set before adding the screen; refresh with set_ash()).
var ash_value: int = 0
## Phylacteries in hand shown in a second header pill (-1 = hidden; set with phyl_of() before adding the screen).
var phyl_value: int = -1
## True: a Back button in the header.
var has_back: bool = true
## True: the Soul Ash held shows top-right in the header.
var show_ash: bool = false
## Bottom hint strip: [[action or [actions], word], ...] (InputHints.strip()).
var hints: Array = MenuData.DEFAULT_HINTS
## The content column (built before _build()).
var box: VBoxContainer = null
## The row under the content (subclasses add Start / Refund... to it; hidden while empty).
var nav: HBoxContainer = null
## The Back button (null when has_back is false).
var back_button: Button = null
## The title Label in the header band (null without a title).
var title_label: Label = null
## The Soul Ash count in the header (null unless show_ash).
var ash_label: Label = null
## The Phylactery count in the header (null unless phyl_value >= 0).
var phyl_label: Label = null
## The ornate content panel (scaled down to fit its area).
var panel: PanelContainer = null
## The area the panel is centred in.
var _area: Control = null
## Orientation the screen was composed for (true = portrait); a rotation recomposes it (DECISIONS P7).
var _built_portrait: bool = false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiTheme.get_theme()
	mouse_filter = Control.MOUSE_FILTER_STOP
	_compose()
	get_tree().root.size_changed.connect(_on_resized)
	UiMotion.open(self)


## A rotation (portrait <-> landscape): the screen is built again for the new layout (MenuScreen.lay()),
## its state kept in the subclass's own variables.
func _on_resized() -> void:
	if Orientation.is_portrait() == _built_portrait or UiMotion.is_closing(self):
		return
	for c: Node in get_children():
		remove_child(c)
		c.queue_free()
	_compose()


## The layout number `key` (a MenuData constant name) for the current orientation: MenuData.PORTRAIT[key]
## in portrait, else the constant.
static func lay(key: String) -> Variant:
	if Orientation.is_portrait() and MenuData.PORTRAIT.has(key):
		return MenuData.PORTRAIT[key]
	return (MenuData as Script).get_script_constant_map()[key]


## Builds the frame and calls _build() / _after_nav() (from _ready(), and again on a rotation).
func _compose() -> void:
	_built_portrait = Orientation.is_portrait()
	add_child(UiTheme.backdrop(MenuData.BACKDROP_OVERLAY if overlay else MenuData.BACKDROP))
	var frame := MarginContainer.new()  # Screen margins (moved as a whole by UiMotion.open()).
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "right", "top", "bottom"]:
		frame.add_theme_constant_override("margin_" + side, int(MenuData.SCREEN_MARGIN))
	add_child(frame)
	var col := VBoxContainer.new()  # Header, content, hints.
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_theme_constant_override("separation", MenuData.ROW_GAP)
	frame.add_child(col)
	col.add_child(_header())
	_area = Control.new()
	_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_area.clip_contents = false
	col.add_child(_area)
	panel = UiTheme.ornate_panel(accent)
	_area.add_child(panel)
	var inner := VBoxContainer.new()  # Content, then nav.
	inner.add_theme_constant_override("separation", MenuData.ROW_GAP)
	panel.add_child(inner)
	box = VBoxContainer.new()
	box.add_theme_constant_override("separation", MenuData.ROW_GAP)
	inner.add_child(box)
	_build(box)
	nav = HBoxContainer.new()
	nav.alignment = BoxContainer.ALIGNMENT_CENTER
	nav.add_theme_constant_override("separation", 16)
	inner.add_child(nav)
	_after_nav()
	nav.visible = nav.get_child_count() > 0
	if not hints.is_empty():
		col.add_child(InputHints.strip(hints))
	_area.resized.connect(_fit_panel)
	panel.minimum_size_changed.connect(_fit_panel.call_deferred)
	_focus_first.call_deferred()


## Keys / pad need a focus to move from: unless the screen focused something
## itself, the first enabled button of the content (else Back) takes it.
func _focus_first() -> void:
	await get_tree().process_frame  # After the screens' own focus_deferred().
	if not is_inside_tree() or get_viewport().gui_get_focus_owner() != null:
		return
	var b := _first_button(box)  # First enabled button of the content.
	if b == null:
		b = back_button
	if b != null:
		b.grab_focus()


## The first enabled, visible, focusable Button under `n` (depth first), or null.
static func _first_button(n: Node) -> Button:
	for c: Node in n.get_children():
		if c is Button and not (c as Button).disabled and (c as Button).is_visible_in_tree() and (c as Button).focus_mode != Control.FOCUS_NONE:
			return c as Button
		var r := _first_button(c)
		if r != null:
			return r
	return null


## The header row: Back | title band | Soul Ash pill (equal side columns keep the title centred); in
## portrait two rows (Back and the pills, then the title band).
func _header() -> Container:
	var row := HBoxContainer.new()  # The header.
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 12)
	var left := Control.new()  # Back's column.
	left.custom_minimum_size = MenuData.BACK_BUTTON
	left.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(left)
	if has_back:
		back_button = Button.new()
		back_button.text = "Back"
		back_button.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		back_button.pressed.connect(_on_back)
		InputHints.attach(back_button, "ui_cancel", false, 10.0)
		left.add_child(back_button)
	var mid := CenterContainer.new()  # Title band, centred.
	mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(mid)
	if title_text != "":
		var band := PanelContainer.new()  # The kit header band.
		band.add_theme_stylebox_override("panel", UiTheme.style("header", accent))
		band.mouse_filter = Control.MOUSE_FILTER_IGNORE
		band.custom_minimum_size.x = MenuData.TITLE_BAND_W
		title_label = UiTheme.title(title_text, UiTheme.HEADER_TEXT.get(accent, UiTheme.TEXT_GOLD) if accent != "violet" else UiTheme.TEXT_GOLD)
		title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		band.add_child(title_label)
		mid.add_child(band)
	var right := HBoxContainer.new()  # Soul Ash pill column.
	right.custom_minimum_size = MenuData.BACK_BUTTON
	right.alignment = BoxContainer.ALIGNMENT_END
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(right)
	if show_ash:
		var pill := ash_pill(ash_value)  # Soul Ash held.
		ash_label = pill.get_meta("label") as Label
		right.add_child(pill)
	if phyl_value >= 0:
		var pp := ash_pill(phyl_value, MenuData.PHYL_ICON_STEM)  # Phylacteries in hand (once any were earned).
		phyl_label = pp.get_meta("label") as Label
		right.add_child(pp)
	left.custom_minimum_size.x = maxf(left.custom_minimum_size.x, right.get_combined_minimum_size().x)  # Title stays centred.
	if _built_portrait:  # Portrait: Back and the pills on one row, the title band on its own row under them.
		var two := VBoxContainer.new()
		two.mouse_filter = Control.MOUSE_FILTER_IGNORE
		two.add_theme_constant_override("separation", MenuData.ROW_GAP)
		left.custom_minimum_size.x = MenuData.BACK_BUTTON.x
		row.remove_child(mid)
		var gap := Control.new()  # Pushes the pills to the right edge.
		gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(gap)
		row.move_child(gap, 1)
		two.add_child(row)
		two.add_child(mid)
		return two
	return row


## The header's Phylactery value for `m`: the Phylacteries in hand, or -1 (no pill) before the first was earned.
static func phyl_of(m: MetaState) -> int:
	return m.phylacteries if m != null and (m.phylacteries_total > 0 or m.phylacteries > 0) else -1


## Shows `v` Phylacteries in the header pill (no-op without one).
func set_phyl(v: int) -> void:
	phyl_value = v
	if phyl_label != null:
		phyl_label.text = NumFmt.short(v)


## Shows `v` Soul Ash in the header pill.
func set_ash(v: int) -> void:
	ash_value = v
	if ash_label != null:
		ash_label.text = NumFmt.short(v)


## A Soul Ash pill (icon `stem` + `amount`) in a dim kit panel; its number Label is meta "label".
static func ash_pill(amount: int, stem: String = MenuData.ASH_ICON_STEM) -> PanelContainer:
	var p := PanelContainer.new()  # The pill.
	p.add_theme_stylebox_override("panel", UiTheme.style("panel", "dim"))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.custom_minimum_size = Vector2(MenuData.ASH_PILL_W, MenuData.BACK_BUTTON.y)
	var r := HBoxContainer.new()  # Icon and number.
	r.alignment = BoxContainer.ALIGNMENT_CENTER
	r.add_theme_constant_override("separation", 6)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(r)
	r.add_child(IconArt.make(stem, MenuData.ASH_ICON))
	var l := UiTheme.tier_label(NumFmt.short(amount), UiTheme.Tier.NAME, UiTheme.TEXT_GOLD)  # The amount.
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	r.add_child(l)
	p.set_meta("label", l)
	return p


## Centres the panel in its area, scaled down when its minimum size does not fit (phones).
func _fit_panel() -> void:
	if not is_instance_valid(panel) or _area.size.x <= 0.0:
		return
	var want := panel.get_combined_minimum_size()  # Natural size.
	var k := minf(1.0, minf(_area.size.x / want.x, (_area.size.y - MenuData.KEYSTONE_ROOM) / want.y))  # Fit scale.
	panel.size = want
	panel.scale = Vector2.ONE * k
	panel.position = ((_area.size - want * k) * 0.5 + Vector2(0.0, MenuData.KEYSTONE_ROOM * 0.5)).floor()


## Fills the content column (override).
func _build(_box: VBoxContainer) -> void:
	pass


## Called after the nav row is built (override to add Start / Next...).
func _after_nav() -> void:
	pass


## A button with `text` calling `cb` in `parent` (NAV_BUTTON size, optional kit accent).
func button(parent: Control, text: String, cb: Callable, p_accent: String = "") -> Button:
	var b := Button.new()  # The button.
	b.text = text
	b.custom_minimum_size = MenuData.NAV_BUTTON
	b.pressed.connect(cb)
	if p_accent != "":
		UiTheme.style_button(b, "button", p_accent)
	parent.add_child(b)
	return b


## A row of tab buttons in `parent` from `tabs` ([[id, word], ...]), each calling
## `cb(id)`; returns id -> Button. Mark the current one with mark_tabs().
func tab_row(parent: Control, tabs: Array, cb: Callable, px: Vector2 = MenuData.TAB_BUTTON) -> Dictionary:
	var row: Container = null  # The tabs: one row, or in portrait rows that wrap (DECISIONS P7).
	if Orientation.is_portrait():
		var flow := HFlowContainer.new()
		flow.alignment = FlowContainer.ALIGNMENT_CENTER
		flow.add_theme_constant_override("h_separation", MenuData.TAB_GAP)
		flow.add_theme_constant_override("v_separation", MenuData.TAB_GAP)
		row = flow
	else:
		var line := HBoxContainer.new()
		line.alignment = BoxContainer.ALIGNMENT_CENTER
		line.add_theme_constant_override("separation", MenuData.TAB_GAP)
		row = line
	parent.add_child(row)
	var out := {}  # id -> button.
	for t: Array in tabs:
		var b := Button.new()  # One tab.
		b.text = String(t[1])
		b.custom_minimum_size = px
		b.pressed.connect(cb.bind(String(t[0])))
		b.set_meta("ui_lift", false)
		row.add_child(b)
		out[String(t[0])] = b
	return out


## Gold frame and gold text on tab `on` of `tabs` (gold = selection), the rest plain.
static func mark_tabs(tabs: Dictionary, on: String) -> void:
	for k: String in tabs:
		var b := tabs[k] as Button
		UiTheme.style_button(b, "button", "gold" if k == on else "")
		if k == on:
			b.add_theme_color_override("font_color", UiTheme.TEXT_GOLD)
		else:
			b.remove_theme_color_override("font_color")


## A centred LABEL-tier section label.
func section(text: String) -> Label:
	var l := UiTheme.tier_label(text.to_upper(), UiTheme.Tier.LABEL, UiTheme.TEXT_DIM)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _on_back() -> void:
	if UiMotion.is_closing(self):
		return
	back.emit()


func _unhandled_input(event: InputEvent) -> void:
	if has_back and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_back()
