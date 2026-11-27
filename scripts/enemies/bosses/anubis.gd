## Anubis, Opener of the Way (the Necropolis' boss; Necropathy / Gravewatch
## dynasty/anubis: the Procession, the Embalming, the Jackal):
##   Procession — the wrapped dead of `procession` march out beside him.
##   Embalm     — phase 2 on: he opens the way for his fallen: up to embalm_n
##                fallen non-boss enemies within embalm_r_tiles get a gold circle
##                (embalm_tele_s), then rise at embalm_hp (raise_fallen(), the
##                one raising helper; Osiris's Weighing uses it too).
##   Jackal     — phase 3: a lane through his target fills, then the jackal's
##                lunge (BossKit.charge with the charge_* keys).
## kit_args: procession ([[kind, count], ...]), procession_tele_s,
## procession_gap_px; embalm_n, embalm_r_tiles, embalm_tele_s, embalm_hp (0..1);
## charge_*; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"procession":
			KitMoves.call_in(sim, u, a.get("procession", []), float(a.get("procession_tele_s", 1.0)), float(a.get("procession_gap_px", 26.0)))
			return true
		"embalm":
			return raise_fallen(sim, u, int(a.get("embalm_n", 3)), float(a.get("embalm_r_tiles", 8.0)) * BoardData.TILE_PX,
					float(a.get("embalm_tele_s", 1.2)), float(a.get("embalm_hp", 0.5))) > 0
		"jackal":
			return charge(sim, u, u.target)
	return false


## Raises up to `n` fallen allies of `u` (not bosses / minibosses, not timed
## summons, not devoured) within `r` px, nearest first (ties by id): a circle
## on each body for `tele` s (u in its cast pose), then CombatResolver.revive()
## at `frac` of max HP if `u` still lives. Returns how many were chosen.
static func raise_fallen(sim: BattleSim, u: BattleUnit, n: int, r: float, tele: float, frac: float) -> int:
	var bodies: Array[BattleUnit] = []  # Candidates.
	for o: BattleUnit in sim.units:
		var rank := String(o.row.get("rank", "fodder"))  # Its rank.
		if not o.alive and o.side == u.side and o.expires <= 0 and rank != "boss" and rank != "miniboss" \
				and not bool(o.vars.get("eaten", false)) and float(o.row.get("speed", 1.0)) > 0.0 and o.pos.distance_to(u.pos) <= r:
			bodies.append(o)
	if bodies.is_empty():
		return 0
	bodies.sort_custom(func(x: BattleUnit, y: BattleUnit) -> bool:
		var dx := x.pos.distance_squared_to(u.pos)
		var dy := y.pos.distance_squared_to(u.pos)
		return dx < dy or (dx == dy and x.id < y.id))
	bodies = bodies.slice(0, n)
	windup(sim, u, tele, 1)
	if sim.record_events:
		sim.emit({"type": "rule", "src": u.id, "text": "%s raises the fallen" % String(u.row["name"])})
	for o: BattleUnit in bodies:
		circle(sim, u, o.pos, o.radius + 6.0, tele, func() -> void:
			if not bool(o.vars.get("eaten", false)):
				CombatResolver.revive(sim, o, frac))
	return bodies.size()
