## The Gatekeeper (the Burning Gate's miniboss; Necropathy / Gravewatch
## inferno/gatekeeper, a chained giant):
##   Chains — a chain flung at the undead deepest in their lines: a thin line
##            from him for chain_tele_s, then it binds (x chain_mult, a stun of
##            chain_stun_s) everything it crosses.
##   Coffle — he hauls in a coffle of the damned: `coffle` x coffle_kind beside
##            him (KitMoves.call_in), never more than coffle_max standing.
## No phases. kit_args: chain_len_tiles, chain_w_px, chain_tele_s, chain_mult,
## chain_stun_s; coffle, coffle_kind, coffle_max, coffle_tele_s, coffle_gap_px; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"chains":
			var t := deepest(sim, u)  # The back line.
			if t == null:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Throw direction.
			var to := (u.pos + dir * float(a.get("chain_len_tiles", 9.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
			var from := u.pos  # Fixed start.
			var w := float(a.get("chain_w_px", 14.0))  # Width (px).
			windup(sim, u, float(a.get("chain_tele_s", 1.0)), 1)
			line(sim, u, from, to, w, float(a.get("chain_tele_s", 1.0)), func() -> void:
				pose(sim, u, 3, 0.4)
				if sim.record_events:
					sim.emit({"type": "draw", "src": u.id, "from": from, "to": to})
				for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("chain_mult", 1.3)), true)
					CombatResolver.apply_status(sim, u, e, "stun", float(a.get("chain_stun_s", 1.2))))
			return true
		"coffle":
			var kind := String(a.get("coffle_kind", "damned"))  # Who he hauls.
			var n := 0
			for o: BattleUnit in sim.units:
				if o.alive and o.side == u.side and o.kind == kind:
					n += 1
			var want := mini(int(a.get("coffle", 3)), int(a.get("coffle_max", 5)) - n)  # To call now.
			if want <= 0:
				return false
			return KitMoves.call_in(sim, u, [[kind, want]], float(a.get("coffle_tele_s", 1.0)), float(a.get("coffle_gap_px", 28.0))) > 0
	return false
