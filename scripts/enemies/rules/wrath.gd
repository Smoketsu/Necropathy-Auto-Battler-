## Wrath of the Gods (Act VIII, the Olympian Republic; DECISIONS A8-1, picked from
## Necropathy's PantheonRules / DivineWrath for GDD §5.2's open row): the gods
## strike the field and hit BOTH armies. Every every_s seconds (every_full_s in
## waves 6-9, the rule at full strength; the first after first_s) two circles of
## r_tiles are telegraphed for tele_s at their real size: one on the densest knot
## of the whole field (where the two front lines grind) and one on the densest
## knot of the undead (the gods hate the walking dead). Every unit of either side
## still inside then takes hp_frac of its own max HP (x boss_mult on bosses and
## minibosses) as area damage with no attacker, and the stage's status for
## status_s. The stage row's "wrath" key names the god and its look:
## {"name": shown text, "fx": effect strip, "status": CombatData id ("" = none)}.
## rule_args: first_s, every_s, every_full_s, tele_s (s); r_tiles (tiles);
## hp_frac (0..1); boss_mult (0..1); status_s (s).
extends ActRule

## Tick of the next strike.
var _next: int = 0
## Seconds between strikes this fight.
var _every: float = 9.0
## The stage's god row ({name, fx, status}).
var _god: Dictionary = {}
## Strikes landed this fight (the autotest's line).
var strikes: int = 0
## Undead hits this fight (the autotest's line).
var hit_undead: int = 0
## Enemy hits this fight (the autotest's line).
var hit_enemy: int = 0


func setup(sim: BattleSim) -> void:
	_every = float(args.get("every_full_s", 7.0)) if full_strength() else float(args.get("every_s", 9.0))
	_next = BossKit.ticks(float(args.get("first_s", 4.0)))
	_god = Campaign.stage(sim.wave, act).get("wrath", {})


func step(sim: BattleSim) -> void:
	if sim.tick != _next:
		return
	_next = sim.tick + BossKit.ticks(_every)
	var r := float(args.get("r_tiles", 1.6)) * BoardData.TILE_PX  # Circle radius (px).
	var spots: Array[Vector2] = []  # Fixed strike points.
	for side: int in [-1, BattleUnit.UNDEAD]:
		var p: Variant = _densest(sim, side, r)
		if p != null and (spots.is_empty() or (p as Vector2).distance_to(spots[0]) > r):
			spots.append(p)
	if spots.is_empty():
		return
	var tele := float(args.get("tele_s", 1.4))  # Warning (s).
	if sim.record_events:
		sim.emit({"type": "rule", "src": -1, "text": String(_god.get("name", "Wrath of the Gods"))})
		for p: Vector2 in spots:
			sim.emit({"type": "telegraph", "src": -1, "shape": "circle", "pos": p, "r": r, "ticks": BossKit.ticks(tele)})
	sim.later(tele, func() -> void: _strike(sim, spots, r))


## The strike lands on `spots` (radius `r` px): both armies inside take it.
func _strike(sim: BattleSim, spots: Array[Vector2], r: float) -> void:
	strikes += 1
	var status := String(_god.get("status", ""))  # Its status ("" = none).
	for p: Vector2 in spots:
		if sim.record_events:
			sim.emit({"type": "fx", "src": -1, "id": String(_god.get("fx", "holy_impact")), "pos": p, "size": r * 2.2})
			sim.emit({"type": "impact", "src": -1, "pos": p, "splash": r, "rite": true})
		for u: BattleUnit in sim.units:
			if not u.alive or u.pos.distance_to(p) > r + u.radius:
				continue
			var big := String(u.row.get("rank", "")) in ["boss", "miniboss"]  # Gods spare their champions.
			CombatResolver.damage(sim, null, u, u.max_hp * float(args.get("hp_frac", 0.15)) * (float(args.get("boss_mult", 0.25)) if big else 1.0), true)
			if status != "":
				CombatResolver.apply_status(sim, null, u, status, float(args.get("status_s", 1.0)))
			if u.side == BattleUnit.UNDEAD:
				hit_undead += 1
			else:
				hit_enemy += 1


## Centre (px) of the living unit with the most living units within `r` px of
## it, of side `side` (-1 = both sides; ties by id); null when none.
static func _densest(sim: BattleSim, side: int, r: float) -> Variant:
	var best: Variant = null
	var best_n := -1
	for u: BattleUnit in sim.units:
		if not u.alive or (side >= 0 and u.side != side):
			continue
		var n := 0
		for o: BattleUnit in sim.units:
			if o.alive and (side < 0 or o.side == side) and o.pos.distance_to(u.pos) <= r:
				n += 1
		if n > best_n:
			best_n = n
			best = u.pos
	return best


func report() -> Dictionary:
	return {"wrath_strikes": strikes, "wrath_hit_undead": hit_undead, "wrath_hit_enemy": hit_enemy}
