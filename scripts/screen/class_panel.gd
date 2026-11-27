## ClassPanel: the class-level panel (GDD §10.1 bottom, §3.3, §10.3): one
## row per class the player owns (board or bench), its icon, name and level,
## the real change one more level makes for its best-starred copy ("HP 108 ->
## 117 · DMG 18 -> 19", from RunState.class_preview()), and a Level button
## with the cost (soul-teal when affordable, crimson when not). Levelling goes
## through MainScreen.act_level_class().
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


## Builds the panel for `scr`.
func build(scr: MainScreen) -> void:
	screen = scr
	add_theme_stylebox_override("panel", UiTheme.style("panel"))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	add_child(box)
	box.add_child(UiTheme.tier_label("Class levels", UiTheme.Tier.LABEL, UiTheme.TEXT_DIM))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 2)
	scroll.add_child(_list)


## The owned classes, cheapest tier first, then by name.
func _owned() -> Array:
	var ks: Array = []
	for u: Dictionary in screen.s.units:
		if not ks.has(String(u["kind"])):
			ks.append(String(u["kind"]))
	ks.sort_custom(func(a: String, b: String) -> bool:
		return Shop.tier_of(a) < Shop.tier_of(b) or (Shop.tier_of(a) == Shop.tier_of(b) and a < b))
	return ks


## Re-reads the levels and previews.
func refresh() -> void:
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
		(row[0] as Label).text = "  ".join(parts.slice(0, 2))
		var b: Button = row[1]
		b.text = NumFmt.short(int(p["cost"]))
		ShopPanel._afford(b, int(p["cost"]) <= s.bone)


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
