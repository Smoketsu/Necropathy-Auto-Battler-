## Main: the entry scene. Under `-- --autotest` it runs the headless checks
## (Autotest) and quits with their exit code, except `--screen-check`, which
## runs the real main screen headless (MainScreen's own check). Otherwise it
## opens the main screen on a fresh descent; `--view-board=ID` (or any
## --view-* flag) opens the M1 battle view prototype instead.
extends Node


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("--autotest") and not _has_prefix(args, "--screen-check"):
		get_tree().quit(Autotest.run())
		return
	if _has_prefix(args, "--view-"):
		add_child(BattleView.new())
		return
	var screen := MainScreen.new()
	add_child(screen)
	# LOAD HOOK: the save system hands a loaded RunState here instead of a fresh run,
	# and connects screen.fight_applied (emitted after every fight) to write it.
	screen.start(RunState.new_run(MainScreen.launch_seed()))


## True when one of `args` starts with `prefix`.
static func _has_prefix(args: PackedStringArray, prefix: String) -> bool:
	for a: String in args:
		if a.begins_with(prefix):
			return true
	return false
