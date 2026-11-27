## The Dominion of the Spheres (the Wheel of Thrones' miniboss; Necropathy /
## Gravewatch host/dominion_of_the_spheres "keeps every angel near him quick and whole"):
##   Spheres — the crystal rings turn: every ally within sphere_r_tiles (himself
##             included) heals sphere_heal of its max HP and is rallied for
##             sphere_rally_s.
##   Sceptre — a telegraphed ring of light around him: damage and a stun inside
##             (KitMoves.slam).
## No phases. kit_args: sphere_r_tiles, sphere_heal (0..1), sphere_rally_s;
## sceptre_r_tiles, sceptre_tele_s, sceptre_mult, sceptre_stun_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"spheres":
			var r := float(a.get("sphere_r_tiles", 5.0)) * BoardData.TILE_PX  # Reach (px).
			pose(sim, u, 1, 0.6)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "holy_impact", "pos": u.pos, "size": r * 1.2})
			for o: BattleUnit in sim.allies_near(u.side, u.pos, r):
				CombatResolver.heal(sim, u, o, o.max_hp * float(a.get("sphere_heal", 0.0)))
				CombatResolver.apply_status(sim, u, o, "rally", float(a.get("sphere_rally_s", 4.0)))
			return true
		"sceptre":
			return KitMoves.slam(sim, u, float(a.get("sceptre_r_tiles", 2.2)), float(a.get("sceptre_tele_s", 1.0)),
					float(a.get("sceptre_mult", 1.0)), "stun", float(a.get("sceptre_stun_s", 0.0)), "holy_impact")
	return false
