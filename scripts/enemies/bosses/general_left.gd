## The General of the Left (Castle Kurogane's miniboss; Necropathy / Gravewatch shogunate/cavalry):
##   Charge  — a line through his target, then his war horse bowls along it,
##             striking and stunning everything it passes (BossKit.charge).
##   War Cry — every ally within cry_r_tiles rallies (status "rally": faster
##             blows and march) for cry_s.
## No phases. kit_args: the charge_* keys of BossKit.charge(); cry_r_tiles, cry_s;
## BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"charge":
			return charge(sim, u, u.target)
		"war_cry":
			var r := float(a.get("cry_r_tiles", 4.0)) * BoardData.TILE_PX  # Reach (px).
			pose(sim, u, 1, 0.6)
			if sim.record_events:
				sim.emit({"type": "telegraph", "src": u.id, "shape": "circle", "pos": u.pos, "r": r, "ticks": ticks(0.4)})
			for o: BattleUnit in sim.allies_near(u.side, u.pos, r):
				CombatResolver.apply_status(sim, u, o, "rally", float(a.get("cry_s", 4.0)))
			return true
	return false
