## Cerberus, Hound of the Gates (the Asphodel Underworld's miniboss; Necropathy /
## Gravewatch pantheon/cerberus, "three heads, three attacks"):
##   Breath      — the three heads breathe fire: a cone toward his target
##                 (breath_r_tiles, half-angle breath_half_deg) for breath_tele_s,
##                 then x breath_mult and a burn (bleed) on everyone inside.
##   Three Bites — every basic blow also bites up to `bites` - 1 other foes in
##                 his reach for bite_mult of his damage.
## No phases. kit_args: breath_r_tiles, breath_half_deg, breath_tele_s,
## breath_mult, burn_mult (x damage per s), burn_s; bites, bite_mult; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	if id != "breath" or u.target == null or not u.target.alive:
		return false
	var dir := (u.target.pos - u.pos).normalized() if u.target.pos != u.pos else Vector2(float(u.facing), 0.0)  # Toward his target.
	var r := float(a.get("breath_r_tiles", 3.0)) * BoardData.TILE_PX  # Cone length (px).
	var half := deg_to_rad(float(a.get("breath_half_deg", 30.0)))  # Half-angle (rad).
	var tele := float(a.get("breath_tele_s", 1.0))  # Wind-up (s).
	windup(sim, u, tele, 1)
	cone(sim, u, dir, r, half, tele, func() -> void:
		pose(sim, u, 3, 0.5)
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "empire_blast", "pos": u.pos + dir * r * 0.6, "size": r})
		for e: BattleUnit in in_cone(sim, u, dir, r, half):
			CombatResolver.damage(sim, u, e, u.damage * float(a.get("breath_mult", 1.6)), true)
			CombatResolver.bleed(sim, u, e, u.damage * float(a.get("burn_mult", 0.3)), float(a.get("burn_s", 3.0))))
	return true


## Three Bites: the strike pose, then the other heads bite foes in reach.
func on_attack(sim: BattleSim, u: BattleUnit, t: BattleUnit) -> void:
	super(sim, u, t)
	var left := int(u.kit_args.get("bites", 3)) - 1  # Extra bites.
	for e: BattleUnit in sim.foes_near(u.side, u.pos, u.radius + u.reach + CombatData.BODY_QUERY_PX):
		if left <= 0:
			break
		if e != t and UnitAI.in_reach(u, e):
			if sim.record_events:
				sim.emit({"type": "melee", "src": u.id, "dst": e.id})
			CombatResolver.damage(sim, u, e, u.damage * float(u.kit_args.get("bite_mult", 0.6)))
			left -= 1
