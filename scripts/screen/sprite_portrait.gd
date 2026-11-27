## SpritePortrait: draws one SpriteData still (a boss, a Commander, a unit)
## fitted into its rect, feet on the bottom edge, whole art px when it can.
## Optional `dark` draws it as a black silhouette (the Codex's locked
## entries). Ignores the mouse unless the owner changes it; purely visual.
class_name SpritePortrait
extends Control

## SpriteData key of the still ("" draws nothing).
var key: String = ""
## True = a dark silhouette (locked / unknown).
var dark: bool = false


## A new portrait of `p_key` with minimum size `px`.
static func make(p_key: String, px: Vector2) -> SpritePortrait:
	var p := SpritePortrait.new()
	p.key = p_key
	p.custom_minimum_size = px
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return p


## Changes the still (redraws only on change).
func set_key(k: String, p_dark: bool = false) -> void:
	if k == key and p_dark == dark:
		return
	key = k
	dark = p_dark
	queue_redraw()


func _draw() -> void:
	var tex := SpriteBank.texture(key) if key != "" else null
	if tex == null:
		return
	SpriteBank.apply_sharp(self)
	var sc := minf(size.x / float(tex.get_width()), size.y / float(tex.get_height()))  # Fit scale.
	sc = floorf(sc) if sc >= 1.0 else sc  # Whole art px when it can.
	var sz := Vector2(tex.get_width(), tex.get_height()) * sc
	draw_texture_rect(tex, Rect2(Vector2((size.x - sz.x) * 0.5, size.y - sz.y), sz), false,
			ScreenData.SILHOUETTE if dark else Color.WHITE)
