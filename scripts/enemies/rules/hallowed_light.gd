## Hallowed Light (Act X, the Celestial Host; Necropathy's HallowedLight,
## Gravewatch's rules/host/hallowed_light.gd; DECISIONS A10-1): shafts of light
## sweep across the arena. Every every_s seconds (every_full_s in waves 6-9, the
## rule at full strength; first at first_s) a shaft shows where it enters for
## warn_s, then burns and sweeps across the whole arena at speed_px px/s. An
## undead standing inside a burning shaft deals x weaken damage (ONE resolver
## factor, hit()), so the formation's rows and columns matter: a crowded row
## loses its damage all at once. Orientation in turn from `axes` (`axes_full` in
## waves 6-9): 0 = a band across the depth (constant x) sweeping row by row,
## left to right then right to left; 1 = a band along the front (constant y)
## sweeping column by column, top to bottom then bottom to top. Shafts are
## computed from sim.tick only (no RNG). Emits "shaft" {src -1, axis, from, to,
## w, warn (ticks), ticks (sweep ticks)} when a shaft is born, for the view.
## rule_args: first_s, every_s, every_full_s, warn_s (s); speed_px (px/s),
## width_px (px), weaken (0..1), axes, axes_full (Arrays of 0 / 1).
## Counters: "shafts" (shafts born), "undead_hits" (undead hits seen), "light_hits" (of those, dimmed).
extends ActRule

## Live shafts: Array of {axis: int, from: float, to: float (px on its axis),
## burn: int (tick it starts burning), end: int (tick it has crossed)}.
var shafts: Array = []
## Tick the next shaft is born.
var next_tick: int = 0
## Shafts born this fight (picks the axis and direction in turn).
var born: int = 0


func setup(_sim: BattleSim) -> void:
	next_tick = BossKit.ticks(float(args.get("first_s", 3.0)))


func step(sim: BattleSim) -> void:
	for i in range(shafts.size() - 1, -1, -1):
		if sim.tick >= int(shafts[i]["end"]):
			shafts.remove_at(i)
	if sim.tick < next_tick:
		return
	next_tick = sim.tick + BossKit.ticks(float(args.get("every_full_s" if full_strength() else "every_s", 9.0)))
	var axes: Array = args.get("axes_full" if full_strength() else "axes", [0])
	var axis := int(axes[born % axes.size()])  # This shaft's orientation.
	var r := BoardData.ARENA_RECT  # The arena.
	var w := float(args.get("width_px", 64.0))  # Width (px).
	var lo := (r.position.x if axis == 0 else r.position.y) - w * 0.5  # Start just outside one edge (px).
	var hi := (r.end.x if axis == 0 else r.end.y) + w * 0.5  # ...and end just outside the other.
	var forward := (born / axes.size()) % 2 == 0  # Alternate the sweep direction per axis.
	var from := lo if forward else hi
	var to := hi if forward else lo
	var warn := BossKit.ticks(float(args.get("warn_s", 1.5)))  # Warning (ticks).
	var sweep := BossKit.ticks(absf(to - from) / maxf(1.0, float(args.get("speed_px", 70.0))))  # Crossing (ticks).
	shafts.append({"axis": axis, "from": from, "to": to, "burn": sim.tick + warn, "end": sim.tick + warn + sweep})
	born += 1
	count("shafts", 1.0)
	if sim.record_events:
		if born == 1:  # The first shaft names the rule (the view's banner).
			sim.emit({"type": "rule", "src": -1, "text": String(Campaign.act_row(act).get("rule", "")).get_slice(":", 0)})
		sim.emit({"type": "shaft", "src": -1, "axis": axis, "from": from, "to": to, "w": w, "warn": warn, "ticks": sweep})


## True when arena point `p` stands inside a burning shaft at the current tick.
func in_light(sim: BattleSim, p: Vector2) -> bool:
	var half := float(args.get("width_px", 64.0)) * 0.5  # Half width (px).
	for s: Dictionary in shafts:
		var b := int(s["burn"])  # Burn start (tick).
		if sim.tick < b:
			continue
		var f := float(sim.tick - b) / float(maxi(1, int(s["end"]) - b))  # Fraction swept.
		var c := lerpf(float(s["from"]), float(s["to"]), f)  # Centre line now (px).
		if absf((p.x if int(s["axis"]) == 0 else p.y) - c) <= half:
			return true
	return false


func hit(sim: BattleSim, src: BattleUnit, _dst: BattleUnit, amount: float) -> float:
	if src.side != BattleUnit.UNDEAD:
		return amount
	count("undead_hits", 1.0)
	if shafts.is_empty() or not in_light(sim, src.pos):
		return amount
	count("light_hits", 1.0)
	return amount * float(args.get("weaken", 1.0))
