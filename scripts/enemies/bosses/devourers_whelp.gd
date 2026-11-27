## The Devourer's Whelp (the Hall of Two Truths' miniboss; Necropathy / Gravewatch
## dynasty/devour: it eats the fallen and grows stronger):
##   Devour — with fallen bodies (either side, not bosses) within devour_r_tiles,
##            it stoops to feed (devour_tele_s, a circle at its feet): up to
##            devour_max bodies are eaten (never to rise again: u.vars "reborn"
##            is set on an enemy body, so Rebirth skips it), each healing
##            devour_heal of its max HP, and it frenzies for devour_frenzy_s.
##   Lunge  — a lane through its target fills, then the snapping lunge
##            (BossKit.charge with the charge_* keys).
## No phases. kit_args: devour_r_tiles, devour_tele_s, devour_heal (0..1),
## devour_max, devour_frenzy_s; charge_* (BossKit.charge); BossKit's own.
## u.vars: "eaten" (bodies eaten this fight).
extends BossKit


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super(sim, u)
	u.vars["eaten"] = 0


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"devour":
			var r := float(a.get("devour_r_tiles", 3.0)) * BoardData.TILE_PX  # Reach (px).
			var bodies: Array[BattleUnit] = []  # Fallen bodies in reach, by id.
			for o: BattleUnit in sim.units:
				if not o.alive and o != u and o.pos.distance_to(u.pos) <= r and not bool(o.vars.get("eaten", false)) \
						and String(o.row.get("rank", "")) != "boss" and bodies.size() < int(a.get("devour_max", 4)):
					bodies.append(o)
			if bodies.is_empty():
				return false
			var tele := float(a.get("devour_tele_s", 0.8))  # Stooped (s).
			windup(sim, u, tele, 1)
			circle(sim, u, u.pos, r, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				var n := 0  # Bodies eaten now.
				for o: BattleUnit in bodies:
					if o.alive or bool(o.vars.get("eaten", false)):
						continue  # Risen meanwhile, or already eaten.
					o.vars["eaten"] = true
					o.vars["reborn"] = true
					n += 1
					if sim.record_events:
						sim.emit({"type": "fx", "src": u.id, "id": "enemy_death", "pos": o.pos, "size": o.radius * 3.0})
				u.vars["eaten"] = int(u.vars["eaten"]) + n
				CombatResolver.heal(sim, u, u, u.max_hp * float(a.get("devour_heal", 0.0)) * float(n))
				CombatResolver.apply_status(sim, u, u, "frenzy", float(a.get("devour_frenzy_s", 5.0))))
			return true
		"lunge":
			return charge(sim, u, u.target)
	return false
