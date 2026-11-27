## Hades, Lord of the Dead (the Asphodel Underworld's boss; Necropathy BossHades /
## Gravewatch pantheon/hades):
##   Fissures   — the ground splits in a row toward his target: fissures circles
##                (fissure_r_tiles, fissure_gap_px apart) for fissure_tele_s, then
##                x fissure_mult and a stun inside each.
##   Helm       — the Helm of Darkness: he fades for helm_s, taking helm_mult of
##                every hit.
##   The Ring   — (from phase 2) his Tartarus Wardens step up beside him (ring,
##                ring_kind, never more than ring_max standing).
##   Reclaiming — from phase 2, an undead that falls within claim_r_tiles of him
##                rises as his Claimed Shade (claim_kind) where it fell, at most
##                claim_max a fight: the dead belong to him.
## kit_args: fissures, fissure_r_tiles, fissure_gap_px, fissure_tele_s,
## fissure_mult, fissure_stun_s; helm_s, helm_mult; ring, ring_kind, ring_max,
## ring_tele_s, ring_gap_px; claim_r_tiles, claim_kind, claim_max; BossKit's own.
## u.vars: "helm_until" (tick the helm ends), "claimed" ({unit id: true}).
extends BossKit


func setup(sim: BattleSim, u: BattleUnit) -> void:
	super(sim, u)
	u.vars["helm_until"] = 0
	u.vars["claimed"] = {}


func start(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	var a := u.kit_args  # His numbers.
	match id:
		"fissures":
			if u.target == null or not u.target.alive:
				return false
			row_of_circles(sim, u, u.target.pos, int(a.get("fissures", 3)), float(a.get("fissure_gap_px", 40.0)),
					float(a.get("fissure_r_tiles", 1.2)) * BoardData.TILE_PX, float(a.get("fissure_tele_s", 1.3)),
					u.damage * float(a.get("fissure_mult", 1.8)), "stun", float(a.get("fissure_stun_s", 0.6)), "abyssal_burst")
			return true
		"helm":
			u.vars["helm_until"] = sim.tick + ticks(float(a.get("helm_s", 3.0)))
			pose(sim, u, 1, 0.6)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": "shadow_blast", "pos": u.pos, "size": u.radius * 4.0})
			return true
		"ring":
			var kind := String(a.get("ring_kind", "tartarus_warden"))  # His wardens.
			var n := mini(int(a.get("ring", 2)), int(a.get("ring_max", 3)) - _count(sim, u, kind))  # To call now.
			if n <= 0:
				return false
			return KitMoves.call_in(sim, u, [[kind, n]], float(a.get("ring_tele_s", 1.0)), float(a.get("ring_gap_px", 34.0))) > 0
	return false


## The kit's turns, then the Reclaiming (from phase 2).
func step(sim: BattleSim, u: BattleUnit) -> void:
	super(sim, u)
	if int(u.vars["phase"]) < 2:
		return
	var claimed: Dictionary = u.vars["claimed"]
	var r := float(u.kit_args.get("claim_r_tiles", 4.0)) * BoardData.TILE_PX  # Reach (px).
	for d: BattleUnit in sim.units:
		if claimed.size() >= int(u.kit_args.get("claim_max", 3)):
			return
		if not d.alive and d.side == BattleUnit.UNDEAD and d.expires == 0 and not claimed.has(d.id) and d.pos.distance_to(u.pos) <= r:
			claimed[d.id] = true
			sim.spawn(u.side, String(u.kit_args.get("claim_kind", "claimed_shade")), d.pos, u.damage / float(u.row["damage"]))


## The Helm of Darkness.
func incoming(sim: BattleSim, u: BattleUnit, _src: BattleUnit, amount: float) -> float:
	return amount * float(u.kit_args.get("helm_mult", 0.4)) if sim.tick < int(u.vars.get("helm_until", 0)) else amount


## Telegraphs `n` circles of radius `r` px in a row from `u` toward `toward`,
## `gap` px apart (the first one gap from `u`), for `tele` s (u in its wind-up);
## then `dmg` and `status` for `status_s` s on every foe inside each (effect
## strip `fx`). Shared with Moloch's fire waves.
static func row_of_circles(sim: BattleSim, u: BattleUnit, toward: Vector2, n: int, gap: float, r: float, tele: float,
		dmg: float, status: String, status_s: float, fx: String) -> void:
	var dir := (toward - u.pos).normalized() if toward != u.pos else Vector2(float(u.facing), 0.0)  # Row direction.
	windup(sim, u, tele, 1)
	for i in n:
		var at := (u.pos + dir * gap * float(i + 1)).clamp(BoardData.ARENA_RECT.position, BoardData.ARENA_RECT.end)  # Fixed point.
		circle(sim, u, at, r, tele, func() -> void:
			pose(sim, u, 3, 0.4)
			if sim.record_events:
				sim.emit({"type": "fx", "src": u.id, "id": fx, "pos": at, "size": r * 2.2})
				sim.emit({"type": "impact", "src": u.id, "pos": at, "splash": r, "rite": true})
			for e: BattleUnit in in_circle(sim, u, at, r):
				CombatResolver.damage(sim, u, e, dmg, true)
				if status_s > 0.0:
					CombatResolver.apply_status(sim, u, e, status, status_s))


## Living allies of `u` of kind `kind`.
static func _count(sim: BattleSim, u: BattleUnit, kind: String) -> int:
	var n := 0
	for o: BattleUnit in sim.units:
		if o.alive and o.side == u.side and o.kind == kind:
			n += 1
	return n
