## The Morning Star (Pandemonium's boss, the Inferno's finale; Necropathy /
## Gravewatch inferno/morning_star): the Angel, then the Beast.
##   Beam    — a beam of light and dark from him through his target
##             (beam_len_tiles, beam_w_px) for beam_tele_s, then x beam_mult and
##             a weaken on all it crosses.
##   Sword   — the burning sword: a cone toward his target (sword_r_tiles,
##             half-angle sword_half_deg) for sword_tele_s, then x sword_mult.
##   Portal  — (from phase 2) hell opens behind him: portal_squad steps out.
##   Beast   — phase 3: the throne-skull Beast (form_kind's look), damage x
##             form_mult, and the Slam: a slam around him (slam_*), stunning.
## kit_args: beam_len_tiles, beam_w_px, beam_tele_s, beam_mult, beam_weaken_s;
## sword_r_tiles, sword_half_deg, sword_tele_s, sword_mult; portal_squad
## ([[kind, count], ...]), portal_tele_s, portal_gap_px; form_kind, form_mult;
## slam_r_tiles, slam_tele_s, slam_mult, slam_stun_s; BossKit's own.
extends BossKit

## The shared row swap (a unit changes row mid-fight; the view follows its sprite).
const Werewolf: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	var t := u.target  # Aim.
	match id:
		"beam":
			if t == null or not t.alive:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Beam direction.
			var to := (u.pos + dir * float(a.get("beam_len_tiles", 10.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
			var from := u.pos  # Fixed start.
			var w := float(a.get("beam_w_px", 30.0))  # Width (px).
			var tele := float(a.get("beam_tele_s", 1.2))  # Wind-up (s).
			windup(sim, u, tele, 1)
			line(sim, u, from, to, w, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "draw", "src": u.id, "from": from, "to": to})
					sim.emit({"type": "fx", "src": u.id, "id": "beam_hit", "pos": from.lerp(to, 0.5), "size": w * 3.0})
				for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("beam_mult", 2.2)), true)
					CombatResolver.apply_status(sim, u, e, "weaken", float(a.get("beam_weaken_s", 3.0))))
			return true
		"sword":
			if t == null or not t.alive:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Toward his target.
			var r := float(a.get("sword_r_tiles", 2.6)) * BoardData.TILE_PX  # Cone length (px).
			var half := deg_to_rad(float(a.get("sword_half_deg", 45.0)))  # Half-angle (rad).
			var tele := float(a.get("sword_tele_s", 0.9))  # Wind-up (s).
			windup(sim, u, tele, 1)
			cone(sim, u, dir, r, half, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "vael_cleave", "pos": u.pos + dir * r * 0.5, "size": r * 1.6, "angle": dir.angle()})
				for e: BattleUnit in in_cone(sim, u, dir, r, half):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("sword_mult", 2.0)), true))
			return true
		"portal":
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "abyssal_burst", "pos": u.pos + Vector2(float(-u.facing) * 30.0, 0.0), "size": 90.0})
			return KitMoves.call_in(sim, u, a.get("portal_squad", []), float(a.get("portal_tele_s", 1.0)), float(a.get("portal_gap_px", 32.0))) > 0
		"slam":
			return KitMoves.slam(sim, u, float(a.get("slam_r_tiles", 2.6)), float(a.get("slam_tele_s", 1.1)),
					float(a.get("slam_mult", 2.2)), "stun", float(a.get("slam_stun_s", 0.8)), "golem_slam")
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 3:
		Werewolf.transform(sim, u, String(u.kit_args.get("form_kind", "morning_star_beast")), float(u.kit_args.get("form_mult", 1.3)))
