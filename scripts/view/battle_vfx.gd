## BattleVfx: the battle view's attack layer (adapted from Gravewatch's TdVfx,
## its DECISIONS V1-V8): melee lunges with slash crescents and nudges, hit
## sparks, muzzle flashes, impact bursts with splash rings at the REAL radius,
## heal soul-threads, ward and stun rings, Rite flashes and death bursts. The
## battle view TELLS it what the sim resolved (from BattleSim.events); it
## never touches the sim and uses its own RNG, so a fight plays out the same
## with or without it. Textures only (strips, masks, the soft disc), no
## polygons. Numbers in BattleVfxData.
class_name BattleVfx
extends Node2D

## Effect kinds.
enum Kind { ANIM, SLASH, RING, THREAD, TELE, LOB, STREAK, SHAFT, RUN }

## One live effect.
class Fx:
	## Kind (Kind).
	var kind: int = 0
	## Effect strip id (ANIM: effects/<id>).
	var id: String = ""
	## Arena px where it plays (THREAD: its start).
	var pos: Vector2 = Vector2.ZERO
	## THREAD: arena px of its far end.
	var to: Vector2 = Vector2.ZERO
	## Size (px): ANIM / SLASH diameter, RING end radius, THREAD width.
	var size: float = 0.0
	## RING: start radius (px).
	var size0: float = 0.0
	## View s it starts (may be in the future: a delayed effect) and its length (s).
	var t0: float = 0.0
	## See t0.
	var dur: float = 0.3
	## Colour multiplier (SLASH: core colour).
	var tint: Color = Color.WHITE
	## SLASH: additive rim colour.
	var edge: Color = Color.WHITE
	## Rotation (radians; SLASH: its swing direction).
	var ang: float = 0.0
	## SLASH: true mirrors the crescent.
	var flip: bool = false
	## True: drawn on the additive glow layer.
	var glow: bool = false
	## TELE: "circle" | "line" | "cone"; LOB: the flat sprite key flown; RUN: the unit sprite key running.
	var shape: String = ""
	## TELE cone: half-angle (rad).
	var half: float = 0.0
	## SHAFT: 0 = a band across the depth (pos.x -> to.x), 1 = along the front (pos.y -> to.y).
	var axis: int = 0
	## SHAFT: true = the warning line before it burns.
	var warn: bool = false

## View time now (s; set by the battle view every frame).
var time: float = 0.0
## Live effects, oldest first.
var _live: Array[Fx] = []
## Additive glow layer over the effects.
var _add: UnitLayer = null
## Visual-only random source (slash mirroring); never the sim's RNG.
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## The shared soft glow disc (_soft()).
static var _soft_tex: GradientTexture2D = null
## The shared soft band (_band(): clear, white, clear across its width), made once.
static var _band_tex: GradientTexture2D = null


func _ready() -> void:
	_rng.seed = 7  # Fixed: visuals only.
	_add = UnitLayer.new()
	var m := CanvasItemMaterial.new()  # Additive blend.
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_add.material = m
	_add.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED  # The thread mask tiles along its length.
	_add.draw_fn = func(ci: CanvasItem) -> void: _draw_list(ci, true)
	add_child(_add)


## Drops every effect (a new wave).
func clear() -> void:
	_live.clear()


## Adds an effect (see Fx), `delay` s from now. Returns it.
func add(kind: int, pos: Vector2, size: float, dur: float, tint: Color, id: String = "", delay: float = 0.0) -> Fx:
	while _live.size() >= BattleVfxData.CAP:
		_live.pop_front()
	var f := Fx.new()
	f.kind = kind
	f.pos = pos
	f.size = size
	f.dur = maxf(dur, 0.01)
	f.tint = tint
	f.id = id
	f.t0 = time + delay
	f.glow = kind == Kind.RING or kind == Kind.THREAD or kind == Kind.SHAFT or id == "volley_hit" or id == "volley_flash"
	_live.append(f)
	return f


## `src` struck `dst` in melee: the lunge, the slash crescent (gold-white for
## the undead, red for enemies) and the target's nudge.
func melee(src: UnitSprite, dst: UnitSprite) -> void:
	var dir := (dst.position - src.position).normalized() if dst.position != src.position else Vector2(float(src.unit.facing), 0.0)  # src -> dst.
	src.lunge(time, dir)
	var friend := src.unit.side == BattleUnit.UNDEAD  # Undead blow.
	var f := add(Kind.SLASH, dst.position - dir * 4.0, BattleVfxData.SLASH_D if friend else BattleVfxData.ENEMY_SLASH_D,
			BattleVfxData.SLASH_TIME, BattleVfxData.SLASH_TINT if friend else BattleVfxData.ENEMY_SLASH_TINT, "",
			BattleVfxData.LUNGE_TIME * BattleVfxData.LUNGE_OUT * 0.5)
	f.ang = dir.angle()
	f.flip = _rng.randf() < 0.5
	f.edge = BattleVfxData.SLASH_EDGE if friend else BattleVfxData.ENEMY_SLASH_EDGE
	dst.nudge(time + BattleVfxData.LUNGE_TIME * BattleVfxData.LUNGE_OUT, dir)


## `u` took a hit (`crit` = bigger spark): a spark on its body.
func hit(u: UnitSprite, crit: bool) -> void:
	add(Kind.ANIM, u.position + Vector2(_rng.randf_range(-4, 4), -10), BattleVfxData.SPARK_D * (BattleVfxData.CRIT_MULT if crit else 1.0),
			BattleVfxData.SPARK_TIME, BattleVfxData.SPARK_TINT, "volley_hit")


## `u` loosed a projectile: a muzzle flash in its side's shot colour.
func muzzle(u: UnitSprite) -> void:
	add(Kind.ANIM, u.position + Vector2(float(u.unit.facing) * 8.0, -BattleVfxData.MUZZLE_LIFT), BattleVfxData.MUZZLE_D,
			BattleVfxData.MUZZLE_TIME, shot_tint(u.unit.side), "volley_flash")


## A blast landed at `pos` with splash radius `r` (px) from side `side`: a
## burst and a ring showing the real radius (`big`: a Rite's).
func impact(pos: Vector2, r: float, side: int, big: bool) -> void:
	var tint := shot_tint(side)  # Its side's colour.
	add(Kind.ANIM, pos, r * 2.0, BattleVfxData.IMPACT_TIME, Color.WHITE, "bolt_impact" if big else "volley_hit")
	var ring := add(Kind.RING, pos, r * BattleVfxData.RING_TO, BattleVfxData.RING_TIME * (1.5 if big else 1.0), tint)
	ring.size0 = r * BattleVfxData.RING_FROM


## `src` healed `dst`: a soul-thread and a sparkle (only the sparkle when no
## unit healed it: regeneration, Flesh).
func heal(src: UnitSprite, dst: UnitSprite) -> void:
	if src != null:
		var f := add(Kind.THREAD, src.position + Vector2(0, -14), BattleVfxData.THREAD_W, BattleVfxData.THREAD_TIME, BattleVfxData.THREAD_TINT)
		f.to = dst.position + Vector2(0, -8)
	add(Kind.ANIM, dst.position + Vector2(0, -8), BattleVfxData.HEAL_SPARKLE_D, 0.4, BattleVfxData.THREAD_TINT, "volley_hit", 0.12)


## `dst` was warded: a bone-white ring closing on it.
func ward(dst: UnitSprite) -> void:
	var r := add(Kind.RING, dst.position + Vector2(0, -6), BattleVfxData.WARD_R, BattleVfxData.WARD_TIME, BattleVfxData.WARD_TINT)
	r.size0 = BattleVfxData.WARD_R * 1.8


## `dst` was stunned: a small gold ring over it.
func stun(dst: UnitSprite) -> void:
	var r := add(Kind.RING, dst.position + Vector2(0, -20), 14.0, 0.5, BattleVfxData.STUN_TINT)
	r.size0 = 4.0


## `u` cast its Rite: a violet flash and ring.
func rite(u: UnitSprite) -> void:
	add(Kind.ANIM, u.position + Vector2(0, -12), BattleVfxData.RITE_FLASH_D, BattleVfxData.RITE_TIME, BattleVfxData.RITE_TINT, "volley_flash")
	var r := add(Kind.RING, u.position, BattleVfxData.RITE_R, BattleVfxData.RITE_TIME, BattleVfxData.RITE_TINT)
	r.size0 = 6.0


## `u` died: its burst (undead bone dust or enemy blood).
func death(u: UnitSprite) -> void:
	add(Kind.ANIM, u.position + Vector2(0, -8), BattleVfxData.DEATH_D, BattleVfxData.DEATH_TIME, Color.WHITE,
			"undead_death" if u.unit.side == BattleUnit.UNDEAD else "enemy_death")


## A telegraph (BattleSim "telegraph" event `ev`): the warning shape at its REAL
## size, filling up over its wind-up (`friendly`: an undead Rite's, violet).
func telegraph(ev: Dictionary, friendly: bool) -> void:
	var f := add(Kind.TELE, ev["pos"], float(ev["r"]), float(ev["ticks"]) * CombatData.DT,
			BattleVfxData.TELE_FRIEND if friendly else BattleVfxData.TELE_ENEMY)
	f.shape = String(ev["shape"])
	f.to = ev.get("to", f.pos)
	f.half = float(ev.get("half", 0.0))


## A boulder lobbed from `from` to `to`, landing after `dur` s (sprite `sprite`).
func lob(from: Vector2, to: Vector2, dur: float, sprite: String) -> void:
	var f := add(Kind.LOB, from, 0.0, dur, Color.WHITE)
	f.to = to
	f.shape = sprite


## A dash / swoop / charge from `from` to `to` by side `side`: a fading streak.
func dash(from: Vector2, to: Vector2, side: int) -> void:
	var f := add(Kind.STREAK, from + Vector2(0, -10), BattleVfxData.DASH_W, BattleVfxData.DASH_TIME, shot_tint(side))
	f.to = to + Vector2(0, -10)
	f.glow = true


## A stampede (Act XIV's herd) running from `from` to `to` over `dur` s: a few
## beasts of unit sprite `sprite` side by side across the lane, facing the run
## (`one`: a single sprite, e.g. Abduction's saucer; upright, never rotated).
func run(from: Vector2, to: Vector2, dur: float, sprite: String, one: bool = false) -> void:
	var offs: Array[Vector2] = BattleVfxData.HERD_OFFSETS  # Places in the group (px).
	if one:
		offs = [Vector2.ZERO]
	for o: Vector2 in offs:
		var f := add(Kind.RUN, from + o, BattleVfxData.HERD_SCALE, dur, Color.WHITE)
		f.to = to + o
		f.shape = sprite


## An iai cut (Act V's Draw, the Shogun's iai) from `from` to `to`: a thin white
## line running on past both ends and a white slash on the far end.
func draw_cut(from: Vector2, to: Vector2) -> void:
	var dir := (to - from).normalized() if to != from else Vector2.RIGHT  # Cut direction.
	var f := add(Kind.STREAK, from - dir * BattleVfxData.DRAW_OVER + Vector2(0, -10), BattleVfxData.DRAW_W, BattleVfxData.DRAW_TIME, BattleVfxData.DRAW_TINT)
	f.to = to + dir * BattleVfxData.DRAW_OVER + Vector2(0, -10)
	f.glow = true
	var s := add(Kind.SLASH, to + Vector2(0, -10), BattleVfxData.DRAW_SLASH_D, BattleVfxData.SLASH_TIME, BattleVfxData.DRAW_TINT)
	s.ang = dir.angle()
	s.edge = BattleVfxData.DRAW_TINT


## A shaft of light (BattleSim "shaft" event `ev`: Act X's Hallowed Light, a
## boss's still Gate / Gaze): a pulsing line where it enters for its warning,
## then a soft band of light across the arena sweeping from ev.from to ev.to
## over ev.ticks (0 = a still flash of SHAFT_FLASH_S), at its REAL width.
func shaft(ev: Dictionary) -> void:
	var axis := int(ev["axis"])  # Orientation.
	var a := Vector2(float(ev["from"]), float(ev["from"]))  # Start coordinate on both components (only its axis is read).
	var b := Vector2(float(ev["to"]), float(ev["to"]))  # End coordinate.
	var warn := float(ev["warn"]) * CombatData.DT  # Warning (s).
	if warn > 0.0:
		var w := add(Kind.SHAFT, a, BattleVfxData.SHAFT_WARN_W, warn, BattleVfxData.SHAFT_WARN_TINT)
		w.to = a
		w.axis = axis
		w.warn = true
	var dur := float(ev["ticks"]) * CombatData.DT if int(ev["ticks"]) > 0 else BattleVfxData.SHAFT_FLASH_S  # Burn (s).
	var f := add(Kind.SHAFT, a, float(ev["w"]), dur, BattleVfxData.SHAFT_TINT, "", warn)
	f.to = b
	f.axis = axis


## Named effect strip `id` (effects/<id>) at `pos`, `size` px across, rotated `angle` rad.
func fx(id: String, pos: Vector2, size: float, angle: float) -> void:
	var f := add(Kind.ANIM, pos, size, BattleVfxData.FX_TIME, Color.WHITE, id)
	f.ang = angle


## Shot / impact colour of side `side`.
static func shot_tint(side: int) -> Color:
	return BattleVfxData.SHOT_UNDEAD if side == BattleUnit.UNDEAD else BattleVfxData.SHOT_ENEMY


func _process(_delta: float) -> void:
	for i in range(_live.size() - 1, -1, -1):
		if time - _live[i].t0 >= _live[i].dur:
			_live.remove_at(i)
	queue_redraw()
	_add.queue_redraw()


func _draw() -> void:
	_draw_list(self, false)


## Draws every started effect of one layer (`glow`: the additive one) on `ci`.
func _draw_list(ci: CanvasItem, glow: bool) -> void:
	var ring := SpriteBank.texture("td/range_ring")  # Grey ring mask.
	for f: Fx in _live:
		if time < f.t0:
			continue
		var p := clampf((time - f.t0) / f.dur, 0.0, 1.0)  # 0..1 through it.
		if f.kind == Kind.SLASH:
			_draw_slash(ci, f, p, glow)
			continue
		if f.glow != glow:
			continue
		match f.kind:
			Kind.ANIM:
				if f.ang != 0.0:
					ci.draw_set_transform(f.pos, f.ang, Vector2.ONE)
					SpriteBank.draw_anim(ci, f.id, Vector2.ZERO, f.size, p, 1.0, f.tint)
					ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
				else:
					SpriteBank.draw_anim(ci, f.id, f.pos, f.size, p, 1.0, f.tint)
			Kind.TELE:
				_draw_tele(ci, f, p, ring)
			Kind.LOB:
				var at := f.pos.lerp(f.to, p) + Vector2(0, -4.0 * BattleVfxData.LOB_ARC * p * (1.0 - p))  # On its arc.
				var nx := f.pos.lerp(f.to, minf(p + 0.05, 1.0)) + Vector2(0, -4.0 * BattleVfxData.LOB_ARC * (p + 0.05) * (0.95 - p))  # A little later.
				if not SpriteBank.draw_flat(ci, f.shape, at, (nx - at).angle(), Color.WHITE, 1.3):
					SpriteBank.draw_disc(ci, at, 6.0, BattleVfxData.SHOT_UNDEAD)
			Kind.STREAK:
				var streak := SpriteBank.texture("td/vfx_streak")  # Trail mask.
				if streak != null:
					var d := f.to - f.pos  # Streak vector.
					ci.draw_set_transform(f.to, d.angle(), Vector2.ONE)
					ci.draw_texture_rect(streak, Rect2(-d.length(), -f.size * 0.5, d.length(), f.size), false, Color(f.tint, f.tint.a * (1.0 - p)))
					ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			Kind.RUN:
				var tex := SpriteBank.texture(f.shape)  # The beast's still.
				if tex != null:
					var at := f.pos.lerp(f.to, p) + Vector2(0, -absf(sin(p * TAU * BattleVfxData.HERD_BOUNDS)) * BattleVfxData.HERD_BOB)  # Galloping.
					var sz := Vector2(tex.get_width(), tex.get_height()) * f.size  # Drawn size (px).
					if SpriteBank.is_grid(f.shape):
						SpriteBank.apply_sharp(ci)
					ci.draw_set_transform(at, 0.0, Vector2(-1.0 if f.to.x < f.pos.x else 1.0, 1.0))  # Faces its run (the art faces right).
					ci.draw_texture_rect(tex, Rect2(-sz * 0.5, sz), false)
					ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			Kind.RING:
				if ring != null:
					var r := lerpf(f.size0, f.size, 1.0 - (1.0 - p) * (1.0 - p))  # Eased radius (px).
					ci.draw_texture_rect(ring, Rect2(f.pos - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(f.tint, f.tint.a * (1.0 - p)))
			Kind.THREAD:
				_draw_thread(ci, f, p)
			Kind.SHAFT:
				_draw_shaft(ci, f, p)


## A telegraph at `p` (0..1 through its wind-up): the outline at full size from the
## start, the fill growing in, and (circle) a ring closing in to show the timing.
func _draw_tele(ci: CanvasItem, f: Fx, p: float, ring: Texture2D) -> void:
	var fill := Color(f.tint, BattleVfxData.TELE_FILL_A * p)  # Growing fill.
	var edge := Color(f.tint, f.tint.a * (0.6 + 0.4 * p))  # Outline.
	match f.shape:
		"circle":
			ci.draw_texture_rect(_soft(), Rect2(f.pos - Vector2(f.size, f.size), Vector2(f.size, f.size) * 2.0), false, fill)
			if ring != null:
				ci.draw_texture_rect(ring, Rect2(f.pos - Vector2(f.size, f.size), Vector2(f.size, f.size) * 2.0), false, edge)
				var r := f.size * (1.0 - p)  # The closing ring (px).
				ci.draw_texture_rect(ring, Rect2(f.pos - Vector2(r, r), Vector2(r, r) * 2.0), false, Color(f.tint, 0.5))
		"line":
			var d := f.to - f.pos  # Line vector.
			ci.draw_set_transform(f.pos, d.angle(), Vector2.ONE)
			ci.draw_rect(Rect2(0.0, -f.size, d.length(), f.size * 2.0), Color(f.tint, BattleVfxData.TELE_FILL_A * 0.4))
			ci.draw_rect(Rect2(0.0, -f.size, d.length() * p, f.size * 2.0), fill)
			ci.draw_rect(Rect2(0.0, -f.size, d.length(), f.size * 2.0), edge, false, 1.0)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		"cone":
			var base := (f.to - f.pos).angle()  # Centre direction.
			var n := BattleVfxData.TELE_CONE_RAYS  # Rays.
			var w := f.size * f.half * 2.0 / float(n)  # Ray width (px): the arc shared out.
			for i in n:
				var a := base - f.half + f.half * 2.0 * (float(i) + 0.5) / float(n)  # This ray's angle.
				ci.draw_set_transform(f.pos, a, Vector2.ONE)
				ci.draw_rect(Rect2(0.0, -w * 0.5, f.size, w), Color(f.tint, BattleVfxData.TELE_FILL_A * (0.25 + 0.5 * p) / float(n) * 3.0))
				ci.draw_rect(Rect2(f.size - 3.0, -w * 0.5, 3.0, w), edge)
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A shaft at `p` (0..1 through it): the warning line pulsing, or the soft band of
## light across the arena at its centre line now, fading in and out at its ends.
func _draw_shaft(ci: CanvasItem, f: Fx, p: float) -> void:
	var r := BoardData.ARENA_RECT  # The arena.
	var c := lerpf(f.pos.x, f.to.x, p)  # Centre line now (px on its axis).
	var a := f.tint.a  # Opacity.
	if f.warn:  # On the arena's edge where the shaft will enter.
		a *= 0.55 + 0.45 * sin(time * TAU * BattleVfxData.SHAFT_WARN_HZ)
		c = clampf(c, r.position.x, r.end.x) if f.axis == 0 else clampf(c, r.position.y, r.end.y)
	else:
		a *= clampf(minf(p, 1.0 - p) * 8.0, 0.0, 1.0)
	var rect := Rect2(c - f.size * 0.5, r.position.y, f.size, r.size.y) if f.axis == 0 else Rect2(r.position.x, c - f.size * 0.5, r.size.x, f.size)  # The band (px).
	if f.warn:
		ci.draw_rect(rect, Color(f.tint, a))
		return
	if f.axis == 0:
		ci.draw_texture_rect(_band(), rect, false, Color(f.tint, a))
	else:  # The band texture turned a quarter: its gradient runs across y.
		ci.draw_set_transform(Vector2(rect.position.x, rect.end.y), -PI * 0.5, Vector2.ONE)
		ci.draw_texture_rect(_band(), Rect2(0.0, 0.0, rect.size.y, rect.size.x), false, Color(f.tint, a))
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The soft band texture (linear gradient clear -> white -> clear across x, made once).
static func _band() -> Texture2D:
	if _band_tex == null:
		var g := Gradient.new()  # Edge -> centre -> edge.
		g.offsets = PackedFloat32Array([0.0, 0.3, 0.5, 0.7, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.7), Color(1, 1, 1, 1), Color(1, 1, 1, 0.7), Color(1, 1, 1, 0)])
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 64
		t.height = 4
		_band_tex = t
	return _band_tex


## The soft glow disc texture (radial gradient, made once).
static func _soft() -> Texture2D:
	if _soft_tex == null:
		var g := Gradient.new()  # Centre -> rim.
		g.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
		var t := GradientTexture2D.new()
		t.gradient = g
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 64
		t.height = 64
		_soft_tex = t
	return _soft_tex


## A sword crescent (td/vfx_slash strip, 6 frames: 3 sweep, 3 fade) along
## f.ang; the coloured rim is the additive pass (`edge`), the core the normal one.
func _draw_slash(ci: CanvasItem, f: Fx, p: float, edge: bool) -> void:
	var tex := SpriteBank.texture("td/vfx_slash")
	if tex == null:
		return
	var fh := tex.get_size().y  # Frame size (texels).
	var frames := int(tex.get_size().x / fh)  # Frame count.
	var sw := BattleVfxData.SLASH_SWEEP  # Sweep share.
	var hold := sw + BattleVfxData.SLASH_HOLD  # End of the hold.
	var fr := 2  # Frame now.
	if p < sw:
		fr = mini(int(p / sw * 3.0), 2)
	elif p >= hold:
		fr = mini(3 + int((p - hold) / maxf(1.0 - hold, 0.01) * float(frames - 3)), frames - 1)
	var s := f.size * (BattleVfxData.SLASH_EDGE_SCALE if edge else 1.0)  # Drawn size (px).
	ci.draw_set_transform(f.pos, f.ang, Vector2(1.0, -1.0 if f.flip else 1.0))
	ci.draw_texture_rect_region(tex, Rect2(-s * 0.5, -s * 0.5, s, s), Rect2(fh * float(fr), 0.0, fh, fh), f.edge if edge else f.tint)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A heal soul-thread from f.pos to f.to with a mote running along it.
func _draw_thread(ci: CanvasItem, f: Fx, p: float) -> void:
	var link := SpriteBank.texture("td/synergy_link")  # Grey link mask.
	var d := f.to - f.pos  # Thread vector.
	var a := 1.0 - p * p  # Fade.
	if link != null:
		ci.draw_set_transform(f.pos, d.angle(), Vector2.ONE)
		ci.draw_texture_rect(link, Rect2(Vector2(0, -f.size * 0.5), Vector2(d.length(), f.size)), true, Color(f.tint, f.tint.a * a))
		ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var m := f.pos + d * minf(p * 1.6, 1.0)  # The running mote.
	ci.draw_texture_rect(_soft(), Rect2(m - Vector2(8, 8), Vector2(16, 16)), false, Color(f.tint, a))
