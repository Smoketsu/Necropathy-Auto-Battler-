## The Winter Prince (the Fae Court's miniboss; Necropathy WinterPrinceKit,
## Gravewatch wild/winter_prince):
##   Winter — "a minute of winter" in the endless summer: once a fight he forces
##            Winter on the Turning Year for winter_s (the rule's force_season();
##            without that rule the special is skipped).
##   Breath — his frost breath: a cone of breath_r_tiles toward his target, then
##            damage and a freeze on every undead inside.
## No phases. kit_args: winter_s; breath_r_tiles, breath_half_deg, breath_tele_s,
## breath_mult, breath_freeze_s; BossKit's own. u.vars: "wintered" (1 once used).
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"winter":
			if ActRule.find(sim, "force_season") == null or int(u.vars.get("wintered", 0)) > 0:
				return false
			u.vars["wintered"] = 1
			pose(sim, u, 1, 0.8)
			ActRule.find(sim, "force_season").call("force_season", sim, 3, float(a.get("winter_s", 20.0)))
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "frost_nova", "pos": u.pos, "size": 160.0})
			return true
		"breath":
			var t := u.target  # Toward whom.
			if t == null or not t.alive:
				return false
			var r := float(a.get("breath_r_tiles", 3.5)) * BoardData.TILE_PX  # Reach (px).
			var half := deg_to_rad(float(a.get("breath_half_deg", 40.0)))  # Half-angle (rad).
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Fixed direction.
			var tele := float(a.get("breath_tele_s", 1.0))  # Wind-up (s).
			windup(sim, u, tele, 1)
			cone(sim, u, dir, r, half, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "frost_shatter", "pos": u.pos + dir * r * 0.5, "size": r})
				for e: BattleUnit in in_cone(sim, u, dir, r, half):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("breath_mult", 1.0)), true)
					CombatResolver.apply_status(sim, u, e, "freeze", float(a.get("breath_freeze_s", 1.2))))
			return true
	return false
