## KinRail: the left rail's kinship and Bond tracker (GDD §10.1, §4), read
## from Synergies.evaluate() on the board as the next fight will see it
## (Descent.sim_board()). Every kinship row shows its icon, name and
## "count / next threshold" (gold when a tier is on, greyed when off); at its top
## tier the row becomes a taller button with the vow in force: pressing it opens
## the VowScreen (DECISIONS KV4). The
## Bond list shows every Bond with at least one of its classes on the board
## (gold when on; under them the run's boons, as icons with a hint; the active ones first, then the rest in BOND_ORDER). Rows are flat focusable buttons: hover or focus shows the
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
		row[0].pressed.connect(func() -> void: screen.act_open_vow(id))
		_kin[id] = row
	box.add_child(UiTheme.divider())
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
		var top := Synergies.at_top(id, int(k["tier"]))  # A vow decides its effects: the row is a button.
		var b: Button = row[0]
		b.flat = not top
		b.custom_minimum_size.y = ScreenData.RAIL_ROW_H if not top else (ScreenData.P_BUTTON_H if screen.portrait else ScreenData.RAIL_BOND_ROW_H)
		var vow := Vows.kept(screen.s, id)
		(row[2] as Label).text = String(SynergyData.KINSHIPS[id]["name"]) + ("\n" + String(vow.get("name", ScreenData.WORDS["vow_none"])) if top else "")
		(row[2] as Label).add_theme_color_override("font_color", col)
		var nxt := int(k["next"])  # Next threshold (-1 = maxed).
		(row[3] as Label).text = "%d/%d" % [int(k["count"]), nxt] if nxt > 0 else "%d max" % int(k["count"])
		(row[3] as Label).add_theme_color_override("font_color", col)
	for c in _bonds.get_children():
		_bonds.remove_child(c)
		c.queue_free()
	_boon_icons()
	_bonds.add_child(UiTheme.tier_label(String(ScreenData.WORDS["bonds"]), UiTheme.Tier.LABEL, UiTheme.TEXT_DIM))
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


## The run's boons at the top of the scrolling list: a label and one icon button each (nothing without any).
func _boon_icons() -> void:
	if screen.s.boons.is_empty():
		return
	_bonds.add_child(UiTheme.tier_label(String(ScreenData.WORDS["boons"]), UiTheme.Tier.LABEL, UiTheme.TEXT_DIM))
	var grid := GridContainer.new()
	grid.columns = ScreenData.BOON_COLS
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 2)
	_bonds.add_child(grid)
	for id: String in screen.s.boons:
		var boon: Dictionary = BoonData.BOONS[id]
		var b := Button.new()
		b.flat = true
		b.custom_minimum_size = Vector2.ONE * ScreenData.BOON_ICON_PX
		var ic := IconArt.make(String(boon["icon"]), ScreenData.BOON_ICON_PX)
		b.add_child(ic)
		var hint := func() -> void: screen.show_text_detail(String(boon["name"]), true, [String(boon["desc"])], b.get_global_rect())
		b.mouse_entered.connect(hint)
		b.focus_entered.connect(hint)
		b.mouse_exited.connect(screen.hide_detail)
		b.focus_exited.connect(screen.hide_detail)
		grid.add_child(b)


## Every class id a Bond names (alternatives flattened).
static func _flat(bond: Dictionary) -> Array:
	var out: Array = []
	for e: Variant in bond.get("classes", []):
		out.append_array(e if e is Array else [e])
	return out


## A class's display name (ids not in the game yet are prettified).
static func class_name_of(k: String) -> String:
	return String(UnitData.UNITS[k]["name"]) if UnitData.UNITS.has(k) else k.capitalize()


## Kinship `id`'s row (null when unknown).
func row_button(id: String) -> Button:
	return _kin[id][0] if _kin.has(id) else null


## The detail card of kinship `id` beside its row `b`: what it does now, its tiers, its vows, its classes ("+" = on the board).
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
	var vows: Array = (row["vows"] as Dictionary).values().map(func(v: Dictionary) -> String: return String(v["name"]))
	var kept := Vows.kept(screen.s, id) if Synergies.at_top(id, int(k["tier"])) else {}  # The vow in force.
	screen.show_text_detail(String(row["name"]), int(k["tier"]) > 0, [String(kept.get("desc", row["desc"])),
			"Tiers at %s different classes. An evolved one counts as %d" % [" / ".join(th), SynergyData.EVOLVED_COUNT],
			"At %d, a vow: %s" % [int(th[-1]), " or ".join(vows)], ("\n" if names.size() <= ScreenData.KIN_LIST_MAX else ", ").join(names)], b.get_global_rect())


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
