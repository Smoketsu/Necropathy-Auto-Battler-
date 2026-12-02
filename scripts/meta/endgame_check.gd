## EndgameCheck: the self-check of the second prestige layer and the endgame
## (part of `--meta-check`, MetaCheck.run()). Asserts: a Lichdom is refused
## before its wave and resets exactly its listed fields; Phylacteries multiply
## unit stats (neutral at 0); a version-2 save migrates and a full prestige-II
## state survives a round trip; masteries follow lifetime kills and never drop;
## waves past the last built wave run two act rules in one fight and keep the
## record; trials are deterministic and pay once; achievements follow their
## counters. Returns the failures.
class_name EndgameCheck
extends RefCounted

## Failures found (text lines).
static var _fails: PackedStringArray = []


## Runs every check; returns the failure lines (empty = all passed).
static func run() -> PackedStringArray:
	_fails = PackedStringArray()
	_lichdom()
	_migration()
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
	m.best_wave_ever = LichdomData.LICHDOM_WAVE - 1
	_ok(not Lichdom.can(m) and not Lichdom.lichdom(m) and not bool(Lichdom.preview(m)["open"]), "no Lichdom before wave %d" % LichdomData.LICHDOM_WAVE)
	m.best_wave_ever = 160
	m.oath = 1
	m.pinned_sigil = "necrotic_vigor"
	m.relics = ["war_drum", "bone_flute"]
	m.owned = ["war_drum", "bone_flute"]
	m.bosses_cleared = ["alaric", "amaterasu"]
	m.kills = {"warrior": 50}
	m.masteries = {"warrior": 2}
	m.last_claim_best = 4
	m.runs = 9
	m.soul_ash_total = 900
	m.start_act = 2
	var before := m.to_dict()
	var pv := Lichdom.preview(m)
	var p := Lichdom.phylacteries_for(160)
	_ok(bool(pv["open"]) and int(pv["phylacteries"]) == p and p > 0 and Lichdom.phylacteries_for(200) > p, "preview pays more past its wave (%d)" % p)
	_ok(Lichdom.lichdom(m), "Lichdom taken")
	_ok(m.soul_ash == 0 and m.ossuary.is_empty() and m.oath == 0 and m.pinned_sigil == "" and m.relics.size() == RelicData.BASE_SLOTS, "Lichdom resets Soul Ash, Ossuary, Oath, pin, extra relic slots")
	_ok(m.phylacteries_total == p and m.lichdoms == 1 and m.cycle_best() == 0 and not Lichdom.can(m), "Lichdom pays and starts a new cycle")
	var after := m.to_dict()
	for k: String in ["bosses_cleared", "kills", "owned", "evolutions", "best_wave_ever", "runs", "soul_ash_total",
			"commander", "ultimate", "difficulty", "start_act"]:
		_ok(JSON.stringify(after[k]) == JSON.stringify(before[k]), "Lichdom keeps %s" % k)
	for k: String in ["masteries", "last_claim_best", "trials_won"]:
		_ok(JSON.stringify(after["p2"][k]) == JSON.stringify(before["p2"][k]), "Lichdom keeps %s" % k)
	var n := Prestige.next_run(m, null, 1, 41)
	_ok(is_equal_approx(n.meta.phylactery_mult(), pow(LichdomData.PHYLACTERY_MULT, float(p))) and MetaModifiers.of(MetaState.new()).phylactery_mult() == 1.0, "Phylactery multiplier")
	var e: Array = Descent.sim_board(n)
	_ok(e.is_empty() or is_equal_approx(float(e[0]["dmg_mult"]), n.meta.phylactery_mult()), "Phylacteries reach the board")
	# The next cycle's best counts from the Lichdom on.
	for i in 3:
		RunBot.turn(n)
		Descent.play(n)
	_ok(m.cycle_best() == n.best_wave and m.best_wave_ever == 160, "cycle best restarts after a Lichdom")


## Save version 2 migrates; a full prestige-II state round trip.
static func _migration() -> void:
	var v2 := '{"version": 2, "saved_at": 5, "meta": {"soul_ash": 7, "best_wave_ever": 151, "p2": {"phylacteries": 99}}, "run": {}}'
	var d := SaveGame.decode(v2)
	_ok(not d.is_empty() and (d["meta"] as MetaState).soul_ash == 7 and (d["meta"] as MetaState).phylacteries_total == 0
			and not (d["meta"] as MetaState).to_dict().has("p2"), "version 2 migrates (prestige-II fields at defaults)")
	var m := MetaState.new()
	_ok(not m.to_dict().has("p2"), "an empty state has no p2 block")
	m.phylacteries_total = 5
	m.lichdoms = 1
	m.cycle_best_wave = 120
	m.masteries = {"archer": 3}
	m.last_claim_best = 7
	m.trials_won = ["hardened_faith"]
	m.cosmetics = ["banner_blunted"]
	var back := MetaState.from_dict(JSON.parse_string(JSON.stringify(m.to_dict())))
	_ok(back.checksum() == m.checksum(), "prestige-II state survives a JSON round trip")


## Masteries: earned by lifetime kills (DECISIONS Z10), never lowered; recorded after a fight.
static func _masteries() -> void:
	var m := MetaState.new()
	var need: Array[int] = LichdomData.MASTERY_KILLS
	m.kills = {"warrior": need[1], "archer": need[0] - 1}
	Masteries.record(m)
	_ok(Masteries.of(m, "warrior") == 2 and Masteries.of(m, "archer") == 0, "mastery levels from lifetime kills")
	_ok(int(Masteries.row(m, "warrior")["next"]) == need[2] and int(Masteries.row(m, "archer")["next"]) == need[0], "the next mastery's kills")
	m.kills = {"warrior": 0}
	Masteries.record(m)
	var s := RunState.new_run(13, MetaModifiers.of(m))
	_ok(Masteries.of(m, "warrior") == 2 and is_equal_approx(s.meta.mastery_mult("warrior"), 1.0 + 2.0 * LichdomData.MASTERY_BONUS), "masteries never drop")
	var f := MetaState.new()
	f.kills = {"mage": need[0] - 1}
	var r := RunState.new_run(14, MetaModifiers.of(f))
	for i in 4:
		RunBot.turn(r)
		Descent.play(r)
	_ok(Masteries.of(f, "mage") == Masteries.level_for(int(f.kills.get("mage", 0))), "a fight records masteries")


## Past the last built wave: two act rules in one fight, nothing to enter; the record.
static func _last_claim() -> void:
	var lw := LastClaim.last_wave()
	var m := MetaState.new()
	var s := RunState.new_run(14, MetaModifiers.of(m))
	s.wave = lw
	_ok(lw == CampaignData.ACTS.size() * 3 * FormationData.WAVES_PER_STAGE and not LastClaim.active(s), "wave %d is the campaign's" % lw)
	s.wave = lw + 1
	s.best_wave = lw
	var ab := LastClaim.acts(s.run_seed, s.wave)
	_ok(LastClaim.active(s) and ab.size() == 2 and ab[0] != ab[1] and LastClaim.act_key(s) == ab[0] + "+" + ab[1], "two distinct acts per wave past %d" % lw)
	var sim := BattleSim.new(BoardData.TEST_BOARDS["bonds"], FormationBuilder.build("corsair", 160, 1), 1, 160, "corsair+court")
	_ok(sim.rule != null and (sim.rule.get("parts") as Array).size() == 2, "two act rules in one fight")
	sim.release()  # Never stepped: drop its pending references.
	var none := BattleSim.new(BoardData.TEST_BOARDS["bonds"], FormationBuilder.build("covenant", 160, 1), 1, 160, "covenant+covenant")
	_ok(none.rule == null, "a pair of rule-less acts has no rule")
	none.release()
	var res := Descent.play(s)
	_ok(int(res["wave"]) == lw + 1 and s.wave == lw + 2, "a Last Claim wave plays and the run moves on")
	s.best_wave = lw + 3
	LastClaim.record(m, s)
	_ok(m.last_claim_best == 3 and is_equal_approx(s.meta.ash_mult(), 1.0 + 3.0 * LichdomData.CLAIM_ASH_PER_WAVE), "the Last Claim record pays a Soul Ash multiplier")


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
