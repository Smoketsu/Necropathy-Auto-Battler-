## Trample Charge (Bonehorn Rite; Necropathy BonehornBehavior "trample_charge":
## a skeletal horned charger that tramples through packs and trots back): the
## Bonehorn picks the foe within range_tiles with the most foes round it
## (pack_r_tiles; at least min_foes, or an elite / miniboss / boss alone; ties
## by id), paws the ground (a line telegraph at its real width for
## telegraph_s), then charges through the pack and past_tiles beyond in run_s
## (BossKit.dash()): every foe it passes takes damage_mult and stun_s of stun.
## With roar_r_tiles > 0 (the Fossil Tyrant) it roars where it stops: every foe
## within roar_r_tiles is stunned roar_stun_s. rite_args: range_tiles,
## pack_r_tiles, past_tiles, roar_r_tiles (tiles); telegraph_s, run_s, stun_s,
## roar_stun_s (s); w_px (extra half width, px); min_foes (count); damage_mult.
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var pack_r := float(args.get("pack_r_tiles", 1.5)) * BoardData.TILE_PX  # Pack radius (px).
	var best: BattleUnit = null  # The pack's heart.
	var best_n := -1  # Foes round it.
	for e: BattleUnit in sim.foes_near(u.side, u.pos, float(args.get("range_tiles", 6.0)) * BoardData.TILE_PX):
		var n := sim.foes_near(u.side, e.pos, pack_r).size()
		if String(e.row.get("rank", "fodder")) != "fodder":
			n = maxi(n, int(args.get("min_foes", 3)))  # A big one alone is worth the run.
		if n > best_n:
			best_n = n
			best = e
	if best == null or best_n < int(args.get("min_foes", 3)):
		return false
	var dir := (best.pos - u.pos).normalized() if best.pos != u.pos else Vector2(float(u.facing), 0.0)  # The run.
	var to := (best.pos + dir * float(args.get("past_tiles", 2.0)) * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)
	var w := float(args.get("w_px", 8.0))  # Extra half width (px).
	var run_s := float(args.get("run_s", 0.5))  # The charge (s).
	var wait := float(args.get("telegraph_s", 0.45))  # Pawing (s).
	u.facing = 1 if dir.x >= 0.0 else -1
	BossKit.windup(sim, u, wait, 1)
	BossKit.line(sim, u, u.pos, to, (u.radius + w) * 2.0, wait, func() -> void:
		BossKit.dash(sim, u, to, run_s, w, u.damage * float(args.get("damage_mult", 2.0)), float(args.get("stun_s", 0.4)))
		var roar := float(args.get("roar_r_tiles", 0.0)) * BoardData.TILE_PX  # Fossil Tyrant roar (px; 0 = none).
		if roar > 0.0:
			sim.later(run_s + CombatData.DT, func() -> void:
				if not u.alive:
					return
				if sim.record_events:
					sim.emit({"type": "fx", "src": u.id, "id": "abyssal_burst", "pos": u.pos, "size": roar * 2.0})
					sim.emit({"type": "impact", "src": u.id, "pos": u.pos, "splash": roar, "rite": true})
				for e: BattleUnit in BossKit.in_circle(sim, u, u.pos, roar):
					CombatResolver.apply_status(sim, u, e, "stun", float(args.get("roar_stun_s", 0.8)))))
	return true
