## The Motherboard (the Assembly Halls' boss; Necropathy BossMotherboard):
##   Grab and Hurl — a crane claw seizes its target in reach (never a boss):
##                   x grab_mult; then it hurls the body onto the densest undead
##                   knot: it lands there and everyone in hurl_r_tiles takes x
##                   hurl_mult and a stun (the thrown one too).
##   Stamps        — stamp_n telegraphed circles on the usual picks, x stamp_mult, a stun.
##   Turrets       — from phase 2: it builds turret_squad beside itself
##                   (KitMoves.call_in()); never more than turret_max standing.
##   Overclock     — phase 3: phase_cooldown (kit_args) runs it hot.
## kit_args: grab_tele_s, grab_mult, hurl_r_tiles, hurl_mult, hurl_stun_s;
## stamp_n, stamp_r_tiles, stamp_tele_s, stamp_mult, stamp_stun_s;
## turret_squad, turret_max, turret_tele_s, turret_gap_px; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"grab":
			var t := u.target  # The one it seizes.
			if t == null or not t.alive or not UnitAI.in_reach(u, t) or String(t.row.get("rank", "")) in ["boss", "miniboss"]:
				return false
			var tele := float(a.get("grab_tele_s", 0.8))  # Reach (s).
			var r := float(a.get("hurl_r_tiles", 1.3)) * BoardData.TILE_PX  # Landing radius (px).
			windup(sim, u, tele, 1)
			circle(sim, u, t.pos, t.radius + 6.0, tele, func() -> void:
				if not t.alive:
					return
				pose(sim, u, 3, 0.5)
				CombatResolver.damage(sim, u, t, u.damage * float(a.get("grab_mult", 1.6)))
				var k := densest(sim, u, r)  # Where it lands.
				if not t.alive or k == null:
					return
				var from := t.pos  # Seized here.
				var at := k.pos  # Thrown there.
				t.pos = at
				if sim.record_events:
					sim.emit({"type": "dash", "src": u.id, "from": from, "to": at})
				circle(sim, u, at, r, 0.3, func() -> void:
					if sim.record_events:
						sim.emit({"type": "fx", "src": u.id, "id": "golem_slam", "pos": at, "size": r * 2.2})
						sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
					for e: BattleUnit in in_circle(sim, u, at, r):
						CombatResolver.damage(sim, u, e, u.damage * float(a.get("hurl_mult", 1.4)), true)
						CombatResolver.apply_status(sim, u, e, "stun", float(a.get("hurl_stun_s", 1.2)))))
			return true
		"stamps":
			var r := float(a.get("stamp_r_tiles", 1.4))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(a.get("stamp_n", 2)), r * BoardData.TILE_PX), r,
					float(a.get("stamp_tele_s", 1.5)), float(a.get("stamp_mult", 1.5)), "stun", float(a.get("stamp_stun_s", 1.0)), "golem_slam", "")
		"turrets":
			var squad: Array = a.get("turret_squad", [])
			var kind := String((squad[0] as Array)[0]) if not squad.is_empty() else ""  # The built kind.
			var n := 0  # Standing turrets.
			for o: BattleUnit in sim.units:
				if o.alive and o.side == u.side and o.kind == kind:
					n += 1
			if n >= int(a.get("turret_max", 3)):
				return false
			return KitMoves.call_in(sim, u, squad, float(a.get("turret_tele_s", 1.0)), float(a.get("turret_gap_px", 40.0))) > 0
	return false
