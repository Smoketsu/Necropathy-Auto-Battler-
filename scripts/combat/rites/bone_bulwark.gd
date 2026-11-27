## Bone Bulwark (Bone Golem Rite; Necropathy GolemBehavior: a slow fortress that
## holds its ground and slams): a two-fisted slam on every foe within r_tiles
## (damage_mult x its damage, a stun_s stun), and it raises a barrier of
## barrier_frac of its max HP on itself.
## rite_args: r_tiles (tiles), damage_mult, stun_s (s), barrier_frac (0..1).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var r := float(args.get("r_tiles", 2.0)) * BoardData.TILE_PX  # Slam radius (px).
	var foes := BossKit.in_circle(sim, u, u.pos, r)  # Under the slam.
	if foes.is_empty():
		return false
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "golem_slam", "pos": u.pos, "size": r * 2.0})
		sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
	for e: BattleUnit in foes:
		CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 1.5)), true)
		CombatResolver.apply_status(sim, u, e, "stun", float(args.get("stun_s", 0.8)))
	CombatResolver.ward(sim, u, u, u.max_hp * float(args.get("barrier_frac", 0.25)))
	return true
