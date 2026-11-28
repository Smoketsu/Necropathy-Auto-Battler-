## PortraitTabs: the portrait main screen's bottom tab bar (GDD §10.1 "the rails
## collapse into tabs, and the shop opens as a drawer"; DECISIONS P4-P5): one
## touch-sized button per ScreenData.P_TABS id (Shop, Kin, Boss, Army). A tap
## opens that tab's drawer above the bench (MainScreen.act_tab()); a tap on the
## open tab closes it. The open tab is gold (selection); Army turns soul-teal
## when a new sigil waits in it (new).
## While a unit is dragged the whole bar is the sell zone (the landscape shop
## row's job: the portrait shop row hides in its drawer), and the Shop tab
## says so. Calls the screen's actions only; never touches the run.
class_name PortraitTabs
extends PanelContainer

## The owning screen.
var screen: MainScreen = null
## Tab buttons by id (ScreenData.P_TABS).
var buttons: Dictionary = {}


## Builds the bar for `scr`.
func build(scr: MainScreen) -> void:
	screen = scr
	add_theme_stylebox_override("panel", UiTheme.style("panel"))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", int(ScreenData.P_GAP))
	add_child(row)
	for id: String in ScreenData.P_TABS:
		var b := TouchButton.new()
		b.text = String(ScreenData.P_WORDS[id])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = ScreenData.P_BUTTON_H
		b.focus_mode = Control.FOCUS_ALL
		b.mouse_filter = Control.MOUSE_FILTER_PASS  # A dragged unit dropped on a tab reaches the bar (sell).
		b.set_meta("ui_lift", false)
		b.pressed.connect(func() -> void: scr.act_tab(id))
		row.add_child(b)
		buttons[id] = b


## Re-reads the screen (open tab, drag, sigil news).
func refresh() -> void:
	if screen == null or screen.s == null:
		return
	for id: String in buttons:
		var b := buttons[id] as Button
		var accent := ""  # Kit accent (colour meaning).
		if id == screen.drawer_tab:
			accent = "gold"
		elif (id == "classes" and screen.classes.sigil_news):
			accent = "soul"
		UiTheme.style_button(b, "button", accent)
		b.text = String(ScreenData.P_WORDS["sell" if id == "shop" and screen.dragging >= 0 else id])


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and (data as Dictionary).has("uid")


func _drop_data(_at: Vector2, data: Variant) -> void:
	screen.act_sell(int((data as Dictionary)["uid"]))
