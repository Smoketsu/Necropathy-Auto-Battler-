## Odin the All-Father (Vigrid's boss; Necropathy OdinData / Gravewatch
## norse/odin: the Wolf, the All-Father, Ragnarok). Fenrir (kind wolf_kind, its
## own kit fenrir.gd: the swallowed undead) comes into the fight at his side.
##   Gungnir  — the spear raised: a lane through his target to the arena's edge
##              fills, then Gungnir flies: damage on every undead in the lane.
##   Ravens   — Huginn and Muninn's kin: the ravens of `ravens` come to him.
##   Ragnarok — phase 3: fire [per phase] falls on the densest knot, his target
##              and the deepest: circles, then the blasts.
##   Phase 2  — the chain breaks: every Fenrir standing is in a frenzy for
##              unchain_frenzy_s (faster steps and bites).
## kit_args: wolf_kind, wolf_gap_px; spear_len_tiles, spear_w_px, spear_tele_s,
## spear_mult; ravens ([[kind, count], ...]), raven_tele_s, raven_gap_px;
## unchain_frenzy_s; fire ([per phase]), fire_r_tiles, fire_tele_s, fire_mult;
## cast_pose_s; BossKit's own.
extends BossKit


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super(sim, u)
	var a := u.kit_args  # His numbers.
	var mult := u.damage / float(u.row["damage"])  # The wave's growth.
	sim.spawn(u.side, String(a.get("wolf_kind", "fenrir")), u.pos + Vector2(0.0, float(a.get("wolf_gap_px", 50.0))), mult)


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"gungnir":
			var t := u.target  # Through it.
			if t == null or not t.alive:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Throw direction.
			var from := u.pos  # Lane start.
			var to := (from + dir * float(a.get("spear_len_tiles", 10.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # Lane end.
			var w := float(a.get("spear_w_px", 22.0))  # Width (px).
			var tele := float(a.get("spear_tele_s", 1.0))  # Wind-up (s).
			windup(sim, u, tele, 1)
			line(sim, u, from, to, w, tele, func() -> void:
				pose(sim, u, 3, float(a.get("cast_pose_s", 0.6)))
				if sim.record_events:
					sim.emit({"type": "dash", "src": u.id, "from": from, "to": to})
					sim.emit({"type": "fx", "src": u.id, "id": "bolt_impact", "pos": to, "size": w * 3.0})
				for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("spear_mult", 1.0)), true))
			return true
		"ravens":
			KitMoves.call_in(sim, u, a.get("ravens", []), float(a.get("raven_tele_s", 0.8)), float(a.get("raven_gap_px", 24.0)))
			return true
		"ragnarok":
			var counts: Array = a.get("fire", [3])
			var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Fires this phase.
			var r := float(a.get("fire_r_tiles", 1.5)) * BoardData.TILE_PX  # Radius (px).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, n, r), float(a.get("fire_r_tiles", 1.5)), float(a.get("fire_tele_s", 1.4)),
					float(a.get("fire_mult", 1.0)), "", 0.0, "corpse_explosion", "")
	return false


## Phase 2: Fenrir's chain breaks; phase 3: Ragnarok (the banner).
func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	var a := u.kit_args  # His numbers.
	if phase == 2:
		for o: BattleUnit in sim.units:
			if o.alive and o.side == u.side and o.kind == String(a.get("wolf_kind", "fenrir")):
				CombatResolver.apply_status(sim, u, o, "frenzy", float(a.get("unchain_frenzy_s", 30.0)))
		if sim.record_events:
			sim.emit({"type": "rule", "src": u.id, "text": "Fenrir breaks his chain"})
	elif phase == 3 and sim.record_events:
		sim.emit({"type": "rule", "src": u.id, "text": "Ragnarok"})
