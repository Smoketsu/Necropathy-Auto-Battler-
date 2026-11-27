## SigilPanel: the sigils on the main screen (GDD §8.2), the class panel's
## second tab. Top: the selected unit's sigil slots (Sigils.slots(): 1, a
## 3-star unit 2), held sigils shown; tap / Enter or drag one back to the
## inventory takes it off. Middle: the shop's sigil offer (Act IV on;
## Sigils.offer_price(), Buy). Bottom: the inventory (s.sigils, SigilData
## order) as chips: tap / Enter picks one (gold), then tap / Enter on a unit
## equips it; or drag a chip onto a unit or one of its empty slots. With the
## Reliquary, Pin keeps the picked sigil through the Reckoning (Sigils.pin()).
## Every change goes through MainScreen.act_*() (equip / unequip / buy / pin),
## which call Sigils; hover / focus shows the sigil's card (a recipe only once
## discovered, Evolutions.known()).
class_name SigilPanel
extends VBoxContainer

## The owning screen.
var screen: MainScreen = null
## Selected unit's line ("Warrior · 2 stars" or the hint).
var _unit_label: Label = null
## Selected unit's slot chips (rebuilt).
var _held: HBoxContainer = null
## Shop offer row (hidden when none is offered).
var _offer_row: HBoxContainer = null
## Shop offer chip.
var _offer_chip: SigilChip = null
## Shop offer name / price label.
var _offer_label: Label = null
## Buy button of the shop offer.
var buy_button: Button = null
## Pin / Unpin button (only with the Reliquary).
var pin_button: Button = null
## Inventory chips (rebuilt).
var _inv: HFlowContainer = null
## Empty-inventory line.
var _empty: Label = null


## One sigil chip: an inventory sigil ("inv"), a unit's slot ("held", id "" = empty) or the shop offer ("offer").
class SigilChip:
	extends Button
	## The owning screen.
	var screen: MainScreen = null
	## "inv", "held" or "offer".
	var where: String = "inv"
	## SigilData id ("" = an empty slot).
	var id: String = ""
	## The holder's uid ("held"; -1 otherwise).
	var uid: int = -1

	func _init() -> void:
		custom_minimum_size = Vector2(ScreenData.SIGIL_PX, ScreenData.SIGIL_PX)
		focus_mode = Control.FOCUS_ALL
		for st: String in ["normal", "hover", "pressed", "disabled"]:
			add_theme_stylebox_override(st, UiTheme.style("slot"))
		pressed.connect(_on_press)
		mouse_entered.connect(_hint)
		focus_entered.connect(_hint)
		mouse_exited.connect(func() -> void: screen.hide_detail())
		focus_exited.connect(func() -> void: screen.hide_detail())

	func _on_press() -> void:
		if where == "inv":
			screen.pick_sigil(id)
		elif where == "held" and id != "":
			screen.act_unequip(uid, id)
		elif where == "offer":
			screen.show_sigil_detail(id, get_global_rect(), -1)

	func _hint() -> void:
		if id != "":
			screen.show_sigil_detail(id, get_global_rect(), uid)

	func _get_drag_data(_at: Vector2) -> Variant:
		if id == "" or where == "offer":
			return null
		var prev := IconArt.make(String(SigilData.SIGILS[id]["icon"]), ScreenData.SIGIL_ICON_PX)
		prev.position = -Vector2.ONE * ScreenData.SIGIL_ICON_PX * 0.5
		var holder := Control.new()
		holder.add_child(prev)
		set_drag_preview(holder)
		screen.hide_detail()
		return {"sigil": id, "from": uid}

	func _can_drop_data(_at: Vector2, data: Variant) -> bool:
		if not (data is Dictionary and (data as Dictionary).has("sigil")):
			return false
		return (where == "held" and id == "" and int(data["from"]) != uid) or (where == "inv" and int(data["from"]) >= 0)

	func _drop_data(_at: Vector2, data: Variant) -> void:
		screen.drop_sigil(data, uid if where == "held" else -1)

	func _draw() -> void:
		var r := Rect2(Vector2.ZERO, size)
		if id != "":
			var ip := ScreenData.SIGIL_ICON_PX
			SpriteBank.draw_icon_art(self, String(SigilData.SIGILS[id]["icon"]), Rect2((size - Vector2(ip, ip)) * 0.5, Vector2(ip, ip)))
		var m := screen.s.meta.state if screen.s.meta != null else null
		if where != "offer" and id != "" and m != null and m.pinned_sigil == id:
			var pin := SpriteBank.texture(BattleVfxData.PIP_SPRITE)  # The gold star pip marks the pinned sigil.
			if pin != null:
				draw_texture_rect(pin, Rect2(size.x - ScreenData.SIGIL_MARK_PX, 0, ScreenData.SIGIL_MARK_PX, ScreenData.SIGIL_MARK_PX), false)
		var over := ""
		if where == "inv" and id != "" and id == screen.sel_sigil:
			over = ScreenData.CELL_SELECT
		elif is_hovered() or has_focus():
			over = ScreenData.CELL_HOVER
		var tex := SpriteBank.texture(over) if over != "" else null
		if tex != null:
			draw_texture_rect(tex, r, false)


## Builds the panel for `scr`.
func build(scr: MainScreen) -> void:
	screen = scr
	add_theme_constant_override("separation", 2)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", int(ScreenData.SIGIL_GAP))
	add_child(top)
	_unit_label = UiTheme.tier_label("", UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	_unit_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_unit_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_unit_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top.add_child(_unit_label)
	_held = HBoxContainer.new()
	_held.add_theme_constant_override("separation", int(ScreenData.SIGIL_GAP))
	top.add_child(_held)
	_offer_row = HBoxContainer.new()
	_offer_row.add_theme_constant_override("separation", int(ScreenData.SIGIL_GAP))
	add_child(_offer_row)
	_offer_chip = _chip("offer", "", -1)
	_offer_row.add_child(_offer_chip)
	_offer_label = UiTheme.tier_label("", UiTheme.Tier.BODY)
	_offer_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_offer_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_offer_label.clip_text = true
	_offer_row.add_child(_offer_label)
	buy_button = _button(_offer_row, scr.act_buy_sigil)
	buy_button.icon = SpriteBank.texture("icons/" + ScreenData.BONE_ICON)
	buy_button.add_theme_constant_override("icon_max_width", int(ScreenData.SMALL_ICON_PX))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(scroll)
	var inv_box := HBoxContainer.new()
	inv_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(inv_box)
	_inv = HFlowContainer.new()
	_inv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv.add_theme_constant_override("h_separation", int(ScreenData.SIGIL_GAP))
	_inv.add_theme_constant_override("v_separation", int(ScreenData.SIGIL_GAP))
	inv_box.add_child(_inv)
	_empty = UiTheme.tier_label(String(ScreenData.PART1_WORDS["no_sigils"]), UiTheme.Tier.BODY, ScreenData.DIM)
	_empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inv.add_child(_empty)
	pin_button = _button(inv_box, func() -> void: screen.act_pin(screen.sel_sigil))
	pin_button.size_flags_vertical = Control.SIZE_SHRINK_BEGIN


## A chip of kind `where`.
func _chip(where: String, id: String, uid: int) -> SigilChip:
	var c := SigilChip.new()
	c.screen = screen
	c.where = where
	c.id = id
	c.uid = uid
	return c


## A small BODY button calling `fn`.
func _button(parent: Control, fn: Callable) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(ScreenData.SIGIL_BUTTON_W, ScreenData.SHOP_BUTTON_H)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.focus_mode = Control.FOCUS_ALL
	UiTheme.set_tier(b, UiTheme.Tier.BODY)
	b.pressed.connect(fn)
	parent.add_child(b)
	return b


## Chip `k` ("sigil" = Nth inventory chip, "held" = Nth slot of the selected unit), or null (ScreenDemo targets).
func chip(k: String, n: int) -> Control:
	var box: Control = _inv if k == "sigil" else _held
	var chips: Array = box.get_children().filter(func(c: Node) -> bool: return c is SigilChip and not c.is_queued_for_deletion())
	return chips[n] if n >= 0 and n < chips.size() else null


## Frees chip `c` at the frame's end, hidden now (never removed mid-event: the tapped chip may be it).
static func _free(c: Node) -> void:
	(c as Control).visible = false
	c.queue_free()


## Re-reads the selected unit, the offer and the inventory.
func refresh() -> void:
	var s := screen.s
	for c in _held.get_children():
		_free(c)
	var u := s.unit(screen.selected) if screen.selected >= 0 else {}
	if u.is_empty():
		_unit_label.text = String(ScreenData.PART1_WORDS["pick_unit"])
		_unit_label.add_theme_color_override("font_color", ScreenData.DIM)
	else:
		_unit_label.text = "%s · %d-star" % [String(Evolutions.row(u)["name"]), int(u["stars"])]
		_unit_label.add_theme_color_override("font_color", ScreenData.GOLD)
		var held: Array = u.get("sigils", [])
		for i in Sigils.slots(u):
			_held.add_child(_chip("held", String(held[i]) if i < held.size() else "", int(u["uid"])))
	_offer_row.visible = s.sigil_offer != ""
	if _offer_row.visible:
		_offer_chip.id = s.sigil_offer
		_offer_chip.queue_redraw()
		_offer_label.text = String(SigilData.SIGILS[s.sigil_offer]["name"])
		var p := Sigils.offer_price(s)
		buy_button.text = NumFmt.short(p)
		ShopPanel._afford(buy_button, p <= s.bone)
	for c in _inv.get_children():
		if c is SigilChip:
			_free(c)
	var ids: Array = s.sigils.duplicate()
	ids.sort_custom(func(a: String, b: String) -> bool: return SigilData.ORDER.find(a) < SigilData.ORDER.find(b))
	for id: String in ids:
		_inv.add_child(_chip("inv", id, -1))
	_empty.visible = ids.is_empty()
	if screen.sel_sigil != "" and not s.sigils.has(screen.sel_sigil):
		screen.sel_sigil = ""
	var m := s.meta.state if s.meta != null else null
	pin_button.visible = m != null and s.meta.reliquary()
	if pin_button.visible:
		var on := screen.sel_sigil != "" and m.pinned_sigil == screen.sel_sigil
		pin_button.text = String(ScreenData.PART1_WORDS["unpin" if on else "pin"])
		pin_button.disabled = screen.sel_sigil == ""
		UiTheme.style_button(pin_button, "button", "gold" if on else "")
