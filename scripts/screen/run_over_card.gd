## RunOverCard: the results card of an ended run (DECISIONS Z7): the wave
## reached (and the act it started at), rounds played, bosses beaten, the Soul
## Ash paid (already paid by Prestige.end_run(); the card only reports it), a
## gold "New record" line when the run beat the best wave ever, and a line when
## a Lichdom is open (taken in the Ossuary). Two buttons: Ossuary (spend, pick
## the next run's start act and Loadout, then Descend) and Descend (the next
## run at once, from the start act last picked). Numbers come from s.result.
class_name RunOverCard
extends MenuScreen

## The Shell that opened it.
var shell: Shell = null
## The ended run's results card (RunState.result).
var card: Dictionary = {}


## A card for ended run `s` over `p_shell`.
static func make(p_shell: Shell, s: RunState) -> RunOverCard:
	var c := RunOverCard.new()
	c.shell = p_shell
	c.card = s.result
	c.title_text = MenuData.RUN_OVER_TITLE[1] if bool(s.result.get("abandoned", false)) else MenuData.RUN_OVER_TITLE[0]
	c.accent = "gold"
	c.has_back = false
	c.show_ash = true
	c.ash_value = p_shell.meta.soul_ash
	c.phyl_value = MenuScreen.phyl_of(p_shell.meta)
	c.hints = [["ui_accept", MenuData.DESCEND]]
	return c


func _build(b: VBoxContainer) -> void:
	var w: Dictionary = MenuData.RUN_OVER_WORDS
	var wave := int(card.get("wave", 0))
	var start := int(card.get("start", 1))
	b.add_child(_line(String(w["wave"]) % wave, ScreenData.GOLD, UiTheme.Tier.HERO))
	b.add_child(_line(Campaign.label(maxi(wave, 1)), UiTheme.TEXT_DIM, UiTheme.Tier.BODY))
	if start > 1:
		b.add_child(_line(String(w["start"]) % [String(Campaign.act_row(String(Campaign.locate(start)["act"]))["numeral"]), start], UiTheme.TEXT_DIM, UiTheme.Tier.BODY))
	b.add_child(_line(String(w["rounds"]) % [int(card.get("rounds", 0)), int(card.get("bosses", 0))], UiTheme.TEXT, UiTheme.Tier.NAME))
	if wave > int(card.get("best_before", 0)):
		b.add_child(_line(String(w["record"]), ScreenData.GOLD, UiTheme.Tier.NAME))
	b.add_child(_line(String(w["ash"]) % NumFmt.short(int(card.get("ash", 0))), ScreenData.GOLD, UiTheme.Tier.HEADER))
	if Lichdom.can(shell.meta):
		b.add_child(_line(String(w["lichdom"]) % int(Lichdom.preview(shell.meta)["phylacteries"]), ScreenData.SOUL, UiTheme.Tier.BODY))


func _after_nav() -> void:
	button(nav, MenuData.OSSUARY, ossuary)
	var d := button(nav, MenuData.DESCEND, descend, "gold")
	d.grab_focus.call_deferred()


## A centred label.
static func _line(t: String, col: Color, tier: UiTheme.Tier) -> Label:
	var l := UiTheme.tier_label(t, tier, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## Ossuary: the next run is made (pickers live), then the Ossuary opens over it.
func ossuary() -> void:
	Sfx.play("ui_confirm")
	shell.new_run()
	shell.open_ossuary()


## Descend: the next run starts now (from MetaState.start_act).
func descend() -> void:
	Sfx.play("purchase")
	shell.new_run()
	shell.close_menu()
