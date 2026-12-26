## CombatResolver: THE one path for damage, healing, barriers, statuses and
## kills in a battle (GDD §5.1 "Damage, healing and kills all go through one
## resolver", ported in spirit from Necropathy's scripts/core/combat_resolver.gd).
## Nothing else writes a unit's hp, barrier, statuses or kill state, and every
## status read goes through status_mult() / stopped(). Stateless: all state
## lives on the BattleSim and its units; randomness only from sim.rng, so a
## battle replays exactly.
##
## Damage order (damage()): base amount
##   x attacker's "dmg_out" statuses x attacker's synergy damage (syn_dmg)
##   x the Commander's aura (Auras.dmg_mult(): Grave Harvest, boss_dmg auras)
##   x row "undead_mult" (undead targets)
##   x the Bond mark bonus (Synergies.hit_mult(): one per hit, the highest, half on bosses) x a Turncoat's first hit (Synergies.first_mult())
##   x the counter (counter(): blow kind against guard; strong / even / resisted; not on DoTs)
##   x crit (sim.rng; CombatData.BASE_CRIT + row "crit"; not on DoTs)
##   x the act rule (ActRule.hit(): The Draw's iai cut; attacker present, not on DoTs)
##   x the Last Hour (BattleSim.last_hour_mult(): overtime, both armies)
##   x target's "dmg_in" statuses x target's synergy guard (Synergies.guard_mult())
##   x target's trait / kit (EnemyTrait.incoming(): a frontal shield)
##   x (1 - area_guard) on area hits (Unholy Resilience sigil)
##   x (1 - armour)
##   -> barrier absorbs first -> HP -> Rite charge -> the act rule
##   (ActRule.on_dealt(): Bloodfeast) -> kill at 0 (then the dead unit's
##   EnemyTrait.on_death()) -> on-hit rules (row "hit_status", Synergies.on_hit(),
##   the forged sigils' Bleed and Chill (_keyword_hit()), the role's lifesteal).
## A later rule (kinship, Bond, act rule) adds ONE factor here, in this order.
class_name CombatResolver
extends RefCounted


## Unit `u`'s blow kind (RoleData.COUNTERS key): "soul" | "blade" | "shot".
static func blow(row: Dictionary) -> String:
	if RoleData.SOUL_ROLES.has(String(row.get("role", ""))):
		return "soul"
	return "blade" if String(row.get("attack", "melee")) == "melee" else "shot"


## Row `row`'s guard (RoleData.ROLES): "heavy" | "swift" | "light".
static func guard(row: Dictionary) -> String:
	return String(RoleData.ROLES[String(row.get("role", "frontline"))]["guard"])


## How `src`'s blows fare on `dst`: 1 strong, 0 even, -1 resisted (RoleData.COUNTERS).
static func counter(src: BattleUnit, dst: BattleUnit) -> int:
	return int((RoleData.COUNTERS[blow(src.row)] as Dictionary).get(guard(dst.row), 0))


## Deals `amount` of damage from `src` (may be null: no attacker, no crit) to
## `dst`. `area` marks splash / Rite area hits (for the view and the on-hit
## rules); `dot` marks a bleed pulse (no crit, no on-hit rules). Returns the
## damage that reached barrier + HP.
static func damage(sim: BattleSim, src: BattleUnit, dst: BattleUnit, amount: float, area: bool = false, dot: bool = false) -> float:
	if dst == null or not dst.alive or amount <= 0.0:
		return 0.0
	var dmg := amount  # Running damage (HP).
	var crit := false  # Rolled a crit.
	var mark := 1.0  # The Bond mark bonus of this hit.
	var strong := 0  # The counter: 1 strong, 0 even, -1 resisted.
	if src != null and not dot:
		dmg *= status_mult(sim, src, "dmg_out") * src.syn_dmg * Auras.dmg_mult(sim, src, dst)
		if dst.undead:
			dmg *= float(src.row.get("undead_mult", 1.0))
		mark = Synergies.hit_mult(sim, src, dst)
		dmg *= mark * Synergies.first_mult(src, dst)
		strong = counter(src, dst)
		if strong != 0:
			dmg *= RoleData.STRONG_MULT + (float(sim.boon.get("strong", 0.0)) if src.side == BattleUnit.UNDEAD else 0.0) if strong > 0 else RoleData.RESIST_MULT
		crit = sim.rng.randf() < CombatData.BASE_CRIT + float(src.row.get("crit", 0.0)) + src.crit_add
		if crit:
			dmg *= CombatData.CRIT_MULT
		if sim.rule != null:
			dmg = sim.rule.hit(sim, src, dst, dmg)
	dmg *= sim.last_hour_mult(src.side if src != null else -1)
	dmg *= status_mult(sim, dst, "dmg_in") * Synergies.guard_mult(sim, dst)
	if dst.kit != null:
		dmg = dst.kit.incoming(sim, dst, src, dmg)
	if area:
		dmg *= 1.0 - dst.area_guard
	dmg *= 1.0 - clampf(dst.armour, 0.0, CombatData.ARMOUR_CAP)
	var absorbed := minf(dst.barrier, dmg)  # Taken by the barrier.
	dst.barrier -= absorbed
	var lost := minf(dst.hp, dmg - absorbed)  # HP actually lost.
	dst.hp -= lost
	dst.taken += absorbed + lost
	dst.hit_tick = sim.tick
	Rites.charge(dst, lost / dst.max_hp * 100.0 * float(RoleData.ROLES[dst.role]["rite_hurt"]))
	if src != null:
		src.dealt += absorbed + lost
		src.mark_dealt += (absorbed + lost) * (1.0 - 1.0 / mark)
	if sim.record_events:
		sim.emit({"type": "hit", "src": src.id if src != null else -1, "dst": dst.id, "amount": absorbed + lost, "crit": crit, "area": area, "dot": dot, "counter": strong})
	if sim.rule != null:  # The act's rule (Bloodfeast heals the attacker).
		sim.rule.on_dealt(sim, src, dst, absorbed + lost, dot)
	if dst.hp <= 0.0:
		kill(sim, dst, src)
		if sim.rule != null and not dst.alive:  # The act's rule (Rebirth lays a Name).
			sim.rule.on_kill(sim, src, dst, area)
	if src != null and not dot and dst.alive:
		var hs: Array = src.row.get("hit_status", [])  # [status, seconds, power].
		if not hs.is_empty():
			apply_status(sim, src, dst, String(hs[0]), float(hs[1]), float(hs[2]))
		Synergies.on_hit(sim, src, dst, area)
		if not src.keywords.is_empty():
			_keyword_hit(sim, src, dst, absorbed + lost)
	if src != null and not dot and src.alive:
		var steal := float(RoleData.ROLES[src.role]["lifesteal"])  # Skirmishers feed on what they cut.
		if steal > 0.0 and src.hp < src.max_hp:
			heal(sim, src, src, (absorbed + lost) * steal)
	return absorbed + lost


## Strength of keyword `id` on `u` (SigilData.KEYWORDS "per" x its level; 0 = none).
static func keyword(u: BattleUnit, id: String) -> float:
	return float(SigilData.KEYWORDS[id]["per"]) * float(u.keywords.get(id, 0))


## A blow of `src` landed `dealt` damage on living `dst`: its Bleed and Chill
## keywords. Bleeds are dots, so they never bleed or chill again.
static func _keyword_hit(sim: BattleSim, src: BattleUnit, dst: BattleUnit, dealt: float) -> void:
	var b := keyword(src, "bleed")  # Share of the blow bled again.
	if b > 0.0:
		var s := float(SigilData.KEYWORDS["bleed"]["seconds"])  # Bleed length (s).
		bleed(sim, src, dst, dealt * b / s, s)
	var c := keyword(src, "chill")  # Chill power.
	if c > 0.0:
		apply_status(sim, src, dst, "chill", float(SigilData.KEYWORDS["chill"]["seconds"]), minf(c, 1.0))


## `u` cast its Rite (Rites.try_cast()): its Barrier and Haste keywords.
static func keyword_rite(sim: BattleSim, u: BattleUnit) -> void:
	var w := keyword(u, "barrier")  # Barrier (share of max HP).
	if w > 0.0:
		ward(sim, u, u, u.max_hp * w)
	keyword_haste(sim, u)


## `u` cast its Rite or scored a kill: its Haste keyword.
static func keyword_haste(sim: BattleSim, u: BattleUnit) -> void:
	var h := keyword(u, "haste")  # Haste power.
	if h > 0.0:
		apply_status(sim, u, u, "haste", float(SigilData.KEYWORDS["haste"]["seconds"]), minf(h, 1.0))


## Starts a bleed on `dst`: `dps` damage per second for `seconds`, credited to
## `src`, pulsed every CombatData.DOT_PULSE_TICKS (several bleeds run side by side).
static func bleed(sim: BattleSim, src: BattleUnit, dst: BattleUnit, dps: float, seconds: float) -> void:
	if dst == null or not dst.alive or dps <= 0.0:
		return
	dst.dots.append([sim.tick + maxi(1, roundi(seconds * float(CombatData.TICK_RATE))), dps, src])
	apply_status(sim, src, dst, "bleed", seconds)


## Pulses every bleed due this tick and drops finished ones (BattleSim.step()).
static func step_dots(sim: BattleSim) -> void:
	if sim.tick % CombatData.DOT_PULSE_TICKS != 0:
		return
	var pulse := float(CombatData.DOT_PULSE_TICKS) / float(CombatData.TICK_RATE)  # Seconds per pulse.
	for u: BattleUnit in sim.units:
		if not u.alive or u.dots.is_empty():
			continue
		for i in range(u.dots.size() - 1, -1, -1):
			if int(u.dots[i][0]) <= sim.tick:
				u.dots.remove_at(i)
		for d: Array in u.dots.duplicate():
			damage(sim, d[2] as BattleUnit, u, float(d[1]) * pulse, false, true)


## Heals `dst` by up to `amount` x the healer's heal_mult (Clergy), capped at
## max HP. Returns HP restored.
static func heal(sim: BattleSim, src: BattleUnit, dst: BattleUnit, amount: float) -> float:
	if dst == null or not dst.alive or amount <= 0.0:
		return 0.0
	if sim.tick >= CombatData.LAST_HOUR_TICK:
		amount *= CombatData.LAST_HOUR_HEAL
	var got := minf(amount * (src.heal_mult if src != null else 1.0), dst.max_hp - dst.hp)  # HP restored.
	dst.hp += got
	if src != null:
		src.healed += got
	if sim.record_events:
		sim.emit({"type": "heal", "src": src.id if src != null else -1, "dst": dst.id, "amount": got})
	Auras.on_heal(sim, src, dst, got)
	return got


## Raises `dst`'s barrier to `amount` (the stronger barrier wins, no stacking).
## Returns the barrier HP actually added. `amount` is first scaled by
## Synergies.ward_mult() (Shieldwall of the Damned).
static func ward(sim: BattleSim, src: BattleUnit, dst: BattleUnit, amount: float) -> float:
	amount *= Synergies.ward_mult(sim, src, dst)
	if dst == null or not dst.alive or amount <= dst.barrier:
		return 0.0
	var gained := amount - dst.barrier  # Barrier HP added.
	dst.barrier = amount
	if sim.record_events:
		sim.emit({"type": "ward", "src": src.id if src != null else -1, "dst": dst.id, "amount": gained})
	return gained


## Starts or refreshes status `id` (CombatData.STATUSES) on `dst` for
## `seconds`, at `power` 0..1. A longer remaining time or a stronger power is
## kept (no stacking). Bosses take half the duration of "boss_half" statuses.
## A harmful status may be ignored by a Constructs guard (Synergies.status_guard()).
## A Bond's setter status then lays its mark (Synergies.on_status()).
static func apply_status(sim: BattleSim, src: BattleUnit, dst: BattleUnit, id: String, seconds: float, power: float = 1.0) -> void:
	if dst == null or not dst.alive or not CombatData.STATUSES.has(id):
		return
	if not bool(CombatData.STATUSES[id].get("buff", false)) and Synergies.status_guard(dst):
		return
	var s := seconds * Auras.status_time(sim, src, dst, id)  # Duration after the Commander aura and the boss rule (s).
	if bool(CombatData.STATUSES[id].get("boss_half", false)) and String(dst.row.get("rank", "")) == "boss":
		s *= 0.5
	var until := sim.tick + maxi(1, roundi(s * float(CombatData.TICK_RATE)))  # Exclusive end tick.
	var old: Array = dst.statuses.get(id, [0, 0.0])  # [until, power] now.
	dst.statuses[id] = [maxi(int(old[0]), until), maxf(float(old[1]) if int(old[0]) > sim.tick else 0.0, power)]
	if sim.record_events:
		sim.emit({"type": "status", "src": src.id if src != null else -1, "dst": dst.id, "status": id})
	Auras.on_status(sim, src, dst, id, seconds, power)
	Synergies.on_status(sim, src, dst, id, seconds)


## Product of row key `key` ("move", "attack", "dmg_out", "dmg_in") over
## `u`'s active statuses, each lerp(1, value, power). 1.0 with none.
static func status_mult(sim: BattleSim, u: BattleUnit, key: String) -> float:
	var m := 1.0  # Running product.
	for id: String in u.statuses:
		var st: Array = u.statuses[id]  # [until, power].
		if int(st[0]) <= sim.tick:
			continue
		var row: Dictionary = CombatData.STATUSES[id]
		if row.has(key):
			m *= lerpf(1.0, float(row[key]), float(st[1]))
	return m


## True while an active status stops `u` (no moving, no acting).
static func stopped(sim: BattleSim, u: BattleUnit) -> bool:
	for id: String in u.statuses:
		if int(u.statuses[id][0]) > sim.tick and bool(CombatData.STATUSES[id].get("stops", false)):
			return true
	return false


## True while status `id` is active on `u`.
static func has_status(sim: BattleSim, u: BattleUnit, id: String) -> bool:
	return u.statuses.has(id) and int(u.statuses[id][0]) > sim.tick


## Extends status `id` on `dst` by `seconds` when it is active (Requiem stretches the Dirge).
static func extend_status(sim: BattleSim, dst: BattleUnit, id: String, seconds: float) -> void:
	if has_status(sim, dst, id):
		dst.statuses[id][0] = int(dst.statuses[id][0]) + maxi(1, roundi(seconds * float(CombatData.TICK_RATE)))


## Kills `dst` (credited to `src`, which may be null): the one kill path. A
## Bone reassembly may stop it (Synergies.prevent_death()); a real death then
## feeds the kill and death rules (Synergies.on_death()).
static func kill(sim: BattleSim, dst: BattleUnit, src: BattleUnit) -> void:
	if not dst.alive:
		return
	if Synergies.prevent_death(sim, dst):
		return
	if sim.last_rites and dst.side == BattleUnit.UNDEAD:  # Last Rites (Ossuary): the first undead to fall stands at 1 HP.
		sim.last_rites = false
		dst.hp = 1.0
		if sim.record_events:
			sim.emit({"type": "reassemble", "src": -1, "dst": dst.id})
		return
	if Auras.spare(sim, dst):  # Lich's Phylactery (relic).
		return
	UnitAI.cancel_windup(sim, dst)
	dst.alive = false
	dst.hp = 0.0
	dst.barrier = 0.0
	dst.target = null
	dst.dots.clear()
	if src != null:
		src.kills += 1
		if not src.keywords.is_empty():
			keyword_haste(sim, src)
	if sim.record_events:
		sim.emit({"type": "death", "src": src.id if src != null else -1, "dst": dst.id})
	Synergies.on_death(sim, dst, src)
	if dst.kit != null:  # Its own death rule (a keg that bursts, a blood pool).
		dst.kit.on_death(sim, dst)
	Auras.on_kill(sim, dst, src)
	if dst.side == BattleUnit.UNDEAD and sim.boon.has("burst"):  # Volatile Bones (boon): the fallen burst.
		var r := RoleData.BURST_TILES * BoardData.TILE_PX  # Burst radius (px).
		if sim.record_events:
			sim.emit({"type": "impact", "src": dst.id, "pos": dst.pos, "splash": r, "rite": true})
		for e: BattleUnit in sim.foes_near(dst.side, dst.pos, r):
			damage(sim, dst, e, dst.max_hp * float(sim.boon["burst"]), true)


## Brings fallen undead `u` back at `frac` of its max HP (Dread Rally, the
## Lich's Phylactery): the one revive path. Emits "reassemble". A lifted unit
## (lift()) is not fallen: it is left alone.
static func revive(sim: BattleSim, u: BattleUnit, frac: float) -> void:
	if u.alive or u.expires > 0 or u.vars.has("lifted"):
		return
	u.alive = true
	u.hp = maxf(1.0, u.max_hp * frac)
	u.statuses.clear()
	u.cooldown = 0
	if sim.record_events:
		sim.emit({"type": "reassemble", "src": -1, "dst": u.id})


## Charms `dst` for `seconds` (Temptation, the Succubus's kiss, Lilith, Moloch's
## swallow; Acts VIII-IX): the one charm path. Its side flips, so it fights for
## the other army (every side test reads `side`), then flips back when the charm
## ends (a later charm extends it). Bosses, minibosses and the last living unit
## of a side (a charm alone never ends a fight) are never charmed; a
## Constructs status guard stops it ("charmed" is not a buff). Targets on it and
## its own target are dropped both times. False when nothing happened.
## u.vars: "charm_home" (its real side while charmed), "charm_until" (end tick).
static func charm(sim: BattleSim, src: BattleUnit, dst: BattleUnit, seconds: float) -> bool:
	if dst == null or not dst.alive or seconds <= 0.0 or String(dst.row.get("rank", "")) in ["boss", "miniboss"]:
		return false
	if not dst.vars.has("charm_home") and sim.survivors(dst.side) <= 1:  # Never the last of its side: a charm alone never ends a fight.
		return false
	apply_status(sim, src, dst, "charmed", seconds)
	if not has_status(sim, dst, "charmed"):
		return false
	dst.vars["charm_until"] = int(dst.statuses["charmed"][0])
	if not dst.vars.has("charm_home"):
		dst.vars["charm_home"] = dst.side
		dst.side = BattleUnit.ENEMY if dst.side == BattleUnit.UNDEAD else BattleUnit.UNDEAD
		_drop_targets(sim, dst)
	sim.later(seconds, func() -> void:
		if dst.vars.has("charm_home") and sim.tick >= int(dst.vars["charm_until"]):
			dst.side = int(dst.vars["charm_home"])
			dst.vars.erase("charm_home")
			_drop_targets(sim, dst))
	return true


## Clears `u`'s target and every target on `u` (it just changed sides).
static func _drop_targets(sim: BattleSim, u: BattleUnit) -> void:
	u.target = null
	for o: BattleUnit in sim.units:
		if o.target == u:
			o.target = null


## Lifts `dst` out of the fight for `seconds` (Act XIII's Abduction, the
## Harvester's reap emitters, the Ghost Saucer's lift): the one lift path. The
## unit leaves every loop (alive = false: no targeting, no blows, no damage)
## without dying, then comes back where it stood with the HP it had. A lifted
## enemy counts in sim.pending (the fight cannot be won while it hangs). Bosses,
## minibosses, charmed units and the last unit of a side on the ground are never
## lifted. Emits "lift" / "drop". False when nothing happened.
## u.vars: "lifted" (true while it hangs).
static func lift(sim: BattleSim, src: BattleUnit, dst: BattleUnit, seconds: float) -> bool:
	if dst == null or not dst.alive or seconds <= 0.0 or String(dst.row.get("rank", "")) in ["boss", "miniboss"] \
			or dst.vars.has("charm_home") or sim.survivors(dst.side) <= 1:
		return false
	UnitAI.cancel_windup(sim, dst)
	dst.alive = false
	dst.vars["lifted"] = true
	_drop_targets(sim, dst)
	if dst.side == BattleUnit.ENEMY:
		sim.pending += 1
	if sim.record_events:
		sim.emit({"type": "lift", "src": src.id if src != null else -1, "dst": dst.id})
	sim.later(seconds, func() -> void:
		dst.alive = true
		dst.vars.erase("lifted")
		if dst.side == BattleUnit.ENEMY:
			sim.pending -= 1
		if sim.record_events:
			sim.emit({"type": "drop", "src": -1, "dst": dst.id}))
	return true


## Removes `u` without a death (a Grave Tide Risen crumbling): no kill
## credit, no death rules. Emits "death" with no source.
static func unsummon(sim: BattleSim, u: BattleUnit) -> void:
	if not u.alive:
		return
	UnitAI.cancel_windup(sim, u)
	u.alive = false
	u.hp = 0.0
	u.barrier = 0.0
	u.target = null
	u.dots.clear()
	if sim.record_events:
		sim.emit({"type": "death", "src": -1, "dst": u.id})
