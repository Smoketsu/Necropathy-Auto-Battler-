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
## Army Cap readout ("Army 2/3 · Lv 1").
var _army: Label = null
## Phase readout under it ("Next wave" / "Fighting").
var _phase: Label = null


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
	info.add_child(_phase)


## Re-reads the state.
func refresh() -> void:
	var s := screen.s
	var n := s.board_units().size()
	_army.text = "Army %d/%d · Lv %d" % [n, s.army_cap(), s.necro_level]
	_army.add_theme_color_override("font_color", ScreenData.GOLD if n == s.army_cap() else UiTheme.TEXT)
	_phase.text = "Fighting: board locked" if screen.fighting() else "Wave %d ahead" % s.wave
	for u: UnitSlot in cells.values():
		u.queue_redraw()
