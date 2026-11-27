## Old Gravejaw, the Tyrant King (the Last Day's boss, the act finale;
## Necropathy BossGravejaw / Gravewatch primeval/gravejaw):
##   The Bite   — his jaws close on his target in reach (never a boss): x
##                bite_mult, and it is SWALLOWED, out of the fight for
##                swallow_s (CombatResolver.lift(): it comes back where it
##                stood; never a side's last unit).
##   The Roar   — a circle of roar_r_tiles round him for roar_tele_s: every foe
##                inside is stunned roar_stun_s, and `call` comes running.
##   Fire from the Sky — (from phase 2) meteors fall on meteors[phase] undead
##                (KitMoves.barrage): x meteor_mult and a stun.
##   The Last Day — phase 3: he rampages: damage x rampage_mult.
## kit_args: bite_tele_s, bite_mult, swallow_s; roar_r_tiles, roar_tele_s,
## roar_stun_s, call, call_gap_px; meteors ([per phase]), meteor_r_tiles,
## meteor_tele_s, meteor_mult, meteor_stun_s; rampage_mult; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"bite":
			var t := u.target  # His prey.
			if t == null or not t.alive or not UnitAI.in_reach(u, t) or String(t.row.get("rank", "")) in ["boss", "miniboss"]:
				return false
			var tele := float(a.get("bite_tele_s", 0.8))  # Jaws open (s).
			windup(sim, u, tele, 1)
			circle(sim, u, t.pos, t.radius + 8.0, tele, func() -> void:
				if not t.alive:
					return
				pose(sim, u, 3, 0.6)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "vael_cleave", "pos": t.pos, "size": t.radius * 4.5})
				CombatResolver.damage(sim, u, t, u.damage * float(a.get("bite_mult", 2.0)))
				CombatResolver.lift(sim, u, t, float(a.get("swallow_s", 3.0))))
			return true
		"roar":
			var r := float(a.get("roar_r_tiles", 2.6)) * BoardData.TILE_PX  # Radius (px).
			var at := u.pos  # Fixed point.
			var tele := float(a.get("roar_tele_s", 1.2))  # Breath drawn (s).
			windup(sim, u, tele, 1)
			circle(sim, u, at, r, tele, func() -> void:
				pose(sim, u, 3, 0.8)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "abyssal_burst", "pos": at, "size": r * 2.0})
					sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
				for e: BattleUnit in in_circle(sim, u, at, r):
					CombatResolver.apply_status(sim, u, e, "stun", float(a.get("roar_stun_s", 1.2)))
				KitMoves.call_in(sim, u, a.get("call", []), 0.6, float(a.get("call_gap_px", 22.0))))
			return true
		"meteors":
			var counts: Array = a.get("meteors", [2])
			var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Meteors this phase.
			var r := float(a.get("meteor_r_tiles", 1.4))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, n, r * BoardData.TILE_PX), r, float(a.get("meteor_tele_s", 1.5)),
					float(a.get("meteor_mult", 1.8)), "stun", float(a.get("meteor_stun_s", 0.6)), "empire_blast", "projectiles/mortar_shell")
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 3:
		u.damage *= float(u.kit_args.get("rampage_mult", 1.3))
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "empire_blast", "pos": u.pos, "size": u.radius * 5.0})
