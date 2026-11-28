## Cloak (the Concord's Vrask Hunter; Necropathy VraskHunterKit / Gravewatch
## concord/cloak: a shimmer only a near blow finds): until it strikes its first
## blow, a hit from an attacker further than near_tiles away is cut to
## cloak_mult (archers and casters barely find it); its first basic blow drops
## the cloak for good (a "rite" flash shows it). trait_args: near_tiles (tiles),
## cloak_mult (0..1). u.vars: "revealed" (true once it struck).
extends EnemyTrait


func setup(_sim: BattleSim, u: BattleUnit) -> void:
	u.vars["revealed"] = false


func incoming(_sim: BattleSim, u: BattleUnit, src: BattleUnit, amount: float) -> float:
	if bool(u.vars["revealed"]) or src == null or src.pos.distance_to(u.pos) <= float(u.kit_args.get("near_tiles", 1.5)) * BoardData.TILE_PX + u.radius + src.radius:
		return amount
	return amount * float(u.kit_args.get("cloak_mult", 0.4))


func on_attack(sim: BattleSim, u: BattleUnit, _t: BattleUnit) -> void:
	if bool(u.vars["revealed"]):
		return
	u.vars["revealed"] = true
	if sim.record_events:
		sim.emit({"type": "rite", "src": u.id, "rite": "decloak"})
