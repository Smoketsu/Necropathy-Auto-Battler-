## BattleView: the M1 prototype screen (GDD §13.1 milestone 1). Draws the
## arena floor, both 7 x 4 grids, one UnitSprite per unit, the shots in
## flight and the attack effects (BattleVfx), and steps a BattleSim at its
## fixed tick rate x the watch speed. A finished wave waits
## CombatData.MARCH_ON_PAUSE_S, then the next starts by itself (March On):
## a win advances the wave, a loss drops back one (GDD §2.2). Fixed test
## board and the campaign's formations (CampaignData stages, bosses with telegraphs); the real main screen (shop, bench,
## rails) is M2. The view only reads the sim (positions interpolated between
## ticks, events turned into effects); it never writes sim state or uses the
## sim's RNG.
class_name BattleView
extends Node2D

## Test board shown (BoardData.TEST_BOARDS id).
var board_id: String = "default"
## Enemy act (CampaignData.ACTS id; "" = the campaign's own order).
var act: String = ""
## Run seed (wave w is seeded run_seed ^ w).
var run_seed: int = 1
## Current wave (>= 1).
var wave: int = 1
## The fight on screen.
var sim: BattleSim = null
## Index into BattleVfxData.WATCH_SPEEDS.
var speed_index: int = 0
## Unspent sim time (s) toward the next tick.
var _acc: float = 0.0
## View time (s): real time x the watch speed, never read by the sim.
var _time: float = 0.0
## Seconds of March On pause left after a finished wave (< 0 = fighting).
var _pause_left: float = -1.0
## UnitSprite per unit id of the current sim.
var _sprites: Array[UnitSprite] = []
## Parent of the unit sprites (y-sorted).
var _units: Node2D = null
## The shots layer (projectiles in flight).
var _shots: UnitLayer = null
## The attack effects layer.
var _vfx: BattleVfx = null
## Parent of everything drawn in arena px (zoomed by WORLD_ZOOM about ARENA_CENTRE).
var _world: Node2D = null
## HUD: wave label, status label, speed button.
var _wave_label: Label = null
## See _wave_label.
var _status: Label = null
## See _wave_label.
var _speed_btn: Button = null
## Part I preview flags: every undead class with an evolution fights evolved (3-star).
var view_evolve: bool = false
## Part I preview flags: the Commander / ultimate of the fight (ids; "" = none). The ultimate auto-casts.
var view_commander: String = ""
## See view_commander.
var view_ultimate: String = ""
## The Commander's stand behind the back row (drawn when sim.commander is set).
var _cmd: UnitLayer = null


func _ready() -> void:
	# Prototype flags (after `--`): --view-board=ID (BoardData.TEST_BOARDS), --view-wave=N, --view-seed=N, --view-speed=0..2.
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--view-board=") and BoardData.TEST_BOARDS.has(a.get_slice("=", 1)):
			board_id = a.get_slice("=", 1)
		elif a.begins_with("--view-wave="):
			wave = maxi(1, int(a.get_slice("=", 1)))
		elif a.begins_with("--view-seed="):
			run_seed = int(a.get_slice("=", 1))
		elif a == "--view-evolve":
			view_evolve = true
		elif a.begins_with("--view-commander="):
			view_commander = a.get_slice("=", 1)
		elif a.begins_with("--view-ultimate="):
			view_ultimate = a.get_slice("=", 1)
		elif a.begins_with("--view-speed="):
			speed_index = clampi(int(a.get_slice("=", 1)), 0, BattleVfxData.WATCH_SPEEDS.size() - 1)
	var z := BattleVfxData.WORLD_ZOOM  # Screen px per arena px.
	_world = Node2D.new()
	_world.scale = Vector2(z, z)
	_world.position = BoardData.ARENA_CENTRE * (1.0 - z)  # Zoom about the arena centre.
	add_child(_world)
	var floor_layer := UnitLayer.new()  # Static: drawn once.
	floor_layer.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	floor_layer.draw_fn = _draw_floor
	_world.add_child(floor_layer)
	_cmd = UnitLayer.new()
	_cmd.draw_fn = _draw_commander
	_world.add_child(_cmd)
	_units = Node2D.new()
	_units.y_sort_enabled = true
	_world.add_child(_units)
	_shots = UnitLayer.new()
	_shots.draw_fn = _draw_shots
	_shots.z_index = 2
	_world.add_child(_shots)
	_vfx = BattleVfx.new()
	_vfx.z_index = 3
	_world.add_child(_vfx)
	_build_hud()
	_start_wave()


## Builds the top bar: wave, status and the speed button.
func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var panel := PanelContainer.new()
	panel.theme = UiTheme.get_theme()
	panel.add_theme_stylebox_override("panel", UiTheme.style("panel"))
	panel.position = Vector2(16, 12)
	panel.custom_minimum_size = Vector2(1248, 0)
	layer.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	panel.add_child(row)
	_wave_label = UiTheme.tier_label("", UiTheme.Tier.HEADER, UiTheme.TEXT_GOLD)
	row.add_child(_wave_label)
	_status = UiTheme.tier_label("", UiTheme.Tier.NAME, UiTheme.TEXT)
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	row.add_child(_status)
	_speed_btn = Button.new()
	_speed_btn.custom_minimum_size = Vector2(96, 0)
	_speed_btn.pressed.connect(_cycle_speed)
	row.add_child(_speed_btn)
	_update_speed_label()


## Next watch speed (1x -> 2x -> 4x -> 1x).
func _cycle_speed() -> void:
	speed_index = (speed_index + 1) % BattleVfxData.WATCH_SPEEDS.size()
	_update_speed_label()


func _update_speed_label() -> void:
	_speed_btn.text = "%dx" % int(BattleVfxData.WATCH_SPEEDS[speed_index])


## Leaving mid-fight: break the unfinished sim's reference cycles (BattleSim.release()).
func _exit_tree() -> void:
	if sim != null:
		sim.release()


## Builds the fight for `wave` and its sprites.
func _start_wave() -> void:
	for s: UnitSprite in _sprites:
		s.queue_free()
	_sprites.clear()
	_vfx.clear()
	sim = BattleSim.new(_board(), FormationBuilder.build(act, wave, run_seed), run_seed, wave)
	if view_commander != "" or view_ultimate != "":  # Part I preview: the same path a descent takes (Auras.configure()).
		var m := MetaState.new()
		m.commander = view_commander if CommanderData.COMMANDERS.has(view_commander) else ""
		m.ultimate = view_ultimate if UltimateData.ULTIMATES.has(view_ultimate) else ""
		Auras.configure(sim, MetaModifiers.of(m))
	_cmd.queue_redraw()
	sim.record_events = true
	_add_sprites()
	_acc = 0.0
	_pause_left = -1.0
	_wave_label.text = "Wave %d" % wave
	_status.text = Campaign.label(wave, act)
	for u: BattleUnit in sim.units:
		if u.kit is BossKit:
			_status.text += "  ·  " + String(u.row["name"])


func _process(delta: float) -> void:
	var spd := BattleVfxData.WATCH_SPEEDS[speed_index]  # Watch speed.
	_time += delta * spd
	_vfx.time = _time
	if sim.done:
		_pause_left -= delta * spd
		if _pause_left <= 0.0:
			wave = wave + 1 if sim.winner == BattleUnit.UNDEAD else maxi(1, wave - 1)
			_start_wave()
	else:
		_acc += delta * spd
		var steps := 0  # Ticks this frame.
		while _acc >= CombatData.DT and steps < BattleVfxData.MAX_STEPS_PER_FRAME and not sim.done:
			sim.step()
			_add_sprites()
			_play_events()
			_acc -= CombatData.DT
			steps += 1
		if steps == BattleVfxData.MAX_STEPS_PER_FRAME:
			_acc = 0.0  # A slow frame drops time instead of spiralling.
		if sim.done:
			_pause_left = CombatData.MARCH_ON_PAUSE_S
			_status.text = "Victory" if sim.winner == BattleUnit.UNDEAD else ("Dawn breaks" if sim.timed_out else "Defeat")
	var alpha := 1.0 if sim.done else clampf(_acc / CombatData.DT, 0.0, 1.0)  # Fraction of the tick elapsed.
	for s: UnitSprite in _sprites:
		s.sync(alpha, _time, sim.tick)
	_shots.queue_redraw()


## The undead board of the fight: the test board, evolved at 3 stars with --view-evolve.
func _board() -> Array:
	var out: Array = []
	for e: Dictionary in BoardData.TEST_BOARDS[board_id]:
		var c := e.duplicate()
		var evos := Evolutions.of_class(String(c["kind"]))
		if view_evolve and not evos.is_empty():
			c["evo"] = evos[0]
			c["stars"] = 3
		out.append(c)
	return out


## The Commander behind the back row (a non-combatant: never in the sim's units).
func _draw_commander(ci: CanvasItem) -> void:
	if sim == null or sim.commander == "":
		return
	var p := BattleSim.cell_pos(BattleUnit.UNDEAD, CommanderData.STAND_CELL)  # His stand (px).
	SpriteBank.draw_disc(ci, p + Vector2(0, 10), 22.0, BattleVfxData.COMMANDER_DISC)
	SpriteBank.draw(ci, String(CommanderData.COMMANDERS[sim.commander]["sprite"]), p, false, Color(1, 1, 1, BattleVfxData.COMMANDER_ALPHA))


## Adds a UnitSprite for every sim unit that has none yet (the wave's units, then
## anyone spawned mid-fight: Vael's squad, Seraphine's attendants).
func _add_sprites() -> void:
	for i in range(_sprites.size(), sim.units.size()):
		var s := UnitSprite.new()
		s.setup(sim.units[i])
		_units.add_child(s)
		_sprites.append(s)


## Turns the last tick's sim events into effects and sounds.
func _play_events() -> void:
	for ev: Dictionary in sim.events:
		var src: UnitSprite = _sprites[int(ev["src"])] if int(ev.get("src", -1)) >= 0 else null  # Acting unit's sprite.
		var dst: UnitSprite = _sprites[int(ev["dst"])] if int(ev.get("dst", -1)) >= 0 else null  # Target's sprite.
		match String(ev["type"]):
			"melee":
				_vfx.melee(src, dst)
				Sfx.play(String(src.unit.row.get("sound", "")))
			"shot":
				_vfx.muzzle(src)
				Sfx.play(String(src.unit.row.get("sound", "")))
			"hit":
				dst.flash(_time)
				if not bool(ev["area"]):
					_vfx.hit(dst, bool(ev["crit"]))
			"impact":
				_vfx.impact(ev["pos"], float(ev["splash"]), src.unit.side, bool(ev.get("rite", false)))
			"telegraph":
				_vfx.telegraph(ev, src.unit.side == BattleUnit.UNDEAD)
			"lob":
				_vfx.lob(ev["from"], ev["to"], float(ev["ticks"]) * CombatData.DT, String(ev["sprite"]))
			"dash":
				_vfx.dash(ev["from"], ev["to"], src.unit.side)
			"fx":
				_vfx.fx(String(ev["id"]), ev["pos"], float(ev["size"]), float(ev.get("angle", 0.0)))
			"phase":
				_vfx.rite(src)
				_status.text = "%s  ·  phase %d" % [String(src.unit.row["name"]), int(ev["phase"])]
			"spawn":
				_vfx.rite(dst)
			"reassemble":
				_vfx.fx("undead_death", dst.position + Vector2(0, -8), BattleVfxData.DEATH_D, 0.0)
				_vfx.ward(dst)
			"heal":
				_vfx.heal(src, dst)
			"ward":
				_vfx.ward(dst)
				Sfx.play("priest_ward")
			"status":
				match String(ev["status"]):
					"stun":
						_vfx.stun(dst)
					"freeze":
						_vfx.fx("frost_shatter", dst.position + Vector2(0, -10), BattleVfxData.FREEZE_FX_D, 0.0)
			"rite":
				_vfx.rite(src)
			"ultimate":
				var id := String(ev["id"])  # Ultimate cast.
				var side := BattleUnit.ENEMY if id == "eclipse" else BattleUnit.UNDEAD  # The army it touches.
				var at := Vector2.ZERO  # Its living units' centre (px).
				var n := 0
				for u: BattleUnit in sim.units:
					if u.alive and u.side == side:
						at += u.pos
						n += 1
				at = at / float(n) if n > 0 else BattleSim.cell_pos(side, Vector2i(3, 1))
				_vfx.add(BattleVfx.Kind.ANIM, at, BattleVfxData.ULT_FX_D, BattleVfxData.ULT_TIME, Color.WHITE, id)
				var r := _vfx.add(BattleVfx.Kind.RING, at, BattleVfxData.ULT_RING_R, BattleVfxData.ULT_TIME, BattleVfxData.ULT_TINT)
				r.size0 = 20.0
				_status.text = String(UltimateData.ULTIMATES[id]["name"])
				Sfx.play("mage_burst")
			"death":
				dst.die(_time)
				_vfx.death(dst)
				if String(dst.unit.row.get("rank", "")) in ["boss", "miniboss"]:
					_vfx.fx("boss_death", dst.position + Vector2(0, -20), BattleVfxData.BOSS_DEATH_D, 0.0)
				Sfx.play("summon_death" if dst.unit.side == BattleUnit.UNDEAD else "enemy_death")


## The floor: the act's tile over the screen, a dark band outside the arena,
## and both grids' cells (drawn once; the layer never redraws).
func _draw_floor(ci: CanvasItem) -> void:
	var half_view := get_viewport_rect().size * 0.5 / BattleVfxData.WORLD_ZOOM  # Half the visible arena (px).
	var view := Rect2(BoardData.ARENA_CENTRE - half_view, half_view * 2.0).grow(64.0)  # Visible arena (px).
	var tex := SpriteBank.texture(BattleVfxData.FLOOR)
	if tex != null:
		ci.draw_texture_rect(tex, view, true)
	var a := BoardData.ARENA_RECT  # Playable area.
	var shade := BattleVfxData.OUTSIDE_TINT  # Edge band colour.
	ci.draw_rect(Rect2(view.position.x, view.position.y, view.size.x, a.position.y - view.position.y), shade)
	ci.draw_rect(Rect2(view.position.x, a.end.y, view.size.x, view.end.y - a.end.y), shade)
	ci.draw_rect(Rect2(view.position.x, a.position.y, a.position.x - view.position.x, a.size.y), shade)
	ci.draw_rect(Rect2(a.end.x, a.position.y, view.end.x - a.end.x, a.size.y), shade)
	var half := Vector2(BoardData.CELL_PX, BoardData.CELL_PX) * 0.5  # Half a cell (px).
	for side in [BattleUnit.UNDEAD, BattleUnit.ENEMY]:
		var col := BattleVfxData.CELL_UNDEAD if side == BattleUnit.UNDEAD else BattleVfxData.CELL_ENEMY  # Outline colour.
		for c in BoardData.COLS:
			for r in BoardData.ROWS:
				var rect := Rect2(BattleSim.cell_pos(side, Vector2i(c, r)) - half, half * 2.0).grow(-1.0)  # Cell (px).
				ci.draw_rect(rect, Color(col, BattleVfxData.CELL_FILL_A))
				ci.draw_rect(rect, col, false, 1.0)


## The projectiles in flight, interpolated, each with a short trail.
func _draw_shots(ci: CanvasItem) -> void:
	if sim == null:
		return
	var alpha := clampf(_acc / CombatData.DT, 0.0, 1.0)  # Fraction of the tick elapsed.
	var streak := SpriteBank.texture("td/vfx_streak")  # Trail mask.
	var lift := Vector2(0, -BattleVfxData.SHOT_LIFT)  # Shots fly above the ground line.
	for s: BattleShot in sim.shots:
		if not s.alive:
			continue
		var p := s.prev_pos.lerp(s.pos, alpha) + lift  # Interpolated position.
		var ang := (s.aim - s.pos).angle() if s.aim != s.pos else (s.pos - s.prev_pos).angle()  # Flight direction.
		if streak != null:
			var tint := BattleVfx.shot_tint(s.src.side)  # Its side's colour.
			ci.draw_set_transform(p, ang, Vector2.ONE)
			ci.draw_texture_rect(streak, Rect2(-BattleVfxData.TRAIL_LEN, -BattleVfxData.TRAIL_W * 0.5, BattleVfxData.TRAIL_LEN, BattleVfxData.TRAIL_W), false, Color(tint, 0.55))
			ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if not SpriteBank.draw_flat(ci, s.sprite, p, ang):
			SpriteBank.draw_disc(ci, p, 4.0, BattleVfx.shot_tint(s.src.side))
