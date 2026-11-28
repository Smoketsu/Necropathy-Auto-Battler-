## VaultScreen: the Phylactery Vault (GDD §9.3, §9.5; DECISIONS X2, X5). Two
## tabs, every rule through the meta API:
##   Automation  one row per Automation.shop_rows() entry: name, effect, and a
##               Buy button priced in Phylacteries (soul-teal affordable, crimson
##               not) or, once owned, an On / Off switch (Automation.buy() /
##               set_on()); then the settings of what is owned: the Bone reserve
##               of auto-level / auto-shop and Auto-Reckon's wave ("Peak" = at
##               the Soul Ash per hour peak) as steppers over MenuData's choice
##               lists (Automation.set_reserve() / set_reckon_wave()), and the
##               three formation-memory boards (Save the board now / Use one
##               after resets; Automation.save_formation() / pick_formation()).
##   Trials      the Oath trials (Trials.rows()): name, what is changed, waves,
##               reward, Won in gold; Play hands the trial to the main screen
##               (MainScreen.act_trial(): its waves play in the battle view) and
##               closes the Vault; a won trial not yet claimed shows Claim
##               (Shell.claim_trial()).
## Opened from the title / pause menu and the Ossuary. Every change is saved by
## the Shell (meta_changed()). The header shows Phylacteries beside Soul Ash.
class_name VaultScreen
extends MenuScreen

## The Shell that opened it.
var shell: Shell = null
## The tab shown ("automation" | "trials").
var tab: String = "automation"
## Tab buttons by id.
var _tabs: Dictionary = {}
## The rows of the shown tab (rebuilt).
var _list: VBoxContainer = null


## The Vault over `p_shell`, on tab `p_tab`.
static func make(p_shell: Shell, p_tab: String = "automation") -> VaultScreen:
	var o := VaultScreen.new()
	o.shell = p_shell
	o.tab = p_tab
	o.title_text = MenuData.VAULT_TITLE
	o.show_ash = true
	o.ash_value = p_shell.meta.soul_ash
	o.phyl_value = maxi(0, p_shell.meta.phylacteries)  # Always shown here: the Vault's currency.
	o.back.connect(p_shell.close_menu)
	return o


func _build(b: VBoxContainer) -> void:
	b.custom_minimum_size.x = float(MenuScreen.lay("VAULT_W"))
	_tabs = tab_row(b, MenuData.VAULT_TABS, _show, MenuData.OSSUARY_TAB)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 6)
	b.add_child(_list)
	_refresh()


## Shows tab `id`.
func _show(id: String) -> void:
	tab = id
	Sfx.play("ui_tick")
	_refresh()


## Rebuilds the shown tab and the header pills.
func _refresh() -> void:
	mark_tabs(_tabs, tab)
	set_ash(shell.meta.soul_ash)
	set_phyl(shell.meta.phylacteries)
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	if tab == "trials":
		_trials()
	else:
		_automation()


# =====================================================================================
# Automation
# =====================================================================================

func _automation() -> void:
	var m := shell.meta
	var w: Dictionary = MenuData.VAULT_WORDS
	if m.phylacteries_total == 0 and m.phylacteries == 0:
		_list.add_child(_line(String(w["need"]) % LichdomData.LICHDOM_WAVE, UiTheme.TEXT_DIM))
	for r: Dictionary in Automation.shop_rows(m):
		var id := String(r["id"])
		var bt: Button = null
		if bool(r["owned"]):
			bt = _button(String(w["on"]) if bool(r["on"]) else String(w["off"]), func() -> void: toggle(id))
			UiTheme.style_button(bt, "button", "soul" if bool(r["on"]) else "")
		else:
			bt = _button(String(w["buy"]) % int(r["cost"]), func() -> void: buy(id))
			bt.icon = SpriteBank.texture("icons/" + MenuData.PHYL_ICON_STEM)
			bt.expand_icon = false
			bt.add_theme_constant_override("icon_max_width", int(ScreenData.SMALL_ICON_PX))
			_colour(bt, ScreenData.SOUL if bool(r["affordable"]) else ScreenData.CRIMSON)
		_list.add_child(_row(String(r["name"]), bool(r["owned"]), String(r["desc"]), bt))
	if Automation.owned(m, "auto_level") or Automation.owned(m, "auto_shop"):
		_list.add_child(UiTheme.divider())
		_list.add_child(_stepper(String(w["reserve"]), NumFmt.short(m.auto_reserve), step_reserve))
	if Automation.owned(m, "auto_reckon"):
		var at := String(w["peak"]) if m.auto_reckon_wave == 0 else String(w["wave"]) % m.auto_reckon_wave
		_list.add_child(_stepper(String(w["reckon_at"]), at, step_reckon))
	if Automation.owned(m, "formation_memory"):
		_list.add_child(UiTheme.divider())
		_list.add_child(section(String(w["formations"])))
		for i in LichdomData.FORMATION_SLOTS:
			var board: Array = m.formations[i] if i < m.formations.size() else []
			var info := String(w["empty"]) if board.is_empty() else String(w["units"]) % board.size()
			var h := HBoxContainer.new()
			h.add_theme_constant_override("separation", 10)
			var nm := UiTheme.tier_label(String(w["slot"]) % (i + 1), UiTheme.Tier.NAME, ScreenData.GOLD if m.formation_slot == i else UiTheme.TEXT)
			nm.custom_minimum_size.x = float(MenuScreen.lay("VAULT_NAME_W"))
			h.add_child(nm)
			var d := UiTheme.tier_label(info, UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
			d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			h.add_child(d)
			h.add_child(_button(String(w["save"]), func() -> void: save_slot(i)))
			var use := _button(String(w["used"]) if m.formation_slot == i else String(w["use"]), func() -> void: use_slot(i))
			use.disabled = board.is_empty()
			if m.formation_slot == i:
				UiTheme.style_button(use, "button", "gold")
			h.add_child(use)
			_list.add_child(h)


## Buys automation `id` (Automation.buy()); "" or the refusal (with the denied sound).
func buy(id: String) -> String:
	return _done(Automation.buy(shell.meta, id), "purchase")


## Switches owned automation `id` on / off (Automation.set_on()); "" or the refusal.
func toggle(id: String) -> String:
	return _done(Automation.set_on(shell.meta, id, not Automation.on(shell.meta, id)), "ui_tick")


## Moves the Bone reserve one step along MenuData.RESERVE_STEPS (`dir` -1 / +1).
func step_reserve(dir: int) -> void:
	Automation.set_reserve(shell.meta, _step(MenuData.RESERVE_STEPS, shell.meta.auto_reserve, dir))
	_done("", "ui_tick")


## Moves Auto-Reckon's wave one step along MenuData.RECKON_STEPS (`dir` -1 / +1; 0 = the peak).
func step_reckon(dir: int) -> void:
	Automation.set_reckon_wave(shell.meta, _step(MenuData.RECKON_STEPS, shell.meta.auto_reckon_wave, dir))
	_done("", "ui_tick")


## Saves the board on screen into formation slot `i` (Automation.save_formation()); "" or the refusal.
func save_slot(i: int) -> String:
	return _done(Automation.save_formation(shell.meta, shell.screen.s, i), "purchase")


## Picks formation slot `i` (again: none) for the restore after resets (Automation.pick_formation()); "" or the refusal.
func use_slot(i: int) -> String:
	return _done(Automation.pick_formation(shell.meta, -1 if shell.meta.formation_slot == i else i), "ui_tick")


## The value after `now` in `steps` going `dir` (clamped to the list; a value between steps snaps to the nearest one that way).
static func _step(steps: Array[int], now: float, dir: int) -> int:
	var i := 0  # Index of the largest step <= now.
	for k in steps.size():
		if float(steps[k]) <= now:
			i = k
	if dir < 0 and float(steps[i]) < now:
		return steps[i]  # Between two steps: down snaps to the lower one.
	return steps[clampi(i + dir, 0, steps.size() - 1)]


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


## Plays trial `id` on the main screen (MainScreen.act_trial()); closes the Vault when it starts. "" or the refusal.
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


## A labelled stepper: [-] value [+], each arrow calling `fn(-1 / +1)`.
func _stepper(label: String, value: String, fn: Callable) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	var l := UiTheme.tier_label(label, UiTheme.Tier.NAME)
	l.custom_minimum_size.x = float(MenuScreen.lay("VAULT_NAME_W"))
	h.add_child(l)
	var dn := _button("-", func() -> void: fn.call(-1))
	dn.custom_minimum_size = MenuData.STEP_BUTTON
	h.add_child(dn)
	var v := UiTheme.tier_label(value, UiTheme.Tier.NAME, ScreenData.GOLD)
	v.custom_minimum_size.x = MenuData.STEP_VALUE_W
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h.add_child(v)
	var up := _button("+", func() -> void: fn.call(1))
	up.custom_minimum_size = MenuData.STEP_BUTTON
	h.add_child(up)
	return h


## A row button with `text` calling `fn`.
func _button(text: String, fn: Callable) -> Button:
	var b := TouchButton.new()
	b.text = text
	b.custom_minimum_size = MenuData.VAULT_BUTTON
	b.focus_mode = Control.FOCUS_ALL
	b.pressed.connect(fn)
	return b


## Colours `b`'s text `col` in every state.
static func _colour(b: Button, col: Color) -> void:
	for k: String in ["font_color", "font_hover_color", "font_focus_color"]:
		b.add_theme_color_override(k, col)


## A centred BODY line.
static func _line(t: String, col: Color) -> Label:
	var l := UiTheme.tier_label(t, UiTheme.Tier.BODY, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


## After a change: refusal `why` plays "denied"; success plays `sound`, saves (Shell.meta_changed()) and redraws. Returns `why`.
func _done(why: String, sound: String) -> String:
	if why != "":
		Sfx.play("denied")
		return why
	Sfx.play(sound)
	shell.meta_changed()
	_refresh()
	return ""
