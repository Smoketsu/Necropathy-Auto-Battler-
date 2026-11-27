## Old Hollow-Eye (the Treasure Galleon's miniboss, the kraken; Necropathy
## OldHollowEyeKit): Tentacle Grab, grab_count circles (the densest knot, its
## target, the deepest undead) where tentacles burst from the deck: damage and
## a long hold (stun).
## kit_args: grab_count, grab_r_tiles, grab_tele_s, grab_mult, grab_stun_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	if id != "grab":
		return false
	var a := u.kit_args  # Its numbers.
	var r := float(a.get("grab_r_tiles", 1.4)) * BoardData.TILE_PX  # Circle radius (px).
	return BossStrikes.circles(sim, u, BossStrikes.picks(sim, u, int(a.get("grab_count", 2)), "spread", r), r,
			float(a.get("grab_tele_s", 1.2)), u.damage * float(a.get("grab_mult", 1.0)), "stun", float(a.get("grab_stun_s", 1.0)), "drowned_tendrils")
