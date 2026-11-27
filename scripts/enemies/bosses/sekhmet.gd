## Sekhmet, the Lioness of Retribution (the Temple's boss; Necropathy / Gravewatch
## dynasty/sekhmet: the Hunt, the Red Wind, the Feast):
##   Leap     — the Hunt: a circle on the deepest undead fills, then she leaps
##              there (BossKit.dash, no damage on the way) and lands: damage and
##              a stun on every undead inside.
##   Red Wind — phase 2 on: the hot wind: she and every ally within wind_r_tiles
##              frenzy (faster steps and blows) for wind_s.
##   Feast    — phase 3: the jars of red wine (`feast`) are set beside her; while
##              any stands she drinks drink_heal of her max HP every drink_every_s;
##              when the last is broken she stumbles (a stun_s stun). Only called
##              when no jar stands.
## kit_args: leap_r_tiles, leap_tele_s, leap_mult, leap_stun_s, leap_s; wind_r_tiles,
## wind_s; feast_kind, feast ([[kind, count], ...]), feast_tele_s, feast_gap_px,
## drink_every_s, drink_heal (0..1), stumble_s; BossKit's own.
## u.vars: "feasting" (bool: a jar has stood since the last stumble).
extends BossKit


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super(sim, u)
	u.vars["feasting"] = false


func step(sim: BattleSim, u: BattleUnit) -> void:
	var a := u.kit_args  # Her numbers.
	var jars := _jars(sim, u)  # Jars standing.
	if jars > 0:
		u.vars["feasting"] = true
		if sim.tick % ticks(float(a.get("drink_every_s", 1.0))) == 0:
			CombatResolver.heal(sim, u, u, u.max_hp * float(a.get("drink_heal", 0.0)))
	elif bool(u.vars["feasting"]):
		u.vars["feasting"] = false
		CombatResolver.apply_status(sim, u, u, "stun", float(a.get("stumble_s", 3.0)))
		if sim.record_events:
			sim.emit({"type": "rule", "src": u.id, "text": "The wine is spilt: Sekhmet stumbles"})
	super(sim, u)


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"leap":
			var t := deepest(sim, u)  # Her prey.
			if t == null:
				return false
			var at := t.pos  # Landing point (fixed).
			var r := float(a.get("leap_r_tiles", 1.8)) * BoardData.TILE_PX  # Radius (px).
			var tele := float(a.get("leap_tele_s", 0.9))  # Crouched (s).
			var fly := float(a.get("leap_s", 0.25))  # In the air (s).
			windup(sim, u, tele, 1)
			circle(sim, u, at, r, tele, func() -> void:
				dash(sim, u, at, fly, 0.0, 0.0)
				sim.later(fly, func() -> void:
					if not u.alive:
						return
					pose(sim, u, 3, 0.5)
					if sim.record_events:
						sim.emit({"type": "fx", "src": u.id, "id": "golem_slam", "pos": at, "size": r * 2.0})
						sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
					for e: BattleUnit in in_circle(sim, u, at, r):
						CombatResolver.damage(sim, u, e, u.damage * float(a.get("leap_mult", 1.0)), true)
						CombatResolver.apply_status(sim, u, e, "stun", float(a.get("leap_stun_s", 0.0)))))
			return true
		"red_wind":
			pose(sim, u, 1, 0.6)
			BossStrikes.rally(sim, u, float(a.get("wind_r_tiles", 5.0)) * BoardData.TILE_PX, "frenzy", float(a.get("wind_s", 6.0)))
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "spore_cloud", "pos": u.pos, "size": u.radius * 6.0})
			return true
		"feast":
			if _jars(sim, u) > 0:
				return false
			KitMoves.call_in(sim, u, a.get("feast", []), float(a.get("feast_tele_s", 1.0)), float(a.get("feast_gap_px", 50.0)))
			if sim.record_events:
				sim.emit({"type": "rule", "src": u.id, "text": "The Feast: break the wine jars"})
			return true
	return false


## Her wine jars standing.
func _jars(sim: BattleSim, u: BattleUnit) -> int:
	var kind := String(u.kit_args.get("feast_kind", "wine_jar"))  # Jar kind.
	var n := 0
	for o: BattleUnit in sim.units:
		if o.alive and o.side == u.side and o.kind == kind:
			n += 1
	return n
