## BossRail: the right rail (GDD §10.1). Top: the next stage boss (the boss
## of the first boss wave at or after the next fight, from Campaign /
## CampaignData), its portrait, name and how many fights away it stands.
## Then the Reckoning (GDD §9.1): the Reckon button with the Soul Ash it
## would pay now and what the next stage adds (Prestige.preview()), or, while
## closed, the wave it opens at; and the Ossuary button. Once the endgame is
## near (a Lichdom open or taken, or the Last Claim open) a second row: Lichdom
## (gold when open, else disabled with the wave it opens at; Lichdom.preview())
## and Claim (enter the Last Claim; LastClaim.info() / enter_reason()), with a
## short line each. In the Last Claim the boss box shows the boss wave's first
## act's boss and both acts' numerals. Below: the Commander
## box (`commander_box`, filled by CommanderPanel: portrait, aura, Soul meter,
## ultimate). Every line fits the rail's width: long names wrap or clip with
## a tooltip (DECISIONS W1). Hover / tap on the portrait: the act's rule.
class_name BossRail
extends PanelContainer

## The owning screen.
var screen: MainScreen = null
## Portrait (draws the boss still).
var _portrait: SpritePortrait = null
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
## The endgame row: Lichdom and Claim (hidden until the endgame is near).
var endgame_row: HBoxContainer = null
## The Lichdom button.
var lichdom_button: Button = null
## The Claim button (enter the Last Claim).
var claim_button: Button = null
## Lichdom line (Phylacteries now, or the wave it opens at).
var _lich_line: Label = null
## Last Claim line (record, this descent's depth).
var _claim_line: Label = null
## HOOK: the Commander portrait, Soul meter and ultimate button go in here (CommanderPanel fills it).
var commander_box: VBoxContainer = null
## The next boss kind shown (EnemyData id; the hint reads it).
var _kind: String = ""


## Builds the rail for `scr`.
func build(scr: MainScreen) -> void:
	screen = scr
	add_theme_stylebox_override("panel", UiTheme.style("panel"))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	add_child(box)
	box.add_child(UiTheme.tier_label("Next boss", UiTheme.Tier.LABEL, UiTheme.TEXT_DIM))
	_portrait = SpritePortrait.make("", Vector2(ScreenData.BOSS_BOX.x, ScreenData.BOSS_BOX_SHORT))
	_portrait.mouse_filter = Control.MOUSE_FILTER_STOP  # Hover / tap: the boss and the act's rule.
	_portrait.mouse_entered.connect(_hint)
	_portrait.mouse_exited.connect(scr.hide_detail)
	_portrait.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventScreenTouch or (e is InputEventMouseButton and (e as InputEventMouseButton).pressed):
			_hint())
	box.add_child(_portrait)
	# A long name wraps (at most BOSS_NAME_LINES lines, the full name as the tooltip): nothing in
	# the rail may ask for more than its width (DECISIONS W1).
	_name = UiTheme.tier_label("", UiTheme.Tier.NAME, ScreenData.CRIMSON)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_name.max_lines_visible = ScreenData.BOSS_NAME_LINES
	_name.mouse_filter = Control.MOUSE_FILTER_PASS
	box.add_child(_name)
	_when = UiTheme.tier_label("", UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	_when.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_when.clip_text = true
	box.add_child(_when)
	box.add_child(UiTheme.divider())
	var pair := HBoxContainer.new()  # Reckon and Ossuary side by side (room for the Commander box; DECISIONS W1).
	pair.add_theme_constant_override("separation", 4)
	box.add_child(pair)
	reckon_button = _rail_button(pair, MenuData.RECKON, scr.act_reckon)
	ossuary_button = _rail_button(pair, MenuData.OSSUARY, scr.act_ossuary)
	_reckon_now = _line(box, ScreenData.GOLD)
	_reckon_next = _line(box, UiTheme.TEXT_DIM)
	endgame_row = HBoxContainer.new()
	endgame_row.add_theme_constant_override("separation", 4)
	box.add_child(endgame_row)
	lichdom_button = _rail_button(endgame_row, MenuData.LICHDOM, scr.act_lichdom)
	claim_button = _rail_button(endgame_row, MenuData.CLAIM, scr.act_claim)
	_lich_line = _line(box, ScreenData.GOLD)
	_claim_line = _line(box, UiTheme.TEXT_DIM)
	box.add_child(UiTheme.divider())
	commander_box = VBoxContainer.new()
	commander_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	commander_box.add_theme_constant_override("separation", 2)
	box.add_child(commander_box)


## A half-width rail button with `text` calling `fn` (BODY tier: two fit the rail's width).
func _rail_button(box: Control, text: String, fn: Callable) -> Button:
	var b := TouchButton.new()
	b.text = text
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.set_tier(b, UiTheme.Tier.BODY)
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
	var claim := LastClaim.active(screen.s)
	var ab: Array[String] = LastClaim.acts(screen.s.run_seed, w) if claim else ([] as Array[String])
	var kind := String(Campaign.stage(w, ab[0] if claim else "")["boss"])  # The Last Claim builds on its first act's stage.
	var row: Dictionary = EnemyData.KINDS.get(kind, {})
	_portrait.set_key(String(row.get("sprite", "")))
	_kind = kind
	_name.text = String(row.get("name", kind))
	_name.tooltip_text = _name.text
	# A name too long for two NAME lines drops to the BODY tier (Kage, Mistress of a Hundred Shadows...).
	UiTheme.set_tier(_name, UiTheme.Tier.NAME)
	var f := _name.get_theme_font("font")
	var fit := (ScreenData.RIGHT.size.x - ScreenData.RAIL_PAD) * float(ScreenData.BOSS_NAME_LINES) * ScreenData.WRAP_SLACK
	if f.get_string_size(_name.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _name.get_theme_font_size("font_size")).x > fit:
		UiTheme.set_tier(_name, UiTheme.Tier.BODY)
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
	if claim:  # That boss wave's two acts (picked per wave): numerals keep it on one line, the names in the tooltip.
		_when.text += " · %s + %s" % [String(Campaign.act_row(ab[0])["numeral"]), String(Campaign.act_row(ab[1])["numeral"])]
		_when.tooltip_text = "%s + %s" % [String(Campaign.act_row(ab[0])["name"]), String(Campaign.act_row(ab[1])["name"])]
	_refresh_endgame()


## The endgame row and its lines (Lichdom.preview(), LastClaim.info(); the one formula each).
func _refresh_endgame() -> void:
	var m := screen.s.meta.state if screen.s.meta != null else null
	var lp := Lichdom.preview(screen.s)
	var ci := LastClaim.info(screen.s)
	var show := m != null and (bool(lp["open"]) or m.lichdoms > 0 or bool(ci["open"]))
	endgame_row.visible = show
	_portrait.custom_minimum_size.y = ScreenData.BOSS_BOX_ENDGAME if show else ScreenData.BOSS_BOX_SHORT  # Room for the row.
	_lich_line.visible = show
	_claim_line.visible = show and bool(ci["open"])
	claim_button.visible = bool(ci["open"])
	if not show:
		return
	var open := bool(lp["open"])
	lichdom_button.disabled = not open
	UiTheme.style_button(lichdom_button, "button", "gold" if open else "")
	_lich_line.text = (MenuData.LICHDOM_NOW % int(lp["phylacteries"])) if open else MenuData.LICHDOM_LOCKED % [int(lp["open_at"]), int(lp["best"])]
	_lich_line.add_theme_color_override("font_color", ScreenData.GOLD if open else ScreenData.DIM)
	var why := LastClaim.enter_reason(screen.s)
	claim_button.disabled = why != ""
	claim_button.tooltip_text = why
	UiTheme.style_button(claim_button, "button", "crimson" if why == "" else "")
	_claim_line.text = MenuData.CLAIM_LINE % [int(ci["best"]), int(ci["depth"])]


## Detail card of the next boss: its name, when, and the act's rule (GDD §5.2).
func _hint() -> void:
	var w := screen.s.wave
	var act := Campaign.act_row(String(Campaign.locate(w)["act"]))
	screen.show_text_detail(_name.text, false, [_when.text, "%s: %s" % [String(ScreenData.PART1_WORDS["rule"]),
			String(act.get("rule", ""))]], _portrait.get_global_rect())
