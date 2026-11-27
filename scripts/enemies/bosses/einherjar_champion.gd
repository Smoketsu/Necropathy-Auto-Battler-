## The Einherjar Champion (Valgard's miniboss; Necropathy / Gravewatch
## norse/champion: the hall's hero):
##   Sweep — a circle around him fills, then his sword cuts every undead inside.
##   Horn  — his horn wakes the hall: the einherjar of `horn` join him.
## No phases. kit_args: sweep_r_tiles, sweep_tele_s, sweep_mult; horn ([[kind,
## count], ...]), horn_tele_s, horn_gap_px; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"sweep":
			return KitMoves.slam(sim, u, float(a.get("sweep_r_tiles", 1.8)), float(a.get("sweep_tele_s", 0.8)),
					float(a.get("sweep_mult", 1.0)), "", 0.0, "vael_cleave")
		"horn":
			KitMoves.call_in(sim, u, a.get("horn", []), float(a.get("horn_tele_s", 1.0)), float(a.get("horn_gap_px", 26.0)))
			return true
	return false
