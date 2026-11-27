## CombatResolver: THE one path for damage, healing, barriers, statuses and
## kills in a battle (GDD §5.1 "Damage, healing and kills all go through one
## resolver", ported in spirit from Necropathy's scripts/core/combat_resolver.gd).
## Nothing else writes a unit's hp, barrier, statuses or kill state, and every
## status read goes through status_mult() / stopped(). Stateless: all state
## lives on the BattleSim and its units; randomness only from sim.rng, so a
## battle replays exactly.
##
## Damage order (damage()): base amount
##   x attacker's "dmg_out" statuses x row "undead_mult" (undead targets)
##   x crit (sim.rng; CombatData.BASE_CRIT + row "crit")
##   x target's "dmg_in" statuses
##   x (1 - armour)
##   -> barrier absorbs first -> HP -> Rite charge -> kill at 0.
## A later rule (kinship, Bond, act rule) adds ONE factor here, in this order.
class_name CombatResolver
extends RefCounted


## Deals `amount` of damage from `src` (may be null: no attacker, no crit) to
## `dst`. `area` marks splash / Rite area hits (for later armour-vs-area rules
## and the view). Returns the damage that reached barrier + HP.
static func damage(sim: BattleSim, src: BattleUnit, dst: BattleUnit, amount: float, area: bool = false) -> float:
	if dst == null or not dst.alive or amount <= 0.0:
		return 0.0
	var dmg := amount  # Running damage (HP).
	var crit := false  # Rolled a crit.
	if src != null:
		dmg *= status_mult(sim, src, "dmg_out")
		if dst.undead:
			dmg *= float(src.row.get("undead_mult", 1.0))
		crit = sim.rng.randf() < CombatData.BASE_CRIT + float(src.row.get("crit", 0.0))
		if crit:
			dmg *= CombatData.CRIT_MULT
	dmg *= status_mult(sim, dst, "dmg_in")
	dmg *= 1.0 - clampf(dst.armour, 0.0, CombatData.ARMOUR_CAP)
	var absorbed := minf(dst.barrier, dmg)  # Taken by the barrier.
	dst.barrier -= absorbed
	var lost := minf(dst.hp, dmg - absorbed)  # HP actually lost.
	dst.hp -= lost
	dst.taken += absorbed + lost
	dst.hit_tick = sim.tick
	Rites.charge(dst, lost / dst.max_hp * 100.0 * CombatData.RITE_PER_PCT_LOST)
	if src != null:
		src.dealt += absorbed + lost
	if sim.record_events:
		sim.emit({"type": "hit", "src": src.id if src != null else -1, "dst": dst.id, "amount": absorbed + lost, "crit": crit, "area": area})
	if dst.hp <= 0.0:
		kill(sim, dst, src)
	return absorbed + lost


## Heals `dst` by up to `amount` (capped at max HP). Returns HP restored.
static func heal(sim: BattleSim, src: BattleUnit, dst: BattleUnit, amount: float) -> float:
	if dst == null or not dst.alive or amount <= 0.0:
		return 0.0
	var got := minf(amount, dst.max_hp - dst.hp)  # HP restored.
	dst.hp += got
	if src != null:
		src.healed += got
	if sim.record_events:
		sim.emit({"type": "heal", "src": src.id if src != null else -1, "dst": dst.id, "amount": got})
	return got


## Raises `dst`'s barrier to `amount` (the stronger barrier wins, no stacking).
## Returns the barrier HP actually added.
static func ward(sim: BattleSim, src: BattleUnit, dst: BattleUnit, amount: float) -> float:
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
static func apply_status(sim: BattleSim, src: BattleUnit, dst: BattleUnit, id: String, seconds: float, power: float = 1.0) -> void:
	if dst == null or not dst.alive or not CombatData.STATUSES.has(id):
		return
	var s := seconds  # Duration after the boss rule (s).
	if bool(CombatData.STATUSES[id].get("boss_half", false)) and String(dst.row.get("rank", "")) == "boss":
		s *= 0.5
	var until := sim.tick + maxi(1, roundi(s * float(CombatData.TICK_RATE)))  # Exclusive end tick.
	var old: Array = dst.statuses.get(id, [0, 0.0])  # [until, power] now.
	dst.statuses[id] = [maxi(int(old[0]), until), maxf(float(old[1]) if int(old[0]) > sim.tick else 0.0, power)]
	if sim.record_events:
		sim.emit({"type": "status", "src": src.id if src != null else -1, "dst": dst.id, "status": id})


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


## Kills `dst` (credited to `src`, which may be null): the one kill path.
static func kill(sim: BattleSim, dst: BattleUnit, src: BattleUnit) -> void:
	if not dst.alive:
		return
	dst.alive = false
	dst.hp = 0.0
	dst.barrier = 0.0
	dst.target = null
	if src != null:
		src.kills += 1
	if sim.record_events:
		sim.emit({"type": "death", "src": src.id if src != null else -1, "dst": dst.id})
