## Fenrir (the great wolf at Odin's side on Vigrid; Necropathy FenrirKit /
## Gravewatch norse/fenrir; GDD §7.2 "Odin and Fenrir's swallowed summons"):
##   Swallow — he picks the most wounded undead within swallow_reach_tiles: a
##             lane to it fills (swallow_tele_s), then he lunges and bites. One
##             at or below swallow_hp of its max HP is SWALLOWED whole (killed:
##             a Bone reassembly can still claw it out), and Fenrir heals
##             swallow_heal of his max HP; a sturdier one takes swallow_mult x
##             his damage. Counted in u.vars "swallowed" (the autotest's line).
## No phases (Odin breaks his chain, see odin.gd). kit_args: swallow_reach_tiles,
## swallow_tele_s, swallow_hp (0..1), swallow_mult, swallow_heal (0..1); BossKit's own.
extends BossKit


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super(sim, u)
	u.vars["swallowed"] = 0


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	if id != "swallow":
		return false
	var a := u.kit_args  # His numbers.
	var reach := float(a.get("swallow_reach_tiles", 4.0)) * BoardData.TILE_PX  # px.
	var prey: BattleUnit = null  # The most wounded undead in reach.
	for e: BattleUnit in sim.foes_near(u.side, u.pos, reach):
		if prey == null or e.hp / e.max_hp < prey.hp / prey.max_hp:
			prey = e
	if prey == null:
		return false
	var tele := float(a.get("swallow_tele_s", 0.8))  # Wind-up (s).
	windup(sim, u, tele, 1)
	line(sim, u, u.pos, prey.pos, (u.radius + 4.0) * 2.0, tele, func() -> void:
		if not prey.alive:
			return
		pose(sim, u, 3, 0.5)
		if sim.record_events:
			sim.emit({"type": "dash", "src": u.id, "from": u.pos, "to": prey.pos})
			sim.emit({"type": "fx", "src": u.id, "id": "abyssal_burst", "pos": prey.pos, "size": prey.radius * 5.0})
		if prey.hp <= prey.max_hp * float(a.get("swallow_hp", 0.5)):
			u.vars["swallowed"] = int(u.vars["swallowed"]) + 1
			if sim.record_events:
				sim.emit({"type": "rule", "src": u.id, "text": "Fenrir swallows the %s" % String(prey.row["name"])})
			CombatResolver.kill(sim, prey, u)
			CombatResolver.heal(sim, u, u, u.max_hp * float(a.get("swallow_heal", 0.0)))
		else:
			CombatResolver.damage(sim, u, prey, u.damage * float(a.get("swallow_mult", 1.0))))
	return true
