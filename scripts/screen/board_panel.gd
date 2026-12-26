## BoardPanel: the centre of the main screen (GDD §10.1): the battle view in
## embedded mode (zoomed into ScreenData.CENTRE and clipped to it), a
## UnitSlot over each of the 28 undead cells (taps, drags, focus), and the
## Army Cap readout. Between fights the view shows the NEXT fight unstepped
## (both formations as they will start); during a fight it steps it.
class_name BoardPanel
extends Control

## The owning screen.
var screen: MainScreen = null
## The embedded battle view.
var view: BattleView = null
## Board cell slots by cell (Vector2i -> UnitSlot).
var cells: Dictionary = {}
## Who helps or hurts whom between fights (Placement.links(); {} until the next formation is shown): the slots draw it.
var links: Dictionary = {}
## With a unit selected or dragged: {cell: [a neighbour would help, would hurt]} (Placement.links_at(); {} = none).
var hints: Dictionary = {}
## Army Cap readout ("Army 2/3 · Lv 1": the board's cost / the cap; crimson when over it).
var _army: Label = null
## Phase readout under it ("Wave 6 ahead" and the scouting lines / "Fighting").
var _phase: Label = null


## Places the panel at `r` (layout px). `portrait`: the battle view turned (enemy grid on top) at the largest
## zoom that shows ScreenData.P_VIEW_SHOW; otherwise the landscape zoom and centre. The cell slots follow.
func layout(r: Rect2, portrait: bool) -> void:
	position = r.position
	custom_minimum_size = r.size
	size = r.size
	var z := ScreenData.VIEW_ZOOM  # Screen px per arena px.
	var c := ScreenData.VIEW_CENTRE  # Where ARENA_CENTRE lands (panel px).
	if portrait:
		z = minf(ScreenData.P_VIEW_ZOOM_MAX, minf(r.size.x / ScreenData.P_VIEW_SHOW.x, r.size.y / ScreenData.P_VIEW_SHOW.y))
		c = r.size * 0.5
	view.place(z, c, portrait)
	var px := BoardData.CELL_PX * z  # Cell size on screen.
	for cell: Vector2i in cells:
		var u: UnitSlot = cells[cell]
		u.custom_minimum_size = Vector2(px, px)
		u.size = Vector2(px, px)
		u.position = view.to_view(BattleSim.cell_pos(BattleUnit.UNDEAD, cell)) - Vector2(px, px) * 0.5


## Builds the panel for `scr`.
func build(scr: MainScreen) -> void:
	screen = scr
	clip_contents = true
	view = BattleView.new()
	view.embedded = true
	view.zoom = ScreenData.VIEW_ZOOM
	view.screen_centre = ScreenData.VIEW_CENTRE
	add_child(view)
	var px := BoardData.CELL_PX * ScreenData.VIEW_ZOOM  # Cell size on screen.
	for r in BoardData.ROWS:
		for c in BoardData.COLS:
			var cell := Vector2i(c, r)
			var u := UnitSlot.board(scr, cell, px)
			u.position = view.to_view(BattleSim.cell_pos(BattleUnit.UNDEAD, cell)) - Vector2(px, px) * 0.5
			add_child(u)
			cells[cell] = u
	var info := VBoxContainer.new()
	info.position = ScreenData.ARMY_LABEL_POS
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_theme_constant_override("separation", -4)
	add_child(info)
	_army = UiTheme.tier_label("", UiTheme.Tier.NAME)
	info.add_child(_army)
	_phase = UiTheme.tier_label("", UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	_phase.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_phase.custom_minimum_size.x = ScreenData.SCOUT_W
	_phase.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	info.add_child(_phase)


## Re-reads the state.
func refresh() -> void:
	var s := screen.s
	var n := s.board_cost()  # Army Cap used (an evolved unit costs 2).
	_army.text = "Army %d/%d · Lv %d" % [n, s.army_cap(), s.necro_level]
	_army.add_theme_color_override("font_color", ScreenData.CRIMSON if n > s.army_cap() else (ScreenData.GOLD if n == s.army_cap() else UiTheme.TEXT))
	var ahead := "Wave %d ahead" % s.wave  # What the next fight is.
	if s.path == "cursed":
		ahead = String(ScreenData.WORDS["path_board"]) % [s.wave, String(PathData.REWARDS[Paths.offer(s)["reward"]]["name"])]
	_phase.text = "Fighting: board locked" if screen.fighting() else ahead + "\n" + screen.scout()
	_phase.add_theme_color_override("font_color", ScreenData.CRIMSON if s.path == "cursed" else UiTheme.TEXT_DIM)
	var out := s.sitting_out()  # Uids over the cap (drawn dimmed: they do not fight).
	links = {} if not screen.idle() else Placement.links(Placement.entries(s))
	hints = {}
	var held := screen.dragging if screen.dragging >= 0 else screen.selected  # The unit about to move (-1 = none).
	if held >= 0 and not s.unit(held).is_empty() and screen.idle():
		for cell: Vector2i in cells:
			hints[cell] = Placement.links_at(s, held, cell)
	for u: UnitSlot in cells.values():
		u.modulate.a = ScreenData.INACTIVE_ALPHA if out.has(u.unit_uid()) else 1.0
		u.queue_redraw()


## Between fights, pointing at (or tapping) a foe shows its card (numbers, what beats it).
func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseMotion or (event is InputEventMouseButton and event.is_pressed())):
		return
	var foe := screen.foe_at(view.from_view((event as InputEventMouse).position))
	if foe == null:
		screen.hide_detail()
	else:
		var px := Vector2.ONE * BoardData.CELL_PX * view.zoom  # Its cell on screen.
		screen.show_foe_detail(foe, Rect2(global_position + view.to_view(foe.pos) - px * 0.5, px))
