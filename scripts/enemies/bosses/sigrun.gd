## Sigrun, the Shield-Queen (Valgard's boss; Necropathy SigrunData / Gravewatch
## norse/sigrun):
##   Charge   — a lane through her target fills, then her shield charge along it
##              (BossKit.charge with the charge_* keys): damage and a short stun.
##   Holmgang — from phase 2: she names the strongest undead (most max HP) for a
##              duel: a gold line to it fills (duel_tele_s), then for duel_s she
##              fights only it (UnitAI.force_target), her blows heavier (status
##              "holmgang"), and every other undead's hit on her is cut to
##              duel_mult (the holmgang's law: one foe at a time).
##   Doors    — from phase 3: the Doors of the Hall: the einherjar of `doors`
##              march in; when phase 3 begins they open wide (`doors_open`).
## kit_args: charge_* (BossKit.charge); duel_s, duel_mult, duel_tele_s; doors,
## doors_open ([[kind, count], ...]), doors_tele_s, doors_gap_px; BossKit's own.
## u.vars: "duel" (the dueled unit, or null), "duel_until" (tick the duel ends).
extends BossKit


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super(sim, u)
	u.vars["duel"] = null
	u.vars["duel_until"] = 0


func step(sim: BattleSim, u: BattleUnit) -> void:
	var d: BattleUnit = u.vars["duel"]
	if d != null and (not d.alive or sim.tick >= int(u.vars["duel_until"])):
		u.vars["duel"] = null
	elif d != null:
		UnitAI.force_target(u, d)
	super(sim, u)


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"charge":
			return charge(sim, u, u.target)
		"holmgang":
			if u.vars["duel"] != null:
				return false
			var foe: BattleUnit = null  # The strongest undead.
			for e: BattleUnit in sim.units:
				if e.alive and e.side != u.side and (foe == null or e.max_hp > foe.max_hp):
					foe = e
			if foe == null:
				return false
			var tele := float(a.get("duel_tele_s", 0.8))  # Wind-up (s).
			windup(sim, u, tele, 1)
			line(sim, u, u.pos, foe.pos, 10.0, tele, func() -> void:
				if not foe.alive:
					return
				var s := float(a.get("duel_s", 6.0))  # Duel length (s).
				u.vars["duel"] = foe
				u.vars["duel_until"] = sim.tick + ticks(s)
				UnitAI.force_target(u, foe)
				CombatResolver.apply_status(sim, u, u, "holmgang", s)
				if sim.record_events:
					sim.emit({"type": "rule", "src": u.id, "text": "Holmgang: Sigrun duels the %s" % String(foe.row["name"])})
					sim.emit({"type": "draw", "src": u.id, "from": u.pos, "to": foe.pos}))
			return true
		"doors":
			KitMoves.call_in(sim, u, a.get("doors", []), float(a.get("doors_tele_s", 1.0)), float(a.get("doors_gap_px", 30.0)))
			return true
	return false


## Phase 3: the Doors of the Hall open wide.
func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase == 3:
		var a := u.kit_args  # Her numbers.
		KitMoves.call_in(sim, u, a.get("doors_open", []), float(a.get("doors_tele_s", 1.0)), float(a.get("doors_gap_px", 30.0)))


## The holmgang's law: in a duel, only her chosen foe hits her in full.
func incoming(_sim: BattleSim, u: BattleUnit, src: BattleUnit, amount: float) -> float:
	var d: BattleUnit = u.vars.get("duel", null)
	if d != null and src != d:
		return amount * float(u.kit_args.get("duel_mult", 1.0))
	return amount
