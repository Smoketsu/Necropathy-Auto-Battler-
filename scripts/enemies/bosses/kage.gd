## Kage, Mistress of the Hidden Hand (the Burning Province's boss; Necropathy / Gravewatch shogunate/kage):
##   Split         — rally marks beside her, then shadows of Kage step out
##                   (clones [per phase], never more than clone_max standing).
##   Shadow Strike — a thin line from her to the undead deepest in their lines,
##                   then she darts along it, cutting everything she passes.
##   Smoke         — (from phase 2) a smoke bomb on the densest knot: a circle,
##                   then damage and a weaken (blinded).
##   Hidden Hand   — from phase 2 she takes hidden_mult of every hit while one of
##                   her shadows stands ("only light shows her true").
## kit_args: clones ([per phase]), clone_kind, clone_gap_px, clone_tele_s,
## clone_max; hidden_mult; strike_tele_s, strike_s, strike_w_px, strike_mult;
## smoke_r_tiles, smoke_tele_s, smoke_mult, smoke_weaken_s; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # Her numbers.
	match id:
		"split":
			var counts: Array = a.get("clones", [2])
			var want := int(counts[mini(int(u.vars["phase"]), counts.size()) - 1])  # Shadows this phase.
			var n := mini(want, int(a.get("clone_max", 4)) - _shadows(sim, u))  # To call now.
			if n <= 0:
				return false
			var squad: Array = [[String(a.get("clone_kind", "kage_clone")), n]]
			return KitMoves.call_in(sim, u, squad, float(a.get("clone_tele_s", 0.8)), float(a.get("clone_gap_px", 36.0))) > 0
		"shadow_strike":
			var t := deepest(sim, u)  # The back line.
			if t == null:
				return false
			var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Dart direction.
			var to := (t.pos + dir * (t.radius + u.radius)).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # Past the victim.
			var w := float(a.get("strike_w_px", 8.0))  # Extra half width (px).
			var tele := float(a.get("strike_tele_s", 0.8))  # Wind-up (s).
			windup(sim, u, tele, 3)
			line(sim, u, u.pos, to, (u.radius + w) * 2.0, tele, func() -> void:
				dash(sim, u, to, float(a.get("strike_s", 0.3)), w, u.damage * float(a.get("strike_mult", 1.0))))
			return true
		"smoke":
			var r := float(a.get("smoke_r_tiles", 1.8)) * BoardData.TILE_PX  # Radius (px).
			var t := densest(sim, u, r)  # Aim.
			if t == null:
				return false
			var picks: Array[BattleUnit] = [t]
			if not KitMoves.barrage(sim, u, picks, float(a.get("smoke_r_tiles", 1.8)), float(a.get("smoke_tele_s", 1.2)),
					float(a.get("smoke_mult", 1.0)), "weaken", float(a.get("smoke_weaken_s", 0.0)), "spore_cloud", ""):
				return false
			return true
	return false


## Hidden Hand: a standing shadow guards her (from phase 2).
func incoming(sim: BattleSim, u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	if int(u.vars.get("phase", 1)) >= 2 and _shadows(sim, u) > 0:
		return amount * float(u.kit_args.get("hidden_mult", 1.0))
	return amount


## Her shadows standing.
func _shadows(sim: BattleSim, u: BattleUnit) -> int:
	var kind := String(u.kit_args.get("clone_kind", "kage_clone"))  # Shadow kind.
	var n := 0
	for o: BattleUnit in sim.units:
		if o.alive and o.side == u.side and o.kind == kind:
			n += 1
	return n
