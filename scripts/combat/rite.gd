## Rite: base class of a unit ability cast when its Rite meter fills (GDD
## §5.3). One shared instance per Rite id (Rites.behaviour()); keep no
## per-unit state here. Override cast(). Deal damage, heal, ward and apply
## statuses only through CombatResolver; query units through the sim
## (sim.foes_near(), sim.allies_near(), u.target); randomness only from sim.rng.
class_name Rite
extends RefCounted


## Casts the Rite for `u` with its row's "rite_args" `args`. Return false when
## there is nothing to do (no target, nobody hurt): the meter stays full and
## the Rite is tried again next tick.
func cast(_sim: BattleSim, _u: BattleUnit, _args: Dictionary) -> bool:
	return false
