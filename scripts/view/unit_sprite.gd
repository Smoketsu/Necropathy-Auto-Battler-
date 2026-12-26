## UnitSprite: how one BattleUnit looks (the battle view; purely visual).
## Its node position is the unit's interpolated sim position (the parent
## y-sorts them). The body is a UnitLayer drawn with SpriteBank (the still or
## its walk strip frame, the hit flash), mirrored by node scale for facing;
## swings, lunges, nudges, leaps and falls move the body layer, never read by
## the sim. A swing runs wind-up -> contact -> hit-stop -> recovery: a sprite with
## an AttackData sheet plays its posed frames, any other leans and stretches.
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
## View s its swing began and makes contact (-INF = not swinging) and its direction (unit vector).
var swing_at: float = -INF
## See swing_at.
var contact_at: float = -INF
## See swing_at.
var lunge_dir: Vector2 = Vector2.ZERO
## View s of the last nudge start and its direction.
var nudge_at: float = -INF
## See nudge_at.
var nudge_dir: Vector2 = Vector2.ZERO
## Seconds this swing's contact pose is held (hit-stop).
var swing_stop: float = 0.0
## True: this swing steps into its target (melee); false: it stays put (shots, heals, wards).
var swing_melee: bool = false
## Playback rate of the recovery (>= 1: sped up to end before the next attack is due).
var swing_rate: float = 1.0
## Swings begun: picks the next of the sprite's attacks in turn.
var swings: int = 0
## This swing's AttackData entry ({} = none: the body leans instead).
var attack: Dictionary = {}
## View s its rattle from a blow taken ends.
var shake_until: float = -INF
## Nudge size multiplier (1; more for a crit or a strong counter).
var nudge_mult: float = 1.0
## View s of its last Rite cast.
var cast_at: float = -INF
## View s its leap began and its length (s).
var leap_at: float = -INF
## See leap_at.
var leap_dur: float = 0.0
## Direction it is thrown when it dies (unit vector; zero = it only fades).
var death_dir: Vector2 = Vector2.ZERO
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
## Attack sheet frame drawn last (-1 = none).
var _aframe: int = -1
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


## Starts a swing toward `dir` at view s `t` that makes contact `dur` s later (`melee`: it steps in).
func swing(t: float, dur: float, dir: Vector2, melee: bool) -> void:
	swing_at = t
	contact_at = t + maxf(dur, 0.01)
	swing_stop = 0.0
	swing_rate = 1.0
	swing_melee = melee
	lunge_dir = dir
	var list: Array = AttackData.ATTACKS.get(_key, [])  # Its posed attacks.
	attack = {} if list.is_empty() else list[swings % list.size()]
	swings += 1


## The blow lands at view s `t` toward `dir`: the swing under way reaches contact now; a blow
## the sim did not announce (a Rite's) starts at contact.
func strike(t: float, dir: Vector2, melee: bool) -> void:
	if swing_at == -INF or contact_at < t - CombatData.DT * 2.0:  # None under way, or an old one recovering.
		swing(t - 0.01, 0.01, dir, melee)
	contact_at = t
	swing_stop = BattleVfxData.HIT_STOP
	var left := float(unit.cooldown) * CombatData.DT - swing_stop  # Seconds until its next attack.
	if not attack.is_empty() and left > 0.0:
		swing_rate = maxf(1.0, float(int(attack["frames"]) - int(attack["hit"])) / AttackData.FPS / left)


## Drops the swing (broken wind-up).
func cancel_swing() -> void:
	swing_at = -INF
	contact_at = -INF


## Takes a direct blow at view s `t`: a rattle, longer (and a harder nudge) when `strong`.
func struck(t: float, strong: bool) -> void:
	shake_until = t + (BattleVfxData.HIT_STOP_STRONG if strong else BattleVfxData.HIT_STOP)
	nudge_mult = BattleVfxData.NUDGE_STRONG if strong else 1.0


## Starts a nudge back along `dir` at view s `t`.
func nudge(t: float, dir: Vector2) -> void:
	nudge_at = t
	nudge_dir = dir


## Starts a leap of `dur` s at view s `t` (the sim moves it; this is the height).
func leap(t: float, dur: float) -> void:
	cancel_swing()
	leap_at = t
	leap_dur = dur


## Marks it dead at view s `t`, thrown along `dir` (zero = it only fades out).
func die(t: float, dir: Vector2 = Vector2.ZERO) -> void:
	died_at = t
	death_dir = dir
	cancel_swing()


## Updates position, facing, walk frame, offsets and bars for view s `t`;
## `alpha` 0..1 is the fraction of the current sim tick elapsed; `tick` the
## sim's tick (status tints and boss poses are read against it).
func sync(alpha: float, t: float, tick: int) -> void:
	if died_at > -INF:
		var f := (t - died_at) / BattleVfxData.DEATH_FADE  # 0..1 through the fade.
		modulate.a = clampf(1.0 - f, 0.0, 1.0)
		visible = f < 1.0
		if death_dir != Vector2.ZERO:
			var out := 1.0 - (1.0 - minf(f, 1.0)) * (1.0 - minf(f, 1.0))  # Eased 0..1.
			var side := signf(death_dir.rotated(-rotation).x + 0.001)  # Falls to this side of the screen.
			_pose_body(death_dir * BattleVfxData.DEATH_THROW * out, -BattleVfxData.DEATH_HOP * sin(minf(f * 1.6, 1.0) * PI),
					side * BattleVfxData.DEATH_TURN * out, Vector2.ONE)
		return
	var p := unit.prev_pos.lerp(unit.pos, alpha)  # Interpolated position.
	var moved := p.distance_to(position)  # px since last frame.
	position = p
	var frame := -1  # Walk frame (-1 = the still).
	if unit.pos.distance_to(unit.prev_pos) > 0.05:
		_phase = fposmod(_phase + moved / BattleVfxData.STRIDE_PX * TAU, TAU)
		var n := body.walk_count if body.walk_count > 0 else WalkData.FRAMES  # Strip frames.
		frame = int(_phase / TAU * float(n)) % n
	var off := Vector2.ZERO  # Drawn offset of the body (px).
	var rise := 0.0  # Height off the ground on screen (px, negative = up).
	var lean := 0.0  # Body turn (rad, screen).
	var size := Vector2.ONE  # Body squash / stretch.
	var after := t - contact_at - swing_stop  # Seconds since the hit-stop ended (< 0: before).
	if t > contact_at and unit.pos.distance_to(unit.prev_pos) > BattleVfxData.WALK_BREAK_PX and after > 0.0:
		cancel_swing()
	var aframe := -1  # Attack sheet frame (-1 = none).
	if swing_at > -INF:
		var s := _swing_curve((t - swing_at) / (contact_at - swing_at), after)  # -1 drawn back .. 1 struck.
		if swing_melee:
			var reach := BattleVfxData.LUNGE_PX if unit.side == BattleUnit.UNDEAD else BattleVfxData.ENEMY_LUNGE_PX  # px.
			off += lunge_dir * s * (reach if s > 0.0 else BattleVfxData.WINDUP_BACK_PX)
		if attack.is_empty():
			var toward := s if swing_melee else -s * 0.6  # A shot or a cast leans back on release (recoil).
			lean = float(unit.facing) * toward * (BattleVfxData.LEAN_STRIKE if toward > 0.0 else BattleVfxData.LEAN_BACK)
			size = Vector2(1.0 + BattleVfxData.SQUASH * s, 1.0 - BattleVfxData.SQUASH * s * 0.6) if s > 0.0 else Vector2(1.0 - BattleVfxData.SQUASH * s, 1.0 + BattleVfxData.SQUASH * s)
			if after >= BattleVfxData.RECOVER_TIME:
				cancel_swing()
		else:
			var hit := int(attack["hit"])  # Contact frame.
			aframe = mini(int(float(hit) * (t - swing_at) / (contact_at - swing_at)), hit - 1) if t < contact_at else hit + int(maxf(after, 0.0) * AttackData.FPS * swing_rate)
			if aframe >= int(attack["frames"]):
				aframe = -1
				cancel_swing()
	var cf := (t - cast_at) / BattleVfxData.CAST_TIME  # 0..1 through a Rite's hop.
	if cf >= 0.0 and cf < 1.0:
		rise -= BattleVfxData.CAST_HOP * sin(cf * PI)
		size *= Vector2(1.0 - BattleVfxData.CAST_STRETCH * 0.5 * sin(cf * PI), 1.0 + BattleVfxData.CAST_STRETCH * sin(cf * PI))
	var jf := (t - leap_at) / maxf(leap_dur, 0.01)  # 0..1 through a leap.
	if jf >= 0.0 and jf < 1.0:
		rise -= BattleVfxData.LEAP_PX * sin(jf * PI)
		lean += float(unit.facing) * BattleVfxData.LEAN_STRIKE * cos(jf * PI)
	if t < shake_until:
		off.x += BattleVfxData.SHAKE_PX if fposmod(t * 30.0, 2.0) < 1.0 else -BattleVfxData.SHAKE_PX
	var nf := (t - nudge_at) / BattleVfxData.NUDGE_TIME  # 0..1 through the nudge.
	if nf >= 0.0 and nf < 1.0:
		off += nudge_dir * BattleVfxData.NUDGE_PX * nudge_mult * sin(nf * PI)
	var fl := t < flash_until  # Flashing now.
	var pz := unit.pose if tick < unit.pose_until else 0  # Boss pose now.
	if pz > 0:  # A boss holds its painted pose upright.
		lean = 0.0
		size = Vector2.ONE
	_pose_body(off, rise, lean, size)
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
		queue_redraw()
	tint *= _row_tint
	if aframe != _aframe or (aframe >= 0 and attack != body.attack):
		_aframe = aframe
		body.attack = attack if aframe >= 0 else {}
		body.attack_frame = maxi(aframe, 0)
		body.queue_redraw()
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


## Places the body: `off` arena px (a turned view counter-turns the sprite), `rise` px on screen
## (negative = up), turned `lean` rad and scaled `size` about its feet, facing its way.
func _pose_body(off: Vector2, rise: float, lean: float, size: Vector2) -> void:
	var feet := Vector2(0.0, SpriteBank.drawn_height(_key) * (SpriteData.CENTER_OFFSET + 0.5))  # Feet, from the origin (px).
	body.scale = Vector2(float(unit.facing) * size.x, size.y)
	body.rotation = lean
	body.position = (off.rotated(-rotation) + Vector2(0.0, rise)).round() + feet - (feet * size).rotated(lean)


## Where a swing is, from -1 (drawn back) through 0 (rest) to 1 (struck): `w` is the fraction of
## the wind-up elapsed, `after` the seconds since the hit-stop ended (negative = still in it).
static func _swing_curve(w: float, after: float) -> float:
	var b := BattleVfxData.WINDUP_BACK  # Fraction spent drawing back.
	if w < b:
		return -sin(w / b * PI * 0.5)
	if w < 1.0:
		var u := (w - b) / (1.0 - b)  # 0..1 through the rush.
		return lerpf(-1.0, 1.0, u * u)
	return cos(clampf(after / BattleVfxData.RECOVER_TIME, 0.0, 1.0) * PI * 0.5)


## The evolved unit's gold rim (the ring mask, flattened) on the ground under its feet: drawn here, below the
## body layer, so it stays flat while the body lunges, leaps or falls.
func _draw() -> void:
	var ring := SpriteBank.texture("td/range_ring") if unit != null and unit.evo != "" else null  # Rim mask, or null.
	if ring == null:
		return
	var h := SpriteBank.drawn_height(_key)  # Sprite height (px).
	var w := h * BattleVfxData.EVO_RIM_W  # Rim width (px).
	draw_set_transform(Vector2(0.0, h * (SpriteData.CENTER_OFFSET + 0.5) - 2.0), 0.0, Vector2(1.0, SpriteData.SHADOW_SQUASH))
	draw_texture_rect(ring, Rect2(-w * 0.5, -w * 0.5, w, w), false, BattleVfxData.EVO_RIM)


func _draw_body(ci: CanvasItem) -> void:
	if _pose > 0 and _big:
		if SpriteBank.draw_pose(ci, _key, _pose, Vector2.ZERO, _flashing, _tint):
			return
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
