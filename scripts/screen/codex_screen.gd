## CodexScreen: a light Codex (DECISIONS W6) read straight from the data
## tables, so new content appears by itself. Tabs: Units (every UnitData row:
## portrait, name, tier, lifetime kills; a locked class is a dark silhouette
## with its unlock reason, Unlocks.met()), Evolutions (every EvolutionData
## row: once made in any run, Evolutions.known(), its portrait and
## recipe; before that a silhouette marked "Undiscovered": recipes are never
## hinted, GDD §8.2), Commanders (CommanderData: portrait, aura, unlock
## reason), Masteries (every open class: its mastery level, the lifetime
## kills the next one needs and the bonus; Masteries.row(), GDD §9.4), Feats (every
## achievement, earned in gold with its count; Achievements.rows()) and
## Records (the MetaState's lifetime numbers, Lichdoms and the Last Claim
## record included). Read only.
class_name CodexScreen
extends MenuScreen

## The Shell that opened it.
var shell: Shell = null
## The tab shown.
var tab: String = "units"
## Tab buttons by id.
var _tabs: Dictionary = {}
## The tile grid / record list holder (rebuilt).
var _list: VBoxContainer = null


## The screen over `p_shell`.
static func make(p_shell: Shell) -> CodexScreen:
	var o := CodexScreen.new()
	o.shell = p_shell
	o.title_text = MenuData.CODEX
	o.back.connect(p_shell.close_menu)
	return o


func _build(b: VBoxContainer) -> void:
	_tabs = tab_row(b, MenuData.CODEX_TABS, _show, MenuData.OSSUARY_TAB)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(MenuData.CODEX_TILE.x * int(MenuScreen.lay("CODEX_COLS")) + 8.0 * int(MenuScreen.lay("CODEX_COLS")) + 16.0, float(MenuScreen.lay("CODEX_LIST_H")))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	b.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_refresh()


## Shows tab `id`.
func _show(id: String) -> void:
	tab = id
	Sfx.play("ui_tick")
	_refresh()


func _refresh() -> void:
	mark_tabs(_tabs, tab)
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	var m := shell.meta
	var best := shell.screen.s.best_wave if shell.screen.s != null else 0
	var w: Dictionary = MenuData.CODEX_WORDS
	if tab == "records":
		_records()
		return
	if tab == "feats":
		_feats()
		return
	var grid := GridContainer.new()
	grid.columns = int(MenuScreen.lay("CODEX_COLS"))
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_list.add_child(grid)
	match tab:
		"units":
			for k: String in UnitData.UNITS:
				var r: Dictionary = UnitData.UNITS[k]
				var cond: Dictionary = r.get("unlock", {})
				var open := Unlocks.met(m, k, cond, best)
				_tile(grid, String(r["sprite"]), String(r["name"]), String(w["kills"]) % NumFmt.short(int(m.kills.get(k, 0))) if open else Unlocks.reason(cond), not open)
		"evolutions":
			for id: String in EvolutionData.EVOLUTIONS:
				if Evolutions.known(m, id):
					var rc := Evolutions.recipe(id)
					var how := "%s + %s" % [String(UnitData.UNITS[rc["from"]]["name"]), String(SigilData.SIGILS[rc["sigil"]]["name"])]
					if String(rc["partner"]) != "":
						how += " + " + String(UnitData.UNITS[rc["partner"]]["name"])
					_tile(grid, String(EvolutionData.EVOLUTIONS[id]["sprite"]), String(rc["name"]), how, false)
				else:
					_tile(grid, String(EvolutionData.EVOLUTIONS[id]["sprite"]), String(w["unknown"]), "", true)
		"masteries":
			for k: String in UnitData.UNITS:
				var r: Dictionary = UnitData.UNITS[k]
				if not Unlocks.met(m, k, r.get("unlock", {}), best):
					continue
				var mr := Masteries.row(m, k)
				var lv := int(mr["level"])
				var line := String(w["mastery"]) % [lv, LichdomData.MASTERY_KILLS.size()] + "\n"
				if int(mr["next"]) < 0:
					line += String(w["mastery_top"]) % roundi(float(mr["bonus"]) * 100.0)
				else:
					line += String(w["mastery_next"]) % ["%s/%s" % [NumFmt.short(int(mr["kills"])), NumFmt.short(int(mr["next"]))], roundi((float(mr["bonus"]) + LichdomData.MASTERY_BONUS) * 100.0)]
				_tile(grid, String(r["sprite"]), String(r["name"]), line, false, lv > 0)
		"commanders":
			for id: String in CommanderData.ORDER:
				var r: Dictionary = CommanderData.COMMANDERS[id]
				var lock := Loadout.commander_locked(m, id)
				_tile(grid, String(r["sprite"]), String(r["name"]), String(r["desc"]) if lock == "" else lock, lock != "" and Loadout.price(id) < 0)


## One tile: portrait (a silhouette when `dark`), name, and a line.
func _tile(grid: GridContainer, sprite: String, nm: String, line: String, dark: bool, gold: bool = false) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = MenuData.CODEX_TILE
	card.add_theme_stylebox_override("panel", UiTheme.style("card", "gold" if gold else "violet"))
	grid.add_child(card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	card.add_child(v)
	var p := SpritePortrait.make(sprite, MenuData.CODEX_ART)
	p.dark = dark
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(p)
	var n := UiTheme.tier_label(nm, UiTheme.Tier.BODY, ScreenData.DIM if dark else ScreenData.GOLD)
	n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	n.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART  # "Corpse Abomination" / "Spawn of the Deep" wrap, not clip (QA).
	n.custom_minimum_size.x = MenuData.CODEX_TILE.x - 20.0
	n.tooltip_text = nm
	v.add_child(n)
	var l := UiTheme.tier_label(line, UiTheme.Tier.BODY, ScreenData.CRIMSON if dark and line != "" else UiTheme.TEXT_DIM)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = MenuData.CODEX_TILE.x - 20.0
	v.add_child(l)


## The lifetime records (MetaState) and the kills by class.
func _records() -> void:
	var m := shell.meta
	var names: Array = MenuData.CODEX_WORDS["records"]
	var total := 0
	for k: String in m.kills:
		total += int(m.kills[k])
	var vals: Array = [maxi(m.best_wave_ever, shell.screen.s.best_wave), m.runs, m.soul_ash_total, m.soul_ash,
			m.bosses_cleared.size(), "%d/%d" % [m.evolutions.size(), EvolutionData.EVOLUTIONS.size()], total,
			m.lichdoms, m.phylacteries_total, m.last_claim_best, "%d/%d" % [m.trials_won.size(), TrialData.ORDER.size()]]
	for i in names.size():
		var h := HBoxContainer.new()
		var a := UiTheme.tier_label(String(names[i]), UiTheme.Tier.NAME)
		a.custom_minimum_size.x = float(MenuScreen.lay("SETTINGS_LABEL_W"))
		h.add_child(a)
		h.add_child(UiTheme.tier_label(vals[i] if vals[i] is String else NumFmt.short(int(vals[i])), UiTheme.Tier.NAME, ScreenData.GOLD))
		_list.add_child(h)


## The achievements (Achievements.rows()): earned ones in gold, the rest with their progress.
func _feats() -> void:
	var rows := Achievements.rows(shell.meta)
	var got := 0
	for r: Dictionary in rows:
		got += 1 if bool(r["earned"]) else 0
	var head := UiTheme.tier_label(String(MenuData.CODEX_WORDS["feat_count"]) % [got, rows.size()], UiTheme.Tier.NAME, ScreenData.GOLD)
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_list.add_child(head)
	for r: Dictionary in rows:
		var on := bool(r["earned"])
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		var a := UiTheme.tier_label(String(r["name"]), UiTheme.Tier.NAME, ScreenData.GOLD if on else UiTheme.TEXT)
		a.custom_minimum_size.x = float(MenuScreen.lay("SETTINGS_LABEL_W"))
		h.add_child(a)
		var d := UiTheme.tier_label(String(r["desc"]), UiTheme.Tier.BODY, UiTheme.TEXT if on else UiTheme.TEXT_DIM)
		d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(d)
		var v := UiTheme.tier_label(NumFmt.short(mini(int(r["value"]), int(r["n"]))) + " / " + NumFmt.short(int(r["n"])), UiTheme.Tier.BODY,
				ScreenData.GOLD if on else ScreenData.DIM)
		h.add_child(v)
		_list.add_child(h)
