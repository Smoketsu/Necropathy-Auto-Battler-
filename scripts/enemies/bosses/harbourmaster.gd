## The Harbourmaster (Gullhaven Harbour's miniboss; Necropathy HarbourmasterKit):
##   Hurl  — he hurls his chained anchor down a line through the undead deepest
##           in their lines (hurl_len_tiles long, hurl_w_px wide): x hurl_mult
##           and a stun on everyone it crosses.
##   Sweep — the anchor swung round him (KitMoves.slam()): x sweep_mult.
## kit_args: hurl_len_tiles, hurl_w_px, hurl_tele_s, hurl_mult, hurl_stun_s;
## sweep_r_tiles, sweep_tele_s, sweep_mult; BossKit's own.
extends BossKit


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"hurl":
			return throw_line(sim, u, deepest(sim, u), float(a.get("hurl_len_tiles", 9.0)), float(a.get("hurl_w_px", 20.0)),
					float(a.get("hurl_tele_s", 0.9)), float(a.get("hurl_mult", 1.6)), "stun", float(a.get("hurl_stun_s", 1.2)), "tide_splash")
		"sweep":
			return KitMoves.slam(sim, u, float(a.get("sweep_r_tiles", 2.4)), float(a.get("sweep_tele_s", 1.0)),
					float(a.get("sweep_mult", 1.8)), "stun", 0.0, "golem_slam")
	return false


## A telegraphed line from `u` through `t` (`len_tiles` long, `w` px wide, wind-up
## `tele` s): x`mult` damage and `status` for `status_s` s on every foe crossing it,
## the `fx` strip along it. False without a target. Shared by the Act XI kits.
static func throw_line(sim: BattleSim, u: BattleUnit, t: BattleUnit, len_tiles: float, w: float, tele: float, mult: float,
		status: String, status_s: float, fx: String) -> bool:
	if t == null or not t.alive:
		return false
	var dir := (t.pos - u.pos).normalized() if t.pos != u.pos else Vector2(float(u.facing), 0.0)  # Aim.
	var to := (u.pos + dir * len_tiles * BoardData.TILE_PX).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # End.
	var from := u.pos  # Start (fixed).
	windup(sim, u, tele, 1)
	line(sim, u, from, to, w, tele, func() -> void:
		pose(sim, u, 3, 0.5)
		if sim.record_events:
			sim.emit({"type": "fx", "src": u.id, "id": fx, "pos": from.lerp(to, 0.5), "size": w * 3.0})
		for e: BattleUnit in in_line(sim, u, from, to, w * 0.5):
			CombatResolver.damage(sim, u, e, u.damage * mult, true)
			if status_s > 0.0:
				CombatResolver.apply_status(sim, u, e, status, status_s))
	return true
