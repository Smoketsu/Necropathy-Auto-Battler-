## BossRail: the right rail (GDD §10.1). Top: the next stage boss (the boss
## of the first boss wave at or after the next fight, from Campaign /
## CampaignData), its portrait, name and how many fights away it stands.
## Below: the reserved, clearly empty slot for the Commander portrait, Soul
## meter and ultimate (not built yet; no controls).
class_name BossRail
extends PanelContainer

## The owning screen.
var screen: MainScreen = null
## Portrait (draws the boss still).
var _portrait: _Portrait = null
## Boss name.
var _name: Label = null
## "Wave 10 · in 3".
var _when: Label = null


## Draws one sprite key fitted into its rect (feet on the bottom edge).
class _Portrait:
	extends Control
	## SpriteData key of the boss still.
	var key: String = ""

	func _draw() -> void:
		var tex := SpriteBank.texture(key)
		if tex == null:
			return
		SpriteBank.apply_sharp(self)
		var sc := minf(size.x / float(tex.get_width()), size.y / float(tex.get_height()))  # Fit scale.
		sc = floorf(sc) if sc >= 1.0 else sc  # Whole art px when it can.
		var sz := Vector2(tex.get_width(), tex.get_height()) * sc
		draw_texture_rect(tex, Rect2(Vector2((size.x - sz.x) * 0.5, size.y - sz.y), sz), false)


## Builds the rail for `scr`.
func build(scr: MainScreen) -> void:
	screen = scr
	add_theme_stylebox_override("panel", UiTheme.style("panel"))
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	add_child(box)
	box.add_child(UiTheme.tier_label("Next boss", UiTheme.Tier.LABEL, UiTheme.TEXT_DIM))
	_portrait = _Portrait.new()
	_portrait.custom_minimum_size = ScreenData.BOSS_BOX
	_portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(_portrait)
	_name = UiTheme.tier_label("", UiTheme.Tier.NAME, ScreenData.CRIMSON)
	_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_name)
	_when = UiTheme.tier_label("", UiTheme.Tier.BODY, UiTheme.TEXT_DIM)
	_when.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_when)
	box.add_child(UiTheme.divider())
	# Reserved: Commander portrait, Soul meter, ultimate (GDD §10.1; a later milestone).
	var slot := PanelContainer.new()
	slot.add_theme_stylebox_override("panel", UiTheme.style("panel", "dim"))
	slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(slot)
	var inner := VBoxContainer.new()
	inner.alignment = BoxContainer.ALIGNMENT_CENTER
	slot.add_child(inner)
	var t := UiTheme.tier_label("Commander", UiTheme.Tier.LABEL, ScreenData.DIM)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inner.add_child(t)
	var p := UiTheme.para("Soul meter and ultimate arrive with the Commanders", 0.0, ScreenData.DIM)
	p.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	inner.add_child(p)


## Re-reads the next boss.
func refresh() -> void:
	var w := screen.s.wave
	var guard := 0  # Safety bound (a stage always ends on a boss wave).
	while Campaign.wave_kind(w) != "boss" and guard < FormationData.WAVES_PER_STAGE:
		w += 1
		guard += 1
	var kind := String(Campaign.stage(w)["boss"])
	var row: Dictionary = EnemyData.KINDS.get(kind, {})
	if _portrait.key != String(row.get("sprite", "")):
		_portrait.key = String(row.get("sprite", ""))
		_portrait.queue_redraw()
	_name.text = String(row.get("name", kind))
	var away := w - screen.s.wave  # Fights to it when every one is won.
	_when.text = "Wave %d · %s" % [w, "next" if away == 0 else "in %d" % away]
