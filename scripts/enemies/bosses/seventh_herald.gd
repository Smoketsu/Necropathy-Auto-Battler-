## The Herald of the Seventh Trumpet (the Empyrean's miniboss; Necropathy /
## Gravewatch host/herald_of_the_seventh_trumpet "each blast calls the squad of
## an earlier zone, seven in all"):
##   Trumpet — the next of the seven `squads` is called beside him (KitMoves.call_in);
##             after the seventh he sounds no more.
##   Blast   — the trumpet's ring: a telegraphed circle around him, then damage
##             and a stun on every undead inside (KitMoves.slam).
## No phases. kit_args: squads ([[[kind, count], ...] per blast, up to seven]),
## squad_tele_s, squad_gap_px; blast_r_tiles, blast_tele_s, blast_mult,
## blast_stun_s; BossKit's own. Reads u.vars "casts" (BossKit) for the blast count.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"trumpet":
			var squads: Array = a.get("squads", [])
			var n := int((u.vars["casts"] as Dictionary).get("trumpet", 0))  # Blasts sounded so far.
			if n >= squads.size():
				return false
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "holy_impact", "pos": u.pos, "size": 80.0})
			KitMoves.call_in(sim, u, squads[n], float(a.get("squad_tele_s", 1.0)), float(a.get("squad_gap_px", 26.0)))
			return true
		"blast":
			return KitMoves.slam(sim, u, float(a.get("blast_r_tiles", 2.6)), float(a.get("blast_tele_s", 1.0)),
					float(a.get("blast_mult", 1.0)), "stun", float(a.get("blast_stun_s", 0.0)), "holy_impact")
	return false
