## Moloch, the Furnace King (the Burning Gate's boss; Necropathy / Gravewatch
## inferno/moloch):
##   Swallow    — he seizes his target in reach (never a boss): x swallow_mult;
##                if it lives it comes back burning and HIS, charmed for
##                swallow_charm_s (CombatResolver.charm()).
##   Fire Waves — a row of fire_waves circles toward the densest undead knot
##                (Hades' row_of_circles()), then x wave_mult.
##   Cracks     — (from phase 2) the ground cracks under cracks[phase] foes:
##                circles of crack_r_tiles, x crack_mult and a stun.
##   Furnace    — phase 3: his belly roars: damage x furnace_mult.
## kit_args: swallow_tele_s, swallow_mult, swallow_charm_s; fire_waves,
## wave_gap_px, wave_r_tiles, wave_tele_s, wave_mult; cracks
## ([per phase]), crack_r_tiles, crack_tele_s, crack_mult, crack_stun_s;
## furnace_mult; BossKit's own.
extends BossKit

## Hades' row of telegraphed circles (shared).
const Hades: GDScript = preload("res://scripts/enemies/bosses/hades.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"swallow":
			var t := u.target  # The one he seizes.
			if t == null or not t.alive or not UnitAI.in_reach(u, t) or String(t.row.get("rank", "")) in ["boss", "miniboss"]:
				return false
			var tele := float(a.get("swallow_tele_s", 0.7))  # Reach (s).
			windup(sim, u, tele, 1)
			circle(sim, u, t.pos, t.radius + 6.0, tele, func() -> void:
				if not t.alive:
					return
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "empire_blast", "pos": t.pos, "size": t.radius * 4.0})
				CombatResolver.damage(sim, u, t, u.damage * float(a.get("swallow_mult", 2.0)))
				CombatResolver.charm(sim, u, t, float(a.get("swallow_charm_s", 4.0))))
			return true
		"fire_waves":
			var t := densest(sim, u, float(a.get("wave_r_tiles", 1.2)) * BoardData.TILE_PX)  # Aim.
			if t == null:
				return false
			var r := float(a.get("wave_r_tiles", 1.2)) * BoardData.TILE_PX  # Radius (px).
			var dmg := u.damage * float(a.get("wave_mult", 1.6))  # Each circle.
			Hades.row_of_circles(sim, u, t.pos, int(a.get("fire_waves", 3)), float(a.get("wave_gap_px", 44.0)), r,
					float(a.get("wave_tele_s", 1.3)), dmg, "", 0.0, "corpse_explosion")
			return true
		"cracks":
			var counts: Array = a.get("cracks", [2])
			var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Cracks this phase.
			var r := float(a.get("crack_r_tiles", 1.3))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, n, r * BoardData.TILE_PX), r, float(a.get("crack_tele_s", 1.5)),
					float(a.get("crack_mult", 1.8)), "stun", float(a.get("crack_stun_s", 0.8)), "golem_slam", "")
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 3:
		u.damage *= float(u.kit_args.get("furnace_mult", 1.3))
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "empire_blast", "pos": u.pos, "size": u.radius * 5.0})
