## Achilles, the Unkillable (the Shores of Ilion's boss; Necropathy BossAchilles /
## Gravewatch pantheon/achilles):
##   The Heel   — a hit from in front of him (the attacker on his shield side)
##                is cut to front_mult; a hit from behind lands x heel_mult and
##                staggers him (at most every heel_cd_s). Flankers and divers win.
##   Lunge      — a line through his target, then the spear-run along it
##                (BossKit.charge: charge_* keys), striking and stunning.
##   Myrmidons  — (from phase 2) his guard steps up: `guard` Myrmidons
##                (guard_kind) beside him, never more than guard_max standing.
##   Rage       — phase 3: helmet and shield thrown down (rage_kind's look),
##                damage x rage_mult, his front cut only to rage_front_mult.
## kit_args: front_mult, heel_mult, heel_cd_s, heel_stagger_s; the charge_*
## keys; guard, guard_kind, guard_max, guard_tele_s, guard_gap_px; rage_kind,
## rage_mult, rage_front_mult; BossKit's own (phases, attacks, cooldowns).
## u.vars: "heel_next" (tick the heel may stagger again), "front" (front_mult now).
extends BossKit

## The shared row swap (a unit changes row mid-fight; the view follows its sprite).
const Werewolf: GDScript = preload("res://scripts/enemies/traits/court/werewolf.gd")


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super(sim, u)
	u.vars["heel_next"] = 0
	u.vars["front"] = float(u.kit_args.get("front_mult", 0.3))


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"lunge":
			return charge(sim, u, u.target)
		"guard":
			var kind := String(a.get("guard_kind", "myrmidon_guard"))  # His guard.
			var n := mini(int(a.get("guard", 2)), int(a.get("guard_max", 4)) - _count(sim, u, kind))  # To call now.
			if n <= 0:
				return false
			return KitMoves.call_in(sim, u, [[kind, n]], float(a.get("guard_tele_s", 0.8)), float(a.get("guard_gap_px", 30.0))) > 0
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 3:
		u.vars["front"] = float(u.kit_args.get("rage_front_mult", 0.6))
		Werewolf.transform(sim, u, String(u.kit_args.get("rage_kind", "achilles_rage")), float(u.kit_args.get("rage_mult", 1.3)))


## The shield in front, the heel behind.
func incoming(sim: BattleSim, u: BattleUnit, src: BattleUnit, amount: float) -> float:
	if src == null:
		return amount
	var ahead := (src.pos.x - u.pos.x) * float(-1 if u.side == BattleUnit.ENEMY else 1)  # > 0: the attacker is in front.
	if ahead > 0.0:
		return amount * float(u.vars.get("front", 1.0))
	if sim.tick >= int(u.vars.get("heel_next", 0)):
		u.vars["heel_next"] = sim.tick + ticks(float(u.kit_args.get("heel_cd_s", 6.0)))
		CombatResolver.apply_status(sim, src, u, "stagger", float(u.kit_args.get("heel_stagger_s", 1.5)))
		if sim.record_events:
			sim.emit({"type": "fx", "src": src.id, "id": "bolt_impact", "pos": u.pos + Vector2(0, 10), "size": 40.0})
	return amount * float(u.kit_args.get("heel_mult", 1.4))


## Living allies of `u` of kind `kind`.
static func _count(sim: BattleSim, u: BattleUnit, kind: String) -> int:
	var n := 0
	for o: BattleUnit in sim.units:
		if o.alive and o.side == u.side and o.kind == kind:
			n += 1
	return n
