## The escalation clock (Act IV, the Last Line; DECISIONS A4-1, picked from
## Necropathy's Last Line rules for GDD §5.2's open row): the city answers the
## dead in rising order, gangs -> police -> army -> heroes. Each fight calls the
## stage's next tiers as reinforcements (stage row "calls", in order): the first
## `calls` of them (`calls_full` in waves 6-9), the i-th arriving call_at_s[i]
## seconds in, behind the enemy grid. The arrival points are telegraphed warn_s
## before; a "rule" {text} event names the tier for the view. Squads carry the
## wave's growth (the multiplier of the fight's first enemy).
## rule_args: call_at_s ([s per call]), calls, calls_full, warn_s (s), rear_px
## (px behind the centre line), gap_px (px between squad members along the front).
extends ActRule

## Calls of this fight: Array of {"tier": String, "squad": [kind, ...], "at": tick}.
var _calls: Array = []
## HP / damage multiplier of the reinforcements (the wave's growth).
var _mult: float = 1.0
## Unit id that "owns" the telegraphs (the fight's first enemy; the view's side colour).
var _owner: int = -1
## Reinforcements that arrived this fight (the autotest's line).
var arrived: int = 0
## Calls made this fight (the autotest's line).
var called: int = 0


func setup(sim: BattleSim) -> void:
	for u: BattleUnit in sim.units:
		if u.side == BattleUnit.ENEMY:
			_mult = u.max_hp / float(u.row["hp"])
			_owner = u.id
			break
	var stage := Campaign.stage(sim.wave, act)  # This fight's stage.
	var list: Array = stage.get("calls", [])
	var times: Array = args.get("call_at_s", [])
	var n := mini(int(args.get("calls_full", 1)) if full_strength() else int(args.get("calls", 1)), mini(list.size(), times.size()))
	for i in n:
		var c: Dictionary = list[i]
		_calls.append({"tier": String(c["tier"]), "squad": c["squad"], "at": BossKit.ticks(float(times[i]))})


func step(sim: BattleSim) -> void:
	if _owner < 0:
		return
	var warn := BossKit.ticks(float(args.get("warn_s", 1.0)))  # Telegraph lead (ticks).
	for c: Dictionary in _calls:
		var at := int(c["at"])
		if sim.tick == at - warn:
			called += 1
			if sim.record_events:
				sim.emit({"type": "rule", "src": _owner, "text": String(c["tier"])})
				for p: Vector2 in _spots(c["squad"].size()):
					sim.emit({"type": "telegraph", "src": _owner, "shape": "circle", "pos": p, "r": 14.0, "ticks": warn})
		elif sim.tick == at:
			var spots := _spots(c["squad"].size())
			for i in spots.size():
				sim.spawn(BattleUnit.ENEMY, String(c["squad"][i]), spots[i], _mult)
				arrived += 1


## Arrival points of a squad of `n`, centred along the front behind the enemy grid.
func _spots(n: int) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var gap := float(args.get("gap_px", 30.0))  # Spacing (px).
	for i in n:
		out.append(BoardData.ARENA_CENTRE + Vector2(float(args.get("rear_px", 200.0)), (float(i) - float(n - 1) * 0.5) * gap))
	return out


func report() -> Dictionary:
	return {"escalation_calls": called, "reinforcements": arrived}
