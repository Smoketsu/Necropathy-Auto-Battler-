## Zeus, King of the Gods (Mount Olympus's boss; Necropathy BossZeus / Gravewatch
## pantheon/zeus):
##   Storm        — lightning on storm[phase] foes (the densest knot, his target,
##                  the deepest...): circles of storm_r_tiles for storm_tele_s,
##                  then x storm_mult and a stun.
##   Thunderbolt  — a long line from him through his target (bolt_len_tiles,
##                  bolt_w_px) for bolt_tele_s, then x bolt_mult on all it crosses.
##   True Form    — phase 3: the colossus (form_kind's look), damage x form_mult,
##                  and the Stomp: a slam around him (stomp_*), stunning.
## kit_args: storm ([per phase]), storm_r_tiles, storm_tele_s, storm_mult,
## storm_stun_s; bolt_len_tiles, bolt_w_px, bolt_tele_s, bolt_mult; form_kind,
## form_mult; stomp_r_tiles, stomp_tele_s, stomp_mult, stomp_stun_s; BossKit's own.
extends BossKit

## The shared row swap (a unit changes row mid-fight; the view follows its sprite).
const Werewolf: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"storm":
			var counts: Array = a.get("storm", [2])
			var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Bolts this phase.
			var r := float(a.get("storm_r_tiles", 1.3))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, n, r * BoardData.TILE_PX), r, float(a.get("storm_tele_s", 1.4)),
					float(a.get("storm_mult", 1.8)), "stun", float(a.get("storm_stun_s", 0.6)), "beam_hit", "")
		"bolt":
			var t := u.target  # Aim.
			if t == null or not t.alive:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Bolt direction.
			var to := (u.pos + dir * float(a.get("bolt_len_tiles", 10.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
			var from := u.pos  # Fixed start.
			var w := float(a.get("bolt_w_px", 26.0))  # Width (px).
			var tele := float(a.get("bolt_tele_s", 1.1))  # Wind-up (s).
			windup(sim, u, tele, 1)
			line(sim, u, from, to, w, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "draw", "src": u.id, "from": from, "to": to})
					sim.emit({"type": "fx", "src": u.id, "id": "beam_hit", "pos": from.lerp(to, 0.5), "size": w * 3.0})
				for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("bolt_mult", 2.2)), true))
			return true
		"stomp":
			return KitMoves.slam(sim, u, float(a.get("stomp_r_tiles", 2.4)), float(a.get("stomp_tele_s", 1.1)),
					float(a.get("stomp_mult", 2.0)), "stun", float(a.get("stomp_stun_s", 0.8)), "golem_slam")
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 3:
		Werewolf.transform(sim, u, String(u.kit_args.get("form_kind", "zeus_colossus")), float(u.kit_args.get("form_mult", 1.25)))
