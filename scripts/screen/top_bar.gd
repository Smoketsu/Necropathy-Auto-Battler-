## TopBar: the main screen's top bar (GDD §10.1): the wave label
## (Campaign.label()), the banner slot (results, unlocks, refusals: a queue of
## short lines shown one after another, inside the bar so nothing covers the
## board; a banner takes the wave label's room while it shows), the run's
## lives (crimson at one left), Bone with a count-up and the next round's
## income beside it (hover / tap: base, interest, win bonus; DECISIONS Z3), and
## the flow buttons: Fight (the round's commit), watch speed, March On, Pause,
## Menu (the title / pause menu). Past wave 450 the label names its two acts,
## in an Oath trial the trial. Hover / tap on the wave
## label shows the act's rule; act-rule calls arrive as violet banners. Each button carries its input-hint chip. Buttons call the
## screen's actions.
class_name TopBar
extends PanelContainer

## The owning screen.
var screen: MainScreen = null
## Wave label.
var _wave: Label = null
## Banner label (centre).
var _banner: Label = null
## Bone value label.
var _bone: Label = null
## Buttons.
var _fight: Button = null
## See _fight.
var _speed: Button = null
## See _fight.
var _march: Button = null
## See _fight.
var _pause: Button = null
## See _fight.
var _menu: Button = null
## Lives label ("Lives 3/4"; crimson at one left).
var _lives: Label = null
## The next round's income beside the Bone ("+6"; hover / tap for its parts).
var _income: Label = null
## The Bone icon beside the value.
var _bone_icon: Control = null
## The landscape row (one line) and its children in order.
var _row: HBoxContainer = null
## See _row.
var _order: Array[Control] = []
## The portrait column (DECISIONS P3): wave label + Bone + income + Menu, the lives + banner line, the flow buttons.
var _pcol: VBoxContainer = null
## True while laid out for portrait (set_portrait()).
var _portrait: bool = false
## Landscape minimum size of each flow button (restored when portrait ends).
var _min_w: Dictionary = {}
## Queued banners: [text, colour, seconds].
var _queue: Array = []
## Seconds the current banner has left (<= 0 = none showing).
var _left: float = 0.0
## Bone shown (counts toward the real value).
var _shown_bone: float = 0.0
## Count-up start value and elapsed time (s).
var _count_from: float = 0.0
## See _count_from.
var _count_t: float = 1.0e9


## Builds the bar for `scr`.
func build(scr: MainScreen) -> void:
	screen = scr
	add_theme_stylebox_override("panel", UiTheme.style("panel"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", int(ScreenData.TOP_GAP))
	add_child(row)
	_row = row
	_wave = UiTheme.tier_label("", UiTheme.Tier.NAME, ScreenData.GOLD)
	_wave.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_wave.mouse_filter = Control.MOUSE_FILTER_STOP  # Hover / tap: the act and its rule (DECISIONS W5).
	_wave.mouse_entered.connect(_rule_hint)
	_wave.mouse_exited.connect(scr.hide_detail)
	_wave.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventScreenTouch or (e is InputEventMouseButton and (e as InputEventMouseButton).pressed):
			_rule_hint())
	row.add_child(_wave)
	_banner = UiTheme.tier_label("", UiTheme.Tier.NAME)
	_banner.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_banner.clip_text = true
	row.add_child(_banner)
	_lives = UiTheme.tier_label("", UiTheme.Tier.NAME, ScreenData.GOLD)
	_lives.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_lives)
	_bone_icon = IconArt.make(ScreenData.BONE_ICON, ScreenData.CLASS_ICON_PX)
	row.add_child(_bone_icon)
	_bone = UiTheme.tier_label("0", UiTheme.Tier.HEADER, ScreenData.GOLD)
	_bone.custom_minimum_size.x = ScreenData.BONE_LABEL_W
	_bone.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_bone)
	_income = UiTheme.tier_label("", UiTheme.Tier.BODY, ScreenData.SOUL)
	_income.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_income.mouse_filter = Control.MOUSE_FILTER_STOP  # Hover / tap: the round's pay in parts.
	_income.mouse_entered.connect(_income_hint)
	_income.mouse_exited.connect(scr.hide_detail)
	_income.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventScreenTouch or (e is InputEventMouseButton and (e as InputEventMouseButton).pressed):
			_income_hint())
	row.add_child(_income)
	_fight = _button(row, String(ScreenData.WORDS["fight"]), "ot_fight", scr.act_fight)
	_speed = _button(row, "1x", "ot_speed", scr.act_speed)
	_march = _button(row, String(ScreenData.WORDS["march"]), "", scr.act_march)
	_pause = _button(row, String(ScreenData.WORDS["pause"]), "ot_pause", scr.act_pause)
	fit_chip_button(_pause, [String(ScreenData.WORDS["pause"]), String(ScreenData.WORDS["resume"])], "ot_pause")
	_menu = _button(row, MenuData.MENU, "ot_menu", scr.act_menu)
	for c: Node in row.get_children():
		_order.append(c as Control)
	_pcol = VBoxContainer.new()
	_pcol.add_theme_constant_override("separation", int(ScreenData.TOP_GAP))
	for i in 3:
		var r := HBoxContainer.new()
		r.add_theme_constant_override("separation", int(ScreenData.TOP_GAP))
		r.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_pcol.add_child(r)
	_shown_bone = float(scr.s.bone) if scr.s != null else 0.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:  # The layout not in use is detached: free it with the bar.
		for c: Control in [_row, _pcol]:
			if is_instance_valid(c) and c.get_parent() == null:
				c.free()


## Lays the bar out for portrait (three rows, touch-sized flow buttons) or back for landscape (one row).
func set_portrait(on: bool) -> void:
	if on == _portrait:
		return
	_portrait = on
	for c: Control in _order:
		c.get_parent().remove_child(c)
	remove_child(_pcol if not on else _row)
	add_child(_pcol if on else _row)
	var flow: Array[Button] = [_fight, _speed, _march, _pause]  # Third portrait row.
	if on:
		for c: Control in [_wave, _bone_icon, _bone, _income, _menu]:
			_pcol.get_child(0).add_child(c)
		_pcol.get_child(1).add_child(_lives)
		_pcol.get_child(1).add_child(_banner)
		for b: Button in flow:
			_pcol.get_child(2).add_child(b)
	else:
		for c: Control in _order:
			_row.add_child(c)
	_wave.size_flags_horizontal = Control.SIZE_EXPAND_FILL if on else Control.SIZE_FILL
	_wave.visible = true
	for b: Button in flow + [_menu]:
		if on:
			_min_w[b] = b.custom_minimum_size
			b.custom_minimum_size = Vector2(0.0 if b != _menu else b.custom_minimum_size.x, ScreenData.P_BUTTON_H)
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL if b != _menu else Control.SIZE_FILL
		elif _min_w.has(b):
			b.custom_minimum_size = _min_w[b]
			b.size_flags_horizontal = Control.SIZE_FILL


## A button with `text` (and the chip of `action` inside its right edge) calling `fn`.
func _button(row: HBoxContainer, text: String, action: String, fn: Callable) -> Button:
	var b := TouchButton.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(fn)
	row.add_child(b)
	if action != "":
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		InputHints.attach(b, action, true, ScreenData.CHIP_INSET)
		fit_chip_button(b, [text], action)
	return b


## Widens button `b` so its longest word in `words` and `action`'s chip never overlap.
static func fit_chip_button(b: Button, words: Array, action: String) -> void:
	var f := b.get_theme_font("font")
	var px := b.get_theme_font_size("font_size")
	var w := 0.0  # Widest word (px).
	for t: String in words:
		w = maxf(w, f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x)
	var chip := float(InputHints.chip_width(InputHints.glyph(action, InputHints.Device.KEYBOARD)))  # Keyboard chip (the widest).
	b.custom_minimum_size.x = w + chip + ScreenData.CHIP_INSET + ScreenData.CHIP_BUTTON_PAD


## Detail card under the wave label: the act's name and its rule (GDD §5.2).
func _rule_hint() -> void:
	if LastClaim.active(screen.s):  # Two acts this wave: both names and both rules.
		var lines: Array = []
		for id: String in LastClaim.acts(screen.s.run_seed, screen.s.wave):
			var r := Campaign.act_row(id)
			lines.append("%s: %s" % [String(r.get("name", "")), String(r.get("rule", ""))])
		screen.show_text_detail(MenuData.CLAIM, false, lines, _wave.get_global_rect())
		return
	var act := Campaign.act_row(String(Campaign.locate(screen.s.wave)["act"]))
	var rules: Array = [String(act.get("rule", ""))]
	if screen.s.path == "cursed":  # Cursed Ground: its curse too.
		rules.append_array(Paths.lines(screen.s, "cursed"))
	screen.show_text_detail("Act %s · %s" % [String(act.get("numeral", "")), String(act.get("name", ""))], false,
			rules, _wave.get_global_rect())


## Detail card under the income: the next round's pay in parts (Economy.round_pay() through RunState.income_preview()).
func _income_hint() -> void:
	var lose := screen.s.income_preview(false)
	var win := screen.s.income_preview(true)
	var w := ScreenData.WORDS
	var lines: Array = [String(w["income_base"]) % int(lose["base"]),
			String(w["income_interest"]) % [int(lose["interest"]), EconomyData.INTEREST_PER, EconomyData.INTEREST_MAX + Boons.run_value(screen.s, "interest")],
			String(w["income_win"]) % int(win["win"])]
	if int(lose["bonus"]) > 0:
		lines.append(String(w["income_bonus"]) % int(lose["bonus"]))
	for r: Array in [["Win", win], ["Loss", lose]]:  # What a streak adds either way.
		if int(r[1]["streak"]) > 0:
			lines.append(String(w["income_streak"]) % [r[0], int(r[1]["streak"])])
	lines.append(String(w["income_total"]) % [int(lose["total"]), int(win["total"])])
	screen.show_text_detail(String(w["income_title"]), true, lines, _income.get_global_rect())


## Re-reads the state.
func refresh() -> void:
	var s := screen.s
	_wave.text = Campaign.label(s.wave)
	Sfx.play_music(String(Campaign.locate(s.wave)["stage"]))  # The stage's song (DECISIONS N2; same stage = no-op).
	if LastClaim.active(s):
		var ab := LastClaim.acts(s.run_seed, s.wave)
		_wave.text = String(ScreenData.WORDS["claim_label"]) % [String(Campaign.act_row(ab[0])["numeral"]), String(Campaign.act_row(ab[1])["numeral"]), s.wave]
	if screen.trial_label() != "":
		_wave.text = screen.trial_label()
	_wave.add_theme_color_override("font_color", ScreenData.CRIMSON if LastClaim.active(s) else ScreenData.GOLD)
	_lives.text = String(ScreenData.WORDS["lives"]) % [s.lives, s.max_lives()]
	_lives.add_theme_color_override("font_color", ScreenData.CRIMSON if s.lives <= 1 else ScreenData.GOLD)
	_income.text = "+%s" % NumFmt.short(float(s.income_preview(false)["total"]))
	_income.visible = not s.over
	var sp := screen.speeds()  # Offered watch speeds.
	_speed.text = "%dx" % int(sp[mini(screen.speed_index, sp.size() - 1)])
	UiTheme.style_button(_march, "button", "soul" if s.march_on else "")
	_pause.text = String(ScreenData.WORDS["resume"]) if screen.paused else String(ScreenData.WORDS["pause"])
	UiTheme.style_button(_pause, "button", "gold" if screen.paused else "")
	_fight.disabled = screen.fighting() or screen.trial_label() != "" or s.over
	if absf(float(s.bone) - _shown_bone) > 0.5 and _count_t >= ScreenData.COUNT_UP_S:
		_count_from = _shown_bone
		_count_t = 0.0
	if _left <= 0.0 and _queue.is_empty():
		_idle_text()


## Queues a banner line (`colour` per the owner's colour meaning).
func banner(text: String, colour: Color, seconds: float = ScreenData.BANNER_S) -> void:
	_queue.append([text, colour, seconds])
	if _left <= 0.0:
		_next()


## Drops every queued and showing banner (a new fight starts: the last one's
## results must not stay up; the wave label comes back).
func clear_banners() -> void:
	_queue.clear()
	_left = 0.0
	_idle_text()


## Shows a refusal at once (it jumps the queue), in crimson.
func refuse(text: String) -> void:
	_queue.push_front([text, ScreenData.CRIMSON, ScreenData.REFUSAL_S])
	_next()


func _next() -> void:
	if _queue.is_empty():
		_left = 0.0
		_idle_text()
		return
	var b: Array = _queue.pop_front()
	_wave.visible = _portrait  # A banner takes the wave label's room while it shows (portrait: its own line).
	_banner.text = String(b[0])
	_banner.add_theme_color_override("font_color", b[1])
	_left = float(b[2])
	_pop()


## A short scale pop on a new banner (real time; instant under the autotest).
func _pop() -> void:
	if screen.check:
		return
	_banner.pivot_offset = _banner.size * 0.5
	_banner.scale = Vector2.ONE * ScreenData.BANNER_POP
	create_tween().tween_property(_banner, "scale", Vector2.ONE, ScreenData.BANNER_POP_S)


## The banner slot's resting text: a hint when the screen waits for the player.
func _idle_text() -> void:
	_wave.visible = true
	var hint := screen.idle_hint()
	var f := _banner.get_theme_font("font")
	if not _portrait and f != null and f.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, _banner.get_theme_font_size("font_size")).x > _banner.size.x:
		hint = ""  # No room beside a long wave label: a cut hint reads worse than none.
	_banner.text = hint
	_banner.add_theme_color_override("font_color", ScreenData.DIM)


func _process(delta: float) -> void:
	if screen == null or screen.s == null:
		return
	if _left > 0.0:
		_left -= delta
		if _left <= 0.0:
			_next()
	var target := float(screen.s.bone)
	if _count_t < ScreenData.COUNT_UP_S:
		_count_t += delta
		_shown_bone = lerpf(_count_from, target, clampf(_count_t / ScreenData.COUNT_UP_S, 0.0, 1.0))
	else:
		_shown_bone = target
	_bone.text = NumFmt.short(_shown_bone)
