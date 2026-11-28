## The Brood Matriarch (the Crash Site's miniboss; Necropathy BroodMatriarchKit /
## Gravewatch concord/matriarch: egg sacs dropped over the undead ring):
##   Egg Sacs — sacs land on `sacs` undead (KitMoves.picks): circles of
##              sac_r_tiles for sac_tele_s, then x sac_mult inside and `hatch`
##              x hatch_kind burst out of each, IN the undead lines.
##   Spit     — acid on her target: a circle of spit_r_tiles, x spit_mult, weaken.
## No phases. kit_args: sacs, sac_r_tiles, sac_tele_s, sac_mult, hatch,
## hatch_kind, hatch_max; spit_r_tiles, spit_tele_s, spit_mult, spit_weaken_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"sacs":
			var kind := String(a.get("hatch_kind", "concord_broodling"))  # What hatches.
			var n := 0  # Standing now.
			for o: BattleUnit in sim.units:
				if o.alive and o.side == u.side and o.kind == kind:
					n += 1
			if n >= int(a.get("hatch_max", 8)):
				return false
			var r := float(a.get("sac_r_tiles", 1.0)) * BoardData.TILE_PX  # Radius (px).
			var targets := KitMoves.picks(sim, u, int(a.get("sacs", 2)), r)  # Where they land.
			if targets.is_empty():
				return false
			var tele := float(a.get("sac_tele_s", 1.4))  # Fall time (s).
			var mult := u.damage / float(u.row["damage"])  # The wave's growth.
			windup(sim, u, tele, 1)
			for t: BattleUnit in targets:
				var at := t.pos  # Fixed landing point.
				if sim.record_events:
					sim.emit({"type": "lob", "src": u.id, "from": u.pos, "to": at, "ticks": ticks(tele), "sprite": "projectiles/corpse_boulder"})
				circle(sim, u, at, r, tele, func() -> void:
					if sim.record_events:
						sim.emit({"type": "fx", "src": u.id, "id": "spore_cloud", "pos": at, "size": r * 2.4})
					for e: BattleUnit in in_circle(sim, u, at, r):
						CombatResolver.damage(sim, u, e, u.damage * float(a.get("sac_mult", 1.2)), true)
					for i in int(a.get("hatch", 2)):
						sim.spawn(u.side, kind, at + Vector2(0.0, (float(i) - 0.5) * 16.0), mult))
			return true
		"spit":
			var t := u.target  # Aim.
			if t == null or not t.alive:
				return false
			var targets: Array[BattleUnit] = [t]
			return KitMoves.barrage(sim, u, targets, float(a.get("spit_r_tiles", 1.2)), float(a.get("spit_tele_s", 1.0)),
					float(a.get("spit_mult", 1.6)), "weaken", float(a.get("spit_weaken_s", 2.5)), "spore_cloud", "projectiles/radiant_bolt")
	return false
