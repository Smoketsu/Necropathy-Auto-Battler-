## Descent: the wave loop glue (GDD §2.1, §2.2). Turns a RunState into a
## BattleSim (the undead board through unit_mult(), the ONE place a unit's
## multipliers are composed; the enemies through FormationBuilder), and
## applies the result: a win pays Bone (a loss only before the first win,
## DECISIONS R8) and advances the wave (or replays it in
## Farm mode); a loss drops back one wave and turns Farm mode on until push().
## Works stepped (a view calls begin(), owns and steps the sim, then
## finish(sim)) and headless (play()).
class_name Descent
extends RefCounted


## HP and damage multiplier of owned unit `u` in `s`: stars x class level.
## Later multipliers (Soul Ash, relics, Commanders) are extra factors HERE.
static func unit_mult(s: RunState, u: Dictionary) -> float:
	return ShopData.STAR_MULT[int(u["stars"])] * Economy.class_level_mult(s.class_level(String(u["kind"])))


## BattleSim board entries {kind, cell, mult} of `s`'s board, in uid order.
static func sim_board(s: RunState) -> Array:
	var out: Array = []
	for u: Dictionary in s.board_units():
		out.append({"kind": String(u["kind"]), "cell": RunState.cell_of(u), "mult": unit_mult(s, u)})
	return out


## The enemy board of the next fight.
static func enemy_board(s: RunState) -> Array:
	return FormationBuilder.build(Economy.act_table(s.wave), s.wave, s.run_seed)


## The next fight, ready to step (the caller may turn on record_events).
static func begin(s: RunState) -> BattleSim:
	return BattleSim.new(sim_board(s), enemy_board(s), s.run_seed, s.wave)


## Applies a finished fight `sim` (of wave s.wave) to `s` and rolls the shop.
## Returns {"wave", "won", "bone", "first_boss", "farm"} (farm = the mode after it).
static func finish(s: RunState, sim: BattleSim) -> Dictionary:
	var w := s.wave  # Wave just fought.
	var won := sim.winner == BattleUnit.UNDEAD
	var first_boss := won and Economy.is_boss_wave(w) and not s.bosses_cleared.has(w)
	var pay := 0  # Bone paid.
	s.fights += 1
	if won:
		s.wins += 1
		pay = Economy.bone_reward(w, first_boss)
		s.bone += pay
		s.bone_earned += pay
		s.best_wave = maxi(s.best_wave, w)
		if first_boss:
			s.bosses_cleared.append(w)
			s.free_rolls += 1
		if not s.farm:
			s.wave = w + 1
	else:
		s.losses += 1
		pay = Economy.loss_reward(w, s.best_wave)
		s.bone += pay
		s.bone_earned += pay
		s.wave = maxi(1, w - 1)
		s.farm = true
	Shop.after_wave(s)
	# shortcut: two units targeting each other form a RefCounted cycle that
	# outlives the sim (a leak); break it here until BattleSim clears it itself.
	for u: BattleUnit in sim.units:
		u.target = null
	return {"wave": w, "won": won, "bone": pay, "first_boss": first_boss, "farm": s.farm}


## Plays the next fight headless and applies it (see finish()).
static func play(s: RunState) -> Dictionary:
	var sim := begin(s)
	sim.run()
	return finish(s, sim)


## Leaves Farm mode: the next fight is the first unbeaten wave.
static func push(s: RunState) -> void:
	s.farm = false
	s.wave = s.best_wave + 1
