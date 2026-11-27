## The Bog Mother (the Witchwood's miniboss; Gravewatch court/bog_mother):
##   Drag — roots shoot out at the drag_count undead deepest in their lines and
##          drag them into the fen at her feet: damage and a stun (the
##          Grappler's pull()).
##   Slam — a circle on the densest knot, then she slams the bog: damage, stun.
## kit_args: drag_count, drag_mult, drag_stun_s, drag_flight_s, drag_sprite;
## slam_r_tiles, slam_tele_s, slam_mult, slam_stun_s; BossKit's own.
extends BossKit

## The Grappler's pull.
const Hook: GDScript = preload("res://scripts/enemies/traits/corsair/hook.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	match id:
		"drag":
			var foes: Array[BattleUnit] = []  # The undead, deepest first.
			for e: BattleUnit in sim.units:
				if e.alive and e.side != u.side:
					foes.append(e)
			if foes.is_empty():
				return false
			var away := -1.0 if u.side == BattleUnit.ENEMY else 1.0  # Depth sign.
			foes.sort_custom(func(x: BattleUnit, y: BattleUnit) -> bool: return x.pos.x * away > y.pos.x * away or (x.pos.x == y.pos.x and x.id < y.id))
			var flight := float(a.get("drag_flight_s", 0.6))  # s.
			windup(sim, u, flight, 1)
			for i in mini(int(a.get("drag_count", 2)), foes.size()):
				Hook.pull(sim, u, foes[i], flight, u.damage * float(a.get("drag_mult", 1.0)), float(a.get("drag_stun_s", 1.0)), String(a.get("drag_sprite", "")))
			return true
		"slam":
			var r := float(a.get("slam_r_tiles", 2.0)) * BoardData.TILE_PX  # px.
			var t := densest(sim, u, r)
			if t == null:
				return false
			var picks: Array[BattleUnit] = [t]
			return BossStrikes.circles(sim, u, picks, r, float(a.get("slam_tele_s", 1.2)), u.damage * float(a.get("slam_mult", 1.0)),
					"stun", float(a.get("slam_stun_s", 0.8)), "golem_slam")
	return false
