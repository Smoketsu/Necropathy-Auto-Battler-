## Auras: the Part I systems inside a battle (GDD §8.1, §8.3): the
## Commander's aura, the relics that act during a fight, the Soul meter and
## the ultimates. Each effect has ONE hook here, called from one place:
##   configure() / setup()  Descent.begin(): copies the picks from LoadoutModifiers onto the sim
##   step()       BattleSim.step(), at the start of each tick: queued / auto casts, Risen crumbling
##   dmg_mult()   CombatResolver.damage(): the Carrion Lord's Grave Harvest, boss_dmg auras
##   status_time() CombatResolver.apply_status(): status_time auras (longer harmful statuses)
##   on_heal()    CombatResolver.heal(): the Fallen Confessor's Stolen Grace
##   on_status()  CombatResolver.apply_status(): the Plague Scholar's Contagion
##   spare()      CombatResolver.kill(): the Lich's Phylactery
##   on_kill()    CombatResolver.kill(): enemy deaths, the Soul meter, Grave Tide's Risen
##   cast()       the four ultimates (numbers in UltimateData, statuses in CombatData)
## With the sim's defaults (no Commander, relic or ultimate) every hook is
## neutral and never touches the RNG, so the baselines stay byte-identical.
## Stateless apart from the sim (and a re-entry guard for Contagion).
class_name Auras
extends RefCounted

## True while Contagion is spreading a status (so a spread never spreads again).
static var _spreading: bool = false


## Copies the run's picks onto `sim` (from `mm`, the run's MetaModifiers
## and its loadout) and applies the start-of-fight effects. Descent.begin().
static func configure(sim: BattleSim, mm: MetaModifiers) -> void:
	var lo := mm.loadout
	sim.aura = lo.aura()
	sim.commander = lo.commander()
	sim.ultimate = lo.ultimate()
	sim.ult_power = lo.ult_power()
	sim.soul_gain = mm.soul_gain()
	sim.revive_first = lo.relic("revive_first")
	sim.soul = UltimateData.SOUL_MAX * clampf(lo.relic("soul_start"), 0.0, 1.0)  # Black Banner.
	sim.auto_ult = UltimateData.AUTO_FOES
	setup(sim)


## Start-of-fight aura effects: the Bone Oracle's extra reassemblies.
static func setup(sim: BattleSim) -> void:
	var extra := roundi(float(sim.aura.get("reassemble", 0.0)))
	if extra <= 0:
		return
	for u: BattleUnit in sim.units:
		if u.side == BattleUnit.UNDEAD and float(u.vars.get("reassemble", 0.0)) > 0.0:
			u.vars["reassemble_left"] = int(u.vars.get("reassemble_left", 1)) + extra


## Damage factor of attacker `src` on `dst` (may be null): Grave Harvest
## (+kill_dmg per enemy death this wave) and the boss_dmg auras (+fraction on
## an elite, miniboss or boss). 1.0 without.
static func dmg_mult(sim: BattleSim, src: BattleUnit, dst: BattleUnit = null) -> float:
	if sim.aura.is_empty() or src.side != BattleUnit.UNDEAD:
		return 1.0
	var bd := float(sim.aura.get("boss_dmg", 0.0))
	if bd > 0.0 and dst != null and String(dst.row.get("rank", "")) in ["elite", "miniboss", "boss"]:
		return 1.0 + bd
	return 1.0 + float(sim.aura.get("kill_dmg", 0.0)) * float(sim.enemy_deaths)


## Duration factor of harmful status `id` that `src` puts on `dst` (the
## status_time auras: undead on a foe). 1.0 without.
static func status_time(sim: BattleSim, src: BattleUnit, dst: BattleUnit, id: String) -> float:
	var st := float(sim.aura.get("status_time", 0.0))
	if st <= 0.0 or src == null or src.side != BattleUnit.UNDEAD or dst.side == BattleUnit.UNDEAD or bool(CombatData.STATUSES[id].get("buff", false)):
		return 1.0
	return 1.0 + st


## After `src` healed `dst` by `got`: Stolen Grace wards for a fraction of it (Clergy healers).
static func on_heal(sim: BattleSim, src: BattleUnit, dst: BattleUnit, got: float) -> void:
	var cw := float(sim.aura.get("clergy_ward", 0.0))
	if cw <= 0.0 or got <= 0.0 or src == null or src.side != BattleUnit.UNDEAD or String(src.row.get("kinship", "")) != "clergy":
		return
	CombatResolver.ward(sim, src, dst, got * cw)


## After status `id` reached `dst` from `src`: Contagion copies a harmful
## status from an undead onto the nearest other foe (within the aura's tiles)
## that lacks it. One spread per application, never chained.
static func on_status(sim: BattleSim, src: BattleUnit, dst: BattleUnit, id: String, seconds: float, power: float) -> void:
	var r := float(sim.aura.get("contagion", 0.0)) * BoardData.TILE_PX  # Spread radius (px).
	if r <= 0.0 or _spreading or src == null or src.side != BattleUnit.UNDEAD or dst.side == BattleUnit.UNDEAD:
		return
	if id == "bleed" or bool(CombatData.STATUSES[id].get("buff", false)):
		return
	var pick: BattleUnit = null  # Nearest other foe without the status.
	for e: BattleUnit in sim.foes_near(src.side, dst.pos, r):
		if e != dst and not CombatResolver.has_status(sim, e, id) and (pick == null or e.pos.distance_squared_to(dst.pos) < pick.pos.distance_squared_to(dst.pos)):
			pick = e
	if pick == null:
		return
	_spreading = true
	CombatResolver.apply_status(sim, src, pick, id, seconds, power)
	_spreading = false


## Lich's Phylactery: true (and spent) when undead `dst` is spared at its HP fraction instead of dying.
static func spare(sim: BattleSim, dst: BattleUnit) -> bool:
	if sim.revive_first <= 0.0 or dst.side != BattleUnit.UNDEAD or dst.expires > 0:
		return false
	dst.hp = dst.max_hp * sim.revive_first
	sim.revive_first = 0.0
	if sim.record_events:
		sim.emit({"type": "reassemble", "src": -1, "dst": dst.id})
	return true


## After `dst` died (credited to `src`, may be null): counts enemy deaths,
## fills the Soul meter on the undead's kills, and raises a Grave Tide Risen.
static func on_kill(sim: BattleSim, dst: BattleUnit, src: BattleUnit) -> void:
	if dst.side != BattleUnit.ENEMY:
		return
	sim.enemy_deaths += 1
	if src != null and src.side == BattleUnit.UNDEAD and sim.soul < UltimateData.SOUL_MAX:
		sim.soul = minf(UltimateData.SOUL_MAX, sim.soul + UltimateData.SOUL_PER_KILL * sim.soul_gain)
		if sim.soul >= UltimateData.SOUL_MAX:
			sim.soul_fills += 1
	if sim.tick < sim.tide_until and not String(dst.row.get("rank", "")) in ["boss", "miniboss"]:
		var a: Dictionary = UltimateData.ULTIMATES["grave_tide"]["args"]
		if _risen_alive(sim) < int(a["max_alive"]):
			var foe_mult := dst.max_hp / maxf(1.0, float(dst.row["hp"]))  # The fallen foe's growth.
			sim.spawn(BattleUnit.UNDEAD, String(a["kind"]), dst.pos, foe_mult * float(a["mult"]), float(a["life_s"]))


## Living Grave Tide Risen.
static func _risen_alive(sim: BattleSim) -> int:
	var n := 0
	for u: BattleUnit in sim.units:
		if u.alive and u.expires > 0 and u.side == BattleUnit.UNDEAD:  # Not the Eye's thralls / footnotes (Act XI).
			n += 1
	return n


## Start of a tick: Risen whose time is up crumble; a queued cast (or the
## auto-cast policy) fires when the meter is full.
static func step(sim: BattleSim) -> void:
	for u: BattleUnit in sim.units:
		if u.alive and u.expires > 0 and u.expires <= sim.tick:
			CombatResolver.unsummon(sim, u)
	if sim.ultimate == "" or sim.soul < UltimateData.SOUL_MAX:
		sim.ult_queued = false
		return
	if sim.ult_queued or (sim.auto_ult > 0 and _auto_ready(sim)):
		sim.ult_queued = false
		cast(sim)


## Auto-cast condition: at least sim.auto_ult foes alive, or a boss / miniboss alive.
static func _auto_ready(sim: BattleSim) -> bool:
	var n := 0
	for u: BattleUnit in sim.units:
		if u.alive and u.side == BattleUnit.ENEMY:
			n += 1
			if String(u.row.get("rank", "")) in ["boss", "miniboss"]:
				return true
	return n >= sim.auto_ult


## Casts the sim's ultimate now (empties the meter; emits "ultimate" {id}).
## Every number is scaled by sim.ult_power (statuses through their power).
static func cast(sim: BattleSim) -> void:
	var id := sim.ultimate
	var a: Dictionary = UltimateData.ULTIMATES[id]["args"]
	var p := sim.ult_power
	sim.soul = 0.0
	sim.ults_cast += 1
	if sim.record_events:
		sim.emit({"type": "ultimate", "src": -1, "id": id})
	match id:
		"dread_rally":
			for u: BattleUnit in sim.units:
				if u.side != BattleUnit.UNDEAD or u.expires > 0:
					continue
				if u.alive:
					CombatResolver.heal(sim, null, u, u.max_hp * float(a["heal"]) * p)
				else:
					CombatResolver.revive(sim, u, float(a["revive"]) * p)
				CombatResolver.apply_status(sim, null, u, "dread_rally", float(a["seconds"]), p)
		"sovereigns_decree":
			for u: BattleUnit in sim.units:
				if u.alive and u.side == BattleUnit.UNDEAD:
					CombatResolver.apply_status(sim, null, u, "decree", float(a["seconds"]), p)
		"eclipse":
			for u: BattleUnit in sim.units:
				if not u.alive or u.side != BattleUnit.ENEMY:
					continue
				if String(u.row.get("rank", "")) in ["boss", "miniboss"]:
					CombatResolver.apply_status(sim, null, u, "eclipse_slow", float(a["slow_s"]), p)
				else:
					CombatResolver.apply_status(sim, null, u, "freeze", float(a["freeze_s"]) * p)
				CombatResolver.apply_status(sim, null, u, "exposed", float(a["expose_s"]), p)
		"grave_tide":
			sim.tide_until = sim.tick + roundi(float(a["seconds"]) * p * float(CombatData.TICK_RATE))
