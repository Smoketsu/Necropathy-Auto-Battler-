## Descent: the round loop glue (GDD §2.1, revised by owner decision,
## DECISIONS Z1-Z3). Turns a RunState into a BattleSim (the undead board
## through unit_mult(), the ONE place a unit's multipliers are composed; the
## enemies through FormationBuilder, two acts past the last built wave) and
## applies the result: every fight, won or lost, pays the round's Bone
## (Economy.round_pay()) and moves on to the next wave; a loss costs lives
## (more for a stage boss), an act's final boss gives one back; at 0 lives the
## run ends and pays its Soul Ash (Prestige.end_run()). No fight is ever
## replayed. Works stepped (a view calls begin(), owns and steps the sim, then
## finish(sim)) and headless (play()).
class_name Descent
extends RefCounted


## HP and damage multiplier of owned unit `u`: its stars (class levels are gone, DECISIONS Z5).
## The HP-only / damage-only factors (Ossuary, relics, the Commander, sigils)
## ride on the entry keys in sim_board(); an evolution's own multipliers are in its row.
static func unit_mult(_s: RunState, u: Dictionary) -> float:
	return ShopData.STAR_MULT[int(u["stars"])]


## BattleSim board entries {kind, cell, mult, stars} of `s`'s fielded board
## units (RunState.fielded_units(), uid order; stars feed the Bonds, which need
## 2; mult stays unit_mult()'s alone). THE composition point of every other
## factor, as entry keys (neutral values change nothing in the sim):
##   hp_mult    Ossuary (Necrotic Marrow) x Phylacteries x relics / Commander front row (s.meta.loadout) x mastery x sigils
##   dmg_mult   Ossuary (Sharpened Bones, Commander's Presence) x Phylacteries x War Drum x mastery x sigils
##   armour_add Ossuary (Bone Mail) + sigils;   rite_gain Ossuary x Bone Flute x sigils
##   evo        the unit's evolution (Evolutions.row());  rate_mult / speed_mult / crit_add / area_guard / keywords / ward_start: sigils (boons and neighbours add to ward_start)
##   reach_add / raise   marked ground (Placement)
static func sim_board(s: RunState) -> Array:
	var out: Array = []
	var units := s.fielded_units()  # Board units that fight.
	var classes: Dictionary = {}  # Distinct classes on the board (Commander's Presence).
	for u: Dictionary in units:
		classes[String(u["kind"])] = true
	var lo := s.meta.loadout  # Commander and relics.
	var hp := s.meta.unit_hp_mult()  # Necrotic Marrow.
	var dmg := s.meta.unit_dmg_mult(classes.size()) * lo.dmg_mult()  # Sharpened Bones x Commander's Presence x War Drum.
	var rite := s.meta.rite_gain() * lo.rite_gain()  # Quickened Rites x Bone Flute.
	for u: Dictionary in units:
		var cell := RunState.cell_of(u)  # Its cell (row 0 = front).
		var mm := s.meta.mastery_mult(String(u["kind"]))  # Its class mastery (1 = none).
		var e := {"kind": String(u["kind"]), "cell": cell, "mult": unit_mult(s, u), "stars": int(u["stars"]),
				"hp_mult": hp * lo.hp_mult(cell.y == 0) * mm, "dmg_mult": dmg * mm, "armour_add": s.meta.armour_add(), "rite_gain": rite}
		var sm := Sigils.entry_mods(u)  # Its sigils ({} = none).
		if not sm.is_empty():
			e["hp_mult"] = float(e["hp_mult"]) * float(sm["hp_mult"])
			e["dmg_mult"] = float(e["dmg_mult"]) * float(sm["dmg_mult"])
			e["rite_gain"] = float(e["rite_gain"]) * float(sm["rite_gain"])
			e["armour_add"] = float(e["armour_add"]) + float(sm["armour_add"])
			for k: String in ["rate_mult", "speed_mult", "crit_add", "area_guard", "keywords", "ward_start"]:  # The last two only with a forged sigil.
				if sm.has(k):
					e[k] = sm[k]
		if String(u.get("evo", "")) != "":
			e["evo"] = String(u["evo"])
		lo.apply_aura(e)  # The Commander's unit-stat aura (neutral without one).
		out.append(e)
	Boons.apply_units(s, out)  # The run's boons (neutral without any); may add ward_start.
	Placement.apply(Placement.marks(s.run_seed, s.wave), out)  # Marked ground and neighbours.
	return out


## The enemy board of the next fight (difficulty, Oath and Cursed Ground applied here, the one place).
static func enemy_board(s: RunState) -> Array:
	var out := LastClaim.enemy_board(s) if LastClaim.active(s) else FormationBuilder.build("", s.wave, s.run_seed)  # Campaign order (two acts in the Last Claim).
	var em := s.meta.enemy_mult() * Paths.enemy_mult(s)  # Difficulty x Oath x Cursed Ground.
	if em != 1.0:
		for e: Dictionary in out:
			e["mult"] = float(e["mult"]) * em
	Placement.apply_foes(Placement.marks(s.run_seed, s.wave), out)  # The marks lie on their half too.
	return out


## The next fight, ready to step (the caller may turn on record_events).
static func begin(s: RunState) -> BattleSim:
	var sim := BattleSim.new(sim_board(s), enemy_board(s), s.run_seed, s.wave, LastClaim.act_key(s) if LastClaim.active(s) else Paths.act_key(s), s.vows)  # "" = the wave's act.
	sim.last_rites = s.meta.last_rites()
	sim.boon = Boons.fight(s)
	Auras.configure(sim, s.meta)  # Commander aura, relics, ultimate and Soul meter.
	return sim


## Applies a finished fight `sim` (of wave s.wave) to `s`: the round's Bone,
## lives, the next wave, the shop. Returns {"wave", "won", "bone" (paid),
## "pay" (Economy.round_pay()'s parts), "first_boss", "lives_lost", "lives",
## "over" (the run ended here), "sigils" (ids dropped), "path_reward" (PathData.REWARDS id a won
## Cursed Ground paid, "" = none), "ults" (ultimates cast), "soul_fills" (Soul meter fills); with "over", "result" (Prestige.end_run())}.
static func finish(s: RunState, sim: BattleSim) -> Dictionary:
	var w := s.wave  # Wave just fought.
	var won := sim.winner == BattleUnit.UNDEAD
	var boss_wave := Economy.is_boss_wave(w)
	var first_boss := won and boss_wave and not s.bosses_cleared.has(w)
	var dropped: Array = []  # Sigil ids dropped.
	var lost := 0  # Lives lost.
	var pay := s.income_preview(won)  # The one computation of a round's pay.
	s.fights += 1
	s.streak = Economy.next_streak(s.streak, won)
	if won:
		s.wins += 1
		s.best_wave = maxi(s.best_wave, w)
		if first_boss:
			s.bosses_cleared.append(w)
			s.free_rolls += 1
		var every := roundi(s.meta.loadout.relic("reroll_every"))  # Bone Abacus.
		if every > 0 and w % every == 0:
			s.free_rolls += 1
		if Economy.is_act_end(w):
			s.lives = mini(s.max_lives(), s.lives + ShopData.ACT_CLEAR_LIVES)
		dropped = Sigils.after_win(s, w, first_boss)
	else:
		s.losses += 1
		lost = ShopData.LIFE_LOSS_BOSS if boss_wave else ShopData.LIFE_LOSS
		s.lives = maxi(0, s.lives - lost)
	s.gain(float(pay["total"]))
	var prize := Paths.settle(s, won)  # Cursed Ground's reward.
	dropped.append_array(prize["sigils"])
	s.wave = w + 1
	Boons.after_wave(s, w)
	Shop.after_wave(s)
	var res := {"wave": w, "won": won, "bone": float(pay["total"]), "pay": pay, "first_boss": first_boss, "lives_lost": lost,
			"lives": s.lives, "over": false, "sigils": dropped, "path_reward": prize["reward"], "ults": sim.ults_cast, "soul_fills": sim.soul_fills}
	s.meta.on_fight(s, sim, res)
	if s.lives <= 0:
		res["over"] = true
		res["result"] = Prestige.end_run(s)
	return res


## Plays the next fight headless and applies it (see finish()).
static func play(s: RunState) -> Dictionary:
	var sim := begin(s)
	sim.run()
	return finish(s, sim)
