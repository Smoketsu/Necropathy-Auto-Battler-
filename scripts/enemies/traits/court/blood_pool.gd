## Blood Pool (the Bloated Thrall; Gravewatch court/bloated): it dies into a
## pool of r_tiles (shown on the ground at its real size for life_s) that heals
## every enemy standing in it heal_mult x the thrall's damage every every_s.
## trait_args: r_tiles (tiles), life_s, every_s (s), heal_mult.
extends EnemyTrait


func on_death(sim: BattleSim, u: BattleUnit) -> void:
	var a := u.kit_args  # Its numbers.
	var r := float(a.get("r_tiles", 2.0)) * BoardData.TILE_PX  # Pool radius (px).
	var at := u.pos  # Where it burst.
	var life := float(a.get("life_s", 6.0))  # s.
	var every := maxf(float(a.get("every_s", 1.0)), CombatData.DT)  # s between pulses.
	var amount := u.damage * float(a.get("heal_mult", 1.0))  # HP per pulse.
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": u.id, "shape": "circle", "pos": at, "r": r, "ticks": BossKit.ticks(life)})
		sim.emit({"type": "fx", "src": u.id, "id": "corpse_explosion", "pos": at, "size": r * 1.6})
	for i in int(life / every):
		sim.later(float(i + 1) * every, func() -> void:
			for o: BattleUnit in sim.allies_near(u.side, at, r):
				CombatResolver.heal(sim, u, o, amount))
