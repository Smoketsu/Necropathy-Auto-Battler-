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


## Binds the sprite to unit `u`.
func setup(u: BattleUnit) -> void:
	unit = u
	_key = String(u.row.get("sprite", ""))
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
## `alpha` 0..1 is the fraction of the current sim tick elapsed.
func sync(alpha: float, t: float) -> void:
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
	body.position = off.round()
	var fl := t < flash_until  # Flashing now.
	if frame != body.walk_frame or fl != _flashing:
		body.walk_frame = frame
		_flashing = fl
		body.queue_redraw()
	var bars := Vector3(unit.hp, unit.barrier, unit.rite)  # Bar values now.
	if bars != _bars:
		_bars = bars
		over.queue_redraw()


## Lunge offset (0..1 of its reach) at `f` (0..1 through it): quickly out, then a slower step back.
static func _lunge_curve(f: float) -> float:
	var o := BattleVfxData.LUNGE_OUT  # Fraction going out.
	return sin(f / o * PI * 0.5) if f < o else cos((f - o) / (1.0 - o) * PI * 0.5)


func _draw_body(ci: CanvasItem) -> void:
	if not SpriteBank.draw(ci, _key, Vector2.ZERO, _flashing):
		SpriteBank.draw_disc(ci, Vector2.ZERO, unit.radius, BattleVfxData.BAR_UNDEAD if unit.side == BattleUnit.UNDEAD else BattleVfxData.BAR_ENEMY)


func _draw_bars(ci: CanvasItem) -> void:
	if not unit.alive:
		return
	var h := SpriteBank.drawn_height(_key)  # Sprite height (px).
	var top := h * (SpriteData.CENTER_OFFSET - 0.5) - BattleVfxData.BAR_GAP - BattleVfxData.BAR_H  # Bar y (px).
	var w := BattleVfxData.BAR_W  # Bar width (px).
	var bh := BattleVfxData.BAR_H  # Bar height (px).
	var x := -w * 0.5  # Bar left (px).
	ci.draw_rect(Rect2(x - 1, top - 1, w + 2, bh + 2), BattleVfxData.BAR_BACK)
	ci.draw_rect(Rect2(x, top, w * unit.hp / unit.max_hp, bh), BattleVfxData.BAR_UNDEAD if unit.side == BattleUnit.UNDEAD else BattleVfxData.BAR_ENEMY)
	if unit.barrier > 0.0:
		ci.draw_rect(Rect2(x, top - 2, w * minf(unit.barrier / unit.max_hp, 1.0), 2), BattleVfxData.BAR_BARRIER)
	if String(unit.row.get("rite", "")) != "":
		ci.draw_rect(Rect2(x, top + bh + 1, w * unit.rite / CombatData.RITE_MAX, 1), BattleVfxData.BAR_RITE)
