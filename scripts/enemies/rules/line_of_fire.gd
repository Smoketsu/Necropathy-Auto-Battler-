## Line of Fire (Act XII, the Electronic Empire; DECISIONS A12-1, picked from
## Necropathy's EmpireRules for GDD §5.2's open row): every Empire shot stops on
## the first undead in its line. Each tick, every enemy shot in flight that is
## not a blast (blasts arc over the front, as Necropathy's arcing shots ignore
## the rule) looks down its line from where it flies to its target: an undead
## body within its radius + block_px of that line, nearer than the target,
## takes the shot instead (the reservation moves with it). So the front row
## shields the back. The Empire's guns also hit hard: every hit by an enemy
## shooter (row attack "shot" / "blast") is x shot_mult (x shot_mult_full in
## waves 6-9, the rule at full strength). A "rule" event names it once.
## rule_args: block_px (px), shot_mult, shot_mult_full (x).
## Counters: "shielded" (shots that stopped on a nearer undead).
extends ActRule

## The rule's banner was shown this fight.
var _told: bool = false


func step(sim: BattleSim) -> void:
	var pad := float(args.get("block_px", 6.0))  # Extra half width of a line (px).
	for s: BattleShot in sim.shots:
		if not s.alive or s.splash > 0.0 or s.src.side != BattleUnit.ENEMY or not s.dst.alive or s.dst.side != BattleUnit.UNDEAD:
			continue
		var to := s.dst.pos  # The line's end.
		var seg := to - s.pos  # Along the line.
		var len2 := seg.length_squared()  # Its length squared (px^2).
		if len2 < 1.0:
			continue
		var best: BattleUnit = null  # First body in the line.
		var best_t := 1.0  # Its place along the line (0 = the shot, 1 = the target).
		for u: BattleUnit in sim.units:
			if not u.alive or u.side != BattleUnit.UNDEAD or u == s.dst:
				continue
			var t := clampf((u.pos - s.pos).dot(seg) / len2, 0.0, 1.0)  # Nearest point on the line.
			if t < best_t and (s.pos + seg * t).distance_to(u.pos) <= u.radius + pad:
				best_t = t
				best = u
		if best == null:
			continue
		s.dst.incoming = maxf(0.0, s.dst.incoming - s.reserved)
		s.dst = best
		s.aim = best.pos
		best.incoming += s.reserved
		count("shielded", 1.0)
		if sim.record_events and not _told:
			_told = true
			sim.emit({"type": "rule", "src": s.src.id, "text": "Line of Fire"})


func hit(_sim: BattleSim, src: BattleUnit, _dst: BattleUnit, amount: float) -> float:
	if src.side != BattleUnit.ENEMY or not String(src.row.get("attack", "")) in ["shot", "blast"]:
		return amount
	return amount * float(args.get("shot_mult_full", 1.35) if full_strength() else args.get("shot_mult", 1.15))
