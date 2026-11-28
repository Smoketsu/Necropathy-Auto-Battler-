## The Harvester (the Ark of the Concord's boss, the act finale; Necropathy
## BossHarvester / Gravewatch concord/harvester):
##   Council — the Concord's powers in turn: Swarm (`swarm` x swarm_kind beside
##             it, KitMoves.call_in) and Beams (beams lines toward
##             KitMoves.picks, beam_len_tiles long, beam_w_px wide, telegraphed
##             beam_tele_s, then x beam_mult and weakened beam_weaken_s).
##   Reaping — phase 2: it raises `emitters` x emitter_kind between itself and
##             the undead (each lifts undead out of the fight, concord/emitter);
##             while any stands it takes only reaping_mult of every hit.
##   Gardener — phase 3: its true form (form_kind's look), damage x form_mult.
## kit_args: swarm, swarm_kind, swarm_tele_s, swarm_gap_px; beams,
## beam_len_tiles, beam_w_px, beam_tele_s, beam_mult, beam_weaken_s; emitters,
## emitter_kind, emitter_gap_px, emitter_ahead_px, emitter_tele_s,
## reaping_mult; form_kind, form_mult; BossKit's own.
extends BossKit

## The shared row swap (a unit changes row mid-fight; the view follows its sprite).
const Werewolf: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"swarm":
			return KitMoves.call_in(sim, u, [[String(a.get("swarm_kind", "concord_broodling")), int(a.get("swarm", 4))]],
					float(a.get("swarm_tele_s", 1.0)), float(a.get("swarm_gap_px", 24.0))) > 0
		"beams":
			var targets := KitMoves.picks(sim, u, int(a.get("beams", 3)), BoardData.TILE_PX * 1.5)  # Who the beams seek.
			if targets.is_empty():
				return false
			var tele := float(a.get("beam_tele_s", 1.2))  # Wind-up (s).
			var w := float(a.get("beam_w_px", 24.0))  # Width (px).
			windup(sim, u, tele, 1)
			for t: BattleUnit in targets:
				var from := u.pos  # Fixed start.
				var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Aim.
				var to := (from + dir * float(a.get("beam_len_tiles", 10.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
				line(sim, u, from, to, w, tele, func() -> void:
					pose(sim, u, 3, 0.5)
					if sim.record_events:
						sim.emit({"type": "dash", "src": u.id, "from": from, "to": to})
						sim.emit({"type": "fx", "src": u.id, "id": "beam_hit", "pos": to, "size": 48.0})
					for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
						CombatResolver.damage(sim, u, e, u.damage * float(a.get("beam_mult", 1.6)), true)
						CombatResolver.apply_status(sim, u, e, "weaken", float(a.get("beam_weaken_s", 2.0))))
			return true
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	var a := u.kit_args  # Its numbers.
	if phase == 2:  # The Reaping: emitters between it and the undead.
		var n := int(a.get("emitters", 2))
		var squad: Array = []  # Spawn points, spread along the front ahead of it.
		var ahead := Vector2(float(u.facing) * float(a.get("emitter_ahead_px", 60.0)), 0.0)  # Toward the undead.
		for i in n:
			var off := (float(i) - float(n - 1) * 0.5) * float(a.get("emitter_gap_px", 90.0))  # Along the front (px).
			squad.append(u.pos + ahead + Vector2(0.0, off))
		var mult := u.damage / float(u.row["damage"])  # The wave's growth.
		for p: Vector2 in squad:
			circle(sim, u, p, 14.0, float(a.get("emitter_tele_s", 1.0)), func() -> void:
				sim.spawn(u.side, String(a.get("emitter_kind", "concord_reap_emitter")), p, mult))
		if sim.record_events:
			sim.emit({"type": "rule", "src": u.id, "text": "The Reaping"})
	elif phase == 3:
		Werewolf.transform(sim, u, String(a.get("form_kind", "harvester_true")), float(a.get("form_mult", 1.3)))


func incoming(sim: BattleSim, u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	var kind := String(u.kit_args.get("emitter_kind", "concord_reap_emitter"))  # Its pylons.
	for o: BattleUnit in sim.units:
		if o.alive and o.side == u.side and o.kind == kind:
			return amount * float(u.kit_args.get("reaping_mult", 0.25))
	return amount
