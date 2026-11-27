## Old Greymane (Ravensmoor's miniboss, the pack's alpha; Gravewatch court/greymane):
##   Lunge — a line through his target, then he bounds along it (BossKit.charge()).
##   Howl  — the Court within howl_r_tiles is driven into a frenzy (faster
##           steps and blows) for howl_s.
## kit_args: the charge_* keys; howl_r_tiles, howl_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	match id:
		"lunge":
			return charge(sim, u, u.target)
		"howl":
			pose(sim, u, 1, 0.6)
			BossStrikes.rally(sim, u, float(u.kit_args.get("howl_r_tiles", 5.0)) * BoardData.TILE_PX, "frenzy", float(u.kit_args.get("howl_s", 5.0)))
			return true
	return false
