## Ironjaw, the Nest Mother (the Fern Basin's miniboss; Necropathy IronjawKit /
## Gravewatch primeval/ironjaw):
##   Nest  — she raises a nest beside her (nest_kind, primeval/nest: it hatches
##           Scuttlers until it is broken); never more than one standing.
##   Crush — her jaws close on her target in reach: a small circle for
##           crush_tele_s, then x crush_mult and a bleed of bleed_mult x her
##           damage per second for bleed_s.
## No phases. kit_args: nest_kind, nest_tele_s, nest_gap_px; crush_tele_s,
## crush_mult, bleed_mult, bleed_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"nest":
			var kind := String(a.get("nest_kind", "prim_nest"))  # Her nest.
			for o: BattleUnit in sim.units:
				if o.alive and o.side == u.side and o.kind == kind:
					return false
			return KitMoves.call_in(sim, u, [[kind, 1]], float(a.get("nest_tele_s", 1.0)), float(a.get("nest_gap_px", 50.0))) > 0
		"crush":
			var t := u.target  # Her prey.
			if t == null or not t.alive or not UnitAI.in_reach(u, t):
				return false
			var tele := float(a.get("crush_tele_s", 0.7))  # Jaws open (s).
			windup(sim, u, tele, 1)
			circle(sim, u, t.pos, t.radius + 6.0, tele, func() -> void:
				if not t.alive:
					return
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "vael_cleave", "pos": t.pos, "size": t.radius * 4.0})
				CombatResolver.damage(sim, u, t, u.damage * float(a.get("crush_mult", 2.0)))
				CombatResolver.bleed(sim, u, t, u.damage * float(a.get("bleed_mult", 0.4)), float(a.get("bleed_s", 3.0))))
			return true
	return false
