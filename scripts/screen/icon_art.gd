## IconArt: a Control that draws one icon from assets/sprites/icons/ (unit
## classes, kinships, Bonds, the Bone currency) filling its rect, aspect kept,
## through SpriteBank.draw_icon_art(). Greyed by `alpha` (inactive tracker
## rows). Ignores the mouse; purely visual.
class_name IconArt
extends Control

## Icon file stem (assets/sprites/icons/<icon>.png; "" draws nothing).
var icon: String = ""
## Draw opacity 0..1 (ScreenData.INACTIVE_ALPHA for a greyed row).
var alpha: float = 1.0


## A new IconArt of `stem`, `px` layout px square.
static func make(stem: String, px: float) -> IconArt:
	var a := IconArt.new()
	a.icon = stem
	a.custom_minimum_size = Vector2(px, px)
	a.mouse_filter = Control.MOUSE_FILTER_IGNORE
	a.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return a


## Changes the icon and opacity (redraws only on change).
func set_icon(stem: String, a: float = 1.0) -> void:
	if stem == icon and a == alpha:
		return
	icon = stem
	alpha = a
	modulate.a = a
	queue_redraw()


func _draw() -> void:
	if icon == "":
		return
	SpriteBank.draw_icon_art(self, icon, Rect2(Vector2.ZERO, size))
