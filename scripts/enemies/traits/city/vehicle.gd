## Vehicle (the Last Line's squad car and tank; Necropathy city/vehicle: "light
## blockers cannot hold it, it crashes through"): its first blow of the fight is
## a RAM, an extra (ram_mult - 1) x its damage and a stun on the body it hits;
## with shell_every_s > 0 (the tank) it also shells the densest knot of undead:
## a circle telegraphed shell_tele_s (a shell lobbed onto it), then damage.
## trait_args: ram_mult (x damage of the ram, >= 1), ram_stun_s (s),
## shell_every_s (s between shells, 0 = none), shell_first_s (s to the first),
## shell_r_tiles (tiles), shell_tele_s (s), shell_mult (x damage).
## u.vars: "rammed" (bool), "next_shell" (tick).
extends EnemyTrait


func setup(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["rammed"] = false
	u.vars["next_shell"] = sim.tick + BossKit.ticks(float(u.kit_args.get("shell_first_s", 3.0)))


func on_attack(sim: BattleSim, u: BattleUnit, t: BattleUnit) -> void:
	if bool(u.vars["rammed"]) or not t.alive:
		return
	u.vars["rammed"] = true
	var a := u.kit_args  # Its numbers.
	if sim.record_events:
		sim.emit({"type": "fx", "src": u.id, "id": "empire_blast", "pos": t.pos, "size": 40.0})
	CombatResolver.damage(sim, u, t, u.damage * (float(a.get("ram_mult", 1.0)) - 1.0))
	CombatResolver.apply_status(sim, u, t, "stun", float(a.get("ram_stun_s", 0.0)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	var a := u.kit_args  # Its numbers.
	var every := float(a.get("shell_every_s", 0.0))  # Shell cadence (s).
	if every <= 0.0 or sim.tick < int(u.vars["next_shell"]) or CombatResolver.stopped(sim, u) or u.target == null:
		return
	var r := float(a.get("shell_r_tiles", 1.3)) * BoardData.TILE_PX  # Circle radius (px).
	var t := BossKit.densest(sim, u, r)  # Aim.
	if t == null:
		return
	u.vars["next_shell"] = sim.tick + BossKit.ticks(every)
	var at := t.pos  # Fixed landing point.
	var tele := float(a.get("shell_tele_s", 1.2))  # Flight (s).
	if sim.record_events:
		sim.emit({"type": "lob", "src": u.id, "from": u.pos, "to": at, "ticks": BossKit.ticks(tele), "sprite": "projectiles/iron_shell"})
	BossKit.circle(sim, u, at, r, tele, func() -> void:
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "empire_blast", "pos": at, "size": r * 2.0})
			sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r})
		for e: BattleUnit in BossKit.in_circle(sim, u, at, r):
			CombatResolver.damage(sim, u, e, u.damage * float(a.get("shell_mult", 1.0)), true))
