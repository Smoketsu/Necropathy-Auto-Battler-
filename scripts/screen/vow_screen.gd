## VowScreen: the two vows of a kinship at its top tier (Vows; DECISIONS KV1-KV7),
## on the BoonScreen's cards: each says its gain, then its cost. The Shell opens
## it when Fight waits for the first pick, and from the kinship's row to swap the
## vow between fights. Back = leave it as it is.
class_name VowScreen
extends BoonScreen

## The kinship whose vows are shown (SynergyData.KINSHIPS key).
var kid: String = ""


## A picker over `p_shell` for kinship `p_kid`.
static func make_for(p_shell: Shell, p_kid: String) -> VowScreen:
	var v := VowScreen.new()
	v.shell = p_shell
	v.kid = p_kid
	v.title_text = MenuData.VOW_TITLE % String(SynergyData.KINSHIPS[p_kid]["name"])
	v.accent = "gold"
	v.back.connect(p_shell.close_menu)
	return v


func _build(b: VBoxContainer) -> void:
	var head := UiTheme.tier_label(MenuData.VOW_HINT, UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.add_child(head)
	var row := BoxContainer.new()  # The cards.
	row.vertical = Orientation.is_portrait()
	row.add_theme_constant_override("separation", MenuData.ROW_GAP)
	b.add_child(row)
	var vows: Dictionary = SynergyData.KINSHIPS[kid]["vows"]
	for id: String in vows:
		var kept := String(shell.screen.s.vows.get(kid, "")) == id  # The one in force.
		row.add_child(_card(id, vows[id], ("%s\n" % MenuData.VOW_KEPT if kept else "") + String(vows[id]["desc"]).replace(". ", ".\n"), "gold" if kept else ""))


## Keeps vow `id`; the next kinship waiting for one shows, or the screen closes.
func pick(id: String) -> void:
	if UiMotion.is_closing(self) or shell.screen.act_vow(kid, id) != "":
		return
	if Vows.waiting(shell.screen.s) != "":
		shell.open_choice()
	else:
		shell.close_menu()
