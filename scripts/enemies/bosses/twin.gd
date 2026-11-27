## Naamah, the Elder of the Twin Succubi (the Palace of Silk and Ash's miniboss;
## Necropathy / Gravewatch inferno/twin, "kill one and the other rages"):
##   Sister — once, her younger twin (sister_kind) steps out beside her.
##   Kiss   — a kiss at her target (the Succubus kiss, InfernoKiss.kiss()): a
##            line for kiss_tele_s, then it is charmed for kiss_charm_s.
##   Rage   — when her sister falls, she rages for the rest of the fight
##            (status "frenzy", refreshed).
## No phases. kit_args: sister_kind, sister_tele_s, sister_gap_px; kiss_tele_s,
## kiss_charm_s; BossKit's own. u.vars: "sister" (true once called), "seen"
## (true once her sister was seen standing).
extends BossKit

## The shared kiss (scripts/enemies/traits/inferno/kiss.gd).
const InfernoKiss: GDScript = preload("res://scripts/enemies/traits/inferno/kiss.gd")


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super(sim, u)
	u.vars["sister"] = false


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"sister":
			if bool(u.vars["sister"]):
				return false
			u.vars["sister"] = true
			return KitMoves.call_in(sim, u, [[String(a.get("sister_kind", "twin_agrat")), 1]], float(a.get("sister_tele_s", 0.8)), float(a.get("sister_gap_px", 40.0))) > 0
		"kiss":
			return InfernoKiss.kiss(sim, u, u.target, float(a.get("kiss_tele_s", 0.8)), float(a.get("kiss_charm_s", 3.5)))
	return false


## The kit's turns, then her rage once the sister has been seen and has fallen.
func step(sim: BattleSim, u: BattleUnit) -> void:
	super(sim, u)
	if sim.tick % 10 != 0:
		return
	var kind := String(u.kit_args.get("sister_kind", "twin_agrat"))  # Her sister's kind.
	for o: BattleUnit in sim.units:
		if o.kind == kind and o.side == u.side and o.alive:
			u.vars["seen"] = true
			return
	if bool(u.vars.get("seen", false)):
		CombatResolver.apply_status(sim, u, u, "frenzy", 0.6)
