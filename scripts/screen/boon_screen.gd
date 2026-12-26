## BoonScreen: the pick of 1 boon from 3 (Boons; DECISIONS K8). The Shell opens
## it after the fight that brought the pick (MainScreen.choice_requested) and when
## a menu closes with a pick waiting. One card per offered boon (icon, name,
## effect), side by side, stacked in portrait. Picking takes it at once; with
## more picks waiting (a start past Act I) the next three show. Back = look at
## the board first; Fight asks again.
class_name BoonScreen
extends MenuScreen

## The Shell that opened it.
var shell: Shell = null


## A picker over `p_shell` for its run's waiting picks.
static func make(p_shell: Shell) -> BoonScreen:
	var b := BoonScreen.new()
	b.shell = p_shell
	b.title_text = MenuData.BOON_TITLE
	b.accent = "gold"
	b.back.connect(p_shell.close_menu)
	return b


func _build(b: VBoxContainer) -> void:
	var s := shell.screen.s  # The run.
	var head := UiTheme.tier_label(MenuData.BOON_HINT if s.boon_picks <= 1 else MenuData.BOON_LEFT % s.boon_picks, UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(head)
	var row := BoxContainer.new()  # The cards.
	row.vertical = Orientation.is_portrait()
	row.add_theme_constant_override("separation", MenuData.ROW_GAP)
	b.add_child(row)
	for id: String in s.boon_offer:
		var boon: Dictionary = BoonData.BOONS[id]
		row.add_child(_card(id, boon, String(boon["desc"]), "gold"))


## The card of choice `id`: one button that picks it. `look` = its row ("name", "icon"), `text` = the lines
## under the name, `accent` = the button accent (UiTheme.style_button()).
func _card(id: String, look: Dictionary, text: String, accent: String) -> Button:
	var c := Button.new()
	c.custom_minimum_size = lay("BOON_CARD")
	c.set_meta("choice", id)
	UiTheme.style_button(c, "button", accent)
	c.pressed.connect(pick.bind(id))
	var v := VBoxContainer.new()  # Icon, name, effect.
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT, Control.PRESET_MODE_MINSIZE, MenuData.BOON_PAD)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 4)
	c.add_child(v)
	var ic := IconArt.make(String(look["icon"]), MenuData.BOON_ICON)
	ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(ic)
	var nm := UiTheme.tier_label(String(look["name"]), UiTheme.Tier.NAME, ScreenData.GOLD)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(nm)
	var ds := UiTheme.tier_label(text, UiTheme.Tier.BODY)
	ds.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ds.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(ds)
	return c


## Takes boon `id`; the next offer shows, or the screen closes with the last pick.
func pick(id: String) -> void:
	if UiMotion.is_closing(self) or shell.screen.act_boon(id) != "":
		return
	if shell.screen.s.boon_picks > 0:
		shell.open_choice()
	else:
		shell.close_menu()
