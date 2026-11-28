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
## The HP-only / damage-only factors (Ossuary, relics, the Commander, sigils)
## ride on the entry keys in sim_board(); an evolution's own multipliers are in its row.
static func unit_mult(s: RunState, u: Dictionary) -> float:
	return ShopData.STAR_MULT[int(u["stars"])] * Economy.class_level_mult(s.class_level(String(u["kind"])))


## BattleSim board entries {kind, cell, mult, stars} of `s`'s fielded board
## units (RunState.fielded_units(), uid order; stars feed the Bonds, which need
## 2; mult stays unit_mult()'s alone). THE composition point of every other
## factor, as entry keys (neutral values change nothing in the sim):
##   hp_mult    Ossuary (Necrotic Marrow) x Phylacteries x relics / Commander front row (s.meta.loadout) x mastery x sigils
##   dmg_mult   Ossuary (Sharpened Bones, Commander's Presence) x Phylacteries x War Drum x mastery x sigils
##   armour_add Ossuary (Bone Mail) + sigils;   rite_gain Ossuary x Bone Flute x sigils
##   evo        the unit's evolution (Evolutions.row());  rate_mult / speed_mult / crit_add / area_guard: sigils only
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
			for k: String in ["rate_mult", "speed_mult", "crit_add", "area_guard"]:
				e[k] = sm[k]
		if String(u.get("evo", "")) != "":
			e["evo"] = String(u["evo"])
		lo.apply_aura(e)  # The Commander's unit-stat aura (neutral without one).
		out.append(e)
	return out


## The enemy board of the next fight (difficulty and Oath applied here, the one place).
static func enemy_board(s: RunState) -> Array:
	var out := LastClaim.enemy_board(s) if LastClaim.active(s) else FormationBuilder.build("", s.wave, s.run_seed)  # Campaign order (two acts in the Last Claim).
	var em := s.meta.enemy_mult()  # Difficulty x Oath.
	if em != 1.0:
		for e: Dictionary in out:
			e["mult"] = float(e["mult"]) * em
	return out


## The next fight, ready to step (the caller may turn on record_events).
static func begin(s: RunState) -> BattleSim:
	var sim := BattleSim.new(sim_board(s), enemy_board(s), s.run_seed, s.wave, LastClaim.act_key(s))  # "" = the wave's act.
	sim.last_rites = s.meta.last_rites()
	Auras.configure(sim, s.meta)  # Commander aura, relics, ultimate and Soul meter.
	return sim


## Applies a finished fight `sim` (of wave s.wave) to `s` and rolls the shop.
## Returns {"wave", "won", "bone", "first_boss", "farm" (the mode after it),
## "sigils" (ids dropped), "ults" (ultimates cast), "soul_fills" (Soul meter fills),
## "auto" (automation actions taken after it, Automation.after_fight())}.
static func finish(s: RunState, sim: BattleSim) -> Dictionary:
	var w := s.wave  # Wave just fought.
	var won := sim.winner == BattleUnit.UNDEAD
	var first_boss := won and Economy.is_boss_wave(w) and not s.bosses_cleared.has(w)
	var farmed := s.farm  # A farm fight (feeds the offline ring).
	var pay := 0  # Bone paid.
	var dropped: Array = []  # Sigil ids dropped.
	s.fights += 1
	if won:
		s.wins += 1
		pay = Economy.bone_reward(w, first_boss, s.meta.bone_mult() * s.meta.loadout.bone_mult())  # Grave Tithe x the Gravecaller.
		s.bone += pay
		s.bone_earned += pay
		s.best_wave = maxi(s.best_wave, w)
		if first_boss:
			s.bosses_cleared.append(w)
			s.free_rolls += 1
		var every := roundi(s.meta.loadout.relic("reroll_every"))  # Bone Abacus (pushed wins only).
		if every > 0 and not s.farm and w % every == 0:
			s.free_rolls += 1
		dropped = Sigils.after_win(s, w, first_boss)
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
	var res := {"wave": w, "won": won, "bone": pay, "first_boss": first_boss, "farm": s.farm, "sigils": dropped,
			"ults": sim.ults_cast, "soul_fills": sim.soul_fills}
	s.meta.on_fight(s, sim, res, farmed)
	res["auto"] = Automation.after_fight(s, sim)  # The one automation hook: actions taken ([] without automation).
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
