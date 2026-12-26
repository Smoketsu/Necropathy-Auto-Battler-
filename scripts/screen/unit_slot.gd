## UnitSlot: one place a unit can stand on the main screen (GDD §10.2): a
## board cell (laid over the battle view's undead grid, transparent: the
## preview's sprite shows the unit) or a bench slot (a kit slot frame drawing
## the unit's icon and star pips). One control for every input: a click / tap
## selects or moves (MainScreen.on_slot_pressed), a drag carries {"uid"} to
## another slot (move) or to the shop (sell), keys and pads reach it through
## focus. Reads the RunState through its screen; every change goes through
## the screen's actions, never here. A dragged sigil dropped here goes onto
## the unit (MainScreen.drop_sigil()); a bench slot marks its unit's sigils;
## an evolution plays a short gold flourish on the slot (flourish()).
class_name UnitSlot
extends Button

## The owning screen (its RunState and actions).
var screen: MainScreen = null
## Board cell (col, row), or (-1, -1) for a bench slot.
var cell: Vector2i = Vector2i(-1, -1)
## Bench slot 0..ShopData.BENCH_SLOTS-1, or -1 for a board cell.
var slot: int = -1
## True while the pointer is over it (hover overlay).
var _hover: bool = false
## Real-time ms when the evolution flourish started (0 = none; DECISIONS W3).
var _flourish_at: int = 0


## A board cell slot.
static func board(scr: MainScreen, c: Vector2i, px: float) -> UnitSlot:
	var u := UnitSlot.new()
	u.screen = scr
	u.cell = c
	u.flat = true
	u.custom_minimum_size = Vector2(px, px)
	u.size = Vector2(px, px)
	u._setup()
	return u


## A bench slot.
static func bench(scr: MainScreen, i: int) -> UnitSlot:
	var u := UnitSlot.new()
	u.screen = scr
	u.slot = i
	u.custom_minimum_size = ScreenData.SLOT_SIZE
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		u.add_theme_stylebox_override(st, UiTheme.style("slot"))
	u._setup()
	return u


func _setup() -> void:
	set_process(false)  # Only while a flourish plays.
	focus_mode = Control.FOCUS_ALL
	action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	pressed.connect(func() -> void: screen.on_slot_pressed(self))
	mouse_entered.connect(func() -> void:
		_hover = true
		queue_redraw()
		screen.show_slot_detail(self))
	mouse_exited.connect(func() -> void:
		_hover = false
		queue_redraw()
		screen.hide_detail())
	focus_entered.connect(func() -> void:
		queue_redraw()
		screen.show_slot_detail(self))
	focus_exited.connect(func() -> void:
		queue_redraw()
		screen.hide_detail())


## True for a board cell.
func is_board() -> bool:
	return slot < 0


## The move target this slot stands for: {"cell": Vector2i} or {"slot": int}.
func target() -> Dictionary:
	return {"cell": cell} if is_board() else {"slot": slot}


## Uid of the unit standing here, or -1.
func unit_uid() -> int:
	if screen == null or screen.s == null:
		return -1
	var u: Dictionary = screen.s.unit_at(cell) if is_board() else screen.s.unit_in_slot(slot)
	return -1 if u.is_empty() else int(u["uid"])


func _get_drag_data(_at: Vector2) -> Variant:
	var uid := unit_uid()
	if uid < 0:
		return null
	var u := screen.s.unit(uid)
	var prev := IconArt.make(Evolutions.icon(u), ScreenData.UNIT_ICON_PX)  # Follows the pointer.
	prev.position = -Vector2.ONE * ScreenData.UNIT_ICON_PX * 0.5
	var holder := Control.new()  # Centres the icon on the pointer.
	holder.add_child(prev)
	set_drag_preview(holder)
	screen.drag_started(uid)
	return {"uid": uid}


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	if data is Dictionary and (data as Dictionary).has("sigil"):  # A sigil onto the unit standing here.
		return unit_uid() >= 0
	return data is Dictionary and (data as Dictionary).has("uid")


func _drop_data(_at: Vector2, data: Variant) -> void:
	if (data as Dictionary).has("sigil"):
		screen.drop_sigil(data, unit_uid())
		return
	screen.act_move(int((data as Dictionary)["uid"]), target())


## Starts the evolution flourish: a gold ring grows out of the slot and fades (real time; skipped
## under the autotest and Reduce motion, where the banner alone marks it).
func flourish() -> void:
	if not UiMotion.enabled():
		return
	_flourish_at = Time.get_ticks_msec()
	set_process(true)


func _process(_delta: float) -> void:
	queue_redraw()
	if _flourish_at == 0 or Time.get_ticks_msec() - _flourish_at > int(ScreenData.EVO_FLOURISH_S * 1000.0):
		_flourish_at = 0
		set_process(false)


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, size)  # Whole slot.
	var uid := unit_uid()
	if not is_board() and uid >= 0:
		var u := screen.s.unit(uid)
		var ip := ScreenData.UNIT_ICON_PX  # Icon box (px).
		var box := Rect2((size.x - ip) * 0.5, ScreenData.BENCH_ICON_TOP, ip, ip)  # Icon rect.
		_draw_evo_ring(u, box)
		SpriteBank.draw_icon_art(self, Evolutions.icon(u), box)
		_draw_pips(int(u["stars"]), Vector2(size.x * 0.5, size.y - ScreenData.BENCH_PIP_BOTTOM))
	elif is_board() and uid >= 0 and screen.s.sitting_out().has(uid):
		# Over the Army Cap: not in the fight (nor the preview), so its icon shows here (dimmed by BoardPanel).
		var u := screen.s.unit(uid)
		var ip := ScreenData.UNIT_ICON_PX  # Icon box (px).
		var box := Rect2((size - Vector2(ip, ip)) * 0.5, Vector2(ip, ip))  # Icon rect.
		_draw_evo_ring(u, box)
		SpriteBank.draw_icon_art(self, Evolutions.icon(u), box)
	var over := ""  # Cell overlay to draw.
	if uid >= 0 and uid == screen.selected:
		over = ScreenData.CELL_SELECT
	elif screen.dragging >= 0 and (_hover or has_focus()):
		over = ScreenData.CELL_VALID if screen.move_reason(screen.dragging, target()) == "" else ScreenData.CELL_INVALID
	elif screen.selected >= 0 and (_hover or has_focus()):
		over = ScreenData.CELL_VALID if screen.move_reason(screen.selected, target()) == "" else ScreenData.CELL_INVALID
	elif _hover or has_focus():
		over = ScreenData.CELL_HOVER
	var tex := SpriteBank.texture(over) if over != "" else null
	if tex != null:
		draw_texture_rect(tex, r, false)
	if is_board():
		_draw_links()
	if uid >= 0 and not is_board():
		_draw_sigil_marks(screen.s.unit(uid))
	if _flourish_at > 0:
		var p := clampf(float(Time.get_ticks_msec() - _flourish_at) / (ScreenData.EVO_FLOURISH_S * 1000.0), 0.0, 1.0)
		var ring := SpriteBank.texture("td/range_ring")
		if ring != null:
			var g := r.grow(r.size.x * (ScreenData.EVO_FLOURISH_GROW - 1.0) * 0.5 * p)
			draw_texture_rect(ring, g, false, Color(BattleVfxData.EVO_RIM, 1.0 - p))


## The beads on the edges this cell shares with a neighbour (teal = helps, crimson = in the way, side
## by side when both); with a unit picked up, only the corner beads of what it would meet here. Of each
## pair only the first cell draws, so a bead is drawn once.
func _draw_links() -> void:
	var near: Dictionary = screen.board.links.get(cell, {}) if screen.board.hints.is_empty() else {}  # One question at a time.
	for other: Vector2i in near:
		if other < cell:
			continue
		var to := ((screen.board.cells[other] as UnitSlot).position - position) * 0.5  # Half way there on screen (px).
		_draw_beads(near[other], size * 0.5 + to, to.orthogonal().normalized().abs(), size.x * ScreenData.LINK_R)
	var r := size.x * ScreenData.HINT_R  # Corner bead radius (px).
	_draw_beads(screen.board.hints.get(cell, [false, false]), Vector2(size.x - r * 3.0, r * 2.0), Vector2.RIGHT, r)


## Beads for `what` ([helps, hurts]) of radius `r` centred on `at`, side by side along `along`.
func _draw_beads(what: Array, at: Vector2, along: Vector2, r: float) -> void:
	var both := bool(what[0]) and bool(what[1])
	for i in 2:
		if bool(what[i]):
			var p := at + along * r * (float(i) * 2.0 - 1.0) * (1.2 if both else 0.0)  # Bead centre (px).
			SpriteBank.draw_disc(self, p, r + ScreenData.BEAD_RIM, Color(0, 0, 0, 0.8))
			SpriteBank.draw_disc(self, p, r, ScreenData.SOUL if i == 0 else ScreenData.CRIMSON)


## One small icon per held sigil along the bench slot's top edge (who holds what at a glance).
func _draw_sigil_marks(u: Dictionary) -> void:
	var px := ScreenData.SIGIL_MARK_PX
	var held: Array = u.get("sigils", [])
	for i in held.size():
		var row := Sigils.row(String(held[i]))
		if not row.is_empty():
			SpriteBank.draw_icon_art(self, String(row["icon"]), Rect2(size.x - px * float(i + 1) - 2.0, 2.0, px, px))


## An evolved unit's gold ring behind its icon in `box` (BattleVfxData.EVO_RIM, the battle view's rim colour).
func _draw_evo_ring(u: Dictionary, box: Rect2) -> void:
	var ring := SpriteBank.texture("td/range_ring") if String(u.get("evo", "")) != "" else null
	if ring != null:
		draw_texture_rect(ring, box.grow(ScreenData.EVO_RING_GROW), false, BattleVfxData.EVO_RIM)


## Star pips centred on `c` (the bench; board units show theirs under the sprite).
func _draw_pips(stars: int, c: Vector2) -> void:
	var pip := SpriteBank.texture(BattleVfxData.PIP_SPRITE)
	if pip == null:
		return
	var px := ScreenData.BENCH_PIP_PX  # Pip size here (px).
	var gap := ScreenData.BENCH_PIP_GAP  # Gap (px).
	var w := float(stars) * px + float(stars - 1) * gap  # Row width (px).
	for i in stars:
		draw_texture_rect(pip, Rect2(c.x - w * 0.5 + float(i) * (px + gap), c.y, px, px), false)
