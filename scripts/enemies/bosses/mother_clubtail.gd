## Mother Clubtail (the Great Plain's miniboss; Necropathy / Gravewatch
## primeval/tail_sweep on an armoured matriarch):
##   Tail Sweep — her club tail swings round her (KitMoves.slam): a circle of
##                sweep_r_tiles for sweep_tele_s, then x sweep_mult and a stun.
##   Herd Guard — she guards her herd: allies within guard_r_tiles get
##                "sun_ward" (less damage taken) for guard_s.
## No phases. kit_args: sweep_r_tiles, sweep_tele_s, sweep_mult, sweep_stun_s;
## guard_r_tiles, guard_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"sweep":
			return KitMoves.slam(sim, u, float(a.get("sweep_r_tiles", 2.2)), float(a.get("sweep_tele_s", 1.0)),
					float(a.get("sweep_mult", 1.7)), "stun", float(a.get("sweep_stun_s", 1.0)), "sentinel_sweep")
		"guard":
			BossStrikes.rally(sim, u, float(a.get("guard_r_tiles", 3.0)) * BoardData.TILE_PX, "sun_ward", float(a.get("guard_s", 5.0)))
			return true
	return false
