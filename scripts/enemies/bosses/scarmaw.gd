## Scarmaw, the Great Raptor (the Fern Basin's boss; Necropathy BossScarmaw /
## Gravewatch primeval/scarmaw):
##   The Hunt  — she calls her pack: `hunt` ([[kind, count], ...]) beside her.
##   Pack Leap — she springs onto the undead deepest in their lines (Vrask'Tal's
##               leap()): a circle of leap_r_tiles, x leap_mult and a stun.
##   Ambush    — (from phase 2) she melts into the ferns and bursts out behind
##               the undead deepest in their lines (behind_px past it), raking
##               it for x ambush_mult and a bleed.
##   Blood Up  — phase 3: she rages ("frenzy" for the rest of the fight) and her
##               alpha-guard (guard_kind) joins her.
## kit_args: hunt, hunt_tele_s, hunt_gap_px; leap_r_tiles, leap_tele_s,
## leap_mult, leap_stun_s; ambush_tele_s, behind_px, ambush_mult, bleed_mult,
## bleed_s; guard_kind, blood_s; BossKit's own.
extends BossKit

## Vrask'Tal's leap (shared).
const VraskTal: GDScript = preload("res://scripts/enemies/bosses/vrask_tal.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"hunt":
			return KitMoves.call_in(sim, u, a.get("hunt", []), float(a.get("hunt_tele_s", 1.0)), float(a.get("hunt_gap_px", 26.0))) > 0
		"leap":
			return VraskTal.leap(sim, u, deepest(sim, u), float(a.get("leap_r_tiles", 1.4)), float(a.get("leap_tele_s", 0.9)),
					float(a.get("leap_mult", 1.8)), float(a.get("leap_stun_s", 0.6)))
		"ambush":
			var t := deepest(sim, u)  # Her prey.
			if t == null:
				return false
			var tele := float(a.get("ambush_tele_s", 1.0))  # In the ferns (s).
			windup(sim, u, tele, 1)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "shadow_blast", "pos": u.pos, "size": u.radius * 3.0})
			circle(sim, u, t.pos, t.radius + 8.0, tele, func() -> void:
				if not t.alive:
					return
				var away := 1.0 if t.pos.x < BoardData.ARENA_CENTRE.x else -1.0  # Toward its own back edge.
				var from := u.pos  # Where she vanished.
				u.pos = (t.pos + Vector2(-away * float(a.get("behind_px", 24.0)), 0.0)).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
				u.prev_pos = u.pos
				UnitAI.force_target(u, t)
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "dash", "src": u.id, "from": from, "to": u.pos})
					sim.emit({"type": "melee", "src": u.id, "dst": t.id})
				CombatResolver.damage(sim, u, t, u.damage * float(a.get("ambush_mult", 2.0)))
				CombatResolver.bleed(sim, u, t, u.damage * float(a.get("bleed_mult", 0.4)), float(a.get("bleed_s", 3.0))))
			return true
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase != 3:
		return
	var a := u.kit_args  # Her numbers.
	CombatResolver.apply_status(sim, u, u, "frenzy", float(a.get("blood_s", 60.0)))
	KitMoves.call_in(sim, u, [[String(a.get("guard_kind", "prim_scarmaw_guard")), 1]], 0.8, 30.0)
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "abyssal_burst", "pos": u.pos, "size": u.radius * 5.0})
