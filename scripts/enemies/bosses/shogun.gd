## Shogun Kurogane (Castle Kurogane's boss; Necropathy / Gravewatch shogunate/shogun):
##   Regiment — (phases 1-2) rally marks beside him, then the next of his
##              regiments marches in (kit_args "regiments", in turn).
##   Iai      — the Draw: a thin white line through his target, then one cut
##              along it (emits "draw" for the view's white cut line).
##   Guard    — phase 2: "his army is his health bar": he takes guard_mult of
##              every hit while any of his soldiers stands.
##   The Duel — phase 3: no more regiments; he cuts twice as often
##              (phase_cooldown), every blow in his iai stance (pose 3 "duel").
## kit_args: regiments ([[kind, n], ...]), squad_tele_s, squad_gap_px; guard_mult;
## iai_len_tiles, iai_w_px, iai_tele_s, iai_mult; BossKit's own.
## u.vars: "regiment" (index of the next regiment).
extends BossKit


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super.setup(sim, u)
	u.vars["regiment"] = 0


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"regiment":
			var list: Array = a.get("regiments", [])
			if int(u.vars["phase"]) >= 3 or list.is_empty():
				return false
			var k := int(u.vars["regiment"]) % list.size()  # This regiment.
			u.vars["regiment"] = k + 1
			var squad: Array = [list[k]]
			return KitMoves.call_in(sim, u, squad, float(a.get("squad_tele_s", 1.0)), float(a.get("squad_gap_px", 30.0))) > 0
		"iai":
			var t := u.target  # Through it.
			if t == null or not t.alive:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Cut direction.
			var from := u.pos  # Line start.
			var to := (from + dir * float(a.get("iai_len_tiles", 6.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # Line end.
			var w := float(a.get("iai_w_px", 22.0))  # Width (px).
			var tele := float(a.get("iai_tele_s", 0.8))  # Hand on the hilt (s).
			windup(sim, u, tele, 3)
			line(sim, u, from, to, w, tele, func() -> void:
				pose(sim, u, 3, 0.5)
				if sim.record_events:
					sim.emit({"type": "draw", "src": u.id, "from": from, "to": to})
				for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
					CombatResolver.damage(sim, u, e, u.damage * float(a.get("iai_mult", 1.0)), true))
			return true
	return false


## Guard (phase 2): a soldier standing takes the blows for him.
func incoming(sim: BattleSim, u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	if int(u.vars.get("phase", 1)) != 2:
		return amount
	for o: BattleUnit in sim.units:
		if o.alive and o.side == u.side and o != u:
			return amount * float(u.kit_args.get("guard_mult", 1.0))
	return amount
