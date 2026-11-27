## TouchButton: a Button whose TAP area is taller than its drawn frame on a
## phone or tablet (TouchSupport.is_mobile()): _has_point() accepts a press up
## to TouchData.TAP_MIN_H layout px tall, centred on the button, so a finger
## that lands just above or below a small button still presses it. The frame,
## the layout and the desktop are unchanged. Use it only where the grown area
## overlaps nothing else that takes taps (the top bar, the rails, menus).
class_name TouchButton
extends Button


func _has_point(point: Vector2) -> bool:
	if not TouchSupport.is_mobile() or size.y >= TouchData.TAP_MIN_H:
		return Rect2(Vector2.ZERO, size).has_point(point)
	var grow := (TouchData.TAP_MIN_H - size.y) * 0.5  # Extra tap height above and below (layout px).
	return Rect2(Vector2(0.0, -grow), Vector2(size.x, TouchData.TAP_MIN_H)).has_point(point)
