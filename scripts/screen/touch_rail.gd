## TouchRail: thumb-sized copies of the main screen's busiest buttons for a
## phone in landscape (DECISIONS V5). A phone is wider than 16:9, so the
## canvas_items / expand stretch leaves spare layout width beside the fixed
## 1280 x 720 screen; MainScreen puts this column there when
## TouchSupport.is_mobile() and the spare width holds it. Each button is
## ScreenData.TOUCH_RAIL_BUTTON_H layout px tall (about 44 CSS px at 844 x 390)
## and calls the same act_*() as the original, so there is no second rule
## path. The desktop never shows it.
class_name TouchRail
extends PanelContainer

## The owning screen.
var screen: MainScreen = null
## Buttons by id (ScreenData.TOUCH_RAIL_ITEMS).
var buttons: Dictionary = {}


## Builds the column for `scr`.
func build(scr: MainScreen) -> void:
	screen = scr
	add_theme_stylebox_override("panel", UiTheme.style("panel"))
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", int(ScreenData.TOUCH_RAIL_GAP))
	add_child(box)
	var acts := {"fight": scr.act_fight, "speed": scr.act_speed, "pause": scr.act_pause, "reroll": scr.act_reroll,
			"lock": scr.act_lock, "level": scr.act_level_necro, "menu": scr.act_menu}  # Item id -> its action.
	for id: String in ScreenData.TOUCH_RAIL_ITEMS:
		var b := Button.new()
		b.custom_minimum_size.y = ScreenData.TOUCH_RAIL_BUTTON_H
		b.focus_mode = Control.FOCUS_NONE
		UiTheme.set_tier(b, UiTheme.Tier.BODY)
		b.pressed.connect(acts[id])
		box.add_child(b)
		buttons[id] = b


## Re-reads the state (the same words and colours as the top bar and the shop column).
func refresh() -> void:
	var s := screen.s
	var w := ScreenData.WORDS
	var sp := screen.speeds()
	(buttons["fight"] as Button).text = String(w["fight"])
	(buttons["fight"] as Button).disabled = screen.fighting()
	(buttons["speed"] as Button).text = "%dx" % int(sp[mini(screen.speed_index, sp.size() - 1)])
	(buttons["pause"] as Button).text = String(w["resume"]) if screen.paused else String(w["pause"])
	UiTheme.style_button(buttons["pause"], "button", "gold" if screen.paused else "")
	var rc := Shop.reroll_cost(s)
	(buttons["reroll"] as Button).text = "%s\n%s" % [String(w["reroll"]), "free" if rc == 0 else NumFmt.short(rc)]
	ShopPanel._afford(buttons["reroll"], rc <= s.bone)
	(buttons["lock"] as Button).text = String(w["unlock"]) if s.locked else String(w["lock"])
	UiTheme.style_button(buttons["lock"], "button", "gold" if s.locked else "")
	var lc := s.necro_level_cost()
	(buttons["level"] as Button).text = String(w["top"]) if lc < 0 else "%s\n%s" % [String(w["level"]), NumFmt.short(lc)]
	ShopPanel._afford(buttons["level"], lc >= 0 and lc <= s.bone)
	(buttons["menu"] as Button).text = MenuData.MENU
