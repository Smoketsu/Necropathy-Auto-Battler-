## Valkyrie 2.0 (the Iron Citadel's miniboss; Necropathy ValkyrieKit):
##   Dash  — the jet pack fires: a line through her target, then she runs it
##           (BossKit.charge() with the charge_* kit_args), striking all she passes.
##   Storm — her shoulder pods loose storm_n missiles onto the usual picks
##           (telegraphed circles, lobbed), x storm_mult.
## kit_args: BossKit.charge()'s charge_*; storm_n, storm_r_tiles, storm_tele_s,
## storm_mult; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"dash":
			return charge(sim, u, u.target)
		"storm":
			var r := float(a.get("storm_r_tiles", 1.4))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(a.get("storm_n", 3)), r * BoardData.TILE_PX), r,
					float(a.get("storm_tele_s", 1.2)), float(a.get("storm_mult", 1.5)), "stun", 0.0, "empire_blast", "projectiles/empire_missile")
	return false
