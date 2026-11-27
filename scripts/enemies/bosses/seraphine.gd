## Grand Inquisitor Seraphine (the Sanctum of Judgment's boss; Necropathy
## boss_seraphine.gd), a caster who fights from range:
##   Divine Judgment — gold circles under several undead (the lowest HP first),
##                     then pillars of light: 3 / 4 / 5 by phase.
##   Blink           — (phase 2+) she vanishes and reappears blink_tiles from her
##                     target, out of the front line's reach.
##   Judgment Nova   — (phase 3) a wide circle around herself, then a nova.
## Entering phase 2 she calls her High Confessor attendants, who heal her.
## kit_args: judgment_count ([per phase]), judgment_r_tiles, judgment_tele_s,
## judgment_mult; blink_tiles; nova_r_tiles, nova_tele_s, nova_mult; attendants,
## attendant_kind, attendant_gap_px; cast_pose_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"divine_judgment":
			var counts: Array = a.get("judgment_count", [3])  # Pillars per phase.
			var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Pillars now.
			var foes: Array[BattleUnit] = []  # Undead, weakest first.
			for e: BattleUnit in sim.units:
				if e.alive and e.side != u.side:
					foes.append(e)
			if foes.is_empty():
				return false
			foes.sort_custom(func(x: BattleUnit, y: BattleUnit) -> bool: return x.hp < y.hp or (x.hp == y.hp and x.id < y.id))
			var r := float(a.get("judgment_r_tiles", 1.2)) * BoardData.TILE_PX  # Pillar radius (px).
			var tele := float(a.get("judgment_tele_s", 1.4))  # Wind-up (s).
			windup(sim, u, tele, 1)
			for i in mini(n, foes.size()):
				var at := foes[i].pos  # Fixed pillar point.
				circle(sim, u, at, r, tele, func() -> void:
					if sim.record_events:
						sim.emit({"type": "fx", "src": u.id, "id": "holy_impact", "pos": at, "size": r * 2.4})
						sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
					for e: BattleUnit in in_circle(sim, u, at, r):
						CombatResolver.damage(sim, u, e, u.damage * float(a.get("judgment_mult", 1.0)), true))
			return true
		"blink":
			var t := u.target  # She reappears facing it.
			if t == null or not t.alive:
				return false
			var away := Vector2(1.0 if u.side == BattleUnit.ENEMY else -1.0, 0.0)  # Toward her own lines.
			var to := (t.pos + away * float(a.get("blink_tiles", 3.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "volley_flash", "pos": u.pos, "size": 60.0})
				sim.emit({"type": "fx", "src": u.id, "id": "volley_flash", "pos": to, "size": 60.0})
			u.pos = to
			pose(sim, u, 1, float(a.get("cast_pose_s", 0.6)))
			return true
		"judgment_nova":
			var r := float(a.get("nova_r_tiles", 3.0)) * BoardData.TILE_PX  # Nova radius (px).
			if in_circle(sim, u, u.pos, r).is_empty():
				return false
			var tele := float(a.get("nova_tele_s", 1.6))  # Wind-up (s).
			windup(sim, u, tele, 1)
			circle(sim, u, u.pos, r, tele, func() -> void:
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "holy_impact", "pos": u.pos, "size": r * 2.0})
					sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
				for e: BattleUnit in in_circle(sim, u, u.pos, r):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("nova_mult", 1.0)), true))
			return true
	return false


## Phase 2: her attendants arrive.
func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase != 2:
		return
	var a := u.kit_args  # Its numbers.
	var gap := float(a.get("attendant_gap_px", 34.0))  # Distance from her (px).
	var mult := u.damage / float(u.row["damage"])  # The wave's growth.
	for i in int(a.get("attendants", 0)):
		var at := u.pos + Vector2(gap * 0.6, gap * (1.0 if i % 2 == 0 else -1.0) * float(i / 2 + 1))  # Arrival point.
		circle(sim, u, at, 12.0, 0.8, func() -> void:
			sim.spawn(u.side, String(a.get("attendant_kind", "high_confessor")), at, mult))
	pose(sim, u, 1, float(a.get("cast_pose_s", 0.6)))
	var casts: Dictionary = u.vars["casts"]
	casts["attendants"] = int(casts.get("attendants", 0)) + 1
