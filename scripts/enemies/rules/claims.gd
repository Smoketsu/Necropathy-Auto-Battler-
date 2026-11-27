## Claims (Act XI, the Ancient Eye; GDD §5.2 "your fallen units rise as hostile
## Drowned Thralls"; Necropathy's EyeClaims): the Eye fights the necromancer for
## the dead. An undead that falls within claim_r_tiles of a living claimer (a
## row with "claimer": true; in waves 6-9 with all_full, any enemy) is claimed:
## its body lies drowned for rise_s (a circle at its real size), then rises as a
## hostile Drowned Thrall (thrall_kind) where it fell, wearing the fallen unit's
## look (its sprite, the drowned tint), at thrall_hp x the claimer's growth, and
## crumbles after life_s. Killed by the undead, the thrall's soul comes home:
## +soul_back on the Soul meter (Necropathy: "its soul is Dread Rally charge").
## At most max_thralls a fight (max_thralls_full in waves 6-9). Summoned undead
## (Risen) and charmed units are never claimed. While a body lies drowned the
## fight is not won (sim.pending). A "rule" event names it once.
## rule_args: claim_r_tiles (tiles), all_full (bool), thrall_kind (EnemyData
## kind), thrall_hp (x), life_s, rise_s (s), max_thralls, max_thralls_full
## (count), soul_back (Soul meter points), tint (Color, view only).
## Counters: "claimed" (thralls risen), "thralls_slain", "souls_home" (meter points).
extends ActRule

## Thralls raised this fight.
var _raised: int = 0
## The rule's banner was shown this fight.
var _told: bool = false


func on_kill(sim: BattleSim, src: BattleUnit, dst: BattleUnit, _area: bool) -> void:
	if dst.side == BattleUnit.ENEMY:
		if dst.kind == String(args.get("thrall_kind", "eye_thrall")) and src != null and src.side == BattleUnit.UNDEAD:
			_soul_home(sim)
		return
	if dst.expires > 0 or dst.vars.has("charm_home"):
		return
	var cap := int(args.get("max_thralls_full", 6)) if full_strength() else int(args.get("max_thralls", 4))  # Thralls this fight.
	if _raised >= cap:
		return
	var claimer := _claimer(sim, dst.pos)  # Who takes the body.
	if claimer == null:
		return
	_raised += 1
	var at := dst.pos  # Where it fell.
	var look := String(dst.row.get("sprite", ""))  # The body it will wear.
	var mult := float(args.get("thrall_hp", 0.6)) * claimer.damage / maxf(0.001, float(claimer.row["damage"]))  # Its strength.
	var wait := float(args.get("rise_s", 1.0))  # Drowned this long (s).
	sim.pending += 1
	if sim.record_events:
		if not _told:
			_told = true
			sim.emit({"type": "rule", "src": claimer.id, "text": "Claims: the dead rise for the Eye"})
		sim.emit({"type": "telegraph", "src": claimer.id, "shape": "circle", "pos": at, "r": dst.radius + 8.0, "ticks": BossKit.ticks(wait)})
		sim.emit({"type": "fx", "src": claimer.id, "id": "drowned_tendrils", "pos": at, "size": dst.radius * 4.0})
	sim.later(wait, func() -> void:
		sim.pending -= 1
		if sim.done:
			return
		var idx := sim.units.size() + sim._spawns.size()  # The thrall's id once it joins (spawns join in order).
		sim.spawn(BattleUnit.ENEMY, String(args.get("thrall_kind", "eye_thrall")), at, mult, float(args.get("life_s", 15.0)))
		count("claimed", 1.0)
		if sim.record_events:
			sim.emit({"type": "fx", "src": -1, "id": "tide_splash", "pos": at, "size": 48.0})
		sim.later(CombatData.DT, func() -> void:  # It has joined: it wears the body (view only: row sprite + tint).
			if idx < sim.units.size() and look != "":
				var t := sim.units[idx]
				t.row = t.row.duplicate()
				t.row["sprite"] = look
				t.row["tint"] = args.get("tint", Color.WHITE)))


## The living claimer nearest to `p` within reach (ties by id); null when none.
func _claimer(sim: BattleSim, p: Vector2) -> BattleUnit:
	var r := float(args.get("claim_r_tiles", 3.5)) * BoardData.TILE_PX  # Reach (px).
	var any := full_strength() and bool(args.get("all_full", false))  # Every enemy claims.
	var best: BattleUnit = null
	var best_d := INF
	for e: BattleUnit in sim.foes_near(BattleUnit.UNDEAD, p, r):
		if any or bool(e.row.get("claimer", false)):
			var d := e.pos.distance_to(p)
			if d < best_d:
				best_d = d
				best = e
	return best


## A slain thrall's soul comes home: Soul meter points (x the meter's gain), capped.
func _soul_home(sim: BattleSim) -> void:
	count("thralls_slain", 1.0)
	if sim.soul >= UltimateData.SOUL_MAX:
		return
	var add := minf(UltimateData.SOUL_MAX - sim.soul, float(args.get("soul_back", 20.0)) * sim.soul_gain)  # Points gained.
	sim.soul += add
	count("souls_home", add)
	if sim.soul >= UltimateData.SOUL_MAX:
		sim.soul_fills += 1
