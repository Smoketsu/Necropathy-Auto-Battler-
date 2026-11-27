## EndgameCheck: the self-check of the second prestige layer and the endgame
## (part of `--meta-check`, MetaCheck.run()). Asserts: a Lichdom is refused
## before its wave and resets exactly its listed fields; Phylacteries multiply
## unit stats and Bone (neutral at 0); a version-2 save migrates and a full
## prestige-II state survives a round trip; every automation acts only through
## legal run-layer actions (Army Cap, unique cells, the Bone reserve) and
## switched-off automation is neutral; FarmSkip in slices equals Descent.play();
## masteries never drop; the Last Claim opens only after the last built wave and
## runs two act rules in one fight; trials are deterministic and pay once;
## achievements follow their counters. Returns the failures.
class_name EndgameCheck
extends RefCounted

## Failures found (text lines).
static var _fails: PackedStringArray = []


## Runs every check; returns the failure lines (empty = all passed).
static func run() -> PackedStringArray:
	_fails = PackedStringArray()
	_lichdom()
	_migration()
	_automation()
	_farm_skip()
	_masteries()
	_last_claim()
	_trials()
	_achievements()
	return _fails


## Lichdom: refused before the wave; pays; resets exactly RESETS; keeps the rest.
static func _lichdom() -> void:
	var m := MetaState.new()
	m.soul_ash = 400
	for id: String in ["sharpened_bones", "relic_altar", "reliquary", "profane_oath"]:
		Ossuary.buy(m, id)
	var s := RunState.new_run(41, MetaModifiers.of(m))
	m.best_wave_ever = LichdomData.LICHDOM_WAVE - 1
	_ok(not Lichdom.can(m) and Lichdom.lichdom(s) == null and not bool(Lichdom.preview(s)["open"]), "no Lichdom before wave %d" % LichdomData.LICHDOM_WAVE)
	m.best_wave_ever = 160
	s.best_wave = 160
	m.oath = 1
	m.pinned_sigil = "necrotic_vigor"
	m.relics = ["war_drum", "bone_flute"]
	m.owned = ["war_drum", "bone_flute"]
	m.bosses_cleared = ["alaric", "amaterasu"]
	m.kills = {"warrior": 50}
	m.masteries = {"warrior": 2}
	m.automation = {"auto_level": true}
	m.last_claim_best = 4
	m.reckonings = 9
	m.soul_ash_total = 900
	m.commander = ""
	Offline.record(m, 400, 10, true)
	var before := m.to_dict()
	var pv := Lichdom.preview(s)
	var p := Lichdom.phylacteries_for(160)
	_ok(bool(pv["open"]) and int(pv["phylacteries"]) == p and p > 0 and Lichdom.phylacteries_for(200) > p, "preview pays more past wave 150 (%d)" % p)
	var n := Lichdom.lichdom(s)
	_ok(n != null and n.wave == 1 and n.best_wave == 0 and n.units.is_empty() and n.class_levels.is_empty() and n.bone == ShopData.START_BONE, "Lichdom resets the descent")
	_ok(m.soul_ash == 0 and m.ossuary.is_empty() and m.oath == 0 and m.pinned_sigil == "" and m.relics.size() == RelicData.BASE_SLOTS, "Lichdom resets Soul Ash, Ossuary, Oath, pin, extra relic slots")
	_ok(m.phylacteries == p and m.phylacteries_total == p and m.lichdoms == 1 and m.cycle_best() == 0 and not Lichdom.can(m), "Lichdom pays and starts a new cycle")
	var after := m.to_dict()
	for k: String in ["bosses_cleared", "kills", "owned", "evolutions", "best_wave_ever", "reckonings", "soul_ash_total",
			"farm_ring", "commander", "ultimate", "difficulty"]:
		_ok(JSON.stringify(after[k]) == JSON.stringify(before[k]), "Lichdom keeps %s" % k)
	for k: String in ["masteries", "automation", "last_claim_best", "trials_won", "formations"]:
		_ok(JSON.stringify(after["p2"][k]) == JSON.stringify(before["p2"][k]), "Lichdom keeps %s" % k)
	_ok(is_equal_approx(n.meta.phylactery_mult(), pow(LichdomData.PHYLACTERY_MULT, float(p))) and MetaModifiers.of(MetaState.new()).phylactery_mult() == 1.0, "Phylactery multiplier")
	_ok(is_equal_approx(n.meta.bone_mult(), pow(LichdomData.PHYLACTERY_MULT, float(p))), "Phylacteries multiply Bone")
	# The next cycle's best counts from the Lichdom on.
	for i in 3:
		RunBot.turn(n)
		Descent.play(n)
	_ok(m.cycle_best() == n.best_wave and m.best_wave_ever == 160, "cycle best restarts after a Lichdom")


## Save version 2 -> 3, and a full prestige-II state round trip.
static func _migration() -> void:
	var v2 := '{"version": 2, "saved_at": 5, "meta": {"soul_ash": 7, "best_wave_ever": 151, "p2": {"phylacteries": 99}}, "run": {}}'
	var d := SaveGame.decode(v2)
	_ok(not d.is_empty() and (d["meta"] as MetaState).soul_ash == 7 and (d["meta"] as MetaState).phylacteries == 0
			and not (d["meta"] as MetaState).to_dict().has("p2"), "version 2 migrates (prestige-II fields at defaults)")
	var m := MetaState.new()
	_ok(not m.to_dict().has("p2"), "an empty state has no p2 block (old checksums kept)")
	m.phylacteries = 2
	m.phylacteries_total = 5
	m.lichdoms = 1
	m.cycle_best_wave = 120
	m.automation = {"auto_level": true, "auto_shop": false}
	m.auto_reserve = 30
	m.auto_reckon_wave = 90
	m.auto_track = {"seed": 3, "ticks": 1000, "peak": 12.5}
	m.formations = [[["warrior", 3, 0]], [], []]
	m.formation_slot = 0
	m.masteries = {"archer": 3}
	m.last_claim_best = 7
	m.trials_won = ["hardened_faith"]
	m.cosmetics = ["banner_blunted"]
	var back := MetaState.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	_ok(back.checksum() == m.checksum(), "prestige-II state survives a JSON round trip")
	var r := RunState.new_run(2)
	r.claim_from = 151
	_ok(RunState.from_dict(JSON.parse_string(JSON.stringify(r.to_dict()))).claim_from == 151 and not RunState.new_run(2).to_dict().has("claim_from"), "Last Claim run flag saved only when set")


## Automation: legal actions only; the reserve kept; switched off = neutral.
static func _automation() -> void:
	var m := MetaState.new()
	m.phylacteries = 20
	_ok(Automation.buy(m, "auto_reckon") == "" and Automation.buy(m, "auto_reckon") != "" and Automation.buy(MetaState.new(), "auto_level") != "", "automation bought once, needs Phylacteries")
	for id: String in LichdomData.AUTOMATION_ORDER:
		Automation.buy(m, id)
		Automation.set_on(m, id, false)
	var off := RunState.new_run(7, MetaModifiers.of(m))
	var none := RunState.new_run(7, MetaModifiers.of(MetaState.new()))
	for i in 12:
		RunBot.turn(off)
		RunBot.turn(none)
		Descent.play(off)
		Descent.play(none)
	_ok(off.checksum() == none.checksum(), "switched-off automation is neutral")
	for id: String in LichdomData.AUTOMATION_ORDER:
		Automation.set_on(m, id, true)
	Automation.set_reserve(m, 25)
	var s := RunState.new_run(8, MetaModifiers.of(m))
	RunBot.turn(s)  # A first board; automation does the rest.
	var acted: Dictionary = {}
	var legal := true
	for i in 60:
		var res := Descent.play(s)
		for a: String in res["auto"]:
			acted[a.get_slice(":", 0)] = true
			if a.begins_with("auto_level") or a.begins_with("auto_shop"):
				legal = legal and s.bone >= m.auto_reserve
		legal = legal and s.bone >= 0 and s.fielded_units().size() == s.board_units().size() - s.sitting_out().size() and _cells_unique(s)
		legal = legal and _fielded_cost(s) <= s.army_cap()
	_ok(legal, "automation keeps Army Cap, unique cells and the Bone reserve")
	_ok(acted.has("auto_level") and acted.has("auto_shop"), "auto-level and auto-shop act (%s)" % str(acted.keys()))
	# Formation memory restores a saved board onto fresh units.
	Automation.save_formation(m, s, 1)
	_ok(Automation.pick_formation(m, 1) == "" and Automation.pick_formation(m, 2) != "", "formation slots")
	var f := RunState.new_run(9, MetaModifiers.of(m))
	var want: Array = m.formations[1]
	f.add_unit(String(want[0][0]), 1, 0, 0)
	Automation.restore(f)
	_ok(RunState.cell_of(f.units[0]) == Vector2i(int(want[0][1]), int(want[0][2])) and int(f.units[0]["slot"]) < 0, "formation memory places a unit on its saved cell")
	# Auto-Reckon at a chosen wave.
	Automation.set_reckon_wave(m, 30)
	var w := RunState.new_run(10, MetaModifiers.of(m))
	w.best_wave = 29
	var no := Automation.wants_reckon(w)
	w.best_wave = 30
	_ok(not no and Automation.wants_reckon(w), "Auto-Reckon at the chosen wave")


## Army Cap taken by the units that fight.
static func _fielded_cost(s: RunState) -> int:
	var n := 0
	for u: Dictionary in s.fielded_units():
		n += Evolutions.cap_cost(u)
	return n


## True when no two board units share a cell and no two bench units a slot.
static func _cells_unique(s: RunState) -> bool:
	var seen: Dictionary = {}
	for u: Dictionary in s.units:
		var key := ("c%d,%d" % [int(u["cell"][0]), int(u["cell"][1])]) if int(u["slot"]) < 0 else "s%d" % int(u["slot"])
		if seen.has(key):
			return false
		seen[key] = true
	return true


## FarmSkip in odd slices plays exactly Descent.play()'s fights (and feeds the farm ring).
static func _farm_skip() -> void:
	var a := RunState.new_run(12, MetaModifiers.of(MetaState.new()))
	var b := RunState.new_run(12, MetaModifiers.of(MetaState.new()))
	for i in 25:
		RunBot.turn(a)
		RunBot.turn(b)
		Descent.play(a)
		Descent.play(b)
	a.farm = true
	b.farm = true
	a.meta.state.farm_ring.clear()
	b.meta.state.farm_ring.clear()
	for i in 4:
		Descent.play(a)
	var fs := FarmSkip.of(b)
	var guard := 0
	while fs.fights < 4 and fs.stopped == "" and guard < 100000:
		fs.advance(37)
		guard += 1
	_ok(fs.fights == 4 and a.checksum() == b.checksum() and a.meta.state.farm_ring == b.meta.state.farm_ring
			and b.meta.state.farm_ring.size() == 4, "farm skip equals Descent.play and feeds the offline ring")
	b.farm = false
	fs.advance(10)
	_ok(fs.stopped == "pushed", "farm skip stops when the run pushes")
	b.farm = true
	var fs2 := FarmSkip.of(b)
	var c := RunState.from_dict(b.to_dict())
	c.meta = b.meta
	fs2.advance(5)
	var done := fs2.stop()
	Descent.play(c)
	_ok(fs2.sim == null and fs2.stopped == "stopped" and done.size() == 1 and b.checksum() == c.checksum(), "farm skip stop() finishes the fight in progress")


## Masteries: earned at class levels 25 / 50 / 100 in one descent, never lowered.
static func _masteries() -> void:
	var m := MetaState.new()
	var s := RunState.new_run(13, MetaModifiers.of(m))
	s.class_levels = {"warrior": 51, "archer": 24}
	Masteries.record(m, s)
	_ok(Masteries.of(m, "warrior") == 2 and Masteries.of(m, "archer") == 0, "mastery levels from class levels")
	s.class_levels = {"warrior": 1}
	Masteries.record(m, s)
	_ok(Masteries.of(m, "warrior") == 2 and is_equal_approx(s.meta.mastery_mult("warrior"), 1.0 + 2.0 * LichdomData.MASTERY_BONUS), "masteries never drop")


## Last Claim: the gate is the last built wave; two act rules in one fight.
static func _last_claim() -> void:
	var lw := LastClaim.last_wave()
	var m := MetaState.new()
	m.best_wave_ever = lw - 1
	var s := RunState.new_run(14, MetaModifiers.of(m))
	s.best_wave = lw - 1
	_ok(lw == CampaignData.ACTS.size() * 3 * FormationData.WAVES_PER_STAGE and not LastClaim.open(m) and LastClaim.enter(s) != "", "Last Claim closed before wave %d" % lw)
	m.best_wave_ever = lw
	s.best_wave = lw
	_ok(LastClaim.open(m) and LastClaim.enter(s) == "" and s.claim_from == lw + 1 and s.wave == lw + 1 and LastClaim.active(s), "Last Claim opens after wave %d" % lw)
	var ab := LastClaim.acts(s.run_seed, s.wave)
	_ok(ab.size() == 2 and ab[0] != ab[1] and LastClaim.act_key(s) == ab[0] + "+" + ab[1], "two distinct acts per wave")
	var sim := BattleSim.new(BoardData.TEST_BOARDS["bonds"], FormationBuilder.build("corsair", 160, 1), 1, 160, "corsair+court")
	_ok(sim.rule != null and (sim.rule.get("parts") as Array).size() == 2, "two act rules in one fight")
	sim.release()  # Never stepped: drop its pending references.
	var none := BattleSim.new(BoardData.TEST_BOARDS["bonds"], FormationBuilder.build("covenant", 160, 1), 1, 160, "covenant+covenant")
	_ok(none.rule == null, "a pair of rule-less acts has no rule")
	none.release()
	var res := Descent.play(s)
	_ok(int(res["wave"]) == lw + 1, "a Last Claim wave plays")
	s.best_wave = lw + 3
	LastClaim.record(m, s)
	_ok(m.last_claim_best == 3 and is_equal_approx(s.meta.ash_mult(), 1.0 + 3.0 * LichdomData.CLAIM_ASH_PER_WAVE), "Last Claim record pays a Soul Ash multiplier")


## Trials: deterministic, paid once.
static func _trials() -> void:
	var m := MetaState.new()
	var wins := 0
	for id: String in TrialData.ORDER:
		var a := Trials.play(id)
		var b := Trials.play(id)
		_ok(int(a["checksum"]) == int(b["checksum"]) and bool(a["won"]) == bool(b["won"]), "trial %s deterministic" % id)
		if bool(a["won"]):
			wins += 1
		print("trial %s: won=%s waves_won=%d/%d" % [id, a["won"], int(a["waves_won"]), int(a["waves"])])
	var fake := {"won": true}
	_ok(Trials.claim(m, "hardened_faith", fake) != "" and m.owned.has("bone_abacus") and Trials.claim(m, "hardened_faith", fake) == "", "trial reward paid once")
	_ok(Trials.claim(m, "blunted_bones", {"won": false}) == "" and Trials.claim(m, "blunted_bones", fake) != "" and m.cosmetics.has("banner_blunted"), "cosmetic trial reward")


## Achievements follow their counters.
static func _achievements() -> void:
	var m := MetaState.new()
	_ok(Achievements.earned(m).is_empty(), "no achievements on an empty save")
	var before := Achievements.earned(m)
	m.best_wave_ever = 61
	m.bosses_cleared = ["alaric"]
	m.kills = {"warrior": 10000}
	_ok(Achievements.newly(m, before) == ["wave_25", "wave_60", "alaric_falls", "warrior_kills"], "achievements from counters")
	for id: String in AchievementData.ORDER:
		_ok(AchievementData.ACHIEVEMENTS.has(id), "achievement row %s" % id)


## Records `what` as failed unless `cond`.
static func _ok(cond: bool, what: String) -> void:
	if not cond:
		_fails.append(what)
