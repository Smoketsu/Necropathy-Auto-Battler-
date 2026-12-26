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
##
## Embedded mode (`embedded` = true, the main screen): no HUD and no wave flow
## of its own. The owner hands it a sim with show_sim() (a fresh, unstepped
## sim is the between-fights preview of both formations), sets `running`,
## `speed` and `turbo`, and hears `fight_done` when a stepped sim finishes.
## `zoom` and `screen_centre` place the arena inside the owner's area.
class_name BattleView
extends Node2D

## Emitted (embedded mode) once the sim being stepped is done.
signal fight_done
## Emitted (embedded mode) when the fight announces something worth a top-bar
## banner: an act rule's call (escalation tiers), its first Boarding landing or
## The Draw (the act rule's name), or an ultimate cast (its name). Visual only.
signal announce(text: String)

## True when a MainScreen owns the flow (no HUD, no wave loop; see the header).
var embedded: bool = false
## Screen px per arena px (BattleVfxData.WORLD_ZOOM standalone; the main screen's own).
var zoom: float = BattleVfxData.WORLD_ZOOM
## Local px where BoardData.ARENA_CENTRE is drawn (standalone: the arena centre itself).
var screen_centre: Vector2 = BoardData.ARENA_CENTRE
## True: the arena is turned a quarter left on screen (the portrait main screen, DECISIONS P2): the enemy
## grid on top, the undead grid below, the sim's column axis across. Visual only: the sim's coordinates never
## change; sprites, bars and the Commander stay upright (counter-turned) and keep their left / right facing.
var turned: bool = false
## Embedded: true while the sim is stepped (false = preview, paused or finished).
var running: bool = false
## Embedded: watch speed multiplier (BattleVfxData.WATCH_SPEEDS value).
var speed: float = 1.0
## Embedded: > 0 steps this many ticks per frame regardless of time (headless screen check).
var turbo: int = 0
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
## Board HP / damage multiplier (--view-mult; 1 = the test board as it is).
var board_mult: float = 1.0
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
## The floor layer (redrawn when the stage's floor tile changes).
var _floor: UnitLayer = null
## Floor tile key drawn now (the stage row's "floor"; BattleVfxData.FLOOR as fallback).
var _floor_key: String = BattleVfxData.FLOOR
## The marked cells drawn on both grids, {cell: PlacementData.MARKS id} (set_marks(); {} = none).
var _marks: Dictionary = {}
## The marks' layer, over the floor and under the units (redrawn when they or the layout change).
var _mark_layer: UnitLayer = null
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
	# Prototype flags (after `--`): --view-board=ID (BoardData.TEST_BOARDS), --view-wave=N, --view-seed=N, --view-speed=0..2,
	# --view-mult=X (board HP / damage x X, like the autotest's --board-mult: to watch late bosses).
	# --view-act=ID (an act id: keeps the waves inside that act, e.g. city / shogunate).
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--view-board=") and BoardData.TEST_BOARDS.has(a.get_slice("=", 1)):
			board_id = a.get_slice("=", 1)
		elif a.begins_with("--view-wave="):
			wave = maxi(1, int(a.get_slice("=", 1)))
		elif a.begins_with("--view-seed="):
			run_seed = int(a.get_slice("=", 1))
		elif a.begins_with("--view-mult="):
			board_mult = maxf(0.01, float(a.get_slice("=", 1)))
		elif a.begins_with("--view-act=") and not Campaign.act_row(a.get_slice("=", 1)).is_empty():
			act = a.get_slice("=", 1)
		elif a == "--view-evolve":
			view_evolve = true
		elif a.begins_with("--view-commander="):
			view_commander = a.get_slice("=", 1)
		elif a.begins_with("--view-ultimate="):
			view_ultimate = a.get_slice("=", 1)
		elif a.begins_with("--view-speed="):
			speed_index = clampi(int(a.get_slice("=", 1)), 0, BattleVfxData.WATCH_SPEEDS.size() - 1)
	_world = Node2D.new()
	add_child(_world)
	_place_world()
	_floor = UnitLayer.new()  # Static: redrawn only when the stage changes.
	_floor.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_floor.draw_fn = _draw_floor
	_world.add_child(_floor)
	_mark_layer = UnitLayer.new()
	_mark_layer.draw_fn = _draw_marks
	_world.add_child(_mark_layer)
	_cmd = UnitLayer.new()
	_cmd.position = BattleSim.cell_pos(BattleUnit.UNDEAD, CommanderData.STAND_CELL)  # His stand (px); drawn about it.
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
	if embedded:
		return
	_build_hud()
	_start_wave()


## Local px of arena point `p` (where the view draws it).
func to_view(p: Vector2) -> Vector2:
	return _world.transform * p


## The arena point (px) under local point `p` (to_view() undone).
func from_view(p: Vector2) -> Vector2:
	return _world.transform.affine_inverse() * p


## Places the arena: `z` screen px per arena px, ARENA_CENTRE at local `centre`, `turn` = turned (see
## `turned`). The main screen calls it on every layout change; nothing in the sim moves.
func place(z: float, centre: Vector2, turn: bool) -> void:
	var redraw := turn != turned or z != zoom
	zoom = z
	screen_centre = centre
	turned = turn
	_place_world()
	if redraw:
		_floor.queue_redraw()
		_mark_layer.queue_redraw()


## Applies zoom / screen_centre / turned to the arena node and keeps the sprites and the Commander upright.
func _place_world() -> void:
	_world.scale = Vector2(zoom, zoom)
	_world.rotation = -PI * 0.5 if turned else 0.0
	_world.position = screen_centre - (BoardData.ARENA_CENTRE * zoom).rotated(_world.rotation)  # ARENA_CENTRE lands on screen_centre.
	if _units != null:
		_units.y_sort_enabled = not turned  # Turned: screen depth is the sim's x, sorted by _depth_sort().
		for sp: UnitSprite in _sprites:
			sp.rotation = -_world.rotation
	if _cmd != null:
		_cmd.rotation = -_world.rotation


## Turned only: draws the sprites far side first (the sim's larger x is higher on screen), as the
## unturned view's y-sort does by y. Reorders only the children out of place.
func _depth_sort() -> void:
	var order := _sprites.duplicate()
	order.sort_custom(func(a: UnitSprite, b: UnitSprite) -> bool: return a.position.x > b.position.x or (a.position.x == b.position.x and a.unit.id < b.unit.id))
	for i in order.size():
		if (order[i] as UnitSprite).get_index() != i:
			_units.move_child(order[i], i)


## Embedded: shows `s` (its sprites at their current positions; a fresh sim is
## a preview). The caller releases the sim it replaces when it owns that one.
func show_sim(s: BattleSim) -> void:
	for sp: UnitSprite in _sprites:
		sp.queue_free()
	_sprites.clear()
	_vfx.clear()
	sim = s
	_acc = 0.0
	_set_floor(sim)
	_cmd.queue_redraw()
	_add_sprites()
	for sp: UnitSprite in _sprites:
		sp.sync(1.0, _time, sim.tick)


## The ONE floor pick: the tile of `s`'s stage (Campaign.stage(wave, act) "floor";
## BattleVfxData.FLOOR as fallback); the floor layer redraws only when it changes.
func _set_floor(s: BattleSim) -> void:
	var fk := String(Campaign.stage(s.wave, s.act.get_slice("+", 0)).get("floor", BattleVfxData.FLOOR))  # The stage's tile ("a+b": the first act's, whose table it uses).
	if fk != _floor_key:
		_floor_key = fk
		_floor.queue_redraw()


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
	if sim != null and not embedded:
		sim.release()


## Builds the fight for `wave` and its sprites.
func _start_wave() -> void:
	for s: UnitSprite in _sprites:
		s.queue_free()
	_sprites.clear()
	_vfx.clear()
	sim = BattleSim.new(_board(), FormationBuilder.build(act, wave, run_seed), run_seed, wave, act)
	if view_commander != "" or view_ultimate != "":  # Part I preview: the same path a run takes (Auras.configure()).
		var m := MetaState.new()
		m.commander = view_commander if CommanderData.COMMANDERS.has(view_commander) else ""
		m.ultimate = view_ultimate if UltimateData.ULTIMATES.has(view_ultimate) else ""
		Auras.configure(sim, MetaModifiers.of(m))
	_cmd.queue_redraw()
	sim.record_events = true
	_set_floor(sim)
	_add_sprites()
	_acc = 0.0
	_pause_left = -1.0
	_wave_label.text = "Wave %d" % wave
	_status.text = Campaign.label(wave, act)
	_status.remove_theme_color_override("font_color")
	for u: BattleUnit in sim.units:
		if u.kit is BossKit:
			_status.text += "  ·  " + String(u.row["name"])


func _process(delta: float) -> void:
	if embedded:
		_process_embedded(delta)
		return
	var spd := BattleVfxData.WATCH_SPEEDS[speed_index]  # Watch speed.
	_time += delta * spd
	_vfx.time = _time
	if sim.done:
		_pause_left -= delta * spd
		if _pause_left <= 0.0:
			wave = wave + 1 if sim.winner == BattleUnit.UNDEAD else maxi(1, wave - 1)
			_start_wave()
	else:
		_advance(delta * spd)
		if sim.done:
			_pause_left = CombatData.MARCH_ON_PAUSE_S
			_status.text = "Victory" if sim.winner == BattleUnit.UNDEAD else ("Dawn breaks" if sim.timed_out else "Defeat")
	var alpha := 1.0 if sim.done else clampf(_acc / CombatData.DT, 0.0, 1.0)  # Fraction of the tick elapsed.
	for s: UnitSprite in _sprites:
		s.sync(alpha, _time, sim.tick)
	_shots.queue_redraw()


## Steps the sim by `dt` s of sim time (at most MAX_STEPS_PER_FRAME ticks,
## or exactly `turbo` ticks when turbo > 0), adding sprites and effects.
func _advance(dt: float) -> void:
	_acc += dt
	var cap := turbo if turbo > 0 else BattleVfxData.MAX_STEPS_PER_FRAME  # Ticks allowed this frame.
	if turbo > 0:
		_acc = CombatData.DT * float(turbo)
	var steps := 0  # Ticks this frame.
	while _acc >= CombatData.DT and steps < cap and not sim.done:
		sim.step()
		_add_sprites()
		_play_events()
		_acc -= CombatData.DT
		steps += 1
	if steps == cap:
		_acc = 0.0  # A slow frame drops time instead of spiralling.
	if turbo > 0:
		_vfx.clear()  # Turbo: view time barely moves, so effects would pile up undrawn.


## Embedded frame: steps a running sim at `speed`, reports its end, syncs the sprites.
func _process_embedded(delta: float) -> void:
	if sim == null:
		return
	var spd := speed if running else 0.0  # Effective watch speed (0 = frozen).
	_time += delta * spd
	_vfx.time = _time
	if running and not sim.done:
		_advance(delta * spd)
		if sim.done:
			running = false
			fight_done.emit()
	var alpha := 1.0 if (sim.done or not running) else clampf(_acc / CombatData.DT, 0.0, 1.0)  # Fraction of the tick elapsed.
	for s: UnitSprite in _sprites:
		s.sync(alpha, _time, sim.tick)
	if turned:
		_depth_sort()
	_shots.queue_redraw()


## The undead board of the fight: the test board x board_mult (--view-mult),
## evolved at 3 stars with --view-evolve.
func _board() -> Array:
	var out: Array = []
	for e: Dictionary in BoardData.TEST_BOARDS[board_id]:
		var c := e.duplicate()
		c["mult"] = float(e.get("mult", 1.0)) * board_mult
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
	var p := Vector2.ZERO  # His stand (the layer sits on it, upright).
	SpriteBank.draw_disc(ci, p + Vector2(0, 10), 22.0, BattleVfxData.COMMANDER_DISC)
	SpriteBank.draw(ci, String(CommanderData.COMMANDERS[sim.commander]["sprite"]), p, false, Color(1, 1, 1, BattleVfxData.COMMANDER_ALPHA))


## The short name of the fight's act rule (its rule text before the colon: "The Draw", "Boarding").
func _rule_name() -> String:
	if sim == null:
		return ""
	var names := PackedStringArray()  # "a+b" (the Last Claim, a trial): both acts' rule names.
	for id: String in sim.act.split("+", false):
		var r := String(Campaign.act_row(id).get("rule", "")).get_slice(":", 0)
		if r != "":
			names.append(r)
	return " + ".join(names)


## Adds a UnitSprite for every sim unit that has none yet (the wave's units, then
## anyone spawned mid-fight: Vael's squad, Seraphine's attendants).
func _add_sprites() -> void:
	for i in range(_sprites.size(), sim.units.size()):
		var s := UnitSprite.new()
		s.setup(sim.units[i])
		s.rotation = -_world.rotation  # Upright in a turned view.
		_units.add_child(s)
		_sprites.append(s)


## Turns the last tick's sim events into effects and sounds.
func _play_events() -> void:
	for ev: Dictionary in sim.events:
		var src: UnitSprite = _sprites[int(ev["src"])] if int(ev.get("src", -1)) >= 0 else null  # Acting unit's sprite.
		var dst: UnitSprite = _sprites[int(ev["dst"])] if int(ev.get("dst", -1)) >= 0 else null  # Target's sprite.
		match String(ev["type"]):
			"windup":  # A basic attack starts: the swing reaches contact when the blow lands.
				src.swing(_time, float(ev["ticks"]) * CombatData.DT, src.position.direction_to(dst.position), String(ev["style"]) == "melee")
			"windup_cancel":
				src.cancel_swing()
			"leap":
				src.leap(_time, float(ev["ticks"]) * CombatData.DT)
				_vfx.dash(ev["from"], ev["to"], src.unit.side)
				Sfx.play("rogue_dash")
			"melee":
				_vfx.melee(src, dst)
				Sfx.play(String(src.unit.row.get("sound", "")))
			"shot":
				src.strike(_time, src.position.direction_to(dst.position), false)
				_vfx.muzzle(src)
				Sfx.play(String(src.unit.row.get("sound", "")))
			"hit":
				dst.flash(_time)
				if not bool(ev["area"]) and not bool(ev.get("dot", false)):  # A bleed only flashes.
					var strong := bool(ev["crit"]) or int(ev.get("counter", 0)) > 0  # A telling blow.
					_vfx.hit(dst, strong)
					if strong and src != null and src.contact_at == _time:  # Its own blow, not a shot landing later.
						src.swing_stop = BattleVfxData.HIT_STOP_STRONG
			"impact":
				_vfx.impact(ev["pos"], float(ev["splash"]), src.unit.side if src != null else BattleUnit.ENEMY, bool(ev.get("rite", false)))
			"telegraph":
				_vfx.telegraph(ev, src != null and src.unit.side == BattleUnit.UNDEAD)
			"draw":
				_vfx.draw_cut(ev["from"], ev["to"])
				Sfx.play("spear_cast")
				announce.emit(_rule_name())
			"rule":
				announce.emit(String(ev["text"]))
				if _status != null:
					_status.text = String(ev["text"])
					_status.add_theme_color_override("font_color", BattleVfxData.RULE_TEXT)
			"shaft":
				_vfx.shaft(ev)
			"lob":
				_vfx.lob(ev["from"], ev["to"], float(ev["ticks"]) * CombatData.DT, String(ev["sprite"]))
			"dash":
				_vfx.dash(ev["from"], ev["to"], src.unit.side if src != null else BattleUnit.ENEMY)
				Sfx.play("rogue_dash")
			"fx":
				_vfx.fx(String(ev["id"]), ev["pos"], float(ev["size"]), float(ev.get("angle", 0.0)))
				if BattleVfxData.RULE_FX.has(String(ev["id"])) and src == null:  # The act rule itself (src -1), not a boss's crew.
					announce.emit(_rule_name())
				Sfx.play(String(BattleVfxData.FX_SOUNDS.get(String(ev["id"]), "")))
			"phase":
				_vfx.rite(src)
				if _status != null:
					_status.text = "%s  ·  phase %d" % [String(src.unit.row["name"]), int(ev["phase"])]
			"spawn":
				_vfx.rite(dst)
			"lift":  # Abduction / the Ghost Saucer: pulled up a tractor beam, out of the fight.
				dst.die(_time)
				_vfx.dash(dst.position, dst.position + Vector2(0, -BattleVfxData.LIFT_PX), BattleUnit.ENEMY if dst.unit.side == BattleUnit.UNDEAD else BattleUnit.UNDEAD)
				_vfx.fx("beam_hit", dst.position + Vector2(0, -10), BattleVfxData.LIFT_FX_D, 0.0)
			"drop":  # Back where it stood (CombatResolver.lift()).
				dst.died_at = -INF
				dst.modulate.a = 1.0
				dst.visible = true
				_vfx.fx("beam_hit", dst.position + Vector2(0, -10), BattleVfxData.LIFT_FX_D, 0.0)
			"run":  # Act XIV's Stampedes (the herd running its lane), Abduction's saucer ("one").
				_vfx.run(ev["from"], ev["to"], float(ev["ticks"]) * CombatData.DT, String(ev["sprite"]), bool(ev.get("one", false)))
			"reassemble":
				dst.died_at = -INF  # Revived after a death (Rebirth, Anubis, Dread Rally): shown again.
				dst.modulate.a = 1.0
				dst.visible = true
				_vfx.fx("undead_death", dst.position + Vector2(0, -8), BattleVfxData.DEATH_D, 0.0)
				_vfx.ward(dst)
			"heal":
				_cast_quick(src, dst)
				_vfx.heal(src, dst)
			"ward":
				_cast_quick(src, dst)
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
				if _status != null:  # Embedded (the main screen) has no status line: it banners instead.
					_status.text = String(UltimateData.ULTIMATES[id]["name"])
				announce.emit(String(UltimateData.ULTIMATES[id]["name"]))
				Sfx.play("mage_burst")
			"death":
				var killer := src != null and src != dst  # Thrown away from its killer, else onto its back.
				dst.die(_time, src.position.direction_to(dst.position) if killer else Vector2(-float(dst.unit.facing), 0.0))
				_vfx.death(dst)
				if String(dst.unit.row.get("rank", "")) in ["boss", "miniboss"]:
					_vfx.fx("boss_death", dst.position + Vector2(0, -20), BattleVfxData.BOSS_DEATH_D, 0.0)
				Sfx.play("summon_death" if dst.unit.side == BattleUnit.UNDEAD else "enemy_death")


## A priest's heal or ward on `dst` plays its attack gesture once (a mass heal sends many events a tick;
## a drain that heals its own striker, or no source at all, plays nothing).
func _cast_quick(src: UnitSprite, dst: UnitSprite) -> void:
	if src == null or src.unit.heal_amount + src.unit.ward_amount <= 0.0 or src.swing_at == _time:
		return
	src.swing(_time, BattleVfxData.QUICK_WINDUP, src.position.direction_to(dst.position), false)


## The floor: the stage's tile (its STAGES "floor") over the screen, a dark band outside the arena,
## and both grids' cells (drawn once; the layer never redraws).
func _draw_floor(ci: CanvasItem) -> void:
	var vp := get_viewport_rect().size / zoom  # Viewport size in arena px.
	if turned:
		vp = Vector2.ONE * maxf(vp.x, vp.y)  # The turned arena's screen height runs along its x.
	var view := Rect2(BoardData.ARENA_CENTRE - vp, vp * 2.0)  # Covers the visible arena wherever it is placed (px).
	var tex := SpriteBank.texture(_floor_key)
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


## Shows the marked cells `at` (Placement.marks(); {} = none).
func set_marks(at: Dictionary) -> void:
	if at != _marks:
		_marks = at
		_mark_layer.queue_redraw()


## The marked cells of both grids: a tinted cell and its ground art, upright in a turned view.
func _draw_marks(ci: CanvasItem) -> void:
	var half := Vector2.ONE * BoardData.CELL_PX * 0.5  # Half a cell (px).
	for cell: Vector2i in _marks:
		var m: Dictionary = PlacementData.MARKS[_marks[cell]]
		for side in [BattleUnit.UNDEAD, BattleUnit.ENEMY]:
			var a := 1.0 if side == BattleUnit.UNDEAD else BattleVfxData.MARK_FOE_A  # Opacity of this half.
			var p := BattleSim.cell_pos(side, cell)  # Cell centre (px).
			var rect := Rect2(p - half, half * 2.0).grow(-2.0)
			ci.draw_rect(rect, Color(m["tint"], BattleVfxData.MARK_FILL_A * a))
			ci.draw_rect(rect, Color(m["tint"], a), false, 2.0)
			var tex := SpriteBank.texture(String(m["sprite"]))
			if tex != null:
				SpriteBank.draw_flat(ci, String(m["sprite"]), p, -_world.rotation, Color(1, 1, 1, a), minf(1.0, BattleVfxData.MARK_ART_PX / float(tex.get_height())))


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
