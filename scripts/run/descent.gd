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
## Later multipliers common to HP and damage (relics, Commanders) are extra
## factors HERE; the Ossuary's HP-only / damage-only ones come from s.meta in sim_board().
static func unit_mult(s: RunState, u: Dictionary) -> float:
	return ShopData.STAR_MULT[int(u["stars"])] * Economy.class_level_mult(s.class_level(String(u["kind"])))


## BattleSim board entries {kind, cell, mult, stars} of `s`'s board, in uid
## order (stars feed the Bonds, which need 2; mult stays unit_mult()'s alone).
## The meta layer's HP-only / damage-only / armour / Rite factors ride along
## as hp_mult, dmg_mult, armour_add and rite_gain, all from s.meta (neutral
## values change nothing in the sim).
static func sim_board(s: RunState) -> Array:
	var out: Array = []
	var classes: Dictionary = {}  # Distinct classes on the board (Commander's Presence).
	for u: Dictionary in s.board_units():
		classes[String(u["kind"])] = true
	var hp := s.meta.unit_hp_mult()  # Necrotic Marrow.
	var dmg := s.meta.unit_dmg_mult(classes.size())  # Sharpened Bones x Commander's Presence.
	for u: Dictionary in s.board_units():
		out.append({"kind": String(u["kind"]), "cell": RunState.cell_of(u), "mult": unit_mult(s, u), "stars": int(u["stars"]),
				"hp_mult": hp, "dmg_mult": dmg, "armour_add": s.meta.armour_add(), "rite_gain": s.meta.rite_gain()})
	return out


## The enemy board of the next fight (difficulty and Oath applied here, the one place).
static func enemy_board(s: RunState) -> Array:
	var out := FormationBuilder.build("", s.wave, s.run_seed)  # Campaign order.
	var em := s.meta.enemy_mult()  # Difficulty x Oath.
	if em != 1.0:
		for e: Dictionary in out:
			e["mult"] = float(e["mult"]) * em
	return out


## The next fight, ready to step (the caller may turn on record_events).
static func begin(s: RunState) -> BattleSim:
	var sim := BattleSim.new(sim_board(s), enemy_board(s), s.run_seed, s.wave)
	sim.last_rites = s.meta.last_rites()
	return sim


## Applies a finished fight `sim` (of wave s.wave) to `s` and rolls the shop.
## Returns {"wave", "won", "bone", "first_boss", "farm"} (farm = the mode after it).
static func finish(s: RunState, sim: BattleSim) -> Dictionary:
	var w := s.wave  # Wave just fought.
	var won := sim.winner == BattleUnit.UNDEAD
	var first_boss := won and Economy.is_boss_wave(w) and not s.bosses_cleared.has(w)
	var farmed := s.farm  # A farm fight (feeds the offline ring).
	var pay := 0  # Bone paid.
	s.fights += 1
	if won:
		s.wins += 1
		pay = Economy.bone_reward(w, first_boss, s.meta.bone_mult())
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
	var res := {"wave": w, "won": won, "bone": pay, "first_boss": first_boss, "farm": s.farm}
	s.meta.on_fight(s, sim, res, farmed)
	return res


## Plays the next fight headless and applies it (see finish()).
static func play(s: RunState) -> Dictionary:
	var sim := begin(s)
	sim.run()
	return finish(s, sim)


## Leaves Farm mode: the next fight is the first unbeaten wave.
static func push(s: RunState) -> void:
	s.farm = false
	s.wave = s.best_wave + 1
