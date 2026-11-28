## The Green Mother (the World-Tree's boss, the campaign's last; Necropathy
## BossGreenMother, Gravewatch wild/green_mother):
##   The Turning    — she turns the year (pose 1): the next season is forced on the
##                    Turning Year for turn_hold_s (its force_season(); without that
##                    rule she only counts seasons herself), and a burst of it
##                    bursts round her: a circle of turn_r_tiles, then damage and
##                    turn_statuses[season] for turn_status_s on every undead inside.
##   The Burial     — the earth takes the dead (pose 2): burials [per phase]
##                    circles on the usual picks (KitMoves.barrage), damage and
##                    status "buried" (held fast, no acting) for burial_s.
##   Her call       — phase 2 on: `call` beside her (KitMoves.call_in).
##   The Last Claim — phase 3 (from a third of her HP): she borrows the other acts'
##                    rules, one at a time. The `claims` act ids are shuffled once
##                    with sim.rng; every claim_s + claim_gap_s the next one is made
##                    a REAL ActRule of that act (ActRule.for_fight(), setup(); a
##                    rule that keeps its next strike in "_next" from tick 0 —
##                    Wrath, Temptation — is shifted to start now). While it holds
##                    this kit steps it every tick, and the Turning Year forwards
##                    its hit / on_dealt / on_kill hooks to it (claim()); she takes
##                    x claim_mult damage (incoming()). The Turning Year is found as
##                    the fight's rule or its part in a Last Claim pair (_year()).
## kit_args: turn_r_tiles, turn_tele_s, turn_mult, turn_status_s, turn_statuses
## (4 status ids), turn_hold_s; burials ([per phase]), burial_r_tiles,
## burial_tele_s, burial_mult, burial_s; call ([[kind, count], ...]), call_tele_s,
## call_gap_px; claims (act ids), claim_first_s, claim_s, claim_gap_s, claim_mult;
## BossKit's own.
## u.vars: "season" (her own count when no rule), "claim_order" (Array of act ids),
## "claim_i" (next index), "claim_next" (tick of the next claim), "claim"
## (the borrowed ActRule or null), "claim_end" (tick it ends).
extends BossKit


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super.setup(sim, u)
	u.vars["season"] = 0
	u.vars["claim"] = null
	u.vars["claim_next"] = -1


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	var ph := int(u.vars["phase"])  # Phase now.
	match id:
		"turning":
			var r := float(a.get("turn_r_tiles", 3.2)) * BoardData.TILE_PX  # Radius (px).
			if in_circle(sim, u, u.pos, r).is_empty():
				return false
			var yr := _year(sim)  # The Turning Year.
			var s := (int(yr.get("season")) + 1) % 4 if yr != null else (int(u.vars["season"]) + 1) % 4  # The season she turns to.
			u.vars["season"] = s
			var tele := float(a.get("turn_tele_s", 1.2))  # Wind-up (s).
			var at := u.pos  # Fixed centre.
			var st: Array = a.get("turn_statuses", ["chill"])
			windup(sim, u, tele, 1)
			circle(sim, u, at, r, tele, func() -> void:
				pose(sim, u, 1, 0.6)
				if yr != null:
					yr.call("force_season", sim, s, float(a.get("turn_hold_s", 8.0)))
				if sim.record_events:
					sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
				for e: BattleUnit in in_circle(sim, u, at, r):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("turn_mult", 1.0)), true)
					CombatResolver.apply_status(sim, u, e, String(st[s % st.size()]), float(a.get("turn_status_s", 3.0))))
			return true
		"burial":
			var counts: Array = a.get("burials", [1])
			var r := float(a.get("burial_r_tiles", 1.4))  # Radius (tiles).
			var ok := KitMoves.barrage(sim, u, KitMoves.picks(sim, u, int(counts[mini(ph, counts.size()) - 1]), r * BoardData.TILE_PX), r,
					float(a.get("burial_tele_s", 1.2)), float(a.get("burial_mult", 1.0)), "buried", float(a.get("burial_s", 2.5)), "wild_bury", "")
			if ok:
				pose(sim, u, 2, float(a.get("burial_tele_s", 1.2)))
			return ok
		"call":
			KitMoves.call_in(sim, u, a.get("call", []), float(a.get("call_tele_s", 1.0)), float(a.get("call_gap_px", 26.0)))
			return true
	return false


func on_phase(sim: BattleSim, u: BattleUnit, phase: int) -> void:
	if phase != 3:
		return
	var order: Array = (u.kit_args.get("claims", []) as Array).duplicate()  # Act ids, shuffled once.
	for i in range(order.size() - 1, 0, -1):
		var j := sim.rng.randi_range(0, i)
		var t: Variant = order[i]
		order[i] = order[j]
		order[j] = t
	u.vars["claim_order"] = order
	u.vars["claim_i"] = 0
	u.vars["claim_next"] = sim.tick + ticks(float(u.kit_args.get("claim_first_s", 0.5)))


func step(sim: BattleSim, u: BattleUnit) -> void:
	super.step(sim, u)
	var c: ActRule = u.vars["claim"]  # The claim that holds, if any.
	if c != null:
		if sim.tick >= int(u.vars["claim_end"]):
			_end_claim(sim, u)
		else:
			c.step(sim)
		return
	var nx := int(u.vars["claim_next"])  # Tick of the next claim (-1 = not yet in phase 3).
	var order: Array = u.vars.get("claim_order", [])
	if nx < 0 or sim.tick < nx or order.is_empty():
		return
	var act_id := String(order[int(u.vars["claim_i"]) % order.size()])  # Whose rule.
	u.vars["claim_i"] = int(u.vars["claim_i"]) + 1
	var r := ActRule.for_fight(sim, act_id)
	if r == null:
		return
	r.setup(sim)
	if "_next" in r:  # Its first strike counted from tick 0: count it from now.
		r.set("_next", sim.tick + int(r.get("_next")))
	u.vars["claim"] = r
	u.vars["claim_end"] = sim.tick + ticks(float(u.kit_args.get("claim_s", 7.0)))
	if _year(sim) != null:
		_year(sim).call("claim", r)
	pose(sim, u, 1, 0.8)
	if sim.record_events:
		var rule_name := String(Campaign.act_row(act_id).get("rule", "")).get_slice(":", 0)  # The borrowed rule's name.
		sim.emit({"type": "rule", "src": u.id, "text": "The Last Claim: %s" % rule_name})
		sim.emit({"type": "fx", "src": u.id, "id": "abyssal_burst", "pos": u.pos, "size": 180.0})


## The fight's Turning Year rule (alone or in a Last Claim pair), or null.
static func _year(sim: BattleSim) -> ActRule:
	return ActRule.find(sim, "force_season")


## The claim that held ends: the rule is given back.
func _end_claim(sim: BattleSim, u: BattleUnit) -> void:
	u.vars["claim"] = null
	u.vars["claim_next"] = sim.tick + ticks(float(u.kit_args.get("claim_gap_s", 1.5)))
	if _year(sim) != null:
		_year(sim).call("claim", null)


func incoming(_sim: BattleSim, u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	return amount * float(u.kit_args.get("claim_mult", 1.0)) if u.vars.get("claim") != null else amount


func on_death(sim: BattleSim, u: BattleUnit) -> void:
	if u.vars.get("claim") != null:
		_end_claim(sim, u)
