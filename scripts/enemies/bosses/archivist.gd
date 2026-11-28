## The Archivist, Keeper of the Unwritten (the Hollow Archive's boss; Necropathy
## BossArchivist):
##   Recitation — she reads aloud and the pages fly: pages[phase] circles on the
##                usual picks (a page lobbed onto each), x page_mult and weaken.
##   Footnotes  — (cast pose 2) foot_n paler copies of her step out beside her
##                (foot_kind, at her growth), and fade after foot_life_s.
##   Erasure    — from phase 2: the open book wipes a cone before her, x
##                erase_mult and a stun on everyone written there.
## kit_args: pages ([per phase]), page_r_tiles, page_tele_s, page_mult,
## page_weaken_s; foot_n, foot_kind, foot_life_s, foot_gap_px, foot_tele_s;
## erase_r_tiles, erase_half_deg, erase_tele_s, erase_mult, erase_stun_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"recite":
			var counts: Array = a.get("pages", [3])
			var n := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Pages this phase.
			var r := float(a.get("page_r_tiles", 1.1))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, n, r * BoardData.TILE_PX), r, float(a.get("page_tele_s", 1.1)),
					float(a.get("page_mult", 1.3)), "weaken", float(a.get("page_weaken_s", 2.5)), "drowned_tendrils", "projectiles/archive_page")
		"footnotes":
			var tele := float(a.get("foot_tele_s", 0.9))  # Cast (s).
			var gap := float(a.get("foot_gap_px", 40.0))  # Spacing (px).
			var mult := u.damage / float(u.row["damage"])  # Her growth.
			windup(sim, u, tele, 2)
			for i in int(a.get("foot_n", 2)):
				var at := u.pos + Vector2(float(-u.facing) * gap * 0.3, gap * (1.0 if i % 2 == 0 else -1.0) * float(i / 2 + 1))  # Beside her.
				circle(sim, u, at, 16.0, tele, func() -> void:
					sim.spawn(u.side, String(a.get("foot_kind", "archivist_copy")), at, mult, float(a.get("foot_life_s", 8.0))))
			return true
		"erasure":
			var t := u.target  # Toward her target.
			if t == null or not t.alive:
				return false
			var r := float(a.get("erase_r_tiles", 2.4)) * BoardData.TILE_PX  # Reach (px).
			var half := deg_to_rad(float(a.get("erase_half_deg", 50.0)))  # Half-angle (rad).
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Aim.
			var tele := float(a.get("erase_tele_s", 1.0))  # Wind-up (s).
			windup(sim, u, tele, 1)
			cone(sim, u, dir, r, half, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "shadow_blast", "pos": u.pos + dir * r * 0.5, "size": r * 1.6})
				for e: BattleUnit in in_cone(sim, u, dir, r, half):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("erase_mult", 1.8)), true)
					CombatResolver.apply_status(sim, u, e, "stun", float(a.get("erase_stun_s", 1.0))))
			return true
	return false
