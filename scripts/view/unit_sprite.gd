## UnitSprite: how one BattleUnit looks (the battle view; purely visual).
## Its node position is the unit's interpolated sim position (the parent
## y-sorts them). The body is a UnitLayer drawn with SpriteBank (the still or
## its walk strip frame, the hit flash), mirrored by node scale for facing;
## lunges and nudges are offsets of the body layer, never read by the sim.
## The overlay layer draws the HP / barrier / Rite bars and redraws only when
## they change. Reads its unit, never writes it.
class_name UnitSprite
extends Node2D

## The unit shown (read only).
var unit: BattleUnit = null
## Body layer (sprite).
var body: UnitLayer = null
## Overlay layer (bars).
var over: UnitLayer = null
## View s the hit flash ends.
var flash_until: float = -INF
## View s of the last lunge start (-INF = none) and its direction (unit vector).
var lunge_at: float = -INF
## See lunge_at.
var lunge_dir: Vector2 = Vector2.ZERO
## View s of the last nudge start and its direction.
var nudge_at: float = -INF
## See nudge_at.
var nudge_dir: Vector2 = Vector2.ZERO
## View s it died (-INF = alive).
var died_at: float = -INF
## Walk cycle phase (radians), advanced by distance moved.
var _phase: float = 0.0
## Flash state drawn last (redraw on change).
var _flashing: bool = false
## Bar values drawn last: [hp, barrier, rite] (redraw on change).
var _bars: Vector3 = Vector3(-1, -1, -1)
## Sprite key (row "sprite").
var _key: String = ""
## Boss pose drawn last (BossPoseData; 0 = walk / still).
var _pose: int = 0
## Status tint drawn last (BattleVfxData.STATUS_TINT; white = none).
var _tint: Color = Color.WHITE
## Status icon drawn last (index into td/vfx_status.png, -1 = none).
var _icon: int = -1
## True for a boss / miniboss (wider bars, poses).
var _big: bool = false
## Row tint (row "tint", e.g. the drowned crew's spectral green; white = none), times the status tint.
var _row_tint: Color = Color.WHITE


## Binds the sprite to unit `u`.
func setup(u: BattleUnit) -> void:
	unit = u
	_key = String(u.row.get("sprite", ""))
	_row_tint = u.row.get("tint", Color.WHITE)
	_big = String(u.row.get("rank", "")) in ["boss", "miniboss"]
	body = UnitLayer.new()
	body.draw_fn = _draw_body
	add_child(body)
	over = UnitLayer.new()
	over.draw_fn = _draw_bars
	over.z_index = 1
	add_child(over)
	position = u.pos


## Starts a hit flash at view s `t`.
func flash(t: float) -> void:
	flash_until = t + BattleVfxData.FLASH_TIME


## Starts a lunge toward `dir` at view s `t`.
func lunge(t: float, dir: Vector2) -> void:
	lunge_at = t
	lunge_dir = dir


## Starts a nudge back along `dir` at view s `t`.
func nudge(t: float, dir: Vector2) -> void:
	nudge_at = t
	nudge_dir = dir


## Marks it dead at view s `t` (it fades out).
func die(t: float) -> void:
	died_at = t


## Updates position, facing, walk frame, offsets and bars for view s `t`;
## `alpha` 0..1 is the fraction of the current sim tick elapsed; `tick` the
## sim's tick (status tints and boss poses are read against it).
func sync(alpha: float, t: float, tick: int) -> void:
	if died_at > -INF:
		var f := (t - died_at) / BattleVfxData.DEATH_FADE  # 0..1 through the fade.
		modulate.a = clampf(1.0 - f, 0.0, 1.0)
		visible = f < 1.0
		return
	var p := unit.prev_pos.lerp(unit.pos, alpha)  # Interpolated position.
	var moved := p.distance_to(position)  # px since last frame.
	position = p
	body.scale.x = float(unit.facing)
	var frame := -1  # Walk frame (-1 = the still).
	if unit.pos.distance_to(unit.prev_pos) > 0.05:
		_phase = fposmod(_phase + moved / BattleVfxData.STRIDE_PX * TAU, TAU)
		var n := body.walk_count if body.walk_count > 0 else WalkData.FRAMES  # Strip frames.
		frame = int(_phase / TAU * float(n)) % n
	var off := Vector2.ZERO  # Drawn offset of the body (px).
	var lf := (t - lunge_at) / BattleVfxData.LUNGE_TIME  # 0..1 through the lunge.
	if lf >= 0.0 and lf < 1.0:
		var reach := BattleVfxData.LUNGE_PX if unit.side == BattleUnit.UNDEAD else BattleVfxData.ENEMY_LUNGE_PX  # px.
		off += lunge_dir * reach * _lunge_curve(lf)
	var nf := (t - nudge_at) / BattleVfxData.NUDGE_TIME  # 0..1 through the nudge.
	if nf >= 0.0 and nf < 1.0:
		off += nudge_dir * BattleVfxData.NUDGE_PX * sin(nf * PI)
	body.position = off.rotated(-rotation).round()  # Offsets are in arena px; a turned view counter-turns the sprite.
	var fl := t < flash_until  # Flashing now.
	var pz := unit.pose if tick < unit.pose_until else 0  # Boss pose now.
	var tint := Color.WHITE  # Body tint of the first active status in STATUS_ORDER.
	var icon := -1  # Its icon.
	for id: String in BattleVfxData.STATUS_ORDER:
		if unit.statuses.has(id) and int(unit.statuses[id][0]) > tick:
			tint = BattleVfxData.STATUS_TINT[id]
			icon = int(BattleVfxData.STATUS_ICON.get(id, -1))
			break
	var key := String(unit.row.get("sprite", ""))  # A unit may change form (werewolf, the Elder).
	if key != _key:
		_key = key
		_row_tint = unit.row.get("tint", Color.WHITE)
		_bars = Vector3(-1, -1, -1)
		body.queue_redraw()
	tint *= _row_tint
	if frame != body.walk_frame or fl != _flashing or pz != _pose or tint != _tint:
		body.walk_frame = frame
		_flashing = fl
		_pose = pz
		_tint = tint
		body.queue_redraw()
	if icon != _icon:
		_icon = icon
		over.queue_redraw()
	var bars := Vector3(unit.hp, unit.barrier, unit.rite)  # Bar values now.
	if bars != _bars:
		_bars = bars
		over.queue_redraw()


## Lunge offset (0..1 of its reach) at `f` (0..1 through it): quickly out, then a slower step back.
static func _lunge_curve(f: float) -> float:
	var o := BattleVfxData.LUNGE_OUT  # Fraction going out.
	return sin(f / o * PI * 0.5) if f < o else cos((f - o) / (1.0 - o) * PI * 0.5)


func _draw_body(ci: CanvasItem) -> void:
	if _pose > 0 and _big:
		if SpriteBank.draw_pose(ci, _key, _pose, Vector2.ZERO, _flashing, _tint):
			return
	if unit.evo != "":  # Evolved: a gold rim at its feet (the ring mask, flattened) under the body.
		var ring := SpriteBank.texture("td/range_ring")
		if ring != null:
			var h := SpriteBank.drawn_height(_key)  # Sprite height (px).
			var w := h * BattleVfxData.EVO_RIM_W  # Rim width (px).
			ci.draw_set_transform(Vector2(0.0, h * (SpriteData.CENTER_OFFSET + 0.5) - 2.0), 0.0, Vector2(1.0, SpriteData.SHADOW_SQUASH))
			ci.draw_texture_rect(ring, Rect2(-w * 0.5, -w * 0.5, w, w), false, BattleVfxData.EVO_RIM)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if not SpriteBank.draw(ci, _key, Vector2.ZERO, _flashing, _tint):
		SpriteBank.draw_disc(ci, Vector2.ZERO, unit.radius, BattleVfxData.BAR_UNDEAD if unit.side == BattleUnit.UNDEAD else BattleVfxData.BAR_ENEMY)


func _draw_bars(ci: CanvasItem) -> void:
	if not unit.alive:
		return
	var h := SpriteBank.drawn_height(_key)  # Sprite height (px).
	var top := h * (SpriteData.CENTER_OFFSET - 0.5) - BattleVfxData.BAR_GAP - BattleVfxData.BAR_H  # Bar y (px).
	var w := BattleVfxData.BAR_W * (BattleVfxData.BOSS_BAR_MULT if _big else 1.0)  # Bar width (px).
	var bh := BattleVfxData.BAR_H  # Bar height (px).
	var x := -w * 0.5  # Bar left (px).
	ci.draw_rect(Rect2(x - 1, top - 1, w + 2, bh + 2), BattleVfxData.BAR_BACK)
	ci.draw_rect(Rect2(x, top, w * unit.hp / unit.max_hp, bh), BattleVfxData.BAR_UNDEAD if unit.side == BattleUnit.UNDEAD else BattleVfxData.BAR_ENEMY)
	if unit.barrier > 0.0:
		ci.draw_rect(Rect2(x, top - 2, w * minf(unit.barrier / unit.max_hp, 1.0), 2), BattleVfxData.BAR_BARRIER)
	if String(unit.row.get("rite", "")) != "":
		ci.draw_rect(Rect2(x, top + bh + 1, w * unit.rite / CombatData.RITE_MAX, 1), BattleVfxData.BAR_RITE)
	_draw_pips(ci)
	var tex := SpriteBank.texture("td/vfx_status")  # Status icon strip.
	if _icon >= 0 and tex != null:
		var px := float(BattleVfxData.STATUS_ICON_PX)  # Icon size (texels).
		var s := px * BattleVfxData.STATUS_ICON_SCALE  # Drawn size (px).
		ci.draw_texture_rect_region(tex, Rect2(-s * 0.5, top - s - 3.0, s, s), Rect2(px * float(_icon), 0.0, px, px))


## Star pips under an undead unit's feet (GDD §10.3: 1-3 pips; enemies have none).
func _draw_pips(ci: CanvasItem) -> void:
	var pip := SpriteBank.texture(BattleVfxData.PIP_SPRITE)  # Pip art (null = none drawn).
	if unit.side != BattleUnit.UNDEAD or pip == null:
		return
	SpriteBank.apply_sharp(ci)
	var px := BattleVfxData.PIP_PX  # Pip size (px).
	var w := float(unit.stars) * px + float(unit.stars - 1) * BattleVfxData.PIP_GAP  # Row width (px).
	for i in unit.stars:
		ci.draw_texture_rect(pip, Rect2(-w * 0.5 + float(i) * (px + BattleVfxData.PIP_GAP), BattleVfxData.PIP_Y, px, px), false)
