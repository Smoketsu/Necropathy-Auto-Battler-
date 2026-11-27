## BossRail: the right rail (GDD §10.1). Top: the next stage boss (the boss
## of the first boss wave at or after the next fight, from Campaign /
## CampaignData), its portrait, name and how many fights away it stands.
## Then the Reckoning (GDD §9.1): the Reckon button with the Soul Ash it
## would pay now and what the next stage adds (Prestige.preview()), or, while
## closed, the wave it opens at; and the Ossuary button. Below: the reserved
## slot for the Commander portrait, Soul meter and ultimate. HOOK: the
## Commander UI adds its controls to `commander_box`; the placeholder text
## hides as soon as that box has a child.
class_name BossRail
extends PanelContainer

## The owning screen.
var screen: MainScreen = null
## Portrait (draws the boss still).
var _portrait: _Portrait = null
## Boss name.
var _name: Label = null
## "Wave 10 · in 3".
var _when: Label = null
## The Reckon button (disabled while the Reckoning is closed).
var reckon_button: Button = null
## The Ossuary button.
var ossuary_button: Button = null
## Reckon preview lines (Soul Ash now / what the next stage adds, or the opening wave).
var _reckon_now: Label = null
## See _reckon_now.
var _reckon_next: Label = null
## HOOK: the Commander portrait, Soul meter and ultimate button go in here (empty today).
var commander_box: VBoxContainer = null
## Placeholder lines of the empty Commander slot (hidden once commander_box has children).
var _placeholder: Array[Control] = []


## Draws one sprite key fitted into its rect (feet on the bottom edge).
class _Portrait:
	extends Control
	## SpriteData key of the boss still.
	var key: String = ""

	func _draw() -> void:
		var tex := SpriteBank.texture(key)
		if tex == null:
			return
		SpriteBank.apply_sharp(self)
		var sc := minf(size.x / float(tex.get_width()), size.y / float(tex.get_height()))  # Fit scale.
		sc = floorf(sc) if sc >= 1.0 else sc  # Whole art px when it can.
		var sz := Vector2(tex.get_width(), tex.get_height()) * sc
		draw_texture_rect(tex, Rect2(Vector2((size.x - sz.x) * 0.5, size.y - sz.y), sz), false)


## Builds the rail for `scr`.
func build(scr: MainScreen) -> void:
	screen = scr
	add_theme_stylebox_override("panel", UiTheme.style("panel"))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	add_child(box)
	box.add_child(UiTheme.tier_label("Next boss", UiTheme.Tier.LABEL, UiTheme.TEXT_DIM))
	_portrait = _Portrait.new()
	_portrait.custom_minimum_size = ScreenData.BOSS_BOX
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_portrait)
	_name = UiTheme.tier_label("", UiTheme.Tier.NAME, ScreenData.CRIMSON)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_name)
	_when = UiTheme.tier_label("", UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	_when.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_when)
	box.add_child(UiTheme.divider())
	reckon_button = _rail_button(box, MenuData.RECKON, scr.act_reckon)
	_reckon_now = _line(box, ScreenData.GOLD)
	_reckon_next = _line(box, UiTheme.TEXT_DIM)
	ossuary_button = _rail_button(box, MenuData.OSSUARY, scr.act_ossuary)
	box.add_child(UiTheme.divider())
	# Reserved: Commander portrait, Soul meter, ultimate (GDD §10.1; a later milestone).
	var slot := PanelContainer.new()
	slot.add_theme_stylebox_override("panel", UiTheme.style("panel", "dim"))
	slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(slot)
	var inner := VBoxContainer.new()
	inner.alignment = BoxContainer.ALIGNMENT_CENTER
	slot.add_child(inner)
	var t := UiTheme.tier_label("Commander", UiTheme.Tier.LABEL, ScreenData.DIM)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inner.add_child(t)
	var p := UiTheme.para("Soul meter and ultimate arrive with the Commanders", 0.0, ScreenData.DIM)
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inner.add_child(p)
	_placeholder = [t, p]
	commander_box = VBoxContainer.new()
	inner.add_child(commander_box)


## A full-width rail button with `text` calling `fn`.
func _rail_button(box: VBoxContainer, text: String, fn: Callable) -> Button:
	var b := TouchButton.new()
	b.text = text
	b.custom_minimum_size.y = MenuData.RAIL_BUTTON_H
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(fn)
	box.add_child(b)
	return b


## A centred BODY line in `box`.
func _line(box: VBoxContainer, col: Color) -> Label:
	var l := UiTheme.tier_label("", UiTheme.Tier.BODY, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(l)
	return l


## Re-reads the next boss.
func refresh() -> void:
	var w := screen.s.wave
	var guard := 0  # Safety bound (a stage always ends on a boss wave).
	while Campaign.wave_kind(w) != "boss" and guard < FormationData.WAVES_PER_STAGE:
		w += 1
		guard += 1
	var kind := String(Campaign.stage(w)["boss"])
	var row: Dictionary = EnemyData.KINDS.get(kind, {})
	if _portrait.key != String(row.get("sprite", "")):
		_portrait.key = String(row.get("sprite", ""))
		_portrait.queue_redraw()
	_name.text = String(row.get("name", kind))
	var away := w - screen.s.wave  # Fights to it when every one is won.
	_when.text = "Wave %d · %s" % [w, "next" if away == 0 else "in %d" % away]
	var pv := Prestige.preview(screen.s)  # The Reckon button's numbers (the one formula).
	var open := bool(pv["open"])
	reckon_button.disabled = not open
	UiTheme.style_button(reckon_button, "button", "gold" if open else "")
	_reckon_now.text = MenuData.RECKON_NOW % NumFmt.short(int(pv["ash"])) if open else MenuData.RECKON_LOCKED % [int(pv["open_at"]), screen.s.best_wave]
	_reckon_now.add_theme_color_override("font_color", ScreenData.GOLD if open else ScreenData.DIM)
	_reckon_next.visible = open
	_reckon_next.text = MenuData.RECKON_NEXT % [int(pv["next_wave"]), NumFmt.short(int(pv["adds"]))]
	for c: Control in _placeholder:
		c.visible = commander_box.get_child_count() == 0
