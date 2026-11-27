## The Mammoth (Fort Kessler's miniboss; Necropathy mammoth, the super-heavy tank):
##   Shells — its two turrets lob a shell each onto the densest knot and its
##            target: circles telegraphed for the flight, then the blasts.
##   Charge — the treads: a line toward its target, then it rolls along it,
##            striking and stunning everything it passes (BossKit.charge).
## No phases. kit_args: shell_count, shell_r_tiles, shell_tele_s, shell_mult; the
## charge_* keys of BossKit.charge(); BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"shells":
			var r := float(a.get("shell_r_tiles", 1.4)) * BoardData.TILE_PX  # Circle radius (px).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(a.get("shell_count", 2)), r), float(a.get("shell_r_tiles", 1.4)),
					float(a.get("shell_tele_s", 1.3)), float(a.get("shell_mult", 1.0)), "", 0.0, "empire_blast", "projectiles/iron_shell")
		"charge":
			return charge(sim, u, u.target)
	return false
