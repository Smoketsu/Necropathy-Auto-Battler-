## The Ghost Bosun (the Maelstrom's miniboss; Necropathy GhostBosunKit): his
## Whistle calls a spectral longboat whose drowned crew boards on the undead
## flank (Boarding's landing, scripts/combat/act_rules/corsair.gd land()).
## kit_args: whistle_s (s he whistles = the landing marks' time), crew
## ([[kind, count], ...]); BossKit's own.
extends BossKit

## Boarding's landing helper.
const Boarding: GDScript = preload("res://scripts/combat/act_rules/corsair.gd")


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	if id != "whistle":
		return false
	var a := u.kit_args  # Its numbers.
	var tele := float(a.get("whistle_s", 1.0))  # s.
	windup(sim, u, tele, 1)
	Boarding.land(sim, crew_of(u, a.get("crew", [])), tele, u.id)
	return true


## [[kind, mult], ...] of a crew list [[kind, count], ...], at `u`'s wave growth.
static func crew_of(u: BattleUnit, groups: Array) -> Array:
	var mult := u.damage / float(u.row["damage"])  # The wave's growth.
	var out: Array = []
	for g: Array in groups:
		for i in int(g[1]):
			out.append([String(g[0]), mult])
	return out
