## Orientation: the one layout pick (GDD §10.1 portrait; DECISIONS P1). The
## game is portrait while its window is taller than wide (a phone held
## upright, a tall desktop window), landscape otherwise, and switches live on
## rotation / resize: install() hooks the root window and swaps the stretch's
## design size (project.godot keeps 1280 x 720 with canvas_items / expand; in
## portrait the root's content_scale_size becomes ScreenData.P_LAYOUT, so the
## visible area is at least 720 x 1280 layout px instead of a 1280-wide strip).
## MainScreen and the menus then lay out for the visible area. Purely
## presentation: never reads or changes gameplay state.
class_name Orientation
extends RefCounted

## Forced layout for checks and demos: "" = the window decides, "portrait" or "landscape"
## (--layout=portrait on the command line / the Web page's ?ot_flags=).
static var forced: String = ""


## True when the layout is portrait now (forced, else the root window is taller than wide).
static func is_portrait() -> bool:
	if forced != "":
		return forced == "portrait"
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return false
	var w := tree.root.size  # Window size (device px).
	return w.y > w.x


## Hooks the root window once: reads --layout=, applies the design size now and on every resize.
static func install(tree: SceneTree) -> void:
	for a: String in MainScreen.launch_flags():
		if a.begins_with("--layout="):
			forced = a.get_slice("=", 1)
	if not tree.root.size_changed.is_connected(_apply):
		tree.root.size_changed.connect(_apply)
	_apply()


## Sets the root's stretch design size for the current orientation (only when it changes).
static func _apply() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null or DisplayServer.get_name() == "headless":
		return
	var want := Vector2i(ScreenData.P_LAYOUT if is_portrait() else ScreenData.LAYOUT)  # Design size.
	if tree.root.content_scale_size != want:
		tree.root.content_scale_size = want
