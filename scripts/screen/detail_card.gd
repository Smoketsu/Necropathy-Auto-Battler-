## DetailCard: the floating card shown while a unit, offer or tracker row is
## hovered or focused (GDD §10.3 "a unit tooltip / detail card"): a title and
## a few BODY lines, placed beside the hovered rect and kept on screen.
## Purely a view: the screen builds the lines (MainScreen.show_*_detail()).
class_name DetailCard
extends PanelContainer

## Title label.
var _title: Label = null
## Body lines.
var _body: VBoxContainer = null
## True: placed above (else below) its anchor first, centred on it (the portrait screen is narrow; DECISIONS P6).
var prefer_vertical: bool = false
## Engine process frame of the last show_lines() (a tap on touch keeps a card shown in its own frame; MainScreen._hide_after_tap()).
var shown_frame: int = -1


func _init() -> void:
	add_theme_stylebox_override("panel", UiTheme.style("card"))
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.x = ScreenData.DETAIL_W
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 0)
	add_child(box)
	_title = UiTheme.tier_label("", UiTheme.Tier.NAME, ScreenData.GOLD)
	box.add_child(_title)
	_body = VBoxContainer.new()
	_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_body.add_theme_constant_override("separation", 0)
	box.add_child(_body)
	visible = false


## Shows `title` (in `colour`) and `lines` beside `anchor` (global rect).
func show_lines(title: String, colour: Color, lines: Array, anchor: Rect2) -> void:
	shown_frame = Engine.get_process_frames()
	_title.text = title
	_title.add_theme_color_override("font_color", colour)
	for c in _body.get_children():
		c.queue_free()
		_body.remove_child(c)
	for l: String in lines:
		var lab := UiTheme.tier_label(l, UiTheme.Tier.BODY)
		lab.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lab.custom_minimum_size.x = ScreenData.DETAIL_W - ScreenData.DETAIL_PAD
		_body.add_child(lab)
	visible = true
	reset_size()
	var vp := get_viewport_rect().size  # Screen (layout px).
	var sz := get_combined_minimum_size()
	var x := anchor.end.x + ScreenData.DETAIL_GAP  # Right of the anchor first.
	if x + sz.x > vp.x:
		x = anchor.position.x - ScreenData.DETAIL_GAP - sz.x
	var y := clampf(anchor.position.y, 0.0, vp.y - sz.y)
	if x < 0.0 or prefer_vertical:  # No room either side (a wide anchor): above or below it instead.
		x = clampf(anchor.position.x, 0.0, vp.x - sz.x)
		y = anchor.position.y - sz.y - ScreenData.DETAIL_GAP if anchor.position.y > vp.y * 0.5 else anchor.end.y + ScreenData.DETAIL_GAP
		if prefer_vertical:
			x = clampf(anchor.get_center().x - sz.x * 0.5, 0.0, vp.x - sz.x)
			y = anchor.position.y - sz.y - ScreenData.DETAIL_GAP if anchor.position.y - sz.y - ScreenData.DETAIL_GAP >= 0.0 else anchor.end.y + ScreenData.DETAIL_GAP
	global_position = Vector2(x, clampf(y, 0.0, vp.y - sz.y))  # The anchor is global; the screen may be centred.
