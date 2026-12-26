## OfferCard: one of the shop's five offers (GDD §10.1 bottom, §10.2 "Buy:
## click / tap an offer, 1-5, focus + A"). Shows the class's icon and name,
## its price (soul-teal when affordable, crimson when not), its tier as
## coloured pips, its kinship and the copies left in its pool. Also a sell
## drop target (a unit dragged onto the shop is sold). Reads the RunState and
## Shop for display only; buying goes through MainScreen.act_buy().
class_name OfferCard
extends Button

## The owning screen.
var screen: MainScreen = null
## Offer index 0..ShopData.OFFERS-1.
var index: int = 0
## Unit icon.
var _icon: IconArt = null
## Class name line.
var _name: Label = null
## Price line ("3").
var _cost: Label = null
## Kinship icon.
var _kin: IconArt = null
## Second kinship's icon (the Turncoats; hidden for a class with one kinship).
var _kin2: IconArt = null
## Tier pips + pool line ("12 left").
var _pool: Label = null


## A card for offer `i`.
static func make(scr: MainScreen, i: int) -> OfferCard:
	var c := OfferCard.new()
	c.screen = scr
	c.index = i
	c.custom_minimum_size = ScreenData.OFFER_SIZE
	c.focus_mode = Control.FOCUS_ALL
	c.clip_contents = true
	var box := VBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 0)
	c.add_child(box)
	var top := HBoxContainer.new()  # Icon + price.
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(top)
	c._icon = IconArt.make("", ScreenData.UNIT_ICON_PX)
	top.add_child(c._icon)
	var right := VBoxContainer.new()  # Price over kinship.
	right.mouse_filter = Control.MOUSE_FILTER_IGNORE
	right.add_theme_constant_override("separation", 0)
	top.add_child(right)
	c._cost = UiTheme.tier_label("", UiTheme.Tier.NAME)
	right.add_child(c._cost)
	c._kin = IconArt.make("", ScreenData.SMALL_ICON_PX)
	var kins := HBoxContainer.new()  # Both kinships, side by side.
	kins.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kins.add_theme_constant_override("separation", 0)
	right.add_child(kins)
	kins.add_child(c._kin)
	c._kin2 = IconArt.make("", ScreenData.SMALL_ICON_PX)
	c._kin2.visible = false
	kins.add_child(c._kin2)
	c._name = UiTheme.tier_label("", UiTheme.Tier.BODY)
	c._name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	c._name.clip_text = true
	box.add_child(c._name)
	c._pool = UiTheme.tier_label("", UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	c._pool.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(c._pool)
	c.pressed.connect(func() -> void: scr.act_buy(i))
	c.mouse_entered.connect(func() -> void: scr.show_offer_detail(i, c.get_global_rect()))
	c.focus_entered.connect(func() -> void: scr.show_offer_detail(i, c.get_global_rect()))
	c.mouse_exited.connect(scr.hide_detail)
	c.focus_exited.connect(scr.hide_detail)
	return c


## Re-reads the offer.
func refresh() -> void:
	var s := screen.s
	var kind := String(s.offers[index]) if index < s.offers.size() else ""
	_kin2.visible = false
	var dragging := screen.dragging >= 0  # The shop is a sell zone during a drag.
	if dragging:
		_icon.set_icon("")
		_kin.set_icon("")
		_cost.text = "+" + NumFmt.short(Shop.sell_value(s, screen.dragging))
		_cost.add_theme_color_override("font_color", ScreenData.SOUL)
		_name.text = String(ScreenData.WORDS["sell"])
		_pool.text = ""
		UiTheme.style_button(self, "card", "gold")
		return
	UiTheme.style_button(self, "card", "violet")
	if kind == "":
		_icon.set_icon("")
		_kin.set_icon("")
		_cost.text = ""
		_name.text = String(ScreenData.WORDS["sold"])
		_name.add_theme_color_override("font_color", ScreenData.DIM)
		_pool.text = ""
		return
	var price := Shop.price(s, kind)
	_icon.set_icon(kind)
	var kins := Synergies.kinships_of(kind)
	_kin.set_icon(String(ScreenData.KINSHIP_ICONS[kins[0]]))
	_kin2.visible = kins.size() > 1
	if _kin2.visible:
		_kin2.set_icon(String(ScreenData.KINSHIP_ICONS[kins[1]]))
	_cost.text = NumFmt.short(price)
	_cost.add_theme_color_override("font_color", ScreenData.SOUL if price <= s.bone else ScreenData.CRIMSON)
	_name.text = short_name(kind)
	_name.add_theme_color_override("font_color", ScreenData.TIER_COLOURS[Shop.tier_of(kind)])
	_pool.text = "T%d · %d left" % [Shop.tier_of(kind), Shop.pool_left(s, kind)]


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and (data as Dictionary).has("uid")


func _drop_data(_at: Vector2, data: Variant) -> void:
	screen.act_sell(int((data as Dictionary)["uid"]))


## The class's short name for a card (the last word: "Skeleton Warrior" -> "Warrior"; the card shows the full name).
static func short_name(kind: String) -> String:
	var n := String(UnitData.UNITS[kind]["name"])
	return n.get_slice(" ", n.get_slice_count(" ") - 1)
