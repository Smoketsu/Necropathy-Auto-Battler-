## PathScreen: once a stage, the choice of the next fight: the normal wave or
## Cursed Ground (Paths; DECISIONS CG1-CG5). Two cards on the BoonScreen's frame:
## each says what the fight is and what it pays. The Shell opens it before that
## wave; Back = look at the board first, Fight asks again.
class_name PathScreen
extends BoonScreen


## A picker over `p_shell` for its run's next fight.
static func make(p_shell: Shell) -> BoonScreen:
	var p := PathScreen.new()
	p.shell = p_shell
	p.title_text = MenuData.PATH_TITLE
	p.accent = "gold"
	p.back.connect(p_shell.close_menu)
	return p


func _build(b: VBoxContainer) -> void:
	var s := shell.screen.s  # The run.
	var head := UiTheme.tier_label(MenuData.PATH_HINT % [s.wave, s.lives], UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(head)
	var row := BoxContainer.new()  # The cards.
	row.vertical = Orientation.is_portrait()
	row.add_theme_constant_override("separation", MenuData.ROW_GAP)
	b.add_child(row)
	for id: String in PathData.PATHS:
		var look: Dictionary = PathData.PATHS[id]
		row.add_child(_card(id, look, "\n".join(Paths.lines(s, id)), String(look["accent"])))


## Takes path `id` and closes.
func pick(id: String) -> void:
	if not UiMotion.is_closing(self) and shell.screen.act_path(id) == "":
		shell.close_menu()
