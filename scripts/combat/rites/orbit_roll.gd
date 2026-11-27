## Orbit and Roll (Bound Ophan Rite; Necropathy BoundOphanBehavior "orbit_roll":
## the wheel circles the ring for roll_orbit s, then rolls straight through the
## pack and on beyond it, striking each foe once a roll): with a pack within
## range_tiles (the foe with the most others within pack_r_tiles), the wheel
## winds up spinning for orbit_s (its path shown as a violet lane), then rolls
## through that foe to roll_past_px beyond it in roll_s: every foe it passes
## takes damage_mult x its damage and a stun_s stun (BossKit.dash). With
## roll_back 1 (the Throne of Bones) it rolls back the way it came, striking
## each foe once more. rite_args: range_tiles, pack_r_tiles (tiles); orbit_s,
## roll_s (s); roll_past_px, roll_w_px (extra half width px); damage_mult,
## stun_s (s; halved on bosses); roll_back (0 / 1).
extends Rite


func cast(sim: BattleSim, u: BattleUnit, args: Dictionary) -> bool:
	var pr := float(args.get("pack_r_tiles", 1.6)) * BoardData.TILE_PX  # Pack radius (px).
	var best: BattleUnit = null  # Heart of the pack.
	var best_n := 0  # Foes around it.
	for e: BattleUnit in sim.foes_near(u.side, u.pos, float(args.get("range_tiles", 8.0)) * BoardData.TILE_PX):
		var n := sim.foes_near(u.side, e.pos, pr).size()
		if n > best_n:
			best_n = n
			best = e
	if best == null:
		return false
	var from := u.pos  # Where the roll starts (fixed).
	var dir := (best.pos - from).normalized() if best.pos != from else Vector2(float(u.facing), 0.0)  # Roll direction.
	var to := (best.pos + dir * float(args.get("roll_past_px", 48.0))).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # Roll end.
	var orbit := float(args.get("orbit_s", 0.6))  # Spin-up (s).
	var roll := float(args.get("roll_s", 0.5))  # One pass (s).
	var hw := float(args.get("roll_w_px", 8.0))  # Extra half width (px).
	var dmg := u.damage * float(args.get("damage_mult", 2.0))  # Per foe per pass.
	var stun := float(args.get("stun_s", 0.0))  # Stun per strike (s).
	var back := int(args.get("roll_back", 0)) > 0  # Throne of Bones: the return pass.
	BossKit.windup(sim, u, orbit, 1)
	if sim.record_events:
		sim.emit({"type": "telegraph", "src": u.id, "shape": "line", "pos": from, "to": to, "r": u.radius + hw, "ticks": BossKit.ticks(orbit), "friendly": true})
	sim.later(orbit, func() -> void:
		if not u.alive:
			return
		BossKit.dash(sim, u, to, roll, hw, dmg, stun)
		if back:
			sim.later(roll + CombatData.DT, func() -> void:
				if u.alive:
					BossKit.dash(sim, u, from, roll, hw, dmg, stun)))
	return true
