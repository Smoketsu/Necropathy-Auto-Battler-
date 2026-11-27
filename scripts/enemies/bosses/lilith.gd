## Lilith, Queen of the Night (the Palace of Silk and Ash's boss; Necropathy /
## Gravewatch inferno/lilith):
##   Charm Wave   — a wave of allure on the densest undead knot: a circle of
##                  wave_r_tiles for wave_tele_s, then up to wave_max undead inside
##                  are charmed for wave_charm_s (CombatResolver.charm()).
##   Kiss of Ruin — her target is struck x kiss_mult and weakened for kiss_weaken_s.
##   Brood        — (from phase 2) imps from her wings: brood x brood_kind beside her.
##   True Form    — phase 3: her demon form (form_kind's look), damage x form_mult.
## kit_args: wave_r_tiles, wave_tele_s, wave_charm_s, wave_max; kiss_tele_s,
## kiss_mult, kiss_weaken_s; brood, brood_kind, brood_tele_s, brood_gap_px;
## form_kind, form_mult; BossKit's own.
extends BossKit

## The shared row swap (a unit changes row mid-fight; the view follows its sprite).
const Werewolf: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"charm_wave":
			var r := float(a.get("wave_r_tiles", 1.8)) * BoardData.TILE_PX  # Radius (px).
			var t := densest(sim, u, r)  # Aim.
			if t == null:
				return false
			var at := t.pos  # Fixed point.
			var tele := float(a.get("wave_tele_s", 1.3))  # Wind-up (s).
			windup(sim, u, tele, 1)
			circle(sim, u, at, r, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "shadow_blast", "pos": at, "size": r * 2.2})
				var left := int(a.get("wave_max", 2))  # Charms left.
				for e: BattleUnit in in_circle(sim, u, at, r):
					if left > 0 and CombatResolver.charm(sim, u, e, float(a.get("wave_charm_s", 3.0))):
						left -= 1)
			return true
		"kiss":
			var t := u.target  # Aim.
			if t == null or not t.alive:
				return false
			var tele := float(a.get("kiss_tele_s", 0.7))  # Wind-up (s).
			windup(sim, u, tele, 1)
			line(sim, u, u.pos, t.pos, 8.0, tele, func() -> void:
				if not t.alive:
					return
				pose(sim, u, 3, 0.4)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "shadow_blast", "pos": t.pos, "size": t.radius * 4.0})
				CombatResolver.damage(sim, u, t, u.damage * float(a.get("kiss_mult", 2.0)))
				CombatResolver.apply_status(sim, u, t, "weaken", float(a.get("kiss_weaken_s", 4.0))))
			return true
		"brood":
			return KitMoves.call_in(sim, u, [[String(a.get("brood_kind", "hell_imp")), int(a.get("brood", 3))]],
					float(a.get("brood_tele_s", 0.9)), float(a.get("brood_gap_px", 26.0))) > 0
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 3:
		Werewolf.transform(sim, u, String(u.kit_args.get("form_kind", "lilith_demon")), float(u.kit_args.get("form_mult", 1.3)))
