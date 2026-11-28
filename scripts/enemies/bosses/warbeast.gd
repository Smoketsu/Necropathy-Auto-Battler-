## The Warbeast (the Proving Moon's miniboss; Necropathy WarbeastKit /
## Gravewatch concord/warbeast, the Vrask's armoured war-mount):
##   Charge — it lowers its horns and runs through its target: BossKit.charge()
##            (line telegraph, then the run; charge_* kit_args).
##   Maul   — a telegraphed slam round it (KitMoves.slam): x maul_mult, a stun.
## No phases. kit_args: BossKit.charge()'s charge_*; maul_r_tiles, maul_tele_s,
## maul_mult, maul_stun_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"charge":
			return charge(sim, u, u.target)
		"maul":
			return KitMoves.slam(sim, u, float(a.get("maul_r_tiles", 1.6)), float(a.get("maul_tele_s", 0.9)),
					float(a.get("maul_mult", 1.8)), "stun", float(a.get("maul_stun_s", 0.8)), "golem_slam")
	return false
