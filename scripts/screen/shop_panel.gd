## ShopPanel: the bottom dock (GDD §10.1): the bench row (9 UnitSlots) and
## the shop row (5 OfferCards, then Reroll with its cost, Lock, and the
## Necromancer Level button with its cost; hovering it shows the Army Cap and
## the shop odds now and after). The Army Cap readout sits on the board. The shop row is also the sell zone: drop a unit anywhere on it.
## Prices, odds and caps come from Shop / RunState; buttons call the screen.
class_name ShopPanel
extends VBoxContainer

## The owning screen.
var screen: MainScreen = null
## Bench slots 0..8.
var slots: Array[UnitSlot] = []
## Offer cards 0..4.
var offers: Array[OfferCard] = []
## Shop buttons.
var reroll: Button = null
## See reroll.
var lock: Button = null
## See reroll.
var level: Button = null
## The shop row (offers + Reroll / Lock / Level; the sell zone). In portrait MainScreen moves it into the
## drawer and this dock keeps only the bench (DECISIONS P4).
var shop_row: PanelContainer = null
## The landscape column of Reroll / Lock / Level (right of the offers).
var _col: VBoxContainer = null
## The portrait row of Reroll / Lock / Level under the offers (touch-sized; hidden in landscape).
var _btn_row: HBoxContainer = null


## The sell zone: the shop row's panel accepts a dragged unit.
class _SellZone:
	extends PanelContainer
	## The owning screen.
	var screen: MainScreen = null

	func _can_drop_data(_at: Vector2, data: Variant) -> bool:
		return data is Dictionary and (data as Dictionary).has("uid")

	func _drop_data(_at: Vector2, data: Variant) -> void:
		screen.act_sell(int((data as Dictionary)["uid"]))


## Builds the dock for `scr`.
func build(scr: MainScreen) -> void:
	screen = scr
	add_theme_constant_override("separation", int(ScreenData.SHOP.position.y - ScreenData.BENCH.end.y))
	var bench := PanelContainer.new()
	bench.add_theme_stylebox_override("panel", UiTheme.style("panel"))
	bench.custom_minimum_size = ScreenData.BENCH.size
	add_child(bench)
	var bh := HBoxContainer.new()
	bh.add_theme_constant_override("separation", int(ScreenData.SLOT_GAP))
	bench.add_child(bh)
	for i in ShopData.BENCH_SLOTS:
		var u := UnitSlot.bench(scr, i)
		u.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bh.add_child(u)
		slots.append(u)
	var shop := _SellZone.new()
	shop.screen = scr
	shop.add_theme_stylebox_override("panel", UiTheme.style("panel"))
	shop.custom_minimum_size = ScreenData.SHOP.size
	add_child(shop)
	shop_row = shop
	var stack := VBoxContainer.new()  # The offers row, then (portrait only) the button row.
	stack.add_theme_constant_override("separation", int(ScreenData.OFFER_GAP))
	shop.add_child(stack)
	var sh := HBoxContainer.new()
	sh.add_theme_constant_override("separation", int(ScreenData.OFFER_GAP))
	stack.add_child(sh)
	_btn_row = HBoxContainer.new()
	_btn_row.add_theme_constant_override("separation", int(ScreenData.OFFER_GAP))
	_btn_row.visible = false
	stack.add_child(_btn_row)
	for i in ShopData.OFFERS:
		var c := OfferCard.make(scr, i)
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		sh.add_child(c)
		offers.append(c)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_theme_constant_override("separation", 2)
	sh.add_child(col)
	_col = col
	reroll = _button(col, "ot_reroll", scr.act_reroll)
	lock = _button(col, "ot_lock", scr.act_lock)
	level = _button(col, "", scr.act_level_necro)
	level.mouse_entered.connect(func() -> void: scr.show_level_detail(level.get_global_rect()))
	level.focus_entered.connect(func() -> void: scr.show_level_detail(level.get_global_rect()))
	level.mouse_exited.connect(scr.hide_detail)
	level.focus_exited.connect(scr.hide_detail)


## Portrait (`on`): Reroll / Lock / Level move to a touch-sized row under the offers (the drawer is only
## P_LAYOUT.x wide); landscape: back to the column right of the offers.
func set_portrait(on: bool) -> void:
	if on == _btn_row.visible:
		return
	_btn_row.visible = on
	_col.visible = not on
	for b: Button in [reroll, lock, level]:
		b.get_parent().remove_child(b)
		(_btn_row if on else _col).add_child(b)
		b.custom_minimum_size.y = ScreenData.P_BUTTON_H if on else ScreenData.SHOP_BUTTON_H
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL if on else Control.SIZE_FILL


## A shop-column button calling `fn`, with `action`'s chip inside its right edge.
func _button(col: VBoxContainer, action: String, fn: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size.y = ScreenData.SHOP_BUTTON_H
	b.focus_mode = Control.FOCUS_ALL
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	UiTheme.set_tier(b, UiTheme.Tier.BODY)
	b.pressed.connect(fn)
	b.add_theme_constant_override("icon_max_width", int(ScreenData.SMALL_ICON_PX))
	col.add_child(b)
	if action != "":
		InputHints.attach(b, action, true, ScreenData.CHIP_INSET)
	return b


## Re-reads the state.
func refresh() -> void:
	var s := screen.s
	for u in slots:
		u.queue_redraw()
	for c in offers:
		c.refresh()
	var rc := Shop.reroll_cost(s)
	reroll.text = "%s %s" % [String(ScreenData.WORDS["reroll"]), "free" if rc == 0 else NumFmt.short(rc)]
	_afford(reroll, rc <= s.bone)
	lock.text = String(ScreenData.WORDS["unlock"]) if s.locked else String(ScreenData.WORDS["lock"])
	UiTheme.style_button(lock, "button", "gold" if s.locked else "")
	var lc := s.necro_level_cost()
	level.text = String(ScreenData.WORDS["top"]) if lc < 0 else "%s %s" % [String(ScreenData.WORDS["level"]), NumFmt.short(lc)]
	_afford(level, lc >= 0 and lc <= s.bone)


## Soul-teal text when affordable, crimson when not (owner colour rule).
static func _afford(b: Button, ok: bool) -> void:
	var c := ScreenData.SOUL if ok else ScreenData.CRIMSON
	for k: String in ["font_color", "font_hover_color", "font_focus_color"]:
		b.add_theme_color_override(k, c)
