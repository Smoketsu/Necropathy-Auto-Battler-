## TrialsScreen: the Oath trials (GDD §9.5; DECISIONS X5, Z13: the Vault's
## automation tab went with the idle loop, so its trials tab is this small
## menu): name, what is changed, waves, reward, Won in gold (Trials.rows());
## Play hands the trial to the main screen (MainScreen.act_trial(): its waves
## play in the battle view, nothing of the run changes) and closes the menu; a
## won trial not yet claimed shows Claim (Shell.claim_trial()). Opened from the
## title / pause menu. Every change is saved by the Shell (meta_changed()).
class_name TrialsScreen
extends MenuScreen

## The Shell that opened it.
var shell: Shell = null
## The trial rows (rebuilt).
var _list: VBoxContainer = null


## The trials menu over `p_shell`.
static func make(p_shell: Shell) -> TrialsScreen:
	var o := TrialsScreen.new()
	o.shell = p_shell
	o.title_text = MenuData.TRIALS_TITLE
	o.show_ash = true
	o.ash_value = p_shell.meta.soul_ash
	o.phyl_value = MenuScreen.phyl_of(p_shell.meta)
	o.back.connect(p_shell.close_menu)
	return o


func _build(b: VBoxContainer) -> void:
	b.custom_minimum_size.x = float(MenuScreen.lay("VAULT_W"))
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 6)
	b.add_child(_list)
	_refresh()


## Rebuilds the rows.
func _refresh() -> void:
	set_ash(shell.meta.soul_ash)
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	_trials()


# =====================================================================================
# Trials
# =====================================================================================

func _trials() -> void:
	var w: Dictionary = MenuData.VAULT_WORDS
	_list.add_child(_line(String(w["trial_note"]), UiTheme.TEXT_DIM))
	for r: Dictionary in Trials.rows(shell.meta):
		var id := String(r["id"])
		var desc := "%s · %s · %s" % [String(r["desc"]), String(w["waves"]) % int(r["waves"]), reward_text(r["reward"])]
		var bt: Button = null
		if shell.trial_pending.has(id) and not bool(r["won"]):
			bt = _button(String(w["claim"]), func() -> void: claim(id))
			UiTheme.style_button(bt, "button", "gold")
		else:
			bt = _button(String(w["play"]), func() -> void: play(id))
		_list.add_child(_row(String(r["name"]) + ("  ·  " + String(w["won"]) if bool(r["won"]) else ""), bool(r["won"]), desc, bt))


## A trial reward ({"relic": id} | {"flag": id}) as text.
static func reward_text(r: Dictionary) -> String:
	if r.has("relic"):
		return "Relic: " + String(RelicData.RELICS[String(r["relic"])]["name"])
	return "Cosmetic: " + String(r.get("flag", "")).replace("_", " ").capitalize()


## Plays trial `id` on the main screen (MainScreen.act_trial()); closes the menu when it starts. "" or the refusal.
func play(id: String) -> String:
	var why := shell.screen.act_trial(id)
	if why != "":
		Sfx.play("denied")
		return why
	shell.close_menu()
	return ""


## Claims the pending win of trial `id` (Shell.claim_trial()); "" or the refusal.
func claim(id: String) -> String:
	shell.claim_trial(id)
	_refresh()
	return ""


# =====================================================================================
# Pieces
# =====================================================================================

## A row: name (gold when `on`), a wrapping line, and its button.
func _row(nm: String, on: bool, text: String, bt: Button) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var n := UiTheme.tier_label(nm, UiTheme.Tier.NAME, ScreenData.GOLD if on else UiTheme.TEXT)
	n.custom_minimum_size.x = float(MenuScreen.lay("VAULT_NAME_W"))
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(n)
	var d := UiTheme.tier_label(text, UiTheme.Tier.BODY, UiTheme.TEXT)
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(d)
	h.add_child(bt)
	return h


## A row button with `text` calling `fn`.
func _button(text: String, fn: Callable) -> Button:
	var b := TouchButton.new()
	b.text = text
	b.custom_minimum_size = MenuData.VAULT_BUTTON
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(fn)
	return b


## A centred BODY line.
static func _line(t: String, col: Color) -> Label:
	var l := UiTheme.tier_label(t, UiTheme.Tier.BODY, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
