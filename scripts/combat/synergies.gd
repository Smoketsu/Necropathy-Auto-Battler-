## Synergies: the Kinships (GDD §4.1) and Bonds (GDD §4.2) of the undead board,
## from SynergyData. evaluate() reads a board (for the UI's tracker and the sim);
## setup() applies the static effects to the units once, at sim creation; the
## other hooks are each THE one path for their effect, called from the resolver,
## the AI and the sim:
##   hit_mult()      per-hit mark bonus (CombatResolver.damage(): one per hit, the highest, half on bosses)
##   first_mult()    a Turncoat's first hit on a foe (CombatResolver.damage())
##   guard_mult()    damage-taken factor (the Unholy Host, Bone Bastion)
##   ward_mult()     barrier amounts (Shieldwall of the Damned, Aegis of Tartarus)
##   on_status()     a status applied by a setter brings its mark (Bond "status_mark": held, bleeding)
##   aim_bonus()     targeting score (Killing Field, Cold Blood, Death from Above)
##   on_hit()        Volley's mark, Requiem's stretch, the dash reset, Bound stuns, who a Turncoat has met
##   prevent_death() Bone reassembly         on_death()  Flesh growth, Champions' kills
##   status_guard()  Constructs              step()      March of the Deathless regen
##   on()            a Bond flag read by a Rite (the_wild_hunt, baying_of_the_damned, killing_field)
##   effects()       what a kinship tier does now (a top tier = the vow kept, DECISIONS KV1)
## Only the undead side has synergies. With none active every hook returns its
## neutral value without touching the RNG.
##
## u.vars keys written here: "reassemble" (HP fraction, 0 = spent), "reassemble_left"
## (reassemblies left, absent = 1; a Bone vow sets it, Auras.setup() adds the Bone Oracle's), "flesh_heal",
## "raise" (the Open Grave's HP fraction, 0 = spent; set by BattleSim._add_unit()), "flesh_grow", "kill_dmg", "stun_every", "stun_s", "hits" (damaging hits
## dealt), "guard" (statuses left to ignore), "reset_used" (bool),
## "first_hit" / "first_expose" (the Turncoats' values) and "met" ({foe id: true}: foes it has hit).
class_name Synergies
extends RefCounted

## Bond ids switched off for measuring (autotest `--bonds-off=a,b|all` only; empty in
## the game). evaluate() leaves them out, so the sim and the tracker never see them.
static var disabled: Array[String] = []


## The synergies of `board` (an Array of board entries {kind, cell, mult?, stars?};
## only UnitData classes count). Returns:
##   "classes"  — {class id: best stars on the board}.
##   "kinships" — {kinship id: {"count": its classes (EVOLVED_COUNT for one with an evolved unit, entry key "evo"), "tier": 0 (off) .. n,
##                "next": count needed for the next tier (-1 = maxed), "thresholds"}}
##                (every kinship of SynergyData, in KINSHIP_ORDER).
##   "bonds"    — Array of active Bond ids, in BOND_ORDER.
static func evaluate(board: Array) -> Dictionary:
	var classes := {}  # Class id -> best stars.
	var worth := {}  # Class id -> what it counts for in its kinships.
	for e: Dictionary in board:
		var k := String(e.get("kind", ""))  # Class id.
		if UnitData.UNITS.has(k):
			classes[k] = maxi(int(classes.get(k, 0)), int(e.get("stars", 1)))
			worth[k] = maxi(int(worth.get(k, 1)), SynergyData.EVOLVED_COUNT if String(e.get("evo", "")) != "" else 1)
	var kin := {}  # Kinship id -> tracker row.
	for id: String in SynergyData.KINSHIP_ORDER:
		var row: Dictionary = SynergyData.KINSHIPS[id]
		var n := 0  # This kinship's count.
		for k: String in classes:
			if (row["classes"] as Array).has(k):
				n += int(worth[k])
		var th: Array = row["thresholds"]
		var tier := 0  # Highest threshold reached.
		for i in th.size():
			if n >= int(th[i]):
				tier = i + 1
		kin[id] = {"count": n, "tier": tier, "next": int(th[tier]) if tier < th.size() else -1, "thresholds": th}
	var bonds: Array[String] = []
	for id: String in SynergyData.BOND_ORDER:
		if _bond_on(SynergyData.BONDS[id], classes) and not disabled.has(id) and not disabled.has("all"):
			bonds.append(id)
	return {"classes": classes, "kinships": kin, "bonds": bonds}


## True when Bond `row` is on for `classes` ({class: best stars}).
static func _bond_on(row: Dictionary, classes: Dictionary) -> bool:
	var ok := func(c: String) -> bool: return int(classes.get(c, 0)) >= SynergyData.BOND_STARS
	match String(row["rule"]):
		"distinct", "any_of":
			var n := 0  # Qualifying classes.
			for c: String in classes:
				if ok.call(c) and (String(row["rule"]) == "distinct" or (row["classes"] as Array).has(c)):
					n += 1
			return n >= int(row["count"])
		_:
			for entry: Variant in row["classes"]:
				var alts: Array = entry if entry is Array else [entry]  # Alternatives.
				var any := false  # One alternative qualifies.
				for c: String in alts:
					any = any or ok.call(c)
				if not any:
					return false
			return true


## The kinship ids class `kind` belongs to, in tracker order (its home kinship first).
static func kinships_of(kind: String) -> Array:
	return SynergyData.KINSHIP_ORDER.filter(func(id: String) -> bool: return (SynergyData.KINSHIPS[id]["classes"] as Array).has(kind))


## True when kinship `kid` at `tier` is at its top, where a vow decides its effects.
static func at_top(kid: String, tier: int) -> bool:
	return tier >= (SynergyData.KINSHIPS[kid]["thresholds"] as Array).size()


## The effects of kinship `kid` at `tier` (0 = none): a tier's row, or at the top the vow
## `vows` ({kinship id: vow id}, RunState.vows) names for it (its first vow when it names none).
static func effects(kid: String, tier: int, vows: Dictionary) -> Dictionary:
	var row: Dictionary = SynergyData.KINSHIPS[kid]
	if tier <= 0:
		return {}
	if not at_top(kid, tier):
		return row["tiers"][tier - 1]
	var all: Dictionary = row["vows"]
	return all.get(vows.get(kid, ""), all.values()[0])["fx"]


## Applies `board`'s synergies to `sim`'s undead units (BattleSim._init()); `vows` = the
## top tiers' choices ({kinship id: vow id}; {} = each kinship's first).
static func setup(sim: BattleSim, board: Array, vows: Dictionary = {}) -> void:
	sim.syn = evaluate(board)
	var kin: Dictionary = sim.syn["kinships"]
	for u: BattleUnit in sim.units:
		if u.side != BattleUnit.UNDEAD:
			continue
		for kid: String in kinships_of(u.kind):
			var fx := effects(kid, int(kin[kid]["tier"]), vows)  # What that kinship does now.
			if fx.has("hp"):
				u.max_hp *= 1.0 + float(fx["hp"])
				u.hp = u.max_hp
			u.syn_rate *= float(fx.get("rate", 1.0))
			u.syn_guard *= float(fx.get("guard", 1.0))
			if fx.has("reassembles"):
				u.vars["reassemble_left"] = int(fx["reassembles"])
			u.armour *= 1.0 + float(fx.get("armour_mult", 0.0))
			u.rite_gain *= 1.0 + float(fx.get("rite_gain", 0.0))
			u.syn_dmg *= 1.0 + float(fx.get("dmg", 0.0))
			u.heal_mult *= 1.0 + float(fx.get("heal_mult", 0.0))
			for key: String in ["reassemble", "flesh_heal", "flesh_grow", "kill_dmg", "stun_every", "stun_s", "first_hit", "first_expose"]:
				if fx.has(key):
					u.vars[key] = fx[key]
			if fx.has("status_guard"):
				u.vars["guard"] = int(fx["status_guard"])
	# Clergy at full strength wards the whole front row (any class).
	for kid: String in kin:
		var fw := float(effects(kid, int(kin[kid]["tier"]), vows).get("front_ward", 0.0))  # Fraction.
		if fw > 0.0:
			for u: BattleUnit in sim.units:
				if u.side == BattleUnit.UNDEAD and u.cell.y == 0:
					CombatResolver.ward(sim, null, u, u.max_hp * fw)
	for id: String in sim.syn["bonds"]:
		var b: Dictionary = SynergyData.BONDS[id]
		sim.bonds[id] = b
		for h: Dictionary in b.get("hit", []):
			sim.syn_hits.append(h)
		for u: BattleUnit in sim.units:
			if u.side != BattleUnit.UNDEAD:
				continue
			var who := String(b.get("rate_who", ""))  # Who the rate applies to.
			if b.has("rate") and (who == "all" or who == u.kind or (who == "classes" and (b["classes"] as Array).has(u.kind))):
				u.syn_rate *= float(b["rate"])
			if b.has("rite_gain") and (b["classes"] as Array).has(u.kind):
				u.rite_gain *= 1.0 + float(b["rite_gain"])
			u.syn_guard *= float(b.get("guard", 1.0))
			if b.has("dmg") and (b["classes"] as Array).has(u.kind):
				u.syn_dmg *= 1.0 + float(b["dmg"])
			if b.has("start_barrier") and String(b["start_barrier"][0]) == u.kind:
				CombatResolver.ward(sim, null, u, u.max_hp * float(b["start_barrier"][1]))


## True while Bond `id` is active in this fight.
static func on(sim: BattleSim, id: String) -> bool:
	return sim.bonds.has(id)


## The Bond mark bonus for `src` hitting `dst`: the highest matching "hit" row
## (one per hit), halved (its excess) against a boss. 1.0 without one.
static func hit_mult(sim: BattleSim, src: BattleUnit, dst: BattleUnit) -> float:
	if sim.syn_hits.is_empty() or src.side != BattleUnit.UNDEAD:
		return 1.0
	var best := 1.0  # Highest bonus found.
	for h: Dictionary in sim.syn_hits:
		if String(h["cls"]) == src.kind and float(h["mult"]) > best and CombatResolver.has_status(sim, dst, String(h["vs"])):
			best = float(h["mult"])
	if best > 1.0 and String(dst.row.get("rank", "")) == "boss":
		best = 1.0 + (best - 1.0) * 0.5
	return best


## Damage factor of a Turncoat's hit on a foe it has not hit yet ("first_hit"; half the bonus
## on a boss). 1.0 for everyone else.
static func first_mult(src: BattleUnit, dst: BattleUnit) -> float:
	var f := float(src.vars.get("first_hit", 0.0))  # Bonus of the first hit.
	if f <= 0.0 or (src.vars.get("met", {}) as Dictionary).has(dst.id):
		return 1.0
	return 1.0 + (f * 0.5 if String(dst.row.get("rank", "")) == "boss" else f)


## Damage-taken factor of `dst` from synergies (its syn_guard, Bone Bastion's aura).
static func guard_mult(sim: BattleSim, dst: BattleUnit) -> float:
	var g := dst.syn_guard  # Static guard.
	if dst.side == BattleUnit.UNDEAD and sim.bonds.has("bone_bastion"):
		var a: Array = sim.bonds["bone_bastion"]["aura_guard"]  # [class, radius tiles, mult].
		for o: BattleUnit in sim.allies_near(dst.side, dst.pos, float(a[1]) * BoardData.TILE_PX):
			if o.kind == String(a[0]) and o != dst:
				g *= float(a[2])
				break
	return g


## Barrier multiplier for `src` warding `dst` (Bond "ward_mult": Shieldwall of the
## Damned, Aegis of Tartarus; the highest matching row).
static func ward_mult(sim: BattleSim, src: BattleUnit, dst: BattleUnit) -> float:
	if src == null or dst == null or sim.bonds.is_empty():
		return 1.0
	var best := 1.0  # Highest multiplier found.
	for id: String in sim.bonds:
		var w: Array = sim.bonds[id].get("ward_mult", [])  # [warder, warded, mult].
		if not w.is_empty() and src.kind == String(w[0]) and dst.kind == String(w[1]):
			best = maxf(best, float(w[2]))
	return best


## Extra targeting score for `u` choosing `e` (Bond "aim" rows). 0.0 without one.
static func aim_bonus(sim: BattleSim, u: BattleUnit, e: BattleUnit) -> float:
	if sim.bonds.is_empty() or u.side != BattleUnit.UNDEAD:
		return 0.0
	var best := 0.0  # Highest bonus.
	for id: String in sim.bonds:
		for a: Dictionary in sim.bonds[id].get("aim", []):
			if String(a["cls"]) == u.kind and float(a["bonus"]) > best and CombatResolver.has_status(sim, e, String(a["vs"])):
				best = float(a["bonus"])
	return best


## After `src`'s damaging hit on living `dst` (not a DoT): Volley's mark,
## Requiem's stretch, Death from Above's dash reset, the Bound stun count.
static func on_hit(sim: BattleSim, src: BattleUnit, dst: BattleUnit, area: bool) -> void:
	if src.side != BattleUnit.UNDEAD:
		return
	var every := int(src.vars.get("stun_every", 0))  # Bound: hits per stun.
	if every > 0:
		src.vars["hits"] = int(src.vars.get("hits", 0)) + 1
		if int(src.vars["hits"]) % every == 0:
			CombatResolver.apply_status(sim, src, dst, "stun", float(src.vars["stun_s"]))
	if src.vars.has("first_hit") or src.vars.has("first_expose"):  # Turncoats remember who they have hit.
		var met: Dictionary = src.vars.get_or_add("met", {})
		if not met.has(dst.id):
			met[dst.id] = true
			if src.vars.has("first_expose"):
				CombatResolver.apply_status(sim, src, dst, "exposed", float(src.vars["first_expose"]))
	if sim.bonds.is_empty():
		return
	for id: String in sim.bonds:
		var b: Dictionary = sim.bonds[id]
		if area and b.has("mark") and String(b["mark"][0]) == src.kind:
			CombatResolver.apply_status(sim, src, dst, String(b["mark"][1]), float(b["mark"][2]))
		if b.has("extend") and String(b["extend"][0]) == src.kind:
			CombatResolver.extend_status(sim, dst, String(b["extend"][1]), float(b["extend"][2]))
		if b.has("reset") and String(b["reset"][0]) == src.kind and not bool(src.vars.get("reset_used", false)) \
				and CombatResolver.has_status(sim, dst, String(b["reset"][1])):
			src.vars["reset_used"] = true
			Rites.charge(src, CombatData.RITE_MAX)


## After `src` applied status `id` for `seconds` to `dst` (CombatResolver.apply_status()):
## a Bond "status_mark" row of that setter class and status lays its mark for the
## same seconds + its extra (held after the Spawn's / Oni's stuns, bleeding after a
## Rogue's bleed). Nothing without such a Bond, so no mark is ever written then.
static func on_status(sim: BattleSim, src: BattleUnit, dst: BattleUnit, id: String, seconds: float) -> void:
	if sim.bonds.is_empty() or src == null or src.side != BattleUnit.UNDEAD:
		return
	for bid: String in sim.bonds:
		var m: Array = sim.bonds[bid].get("status_mark", [])  # [setter class, status, mark, extra s].
		if not m.is_empty() and String(m[0]) == src.kind and String(m[1]) == id:
			CombatResolver.apply_status(sim, src, dst, String(m[2]), seconds + float(m[3]))


## Bone reassembly, then the Open Grave it started on (either army): true (and `dst`
## stands again at its fraction of max HP, once per wave each) instead of dying.
static func prevent_death(sim: BattleSim, dst: BattleUnit) -> bool:
	var f := float(dst.vars.get("reassemble", 0.0))  # HP fraction (0 = spent / none).
	if f <= 0.0:
		f = float(dst.vars.get("raise", 0.0))  # The Open Grave's (0 = none / spent).
		if f <= 0.0:
			return false
		dst.vars["raise"] = 0.0
		return _stand_again(sim, dst, f)
	var left := int(dst.vars.get("reassemble_left", 1)) - 1  # Reassemblies left after this one (the Bone Oracle adds some).
	if left > 0:
		dst.vars["reassemble_left"] = left
	else:
		dst.vars["reassemble"] = 0.0
	return _stand_again(sim, dst, f)


## Stands `dst` up at `f` of its max HP (prevent_death()); always true.
static func _stand_again(sim: BattleSim, dst: BattleUnit, f: float) -> bool:
	dst.hp = dst.max_hp * f
	if sim.record_events:
		sim.emit({"type": "reassemble", "src": -1, "dst": dst.id})
	return true


## After `dst` died (killed by `src`, may be null): Champions grow on kills,
## Flesh units of the fallen's side heal and grow.
static func on_death(sim: BattleSim, dst: BattleUnit, src: BattleUnit) -> void:
	if src != null and src.alive:
		src.syn_dmg += float(src.vars.get("kill_dmg", 0.0))
	if dst.side != BattleUnit.UNDEAD:
		return
	for u: BattleUnit in sim.units:
		if u.alive and u.side == dst.side and u.vars.has("flesh_heal"):
			CombatResolver.heal(sim, null, u, u.max_hp * float(u.vars["flesh_heal"]))
			u.syn_dmg += float(u.vars["flesh_grow"])


## Constructs: true (and one guard spent) when `dst` ignores this harmful status.
static func status_guard(dst: BattleUnit) -> bool:
	var g := int(dst.vars.get("guard", 0))  # Statuses left to ignore.
	if g <= 0:
		return false
	dst.vars["guard"] = g - 1
	return true


## Once per second: March of the Deathless regeneration.
static func step(sim: BattleSim) -> void:
	if not sim.bonds.has("march_of_the_deathless") or sim.tick % CombatData.TICK_RATE != 0:
		return
	var r := float(sim.bonds["march_of_the_deathless"]["regen"])  # Fraction of max HP per second.
	for u: BattleUnit in sim.units:
		if u.alive and u.side == BattleUnit.UNDEAD and u.hp < u.max_hp:
			CombatResolver.heal(sim, null, u, u.max_hp * r)
