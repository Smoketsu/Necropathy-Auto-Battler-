## An Arm of Vhal'Neth (Necropathy ArmKit; it never walks): Lane — it rears and
## crashes down a telegraphed lane of lane_n circles toward its target, each
## lane_step_px further, x lane_mult and a stun (Hades' row_of_circles()). While
## any arm stands, Vhal'Neth dreams (vhalneth.gd).
## kit_args: lane_n, lane_step_px, lane_r_tiles, lane_tele_s, lane_mult,
## lane_stun_s; BossKit's own.
extends BossKit

## Hades' row of telegraphed circles (shared).
const Hades: GDScript = preload("res://scripts/enemies/bosses/hades.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Its numbers.
	if id != "lane" or u.target == null or not u.target.alive:
		return false
	Hades.row_of_circles(sim, u, u.target.pos, int(a.get("lane_n", 3)), float(a.get("lane_step_px", 44.0)),
			float(a.get("lane_r_tiles", 1.1)) * BoardData.TILE_PX, float(a.get("lane_tele_s", 1.4)),
			u.damage * float(a.get("lane_mult", 1.6)), "stun", float(a.get("lane_stun_s", 0.8)), "tide_splash")
	return true
