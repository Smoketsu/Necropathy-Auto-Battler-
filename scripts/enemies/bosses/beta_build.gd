## The Beta Build (the Assembly Halls' miniboss; Necropathy BetaBuildKit):
##   Rivets — after a short wind-up it fires rivets_n rivets, one at each of the
##            usual picks (BattleSim.fire(): shots, so Line of Fire stops them on
##            the first undead in their line), x rivets_mult each.
##   Swipe  — its unfinished arm sweeps a cone before it, x swipe_mult.
## kit_args: rivets_n, rivets_tele_s, rivets_mult; swipe_r_tiles,
## swipe_half_deg, swipe_tele_s, swipe_mult; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"rivets":
			return burst(sim, u, int(a.get("rivets_n", 5)), float(a.get("rivets_tele_s", 0.7)), u.damage * float(a.get("rivets_mult", 1.0)))
		"swipe":
			return swing(sim, u, float(a.get("swipe_r_tiles", 2.4)), float(a.get("swipe_half_deg", 60.0)),
					float(a.get("swipe_tele_s", 0.8)), float(a.get("swipe_mult", 2.0)), 0.0, "vael_cleave")
	return false


## A burst of `n` shots of `dmg` from `u` at the usual picks, after a `tele` s
## wind-up (the aims fixed when it begins; a pick that died meanwhile is skipped).
## Shared by the Act XII kits (the Beta Build's rivets, Deus Ex Machina's chaingun).
static func burst(sim: BattleSim, u: BattleUnit, n: int, tele: float, dmg: float) -> bool:
	var picks := KitMoves.picks(sim, u, n, 40.0)  # Who it fires at.
	if picks.is_empty():
		return false
	windup(sim, u, tele, 1)
	for t: BattleUnit in picks:
		if sim.record_events:
			sim.emit({"type": "telegraph", "src": u.id, "shape": "line", "pos": u.pos, "to": t.pos, "r": 2.0, "ticks": ticks(tele)})
	sim.later(tele, func() -> void:
		if not u.alive:
			return
		pose(sim, u, 3, 0.4)
		for t: BattleUnit in picks:
			if t.alive and t.side != u.side:
				sim.fire(u, t, dmg, 0.0))
	return true


## A cone before `u` toward its target (radius `r_tiles`, half-angle `half_deg`,
## wind-up `tele` s): x`mult` damage and a stun of `stun_s` s (0 = none) on every
## foe inside; strip `fx`. False without a target. Shared by the Act XII kits.
static func swing(sim: BattleSim, u: BattleUnit, r_tiles: float, half_deg: float, tele: float, mult: float, stun_s: float, fx: String) -> bool:
	var t := u.target  # Toward its target.
	if t == null or not t.alive:
		return false
	var r := r_tiles * BoardData.TILE_PX  # Reach (px).
	var half := deg_to_rad(half_deg)  # Half-angle (rad).
	var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Aim.
	windup(sim, u, tele, 1)
	cone(sim, u, dir, r, half, tele, func() -> void:
		pose(sim, u, 3, 0.5)
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": fx, "pos": u.pos + dir * r * 0.5, "size": r * 1.6, "angle": dir.angle()})
		for e: BattleUnit in in_cone(sim, u, dir, r, half):
			CombatResolver.damage(sim, u, e, u.damage * mult, true)
			if stun_s > 0.0:
				CombatResolver.apply_status(sim, u, e, "stun", stun_s))
	return true
