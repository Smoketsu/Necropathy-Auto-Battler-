## LoadoutScreen: the pre-descent picks of the Part I systems (GDD §8.1,
## §8.3; DECISIONS W2): three tabs. Commander: every CommanderData row in
## ORDER (the Gravecaller first) as a card with portrait, perk and aura; the
## locked ones show their unlock reason (Loadout.commander_locked()) and a
## Soul Ash Commander a Buy price. Ultimate: the UltimateData rows the same
## way. Relics: every RelicData row with its effect and trade-off, Buy (Soul
## Ash, kept forever) and Equip / Remove in the relic slots
## (MetaModifiers.relic_slots(): 1, more with the Relic Altar). Picks and
## equips work only between descents (shell.between, like difficulty); in a
## descent the screen shows them read-only. Buying works any time (a
## permanent purchase changes nothing in the running descent). Every rule
## goes through Loadout; the Shell saves (meta_changed()). Back returns to
## the Ossuary when it was opened from there.
class_name LoadoutScreen
extends MenuScreen

## The Shell that opened it.
var shell: Shell = null
## The tab shown ("commander", "ultimate", "relics").
var tab: String = "commander"
## Tab buttons by id.
var _tabs: Dictionary = {}
## The card grid (rebuilt).
var _grid: GridContainer = null
## The scroll around the card grid.
var _scroll: ScrollContainer = null
## The status line under the grid (slots / when picks apply).
var _status: Label = null
## True when Back reopens the Ossuary (opened from its before-descent box).
var from_ossuary: bool = false


## The screen over `p_shell` (`p_from_ossuary`: Back reopens the Ossuary).
static func make(p_shell: Shell, p_from_ossuary: bool = false) -> LoadoutScreen:
	var o := LoadoutScreen.new()
	o.shell = p_shell
	o.from_ossuary = p_from_ossuary
	o.title_text = MenuData.LOADOUT_TITLE
	o.show_ash = true
	o.ash_value = p_shell.meta.soul_ash
	o.phyl_value = MenuScreen.phyl_of(p_shell.meta)
	o.back.connect(o._leave)
	return o


func _build(b: VBoxContainer) -> void:
	_tabs = tab_row(b, MenuData.LOADOUT_TABS, _show, MenuData.OSSUARY_TAB)
	_grid = GridContainer.new()
	_grid.columns = int(MenuScreen.lay("LOADOUT_COLS"))
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	var scroll := ScrollContainer.new()  # 54 Commanders do not fit: the grid scrolls (DECISIONS N1).
	_scroll = scroll
	scroll.custom_minimum_size = Vector2((MenuData.LOADOUT_CARD.x + 8.0) * int(MenuScreen.lay("LOADOUT_COLS")) + 16.0, float(MenuScreen.lay("LOADOUT_LIST_H")))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	b.add_child(scroll)
	scroll.add_child(_grid)
	_status = UiTheme.tier_label("", UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(_status)
	_refresh()


## Shows tab `id`.
func _show(id: String) -> void:
	tab = id
	Sfx.play("ui_tick")
	_refresh()


## Rebuilds the cards and the status line.
func _refresh() -> void:
	mark_tabs(_tabs, tab)
	set_ash(shell.meta.soul_ash)
	for c in _grid.get_children():
		(c as Control).visible = false  # Freed at the frame's end: the pressed button may sit in it (DECISIONS W8).
		c.queue_free()
	var m := shell.meta
	match tab:
		"commander":
			for id: String in CommanderData.ORDER:
				var r: Dictionary = CommanderData.COMMANDERS[id]
				_card(id, String(r["name"]), "%s: %s" % [String(r["perk"]), String(r["desc"])], String(r["sprite"]), "",
						Loadout.commander_locked(m, id), m.commander == id)
		"ultimate":
			for id: String in UltimateData.ORDER:
				var r: Dictionary = UltimateData.ULTIMATES[id]
				_card(id, String(r["name"]), String(r["desc"]), "", String(r["icon"]), Loadout.ultimate_locked(m, id), m.ultimate == id)
		"relics":
			for id: String in RelicData.ORDER:
				var r: Dictionary = RelicData.RELICS[id]
				_card(id, String(r["name"]), String(r["desc"]), "", String(r["icon"]), "", m.relics.has(id))
	var w: Dictionary = MenuData.LOADOUT_WORDS
	var when := String(w["pick_now"] if shell.between else w["pick_later"])
	if tab == "relics":
		when = String(w["slots"]) % [m.relics.size(), MetaModifiers.of(m).relic_slots()] + "  ·  " + when
	_status.text = when
	TouchSupport.pass_drags(_scroll)  # Finger-scroll over the new cards.
	_status.add_theme_color_override("font_color", ScreenData.SOUL if shell.between else UiTheme.TEXT_DIM)


## One card: art (a sprite portrait or an icon), name, text, and its button (pick / buy / equip).
func _card(id: String, nm: String, text: String, sprite: String, icon: String, locked: String, on: bool) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = MenuData.LOADOUT_CARD
	card.add_theme_stylebox_override("panel", UiTheme.style("card", "gold" if on else "violet"))
	_grid.add_child(card)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	card.add_child(h)
	var dark := locked != "" and Loadout.price(id) < 0
	if sprite != "":
		h.add_child(SpritePortrait.make(sprite, MenuData.LOADOUT_ART))
		(h.get_child(0) as SpritePortrait).dark = dark
	else:
		var ic := IconArt.make(icon, MenuData.LOADOUT_ART.x)
		ic.alpha = ScreenData.INACTIVE_ALPHA if dark else 1.0
		ic.modulate.a = ic.alpha
		h.add_child(ic)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	h.add_child(v)
	v.add_child(UiTheme.tier_label(nm, UiTheme.Tier.BODY, ScreenData.GOLD if on else UiTheme.TEXT))
	var d := UiTheme.tier_label(text, UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.custom_minimum_size.x = MenuData.LOADOUT_CARD.x - MenuData.LOADOUT_ART.x - 36.0
	d.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(d)
	var m := shell.meta
	var price := Loadout.price(id)
	var b := TouchButton.new()
	b.custom_minimum_size.y = ScreenData.SHOP_BUTTON_H
	UiTheme.set_tier(b, UiTheme.Tier.BODY)
	var w: Dictionary = MenuData.LOADOUT_WORDS
	if price >= 0 and not m.owned.has(id) and (tab == "relics" or locked != ""):
		b.text = NumFmt.short(price)  # Buy with Soul Ash (kept forever).
		b.icon = SpriteBank.texture("icons/" + MenuData.ASH_ICON_STEM)
		b.add_theme_constant_override("icon_max_width", int(ScreenData.SMALL_ICON_PX))
		ShopPanel._afford(b, price <= m.soul_ash)
		b.pressed.connect(func() -> void: buy(id))
	elif locked != "":
		b.text = locked  # The unlock reason (crimson: not yet).
		b.disabled = true
		b.add_theme_color_override("font_disabled_color", ScreenData.CRIMSON)
	elif tab == "relics":
		b.text = String(w["remove"] if on else w["equip"])
		b.disabled = not shell.between
		b.pressed.connect(func() -> void: toggle_relic(id))
	else:
		b.text = String(w["chosen"] if on else w["pick"])
		b.disabled = not shell.between or on
		if on:
			UiTheme.style_button(b, "button", "gold")
		b.pressed.connect(func() -> void: pick(id))
	v.add_child(b)


## Picks Commander / ultimate `id` on the shown tab (between descents). "" or the refusal reason.
func pick(id: String) -> String:
	if not shell.between:
		return String(MenuData.LOADOUT_WORDS["pick_later"])
	var r := Loadout.pick_commander(shell.meta, id) if tab == "commander" else Loadout.pick_ultimate(shell.meta, id)
	_done(r, "ui_confirm")
	return r


## Buys item `id` with Soul Ash (Loadout.buy()). "" or the refusal reason.
func buy(id: String) -> String:
	var r := Loadout.buy(shell.meta, id)
	_done(r, "purchase")
	return r


## Equips relic `id`, or takes it off when equipped (between descents). "" or the refusal reason.
func toggle_relic(id: String) -> String:
	if not shell.between:
		return String(MenuData.LOADOUT_WORDS["pick_later"])
	var r := ""
	if shell.meta.relics.has(id):
		Loadout.unequip_relic(shell.meta, id)
	else:
		r = Loadout.equip_relic(shell.meta, id)
	_done(r, "ui_tick")
	return r


## After an action: the sound (denied on a refusal), save, refresh.
func _done(r: String, sound: String) -> void:
	if r != "":
		Sfx.play("denied")
		_status.text = r
		_status.add_theme_color_override("font_color", ScreenData.CRIMSON)
		return
	Sfx.play(sound)
	shell.meta_changed()
	_refresh()


## Back: to the Ossuary when it came from there; else closed, and between descents the descent
## begins (Shell.descend(): rebuilds the untouched descent so start-of-descent relics apply).
func _leave() -> void:
	if from_ossuary:
		shell.open_ossuary()
		return
	if shell.between:
		shell.descend()
	shell.close_menu()
