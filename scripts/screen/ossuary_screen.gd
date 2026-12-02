## OssuaryScreen: the Soul Ash upgrades (GDD §9.2) and the run pickers
## (GDD §9.4). The trees are tabs (OssuaryData.TREES); each built row
## (Ossuary.rows()) shows its name, level / max, the effect now and at the
## next level (its desc filled from per_level x level), and a Buy button with
## the price (Ossuary.cost(); soul-teal affordable, crimson not, "Max" at the
## top). Rows that act only when a run begins say "Next run" unless the
## screen is open between runs. Below: the start act (the open acts'
## numerals, Prestige.start_acts(); DECISIONS Z6), the difficulty and Profane
## Oath pickers (Ossuary.set_difficulty() / set_oath()), live only between
## runs (DECISIONS V2) with their enemy / Soul Ash multipliers
## (MetaModifiers), and Refund all (asks first, Cancel focused). Between runs
## a Descend button closes it (Shell.descend()) and, once open, a Lichdom
## button asks for the Lichdom (Shell.ask_lichdom(); DECISIONS Z8). Loadout
## opens the LoadoutScreen (Commander, ultimate, relics; Back returns here);
## `before_descent_box` (between runs only) shows the current picks. Every
## change is saved by the Shell (meta_changed()).
class_name OssuaryScreen
extends MenuScreen

## The Shell that opened it.
var shell: Shell = null
## The tree shown.
var tree: String = ""
## Tab buttons by tree id.
var _tabs: Dictionary = {}
## The rows of the shown tree (rebuilt).
var _rows: VBoxContainer = null
## The pickers (rebuilt).
var _pickers: VBoxContainer = null
## The current Loadout picks before a run (shown only between runs).
var before_descent_box: VBoxContainer = null


## The screen over `p_shell`.
static func make(p_shell: Shell) -> OssuaryScreen:
	var o := OssuaryScreen.new()
	o.shell = p_shell
	o.title_text = MenuData.OSSUARY_TITLE
	o.show_ash = true
	o.ash_value = p_shell.meta.soul_ash
	o.phyl_value = MenuScreen.phyl_of(p_shell.meta)
	o.tree = OssuaryData.TREES[0]
	o.back.connect(o._leave)
	return o


func _build(b: VBoxContainer) -> void:
	b.custom_minimum_size.x = float(MenuScreen.lay("OSSUARY_W"))
	var tabs: Array = []
	for t: String in OssuaryData.TREES:
		tabs.append([t, String(OssuaryData.TREE_NAMES[t])])
	_tabs = tab_row(b, tabs, _show_tree, MenuData.OSSUARY_TAB)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 4)
	b.add_child(_rows)
	b.add_child(UiTheme.divider())
	_pickers = VBoxContainer.new()
	_pickers.add_theme_constant_override("separation", 6)
	b.add_child(_pickers)
	before_descent_box = VBoxContainer.new()
	before_descent_box.visible = shell.between
	b.add_child(before_descent_box)
	var m := shell.meta
	var w: Dictionary = MenuData.LOADOUT_WORDS
	var cn := String(CommanderData.COMMANDERS[m.commander]["name"]) if CommanderData.COMMANDERS.has(m.commander) else String(w["none"])
	var un := String(UltimateData.ULTIMATES[m.ultimate]["name"]) if UltimateData.ULTIMATES.has(m.ultimate) else String(w["none"])
	before_descent_box.add_child(_centred(String(w["summary"]) % [cn, un, m.relics.size()], ScreenData.GOLD))
	_refresh()


func _after_nav() -> void:
	var r := button(nav, MenuData.REFUND, refund, "crimson")
	button(nav, MenuData.LOADOUT, func() -> void: shell.open_loadout(true), "soul" if shell.between else "")
	r.disabled = Ossuary.spent(shell.meta) == 0
	if shell.between and Lichdom.can(shell.meta):
		button(nav, MenuData.LICHDOM, shell.ask_lichdom, "gold")
	if shell.between:
		button(nav, MenuData.DESCEND, _leave, "gold")


## True when the nav row offers the Lichdom (between runs, once open).
func has_lichdom() -> bool:
	if nav == null:
		return false
	for c: Node in nav.get_children():
		if c is Button and (c as Button).text == MenuData.LICHDOM and c.visible:
			return true
	return false


## Shows tree `t`.
func _show_tree(t: String) -> void:
	tree = t
	Sfx.play("ui_tick")
	_refresh()


## Rebuilds everything (the meta changed under it: a Lichdom, a test).
func refresh() -> void:
	_refresh()
	if nav != null:
		for c: Node in nav.get_children():
			nav.remove_child(c)
			c.queue_free()
		_after_nav()


## Rebuilds the rows, the pickers and the Soul Ash pill.
func _refresh() -> void:
	mark_tabs(_tabs, tree)
	set_ash(shell.meta.soul_ash)
	for c in _rows.get_children() + _pickers.get_children():
		c.queue_free()
	for id: String in Ossuary.rows(tree):
		_rows.add_child(_row(id))
	_build_pickers()
	if nav != null and nav.get_child_count() > 0:
		(nav.get_child(0) as Button).disabled = Ossuary.spent(shell.meta) == 0


## One upgrade row.
func _row(id: String) -> HBoxContainer:
	var row: Dictionary = OssuaryData.ROWS[id]
	var m := shell.meta
	var lv := m.level(id)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var nm := UiTheme.tier_label(String(row["name"]), UiTheme.Tier.NAME, ScreenData.GOLD if lv > 0 else UiTheme.TEXT)
	nm.custom_minimum_size.x = float(MenuScreen.lay("OSSUARY_NAME_W"))
	h.add_child(nm)
	var lvl := UiTheme.tier_label("%d/%d" % [lv, int(row["max_level"])], UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	lvl.custom_minimum_size.x = MenuData.OSSUARY_LEVEL_W
	h.add_child(lvl)
	var txt := effect_text(id, lv)
	if lv < int(row["max_level"]) and String(row["desc"]).contains("%"):
		txt += "  ->  " + effect_text(id, lv + 1)
	if not shell.between and MenuData.NEXT_DESCENT_STATS.has(String(row["stat"])):
		txt += "  (%s)" % MenuData.NEXT_DESCENT
	var d := UiTheme.tier_label(txt, UiTheme.Tier.BODY, UiTheme.TEXT)
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(d)
	var c := Ossuary.cost(m, id)
	var bt := TouchButton.new()
	bt.custom_minimum_size = MenuData.OSSUARY_BUY
	bt.text = MenuData.MAXED if c < 0 else NumFmt.short(c)
	bt.disabled = c < 0
	if c >= 0:
		bt.icon = SpriteBank.texture("icons/" + MenuData.ASH_ICON_STEM)
		bt.expand_icon = false
		bt.add_theme_constant_override("icon_max_width", int(ScreenData.SMALL_ICON_PX))
		var col := ScreenData.SOUL if c <= m.soul_ash else ScreenData.CRIMSON
		for k: String in ["font_color", "font_hover_color", "font_focus_color"]:
			bt.add_theme_color_override(k, col)
	bt.pressed.connect(func() -> void: buy(id))
	h.add_child(bt)
	return h


## Row `id`'s desc filled with its effect at level `lv` (per_level x lv, scaled: % rows x100, seconds to hours).
static func effect_text(id: String, lv: int) -> String:
	var row: Dictionary = OssuaryData.ROWS[id]
	var desc := String(row["desc"])
	if not desc.contains("%d"):
		return desc
	var k := float(MenuData.OSSUARY_SCALE.get(String(row["stat"]), 100.0 if desc.contains("%%") else 1.0))
	if String(row["stat"]) == "oath_max":
		k = 1.0
	if bool(row.get("compound", false)):  # The compounded total: (1 + per_level)^lv - 1.
		return desc % roundi((pow(1.0 + float(row["per_level"]), float(lv)) - 1.0) * k)
	return desc % roundi(float(row["per_level"]) * float(lv) * k)


## The start act, difficulty and Oath pickers.
func _build_pickers() -> void:
	var m := shell.meta
	var mm := MetaModifiers.of(m)
	_pickers.add_child(section(MenuData.START_ACT))
	var acts := Prestige.start_acts(m)
	if acts.size() <= 1:
		_pickers.add_child(_centred(MenuData.START_NONE, UiTheme.TEXT_DIM))
	else:
		var ar := HFlowContainer.new()
		ar.alignment = FlowContainer.ALIGNMENT_CENTER
		ar.add_theme_constant_override("h_separation", 6)
		ar.add_theme_constant_override("v_separation", 6)
		_pickers.add_child(ar)
		for a: int in acts:
			var b := _pick_button(ar, String(CampaignData.ACTS[a - 1]["numeral"]), a == m.start_act, MenuData.OATH_BUTTON)
			b.pressed.connect(func() -> void: pick_start(a))
		var cur: Dictionary = CampaignData.ACTS[clampi(m.start_act, 1, CampaignData.ACTS.size()) - 1]
		_pickers.add_child(_centred(MenuData.START_LINE % [String(cur["name"]), (m.start_act - 1) * FormationData.WAVES_PER_STAGE * 3 + 1], UiTheme.TEXT))
	_pickers.add_child(section(MenuData.DIFFICULTY))
	var dr := HBoxContainer.new()
	dr.alignment = BoxContainer.ALIGNMENT_CENTER
	dr.add_theme_constant_override("separation", 6)
	_pickers.add_child(dr)
	for id: String in MetaData.DIFFICULTY_ORDER:
		var b := _pick_button(dr, String(MetaData.DIFFICULTIES[id]["name"]), id == m.difficulty, MenuData.PICKER_BUTTON)
		b.pressed.connect(func() -> void: pick_difficulty(id))
	_pickers.add_child(section(MenuData.OATH))
	var top := m.level("profane_oath")
	if top == 0:
		_pickers.add_child(_centred(MenuData.OATH_NONE, UiTheme.TEXT_DIM))
	else:
		var orow := HBoxContainer.new()
		orow.alignment = BoxContainer.ALIGNMENT_CENTER
		orow.add_theme_constant_override("separation", 6)
		_pickers.add_child(orow)
		for t in top + 1:
			var b := _pick_button(orow, str(t), t == m.oath, MenuData.OATH_BUTTON)
			b.pressed.connect(func() -> void: pick_oath(t))
	_pickers.add_child(_centred(MenuData.PICK_MULTS % [mm.enemy_mult(), mm.ash_mult()], UiTheme.TEXT))
	_pickers.add_child(_centred(MenuData.PICK_NOW if shell.between else MenuData.PICK_LATER,
			ScreenData.SOUL if shell.between else UiTheme.TEXT_DIM))


## A picker button (gold = the current choice; disabled outside "between runs").
func _pick_button(parent: Control, text: String, on: bool, px: Vector2) -> Button:
	var b := TouchButton.new()
	b.text = text
	b.custom_minimum_size = px
	b.disabled = not shell.between and not on
	UiTheme.style_button(b, "button", "gold" if on else "")
	if on:
		b.add_theme_color_override("font_color", UiTheme.TEXT_GOLD)
	parent.add_child(b)
	return b


## A centred BODY line.
static func _centred(t: String, col: Color) -> Label:
	var l := UiTheme.tier_label(t, UiTheme.Tier.BODY, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## Buys one level of `id` (Ossuary.buy()); false (with the denied sound) when refused.
func buy(id: String) -> bool:
	if not Ossuary.buy(shell.meta, id):
		Sfx.play("denied")
		return false
	Sfx.play("purchase")
	shell.meta_changed()
	_refresh()
	return true


## Sets the start act (only between runs, an open act; the untouched run is rebuilt). False when refused.
func pick_start(act: int) -> bool:
	if not shell.pick_start_act(act):
		return false
	Sfx.play("ui_tick")
	shell.meta_changed()
	_refresh()
	return true


## Sets the difficulty (only between runs). False when refused.
func pick_difficulty(id: String) -> bool:
	if not shell.between or not Ossuary.set_difficulty(shell.meta, id):
		return false
	Sfx.play("ui_tick")
	shell.meta_changed()
	_refresh()
	return true


## Sets the Oath tier (only between runs). False when refused.
func pick_oath(t: int) -> bool:
	if not shell.between or not Ossuary.set_oath(shell.meta, t):
		return false
	Sfx.play("ui_tick")
	shell.meta_changed()
	_refresh()
	return true


## Refund all: asks first (Cancel focused); under the autotest it refunds at once (no dialog there).
func refund() -> void:
	if Ossuary.spent(shell.meta) == 0:
		return
	if Settings.autotest:
		_do_refund()
		return
	ConfirmDialog.ask(self, String(MenuData.REFUND_ASK[0]), String(MenuData.REFUND_ASK[1]) % NumFmt.short(Ossuary.spent(shell.meta)),
			String(MenuData.REFUND_ASK[2]), _do_refund)


func _do_refund() -> void:
	Ossuary.refund_all(shell.meta)
	Sfx.play("ui_confirm")
	shell.meta_changed()
	_refresh()


## Back / Descend: closes; between runs the run begins (Shell.descend()).
func _leave() -> void:
	if shell.between:
		shell.descend()
	shell.close_menu()
