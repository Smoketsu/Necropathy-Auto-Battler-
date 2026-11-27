## Templar Commander (the Crimson March's miniboss): the Templar charge, a line
## through the front toward the deepest undead, then a heavy run along it
## (BossKit.charge(); its charge_* kit_args).
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	return id == "charge" and charge(sim, u, deepest(sim, u))
