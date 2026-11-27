## Main: the entry scene. Under `-- --autotest` it runs the headless battle
## check (Autotest) and quits with its exit code; otherwise it opens the
## battle view (the M1 prototype screen; the real main screen comes in M2).
extends Node


func _ready() -> void:
	if OS.get_cmdline_user_args().has("--autotest"):
		get_tree().quit(Autotest.run())
		return
	add_child(BattleView.new())
