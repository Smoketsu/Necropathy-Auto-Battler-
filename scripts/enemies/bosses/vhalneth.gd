## Vhal'Neth, the Dreaming Mother (Ul-Thalos's boss, the Ancient Eye's finale;
## Necropathy BossVhalneth). She never walks (row speed 0).
##   Arms     — her arms rear out of the surf before her (arm_n, one more each
##              phase, at most arm_max; regrown only once every arm is cut).
##              While any arm stands she DREAMS: she takes only dream_mult of a hit.
##   Gaze     — her eye opens on the densest knot: a
##              circle x gaze_mult that weakens (KitMoves.barrage()).
##   The Call — from phase 2: the cult and a Spawn of the Deep answer her
##              (KitMoves.call_in(): call_squad).
##   Roar     — phase 3 (Waking: court/werewolf transform() into wake_kind, damage
##              x wake_mult): a huge circle on the densest knot, x roar_mult and a stun.
## kit_args: arm_kind, arm_n, arm_max, arm_gap_px, arm_tele_s, dream_mult;
## gaze_r_tiles, gaze_tele_s, gaze_mult, gaze_weaken_s; call_squad, call_tele_s,
## call_gap_px; roar_r_tiles, roar_tele_s, roar_mult, roar_stun_s; wake_kind,
## wake_mult; BossKit's own.
extends BossKit

## The shared change of form.
const Werewolf: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"arms":
			var kind := String(a.get("arm_kind", "vhalneth_arm"))  # Arm kind.
			if _arms(sim, u) > 0:  # Regrown only once every arm is cut.
				return false
			var n := mini(int(a.get("arm_n", 2)) + int(u.vars["phase"]) - 1, int(a.get("arm_max", 3)))  # Arms to raise (one more each phase).
			var gap := float(a.get("arm_gap_px", 70.0))  # Spacing (px).
			var tele := float(a.get("arm_tele_s", 1.2))  # Rising (s).
			var mult := u.damage / float(u.row["damage"])  # Her growth.
			if u.vars.has("dmg_buff"):
				mult /= float(u.vars["dmg_buff"])
			pose(sim, u, 1, tele)
			for i in n:
				var side := 1.0 if (i + int(u.vars["casts"].get("arms", 0))) % 2 == 0 else -1.0  # Above / below.
				var at := u.pos + Vector2(float(u.facing) * gap, side * gap * (0.5 + float(i / 2)))  # Before her.
				circle(sim, u, at, 18.0, tele, func() -> void:
					sim.spawn(u.side, kind, at, mult)
					if sim.record_events:
						sim.emit({"type": "fx", "src": u.id, "id": "tide_splash", "pos": at, "size": 60.0}))
			return true
		"gaze":
			var r := float(a.get("gaze_r_tiles", 1.8))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, 1, r * BoardData.TILE_PX), r, float(a.get("gaze_tele_s", 1.2)),
					float(a.get("gaze_mult", 1.2)), "weaken", float(a.get("gaze_weaken_s", 4.0)), "abyssal_burst", "")
		"call":
			return KitMoves.call_in(sim, u, a.get("call_squad", []), float(a.get("call_tele_s", 1.2)), float(a.get("call_gap_px", 30.0))) > 0
		"roar":
			var r := float(a.get("roar_r_tiles", 4.5))  # Radius (tiles).
			return KitMoves.barrage(sim, u, KitMoves.picks(sim, u, 1, r * BoardData.TILE_PX), r, float(a.get("roar_tele_s", 1.3)),
					float(a.get("roar_mult", 1.2)), "stun", float(a.get("roar_stun_s", 1.4)), "abyssal_burst", "")
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 3:
		u.vars["dmg_buff"] = float(u.kit_args.get("wake_mult", 1.3))  # Called arms keep her pre-Waking growth.
		Werewolf.transform(sim, u, String(u.kit_args.get("wake_kind", "vhalneth_waking")), float(u.kit_args.get("wake_mult", 1.3)))


## Dreaming: while an arm stands she takes only dream_mult of a hit.
func incoming(sim: BattleSim, u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	return amount * float(u.kit_args.get("dream_mult", 0.5)) if _arms(sim, u) > 0 else amount


## Her living arms.
static func _arms(sim: BattleSim, u: BattleUnit) -> int:
	var n := 0
	var kind := String(u.kit_args.get("arm_kind", "vhalneth_arm"))
	for o: BattleUnit in sim.units:
		if o.alive and o.side == u.side and o.kind == kind:
			n += 1
	return n
