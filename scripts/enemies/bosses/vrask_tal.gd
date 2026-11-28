## Vrask'Tal, the Hunt-Lord (the Proving Moon's boss; Necropathy BossVraskTal /
## Gravewatch concord/vrask_tal):
##   Leap         — he springs onto the undead deepest in their lines: a circle
##                  of leap_r_tiles shows for leap_tele_s, then he lands there:
##                  x leap_mult and a stun (leap(), shared with Scarmaw).
##   Stalk        — he cloaks for cloak_s: a hit from further than near_tiles is
##                  cut to cloak_mult (incoming()).
##   Trophies     — every undead his basic blow fells hangs a skull: +skull_step
##                  damage, up to skull_cap skulls (on_attack()).
##   Last Trophy  — (phase 3, once) the wrist bomb: a circle of bomb_r_tiles round
##                  him counts down trophy_s; if he still lives it goes off: every
##                  undead inside takes x bomb_mult. Kill him first.
## kit_args: leap_r_tiles, leap_tele_s, leap_mult, leap_stun_s; cloak_s,
## near_tiles, cloak_mult; skull_step, skull_cap; bomb_r_tiles, trophy_s,
## bomb_mult; BossKit's own. u.vars: "cloak_until" (tick), "skulls", "skull_base".
extends BossKit


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super.setup(sim, u)
	u.vars["cloak_until"] = 0
	u.vars["skulls"] = 0
	u.vars["skull_base"] = u.damage


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"leap":
			return leap(sim, u, deepest(sim, u), float(a.get("leap_r_tiles", 1.5)), float(a.get("leap_tele_s", 1.1)),
					float(a.get("leap_mult", 2.0)), float(a.get("leap_stun_s", 0.8)))
		"stalk":
			if sim.tick < int(u.vars["cloak_until"]):
				return false
			u.vars["cloak_until"] = sim.tick + ticks(float(a.get("cloak_s", 5.0)))
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "shadow_blast", "pos": u.pos, "size": u.radius * 3.0})
				sim.emit({"type": "rite", "src": u.id, "rite": "cloak"})
			return true
		"trophy":
			if int((u.vars["casts"] as Dictionary).get("trophy", 0)) > 0:
				return false
			var r := float(a.get("bomb_r_tiles", 4.0)) * BoardData.TILE_PX  # Blast radius (px).
			var at := u.pos  # Armed where he stands.
			circle(sim, u, at, r, float(a.get("trophy_s", 8.0)), func() -> void:
				pose(sim, u, 3, 0.8)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "empire_blast", "pos": u.pos, "size": r * 2.0})
					sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": r, "rite": true})
				for e: BattleUnit in in_circle(sim, u, u.pos, r):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("bomb_mult", 3.0)), true))
			return true
	return false


func incoming(sim: BattleSim, u: BattleUnit, src: BattleUnit, amount: float) -> float:
	if sim.tick >= int(u.vars.get("cloak_until", 0)) or src == null \
			or src.pos.distance_to(u.pos) <= float(u.kit_args.get("near_tiles", 1.5)) * BoardData.TILE_PX + u.radius + src.radius:
		return amount
	return amount * float(u.kit_args.get("cloak_mult", 0.5))


func on_attack(sim: BattleSim, u: BattleUnit, t: BattleUnit) -> void:
	super.on_attack(sim, u, t)
	if t.alive or t.side == u.side or int(u.vars["skulls"]) >= int(u.kit_args.get("skull_cap", 6)):
		return
	u.vars["skulls"] = int(u.vars["skulls"]) + 1
	u.damage = float(u.vars["skull_base"]) * (1.0 + float(u.kit_args.get("skull_step", 0.08)) * float(u.vars["skulls"]))
	if sim.record_events:
		sim.emit({"type": "rite", "src": u.id, "rite": "trophy"})


## The shared leap (Vrask'Tal, Scarmaw): `u` crouches (wind-up) while a circle
## of `r_tiles` shows on `t`'s spot for `tele` s, then lands there: every foe
## inside takes x`mult` and a stun of `stun_s`. False without a target.
static func leap(sim: BattleSim, u: BattleUnit, t: BattleUnit, r_tiles: float, tele: float, mult: float, stun_s: float) -> bool:
	if t == null or not t.alive:
		return false
	var at := t.pos  # Landing point.
	var r := r_tiles * BoardData.TILE_PX  # Radius (px).
	windup(sim, u, tele, 1)
	if sim.record_events:
		sim.emit({"type": "dash", "src": u.id, "from": u.pos, "to": at})
	circle(sim, u, at, r, tele, func() -> void:
		u.pos = at
		u.prev_pos = at
		pose(sim, u, 3, 0.5)
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": "golem_slam", "pos": at, "size": r * 2.2})
			sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
		for e: BattleUnit in in_circle(sim, u, at, r):
			CombatResolver.damage(sim, u, e, u.damage * mult, true)
			if stun_s > 0.0:
				CombatResolver.apply_status(sim, u, e, "stun", stun_s))
	return true
