## SynergyCheck: the self-check of the later-class Bonds (DECISIONS B1-B6), run
## inside `--run-check` (run_checks() returns the failures). Asserts: each new
## pair Bond is on exactly when both classes stand at SynergyData.BOND_STARS
## (off with one at 1 star or missing); a mark ("held") is written only while a
## Bond that reads it is active; one mark bonus per hit, the highest (Anchor and
## Stone's "held" beats Killing Field's "stagger" on one boulder); half on a boss;
## Winter's Edge (Cold Blood / Shatterfall with a Draugr Thane, no Frost Wraith);
## the capstones count distinct classes of their own lists only. Headless.
class_name SynergyCheck
extends RefCounted

## Failures found (text lines).
static var _fails: PackedStringArray = []


## Runs every check; returns the failures (empty = ok).
static func run_checks() -> PackedStringArray:
	_fails.clear()
	for id: String in ["pinned_down", "anchor_and_stone", "broken_guard", "searchlight", "carrion_swarm",
			"fallen_choir", "black_ice", "blood_in_the_water", "aegis_of_tartarus"]:
		var cls: Array = SynergyData.BONDS[id]["classes"]  # The pair (plain class ids).
		_ok(_on([[cls[0], 2], [cls[1], 2]], id), "%s on at 2 stars" % id)
		_ok(not _on([[cls[0], 2], [cls[1], 1]], id), "%s off with one at 1 star" % id)
		_ok(not _on([[cls[0], 3]], id), "%s off with one class missing" % id)
	# Winter's Edge: the Thane is a second setter of Cold Blood and Shatterfall.
	_ok(_on([["draugr_thane", 2], ["rogue", 2]], "cold_blood"), "Winter's Edge: Cold Blood with a Thane")
	_ok(_on([["draugr_thane", 2], ["corpse_catapult", 2]], "shatterfall"), "Winter's Edge: Shatterfall with a Thane")
	_ok(not _on([["draugr_thane", 1], ["rogue", 2]], "cold_blood"), "Winter's Edge: Thane at 1 star is not enough")
	# Capstones: distinct classes of their own lists.
	var legion := "the_unhallowed_legion"
	_ok(_on([["bound_oni", 2], ["archfiend", 2], ["bonehorn", 2], ["ossuary_oak", 2]], legion), "Legion on with 4 of its list")
	_ok(not _on([["bound_oni", 2], ["archfiend", 2], ["bonehorn", 2], ["warrior", 2]], legion), "Legion off with a base class as 4th")
	_ok(not _on([["bound_oni", 2], ["bound_oni", 3], ["archfiend", 2], ["bonehorn", 2]], legion), "Legion counts a class once")
	_ok(not _on([["fallen_seraph", 2], ["grave_drone", 2], ["archer", 2]], "the_rain_of_ruin"), "Rain off with a base class as 3rd")
	_ok(_on([["fallen_seraph", 2], ["grave_drone", 2], ["succubus", 2]], "the_rain_of_ruin"), "Rain on with 3 of its list")
	_ok(not _on([["bound_oni", 2], ["archfiend", 2], ["bonehorn", 2], ["ossuary_oak", 2]], "the_charnel_menagerie"),
			"later classes never count toward the Menagerie")
	_marks()
	return _fails


## True when Bond `id` is on for a board of [class, stars] pairs.
static func _on(units: Array, id: String) -> bool:
	var board: Array = []  # Board entries.
	for i in units.size():
		board.append({"kind": units[i][0], "cell": Vector2i(i, 0), "stars": units[i][1]})
	return (Synergies.evaluate(board)["bonds"] as Array).has(id)


## Mark writing, one bonus per hit and the boss half, on a real sim (wave 10: Sir Alaric and his guard).
static func _marks() -> void:
	var enemies := FormationBuilder.build("", 10, 1)  # Has a boss.
	# Without Anchor and Stone (no catapult) a Spawn's stun lays no "held" mark.
	var off := BattleSim.new([{"kind": "spawn_of_the_deep", "cell": Vector2i(3, 0), "stars": 2}], enemies, 1, 10)
	var spawn_off := _first(off, "spawn_of_the_deep")  # The setter.
	var foe_off := _foe(off, false)  # A non-boss foe.
	CombatResolver.apply_status(off, spawn_off, foe_off, "stun", 1.0)
	_ok(CombatResolver.has_status(off, foe_off, "stun") and not CombatResolver.has_status(off, foe_off, "held"),
			"no held mark without its Bond")
	off.release()
	# With Anchor and Stone and Killing Field (Spawn + Catapult + Abomination).
	var board := [{"kind": "spawn_of_the_deep", "cell": Vector2i(3, 0), "stars": 2},
			{"kind": "abomination", "cell": Vector2i(4, 0), "stars": 2},
			{"kind": "corpse_catapult", "cell": Vector2i(3, 3), "stars": 2}]
	var sim := BattleSim.new(board, enemies, 1, 10)
	_ok(Synergies.on(sim, "anchor_and_stone") and Synergies.on(sim, "killing_field"), "anchor + killing field on")
	var spawn := _first(sim, "spawn_of_the_deep")
	var cat := _first(sim, "corpse_catapult")  # The finisher.
	var foe := _foe(sim, false)
	var boss := _foe(sim, true)
	var linger := float(SynergyData.BONDS["anchor_and_stone"]["status_mark"][3])  # Extra seconds.
	CombatResolver.apply_status(sim, spawn, foe, "stun", 1.0)
	_ok(CombatResolver.has_status(sim, foe, "held") and int(foe.statuses["held"][0]) == roundi((1.0 + linger) * CombatData.TICK_RATE),
			"held = stun + linger")
	var held := float(SynergyData.BONDS["anchor_and_stone"]["hit"][0]["mult"])  # Anchor's bonus.
	var stag := float(SynergyData.BONDS["killing_field"]["hit"][0]["mult"])  # Killing Field's.
	CombatResolver.apply_status(sim, null, foe, "stagger", 2.0)
	_ok(is_equal_approx(Synergies.hit_mult(sim, cat, foe), maxf(held, stag)), "one mark bonus per hit, the highest")
	_ok(is_equal_approx(Synergies.hit_mult(sim, spawn, foe), 1.0), "the setter gets no finisher bonus")
	if boss != null:
		CombatResolver.apply_status(sim, spawn, boss, "stun", 1.0)
		_ok(is_equal_approx(Synergies.hit_mult(sim, cat, boss), 1.0 + (held - 1.0) * 0.5), "half the bonus on a boss")
	else:
		_ok(false, "wave 10 has a boss")
	sim.release()


## The first undead unit of class `kind` in `sim`.
static func _first(sim: BattleSim, kind: String) -> BattleUnit:
	for u: BattleUnit in sim.units:
		if u.side == BattleUnit.UNDEAD and u.kind == kind:
			return u
	return null


## The first enemy unit that is (`boss`) or is not a boss in `sim`.
static func _foe(sim: BattleSim, boss: bool) -> BattleUnit:
	for u: BattleUnit in sim.units:
		if u.side == BattleUnit.ENEMY and (String(u.row.get("rank", "")) == "boss") == boss:
			return u
	return null


## Records `what` as failed unless `cond`.
static func _ok(cond: bool, what: String) -> void:
	if not cond:
		_fails.append(what)
