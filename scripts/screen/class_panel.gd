## ClassPanel: the class-level panel (GDD §10.1 bottom, §3.3, §10.3): one
## row per class the player owns (board or bench), its icon, name and level,
## the real change one more level makes for its best-starred copy ("HP 108 ->
## 117 · DMG 18 -> 19", from RunState.class_preview()), and a Level button
## with the cost (soul-teal when affordable, crimson when not). Levelling goes
## through MainScreen.act_level_class(). A second tab, Sigils, shows the
## SigilPanel in the same corner (GDD §8.2; it turns soul-teal when a sigil drops).
class_name ClassPanel
extends PanelContainer

## The owning screen.
var screen: MainScreen = null
## Row list (rebuilt when the owned classes change, refreshed otherwise).
var _list: VBoxContainer = null
## Owned class ids the rows were built for (in row order).
var _kinds: Array = []
## Per row: [stats label, level button, name label].
var _rows: Array = []
## Tab buttons by id ("levels", "sigils"; GDD §8.2: the sigil panel shares this corner).
var tabs: Dictionary = {}
## The class-level list (the "levels" tab).
var _levels: Control = null
## The sigil panel (the "sigils" tab).
var sigils: SigilPanel = null
## The tab shown.
var tab: String = "levels"
## True while a sigil arrived that the Sigils tab has not shown yet (its tab turns soul-teal: new).
var sigil_news: bool = false


## Builds the panel for `scr`.
func build(scr: MainScreen) -> void:
	screen = scr
	add_theme_stylebox_override("panel", UiTheme.style("panel"))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	add_child(box)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 4)
	box.add_child(head)
	for id: String in ["levels", "sigils"]:
		var tb := Button.new()
		tb.text = String(ScreenData.PART1_WORDS[id])
		tb.custom_minimum_size = Vector2(ScreenData.PANEL_TAB_W, ScreenData.PANEL_TAB_H)
		tb.focus_mode = Control.FOCUS_ALL
		UiTheme.set_tier(tb, UiTheme.Tier.BODY)
		tb.pressed.connect(show_tab.bind(id))
		head.add_child(tb)
		tabs[id] = tb
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 2)
	scroll.add_child(_list)
	_levels = scroll
	sigils = SigilPanel.new()
	sigils.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sigils.visible = false
	box.add_child(sigils)
	sigils.build(scr)


## Touch-sized Levels / Sigils tabs in the portrait drawer (ScreenData.P_PANEL_TAB_H), the landscape size otherwise.
func set_portrait(on: bool) -> void:
	for tb: Button in tabs.values():
		tb.custom_minimum_size.y = ScreenData.P_PANEL_TAB_H if on else ScreenData.PANEL_TAB_H


## Shows tab `id` ("levels" / "sigils").
func show_tab(id: String) -> void:
	tab = id
	if id == "sigils":
		sigil_news = false
	Sfx.play("ui_tick")
	refresh()


## The owned classes, cheapest tier first, then by name.
func _owned() -> Array:
	var ks: Array = []
	for u: Dictionary in screen.s.units:
		if not ks.has(String(u["kind"])):
			ks.append(String(u["kind"]))
	ks.sort_custom(func(a: String, b: String) -> bool:
		return Shop.tier_of(a) < Shop.tier_of(b) or (Shop.tier_of(a) == Shop.tier_of(b) and a < b))
	return ks


## Re-reads the levels and previews (and the sigil tab when shown).
func refresh() -> void:
	_levels.visible = tab == "levels"
	sigils.visible = tab == "sigils"
	for id: String in tabs:
		var on := id == tab
		var news := id == "sigils" and sigil_news and not on
		UiTheme.style_button(tabs[id], "button", "gold" if on else ("soul" if news else ""))
	(tabs["sigils"] as Button).text = "%s %d" % [String(ScreenData.PART1_WORDS["sigils"]), screen.s.sigils.size()] \
			if not screen.s.sigils.is_empty() else String(ScreenData.PART1_WORDS["sigils"])
	if sigils.visible:
		sigils.refresh()
	var ks := _owned()
	if ks != _kinds:
		_rebuild(ks)
	var s := screen.s
	for i in _kinds.size():
		var k := String(_kinds[i])
		var best := 1  # Best stars owned (the preview shows that copy).
		for u: Dictionary in s.units:
			if String(u["kind"]) == k:
				best = maxi(best, int(u["stars"]))
		var p := s.class_preview(k, best)
		var parts := PackedStringArray()
		for stat: String in ["hp", "damage", "heal", "ward"]:
			var v: Array = p[stat]
			if float(v[0]) > 0.0:
				parts.append("%s %s->%s" % [String(ScreenData.STAT_SHORT[stat]), NumFmt.short(v[0]), NumFmt.short(v[1])])
		var row: Array = _rows[i]
		(row[2] as Label).text = "%s Lv %d" % [String(UnitData.UNITS[k]["name"]), int(p["level"])]
		var line := "  ".join(parts.slice(0, 2))  # Two stats when they fit, else the first (DECISIONS O4).
		(row[0] as Label).text = line if line.length() <= ScreenData.CLASS_STATS_MAX_CHARS or parts.size() < 2 else parts[0]
		(row[0] as Label).tooltip_text = "\n".join(parts)
		var b: Button = row[1]
		b.text = NumFmt.short(float(p["cost"]))
		var c := float(p["cost"])  # The full cost behind the short one (digits up to 1e21, then scientific).
		b.tooltip_text = "%.0f" % c if c < 1e21 else String.num_scientific(c)
		ShopPanel._afford(b, float(p["cost"]) <= s.bone)


func _rebuild(ks: Array) -> void:
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	_kinds = ks
	_rows.clear()
	for k: String in ks:
		var h := HBoxContainer.new()
		h.custom_minimum_size.y = ScreenData.CLASS_ROW_H
		h.add_theme_constant_override("separation", 6)
		_list.add_child(h)
		h.add_child(IconArt.make(k, ScreenData.CLASS_ICON_PX))
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", -4)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(v)
		var nm := UiTheme.tier_label("", UiTheme.Tier.BODY, ScreenData.TIER_COLOURS[Shop.tier_of(k)])
		nm.clip_text = true
		v.add_child(nm)
		var st := UiTheme.tier_label("", UiTheme.Tier.BODY)
		st.clip_text = true
		st.mouse_filter = Control.MOUSE_FILTER_PASS  # Hover shows the tooltip with every stat.
		v.add_child(st)
		var b := Button.new()
		b.custom_minimum_size = Vector2(ScreenData.CLASS_BUTTON_W, ScreenData.SHOP_BUTTON_H)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		b.focus_mode = Control.FOCUS_ALL
		UiTheme.set_tier(b, UiTheme.Tier.BODY)
		b.icon = SpriteBank.texture("icons/" + ScreenData.BONE_ICON)
		b.add_theme_constant_override("icon_max_width", int(ScreenData.SMALL_ICON_PX))
		b.pressed.connect(func() -> void: screen.act_level_class(k))
		h.add_child(b)
		_rows.append([st, b, nm])


## The Level button of row `i` (scripted input), or null.
func level_button(i: int) -> Button:
	return _rows[i][1] if i >= 0 and i < _rows.size() else null
