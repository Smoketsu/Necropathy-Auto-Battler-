## Stone Reform (Ushabti Sentinel Rite; Necropathy UshabtiSentinelBehavior
## "reassemble": the stone servant answers the blow that would slay it, lies in
## rubble and stands again at half health with a stone shockwave): the Rite
## ARMS its reassembly (u.vars "reassemble" = reassemble_hp, the one death-
## prevention path, Synergies.prevent_death(): its next lethal blow leaves it at
## that share of max HP) and looses the shockwave, damage_mult x its damage and
## a stun_s stun on every foe within r_tiles. Already armed with no foe in
## reach, it waits (false). So it rises once per filled meter (Necropathy: once
## every 25 s). rite_args: reassemble_hp (0..1), r_tiles (tiles), damage_mult,
## stun_s (s; halved on bosses).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var frac := float(args.get("reassemble_hp", 0.5))  # Share of max HP it rises with.
	var r := float(args.get("r_tiles", 1.6)) * BoardData.TILE_PX  # Shockwave radius (px).
	var foes := BossKit.in_circle(sim, u, u.pos, r)  # In the shockwave.
	var armed := float(u.vars.get("reassemble", 0.0)) >= frac  # Already holding a reassembly.
	if armed and foes.is_empty():
		return false
	u.vars["reassemble"] = maxf(float(u.vars.get("reassemble", 0.0)), frac)
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "golem_slam", "pos": u.pos, "size": r * 2.0})
		sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
	for e: BattleUnit in foes:
		CombatResolver.damage(sim, u, e, u.damage * float(args.get("damage_mult", 1.0)), true)
		CombatResolver.apply_status(sim, u, e, "stun", float(args.get("stun_s", 0.0)))
	return true
