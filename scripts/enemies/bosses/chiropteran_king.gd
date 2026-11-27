## The Chiropteran King (Castle Sanguis' miniboss; Gravewatch court/bat_king):
##   Great Shriek — a circle on the densest undead knot, then a shriek: damage
##                  and a long stun.
##   Carry-off    — he swoops on the undead deepest in their lines and carries
##                  it to his side: damage and a stun (the Grappler's pull()).
## kit_args: shriek_r_tiles, shriek_tele_s, shriek_mult, shriek_stun_s;
## grab_mult, grab_stun_s, grab_flight_s, grab_sprite; BossKit's own.
extends BossKit

## The Grappler's pull.
const Hook: GDScript = preload("res://scripts/enemies/traits/corsair/hook.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"shriek":
			var r := float(a.get("shriek_r_tiles", 2.4)) * BoardData.TILE_PX  # px.
			var t := densest(sim, u, r)
			if t == null:
				return false
			var picks: Array[BattleUnit] = [t]
			return BossStrikes.circles(sim, u, picks, r, float(a.get("shriek_tele_s", 1.0)), u.damage * float(a.get("shriek_mult", 1.0)),
					"stun", float(a.get("shriek_stun_s", 1.5)), "volley_flash")
		"grab":
			var v := deepest(sim, u)
			if v == null:
				return false
			var flight := float(a.get("grab_flight_s", 0.5))  # s.
			windup(sim, u, flight, 1)
			Hook.pull(sim, u, v, flight, u.damage * float(a.get("grab_mult", 1.0)), float(a.get("grab_stun_s", 0.8)), String(a.get("grab_sprite", "")))
			return true
	return false
