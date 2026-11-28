## KinRail: the left rail's kinship and Bond tracker (GDD §10.1, §4), read
## from Synergies.evaluate() on the board as the next fight will see it
## (Descent.sim_board()). Every kinship row shows its icon, name and
## "count / next threshold" (gold when a tier is on, greyed when off); the
## Bond list shows every Bond with at least one of its classes on the board
## (gold when on; the active ones first, then the rest in BOND_ORDER). Rows are flat focusable buttons: hover or focus shows the
## hint (what it does, its thresholds or classes) in the detail card.
class_name KinRail
extends PanelContainer

## The owning screen.
var screen: MainScreen = null
## Kinship rows by id: [button, icon, name label, count label].
var _kin: Dictionary = {}
## Bond list box (rebuilt on refresh).
var _bonds: VBoxContainer = null
## Last evaluation (for the hints).
var _eval: Dictionary = {}


## Builds the rail for `scr`.
func build(scr: MainScreen) -> void:
	screen = scr
	add_theme_stylebox_override("panel", UiTheme.style("panel"))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	add_child(box)
	box.add_child(UiTheme.tier_label("Kinships", UiTheme.Tier.LABEL, UiTheme.TEXT_DIM))
	for id: String in SynergyData.KINSHIP_ORDER:
		var row := _row(box, String(ScreenData.KINSHIP_ICONS.get(id, "")))
		row[0].mouse_entered.connect(func() -> void: _hint_kin(id, row[0]))
		row[0].focus_entered.connect(func() -> void: _hint_kin(id, row[0]))
		_kin[id] = row
	box.add_child(UiTheme.divider())
	box.add_child(UiTheme.tier_label("Bonds", UiTheme.Tier.LABEL, UiTheme.TEXT_DIM))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_bonds = VBoxContainer.new()
	_bonds.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bonds.add_theme_constant_override("separation", 0)
	scroll.add_child(_bonds)


## One tracker row in `parent`: [button, icon, name, count]. A `tall` row
## (Bonds: long names) wraps its name onto two lines instead of cutting it.
func _row(parent: Control, icon: String, tall: bool = false) -> Array:
	var b := Button.new()
	b.flat = true
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size.y = ScreenData.RAIL_BOND_ROW_H if tall else ScreenData.RAIL_ROW_H
	b.mouse_exited.connect(screen.hide_detail)
	b.focus_exited.connect(screen.hide_detail)
	parent.add_child(b)
	var h := HBoxContainer.new()
	h.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_theme_constant_override("separation", 4)
	b.add_child(h)
	var ic := IconArt.make(icon, ScreenData.SMALL_ICON_PX + 6.0)
	h.add_child(ic)
	var nm := UiTheme.tier_label("", UiTheme.Tier.BODY)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if tall:
		nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else:
		nm.clip_text = true
	h.add_child(nm)
	var count := UiTheme.tier_label("", UiTheme.Tier.BODY)
	count.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(count)
	return [b, ic, nm, count]


## Re-reads the board's synergies.
func refresh() -> void:
	_eval = Synergies.evaluate(Descent.sim_board(screen.s))
	var kin: Dictionary = _eval["kinships"]
	for id: String in SynergyData.KINSHIP_ORDER:
		var k: Dictionary = kin[id]
		var row: Array = _kin[id]
		var on := int(k["tier"]) > 0  # A tier is active.
		var col := ScreenData.GOLD if on else (UiTheme.TEXT if int(k["count"]) > 0 else ScreenData.DIM)
		(row[1] as IconArt).set_icon((row[1] as IconArt).icon, 1.0 if on else ScreenData.INACTIVE_ALPHA)
		(row[2] as Label).text = String(SynergyData.KINSHIPS[id]["name"])
		(row[2] as Label).add_theme_color_override("font_color", col)
		var nxt := int(k["next"])  # Next threshold (-1 = maxed).
		(row[3] as Label).text = "%d/%d" % [int(k["count"]), nxt] if nxt > 0 else "%d max" % int(k["count"])
		(row[3] as Label).add_theme_color_override("font_color", col)
	for c in _bonds.get_children():
		_bonds.remove_child(c)
		c.queue_free()
	var classes: Dictionary = _eval["classes"]
	var active: Array = _eval["bonds"]
	var order: Array = active.duplicate()  # Active Bonds first (25 Bonds: the lit ones stay above the fold).
	for id: String in SynergyData.BOND_ORDER:
		if not active.has(id):
			order.append(id)
	for id: String in order:
		var bond: Dictionary = SynergyData.BONDS[id]
		var present := false  # One of its classes is on the board.
		for k: String in _flat(bond):
			present = present or classes.has(k)
		if String(bond["rule"]) == "distinct":
			present = not classes.is_empty()
		if not present:
			continue
		var on := active.has(id)
		var row := _row(_bonds, String(ScreenData.BOND_ICONS.get(id, "")), true)
		(row[1] as IconArt).set_icon((row[1] as IconArt).icon, 1.0 if on else ScreenData.INACTIVE_ALPHA)
		(row[2] as Label).text = String(bond["name"])
		(row[2] as Label).add_theme_color_override("font_color", ScreenData.GOLD if on else ScreenData.DIM)
		var b: Button = row[0]
		b.mouse_entered.connect(func() -> void: _hint_bond(id, b))
		b.focus_entered.connect(func() -> void: _hint_bond(id, b))


## Every class id a Bond names (alternatives flattened).
static func _flat(bond: Dictionary) -> Array:
	var out: Array = []
	for e: Variant in bond.get("classes", []):
		out.append_array(e if e is Array else [e])
	return out


## A class's display name (ids not in the game yet are prettified).
static func class_name_of(k: String) -> String:
	return String(UnitData.UNITS[k]["name"]) if UnitData.UNITS.has(k) else k.capitalize()


func _hint_kin(id: String, b: Control) -> void:
	var row: Dictionary = SynergyData.KINSHIPS[id]
	var k: Dictionary = _eval["kinships"][id]
	var th := PackedStringArray()
	for t: Variant in row["thresholds"]:
		th.append(str(int(t)))
	var names := PackedStringArray()
	for c: String in row["classes"]:
		if UnitData.UNITS.has(c):
			names.append(("+ " if (_eval["classes"] as Dictionary).has(c) else "- ") + class_name_of(c))
	screen.show_text_detail(String(row["name"]), int(k["tier"]) > 0, [String(row["desc"]),
			"Tiers at %s different classes" % " / ".join(th), "\n".join(names)], b.get_global_rect())


func _hint_bond(id: String, b: Control) -> void:
	var bond: Dictionary = SynergyData.BONDS[id]
	var need := PackedStringArray()
	for e: Variant in bond.get("classes", []):
		var alts: Array = e if e is Array else [e]
		var n := PackedStringArray()
		for c: String in alts:
			n.append(class_name_of(c))
		need.append(" or ".join(n))
	var rule := String(bond["rule"])
	var who := "Any %d different classes" % int(bond.get("count", 0)) if rule == "distinct" else (
			"Any %d of: %s" % [int(bond.get("count", 0)), ", ".join(need)] if rule == "any_of" else ", ".join(need))
	screen.show_text_detail(String(bond["name"]), (_eval["bonds"] as Array).has(id), [String(bond["desc"]),
			who, "Each at %d stars" % SynergyData.BOND_STARS], b.get_global_rect())
