## OfflineCard: the results card shown on return (GDD §2.3, §10.3): time
## away, waves farmed, Bone earned (already paid by Offline.collect(); the
## card only reports it), the win rate, the cap line when the absence passed
## MetaModifiers.offline_cap_s(), and a line when the backup save was loaded.
## One Collect button closes it. Numbers come from the card Dictionary.
class_name OfflineCard
extends MenuScreen

## The Shell that opened it.
var shell: Shell = null
## Offline.collect()'s card {away_s, counted_s, capped, waves, bone, win_rate} + "from_backup".
var card: Dictionary = {}


## A card for `p_card` over `p_shell`.
static func make(p_shell: Shell, p_card: Dictionary) -> OfflineCard:
	var c := OfflineCard.new()
	c.shell = p_shell
	c.card = p_card
	c.title_text = MenuData.OFFLINE_TITLE
	c.accent = "gold"
	c.has_back = false
	c.hints = [["ui_accept", MenuData.OFFLINE_COLLECT]]
	return c


## "3 h 12 min" / "14 min" from seconds.
static func duration(sec: int) -> String:
	var h := sec / 3600
	var m := (sec % 3600) / 60
	return "%d h %d min" % [h, m] if h > 0 else "%d min" % m


func _build(b: VBoxContainer) -> void:
	if bool(card.get("from_backup", false)):
		b.add_child(_line(MenuData.OFFLINE_BACKUP, ScreenData.CRIMSON, UiTheme.Tier.BODY))
	if int(card.get("waves", 0)) > 0:
		b.add_child(_line(MenuData.OFFLINE_AWAY % duration(int(card["away_s"])), UiTheme.TEXT, UiTheme.Tier.NAME))
		if bool(card["capped"]):
			b.add_child(_line(MenuData.OFFLINE_CAPPED % duration(int(card["counted_s"])), ScreenData.CRIMSON, UiTheme.Tier.BODY))
		b.add_child(_line(MenuData.OFFLINE_WAVES % NumFmt.short(int(card["waves"])), UiTheme.TEXT, UiTheme.Tier.NAME))
		b.add_child(_line(MenuData.OFFLINE_BONE % NumFmt.short(float(card["bone"])), ScreenData.GOLD, UiTheme.Tier.HEADER))
		b.add_child(_line(MenuData.OFFLINE_RATE % roundi(float(card["win_rate"]) * 100.0), UiTheme.TEXT_DIM, UiTheme.Tier.BODY))


func _after_nav() -> void:
	var c := button(nav, MenuData.OFFLINE_COLLECT, _collect, "gold")
	c.grab_focus.call_deferred()


## A centred label.
static func _line(t: String, col: Color, tier: UiTheme.Tier) -> Label:
	var l := UiTheme.tier_label(t, tier, col)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _collect() -> void:
	Sfx.play("purchase")
	shell.close_menu()
