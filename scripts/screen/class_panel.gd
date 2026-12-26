## ClassPanel: the army panel (GDD §10.1 bottom, §3.3, §10.3; class levels
## are gone, DECISIONS Z5): one row per class the player owns (board or
## bench), its icon, name and best star count, that copy's stats ("HP 108 ·
## DMG 18", from RunState.class_preview()), and the copies owned toward the
## next star (soul-teal once the next merge is one copy away). A second tab,
## Sigils, shows the SigilPanel in the same corner (GDD §8.2; it turns
## soul-teal when a sigil drops); a third, Fight, lists what every unit did in
## the last fight (MainScreen.last_fight: damage dealt and taken, healing) and
## the foe that did most harm (DECISIONS K10).
class_name ClassPanel
extends PanelContainer

## The owning screen.
var screen: MainScreen = null
## Row list (rebuilt when the owned classes change, refreshed otherwise).
var _list: VBoxContainer = null
## Owned class ids the rows were built for (in row order).
var _kinds: Array = []
## Per row: [stats label, copies label, name label].
var _rows: Array = []
## The last fight's list (the "recap" tab; rebuilt when shown).
var _recap: VBoxContainer = null
## Its scroll frame.
var _recap_scroll: ScrollContainer = null
## Tab buttons by id ("army", "sigils", "recap"; GDD §8.2: the sigil panel shares this corner).
var tabs: Dictionary = {}
## The army list (the "army" tab).
var _levels: Control = null
## The sigil panel (the "sigils" tab).
var sigils: SigilPanel = null
## The tab shown.
var tab: String = "army"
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
	for id: String in ["army", "sigils", "recap"]:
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
	_recap_scroll = ScrollContainer.new()
	_recap_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_recap_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(_recap_scroll)
	_recap = VBoxContainer.new()
	_recap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_recap.add_theme_constant_override("separation", 2)
	_recap_scroll.add_child(_recap)
	sigils = SigilPanel.new()
	sigils.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sigils.visible = false
	box.add_child(sigils)
	sigils.build(scr)


## Touch-sized Army / Sigils tabs in the portrait drawer (ScreenData.P_PANEL_TAB_H), the landscape size otherwise.
func set_portrait(on: bool) -> void:
	for tb: Button in tabs.values():
		tb.custom_minimum_size.y = ScreenData.P_PANEL_TAB_H if on else ScreenData.PANEL_TAB_H


## Fills the Fight tab from the last fight.
func _show_recap() -> void:
	for c in _recap.get_children():
		_recap.remove_child(c)
		c.queue_free()
	var w := ScreenData.WORDS
	if screen.last_fight.is_empty():
		_recap.add_child(UiTheme.tier_label(String(w["recap_none"]), UiTheme.Tier.BODY, ScreenData.DIM))
		return
	for r: Array in screen.last_fight:  # [kind, name, stars, dealt, taken, healed]
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		_recap.add_child(h)
		h.add_child(IconArt.make(String(r[0]), ScreenData.CLASS_ICON_PX))
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_theme_constant_override("separation", -4)
		h.add_child(v)
		var nm := UiTheme.tier_label("%s · %d-star" % [r[1], int(r[2])], UiTheme.Tier.BODY, ScreenData.GOLD if r == screen.last_fight[0] else UiTheme.TEXT)
		nm.clip_text = true
		v.add_child(nm)
		var st := UiTheme.tier_label(String(w["recap_row"]) % [NumFmt.short(float(r[3])), NumFmt.short(float(r[4]))]
				+ (String(w["recap_heal"]) % NumFmt.short(float(r[5])) if float(r[5]) > 0.0 else ""), UiTheme.Tier.BODY, ScreenData.DIM)
		st.clip_text = true
		v.add_child(st)
	if not screen.last_foe.is_empty():
		var f := UiTheme.tier_label(String(w["recap_foe"]) % [screen.last_foe[0], NumFmt.short(float(screen.last_foe[1]))], UiTheme.Tier.BODY, ScreenData.CRIMSON)
		f.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_recap.add_child(f)


## Shows tab `id` ("army" / "sigils" / "recap").
func show_tab(id: String) -> void:
	tab = id
	if id == "sigils":
		sigil_news = false
	Sfx.play("ui_tick")
	refresh()
	if screen.portrait:
		MainScreen._touch_size(self)  # The rows just rebuilt: full size now, not a jump on the next tap.


## The owned classes, cheapest tier first, then by name.
func _owned() -> Array:
	var ks: Array = []
	for u: Dictionary in screen.s.units:
		if not ks.has(String(u["kind"])):
			ks.append(String(u["kind"]))
	ks.sort_custom(func(a: String, b: String) -> bool:
		return Shop.tier_of(a) < Shop.tier_of(b) or (Shop.tier_of(a) == Shop.tier_of(b) and a < b))
	return ks


## Re-reads the rows (and the sigil tab when shown).
func refresh() -> void:
	_levels.visible = tab == "army"
	sigils.visible = tab == "sigils"
	_recap_scroll.visible = tab == "recap"
	if tab == "recap":
		_show_recap()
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
			if float(p[stat]) > 0.0:
				parts.append("%s %s" % [String(ScreenData.STAT_SHORT[stat]), NumFmt.short(float(p[stat]))])
		var row: Array = _rows[i]
		(row[2] as Label).text = "%s · %d-star" % [String(UnitData.UNITS[k]["name"]), best]
		var line := "  ".join(parts.slice(0, 2))  # Two stats when they fit, else the first (DECISIONS O4).
		(row[0] as Label).text = line if line.length() <= ScreenData.CLASS_STATS_MAX_CHARS or parts.size() < 2 else parts[0]
		(row[0] as Label).tooltip_text = "\n".join(parts)
		var have := s.copies_owned(k)
		var need := int(pow(ShopData.MERGE_COPIES, mini(best, ShopData.STAR_MAX - 1)))  # Copies of the next star (9 for a 3-star).
		var c: Label = row[1]
		c.text = "%d/%d" % [have, need] if best < ShopData.STAR_MAX else String(ScreenData.PART1_WORDS["top_star"])
		c.add_theme_color_override("font_color", ScreenData.SOUL if best < ShopData.STAR_MAX and have % ShopData.MERGE_COPIES == ShopData.MERGE_COPIES - 1 else ScreenData.DIM)
		c.tooltip_text = String(ScreenData.PART1_WORDS["copies"])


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
		var c := UiTheme.tier_label("", UiTheme.Tier.BODY, ScreenData.DIM)
		c.custom_minimum_size.x = ScreenData.CLASS_BUTTON_W
		c.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		c.mouse_filter = Control.MOUSE_FILTER_PASS
		h.add_child(c)
		_rows.append([st, c, nm])
