## Shuten-doji, the Oni King (the Burning Province's miniboss; Necropathy / Gravewatch shogunate/shuten):
##   Barrels — sake barrels lobbed onto the densest knot and his target: circles
##             fill while they fly, then they burst.
##   Smash   — his kanabō: a circle around him, damage and a stun.
## No phases. kit_args: barrels (count), barrel_r_tiles, barrel_tele_s,
## barrel_mult, barrel_sprite; smash_r_tiles, smash_tele_s, smash_mult,
## smash_stun_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"barrels":
			var r := float(a.get("barrel_r_tiles", 1.5)) * BoardData.TILE_PX  # Circle radius (px).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(a.get("barrels", 2)), r), float(a.get("barrel_r_tiles", 1.5)),
					float(a.get("barrel_tele_s", 1.4)), float(a.get("barrel_mult", 1.0)), "", 0.0, "empire_blast", String(a.get("barrel_sprite", "")))
		"smash":
			return KitMoves.slam(sim, u, float(a.get("smash_r_tiles", 2.0)), float(a.get("smash_tele_s", 1.0)),
					float(a.get("smash_mult", 1.0)), "stun", float(a.get("smash_stun_s", 0.0)), "golem_slam")
	return false
