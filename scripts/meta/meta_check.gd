## MetaCheck: the meta layer's self-check (`-- --autotest --meta-check --meta-save`).
## Asserts: an empty MetaState changes nothing in a run; save -> load keeps
## both checksums; a corrupted main file falls back to the backup; a version-1
## save and a REAL version-4 save of the idle loop (tools/fixtures/save_v4.json,
## written by the old code) migrate (DECISIONS Z11: run dropped, retired rows
## refunded, meta kept); a run's end pays once and the next run starts fresh on
## the same meta; refund-all returns every Soul Ash spent; ever-reached waves
## open unlocks; Grave Wards and Grave Tithe change exactly their numbers. The file checks write only
## user://meta_check*.json (removed afterwards) and need `--meta-save`; without
## it they are reported as skipped. Prints "META CHECK OK" or each failure.
class_name MetaCheck
extends RefCounted

## Failures found (text lines).
static var _fails: PackedStringArray = []


## Runs every check; returns the exit code.
static func run() -> int:
	_fails.clear()
	# Neutral: an empty meta save plays exactly like no meta at all.
	var a := RunState.new_run(5)
	var b := RunState.new_run(5, MetaModifiers.of(MetaState.new()))
	for i in 6:
		RunBot.turn(a)
		RunBot.turn(b)
		Descent.play(a)
		Descent.play(b)
	_ok(a.checksum() == b.checksum(), "empty MetaState is neutral")
	# A meta save with some of everything, and a run that used it.
	var m := MetaState.new()
	m.soul_ash = 500
	for id: String in ["necrotic_marrow", "sharpened_bones", "grave_tithe", "legion_of_bone", "bone_mail", "last_rites"]:
		_ok(Ossuary.buy(m, id), "buy %s" % id)
	var s := RunState.new_run(11, MetaModifiers.of(m))
	_ok(s.army_cap() == 4, "Legion of Bone +1 Army Cap")
	var lr := BattleSim.new([{"kind": "archer", "cell": Vector2i(3, 3)}], FormationBuilder.build("", 10, 1), 1, 10)
	lr.last_rites = true
	lr.run()
	_ok(not lr.last_rites and lr.winner == BattleUnit.ENEMY, "Last Rites spares the first fallen once")
	for i in 30:
		s.lives = s.max_lives()  # The run must not end here (it would pay Soul Ash early), whatever the balance.
		RunBot.turn(s)
		Descent.play(s)
	_ok(m.best_wave_ever == s.best_wave and m.best_wave_ever > 0, "best wave ever tracked")
	_ok(int(s.income_preview(false)["bonus"]) == 1, "Grave Tithe +1 Bone a round")
	# Refund-all returns every Soul Ash spent.
	var r := MetaState.from_dict(m.to_dict())
	var spent := 500 - r.soul_ash  # Spent on the six rows above.
	_ok(Ossuary.refund_all(r) == spent and r.soul_ash == 500 and r.ossuary.is_empty(), "refund-all returns %d" % spent)
	# Grave Wards: +1 life a run.
	var gw := MetaState.new()
	gw.soul_ash = 1000
	Ossuary.buy(gw, "grave_wards")
	_ok(RunState.new_run(4, MetaModifiers.of(gw)).lives == ShopData.START_LIVES + 1, "Grave Wards +1 life")
	# A run's end: pays once, the next run starts fresh and reads the same meta.
	s.best_wave = maxi(s.best_wave, 40)
	var before := m.to_dict()
	var want := Prestige.ash_for(s.best_wave, s.meta)
	var card := Prestige.end_run(s)
	_ok(s.over and m.soul_ash == int(before["soul_ash"]) + want and int(card["ash"]) == want and m.runs == 1, "a run's end pays %d Soul Ash" % want)
	var n := Prestige.next_run(m, s, 1)
	_ok(n.wave == 1 and n.best_wave == 0 and n.bone == ShopData.START_BONE and n.units.is_empty() and n.necro_level == 1
			and n.fights == 0 and n.lives == n.max_lives() and not n.over, "the next run starts fresh")
	_ok(m.ossuary == before["ossuary"] and m.bosses_cleared == before["bosses_cleared"] and m.kills == before["kills"], "the run's end keeps the meta")
	_ok(n.meta.state == m, "the next run reads the same meta")
	# Unlocks: a wave reached in an earlier run stays open.
	var u := RunState.new_run(9, MetaModifiers.of(MetaState.new()))
	_ok(not Shop.unlocked(u, "corpse_catapult"), "catapult closed at the start")
	u.meta.state.best_wave_ever = 27
	_ok(Shop.unlocked(u, "corpse_catapult"), "catapult open from an earlier run's wave 27")
	# Migration: a version-1 save (Soul Ash as "ash").
	var v1 := '{"version": 1, "saved_at": 100, "meta": {"ash": 42, "ossuary": {"grave_tithe": 2}}, "run": {}}'
	var d := SaveGame.decode(v1)
	_ok(not d.is_empty() and (d["meta"] as MetaState).soul_ash == 42 and (d["meta"] as MetaState).level("grave_tithe") == 2
			and d["run"] == null, "version 1 migrates")
	_ok(SaveGame.decode("{not json").is_empty() and SaveGame.decode('{"version": 99, "meta": {}}').is_empty(), "bad / newer saves refused")
	_v4()
	# Huge numbers (DECISIONS O1-O3): a save with 1e25 Bone (and a huge paid) encodes and decodes exactly.
	var hm := MetaState.from_dict(m.to_dict())
	var hr := RunState.from_dict(n.to_dict())
	hr.bone = 1e25
	hr.bone_earned = 1.2345678901234567e30
	hr.add_unit("warrior", 1, 4.4e19, 0)
	var hd := SaveGame.decode(SaveGame.encode(hm, hr, 1))
	_ok(not hd.is_empty() and (hd["run"] as RunState).bone == 1e25 and (hd["run"] as RunState).checksum() == hr.checksum()
			and (hd["meta"] as MetaState).checksum() == hm.checksum(), "1e25 Bone save round trip")
	var v3 := SaveGame.decode('{"version": 3, "saved_at": 5, "meta": {"soul_ash": 3}, "run": {"bone": -9223372036854775808}}')
	_ok(not v3.is_empty() and v3["run"] == null and (v3["meta"] as MetaState).soul_ash == 3, "version 3 migrates through 4 to 5 (its run dropped)")
	_files(m, n)
	_fails.append_array(Part1Check.meta_checks())  # Reliquary pin, Commander auras, relics.
	_fails.append_array(EndgameCheck.run())  # Lichdom, masteries, the Last Claim, trials, achievements.
	for f: String in _fails:
		print("META CHECK FAIL: " + f)
	print("META CHECK OK" if _fails.is_empty() else "META CHECK FAILED (%d)" % _fails.size())
	return 0 if _fails.is_empty() else 1


## The file checks (round trip, backup fallback) on user://meta_check*.json.
static func _files(m: MetaState, run: RunState) -> void:
	if not SaveGame.can_write():
		print("meta check: file checks skipped (pass --meta-save)")
		return
	SaveGame.path = "user://meta_check.json"
	SaveGame.backup_path = "user://meta_check.bak.json"
	for p: String in [SaveGame.path, SaveGame.backup_path]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	Descent.play(run)
	var first_meta := m.checksum()
	_ok(SaveGame.write(m, run, 1000) == OK, "write")
	var back := SaveGame.read(1500)
	_ok(not back.is_empty() and (back["meta"] as MetaState).checksum() == m.checksum()
			and (back["run"] as RunState).checksum() == run.checksum()
			and not bool(back["from_backup"]), "save -> load keeps both checksums")
	var again: RunState = back["run"]
	Descent.play(run)
	Descent.play(again)
	_ok(again.checksum() == run.checksum(), "same play after loading")
	m.soul_ash += 7
	_ok(SaveGame.write(m, run, 2000) == OK, "second write")
	var f := FileAccess.open(SaveGame.path, FileAccess.WRITE)
	f.store_string("{\"version\": 2, \"meta\": {trunc")
	f.close()
	var fb := SaveGame.read(2000)
	_ok(not fb.is_empty() and bool(fb["from_backup"]) and (fb["meta"] as MetaState).checksum() == first_meta, "corrupted main falls back to the backup")
	for p: String in [SaveGame.path, SaveGame.backup_path]:
		DirAccess.remove_absolute(p)
	SaveGame.path = MetaData.SAVE_PATH
	SaveGame.backup_path = MetaData.BACKUP_PATH


## The real version-4 save (tools/fixtures/save_v4.json, written by the idle loop's own code: a
## Reckoned run, retired rows bought, Phylacteries and automation) migrates to version 5.
static func _v4() -> void:
	var raw := FileAccess.get_file_as_string("res://tools/fixtures/save_v4.json")
	var old: Dictionary = JSON.parse_string(raw)
	var om: Dictionary = old["meta"]
	var refund := 0  # What the retired rows cost.
	for id: String in MetaData.RETIRED_ROWS:
		var r: Array = MetaData.RETIRED_ROWS[id]
		for l in range(1, int((om["ossuary"] as Dictionary).get(id, 0)) + 1):
			refund += ceili(float(r[0]) * pow(float(r[1]), float(l - 1)) - 0.000001)
	var d := SaveGame.decode(raw)
	_ok(not d.is_empty() and d["run"] == null, "version 4: the idle descent is dropped")
	if d.is_empty():
		return
	var m := d["meta"] as MetaState
	_ok(refund > 0 and m.soul_ash == int(om["soul_ash"]) + refund, "version 4: retired rows refunded (%d Soul Ash)" % refund)
	_ok(m.runs == int(om["reckonings"]) and m.best_wave_ever == int(om["best_wave_ever"]) and m.kills.size() == (om["kills"] as Dictionary).size()
			and m.bosses_cleared.size() == (om["bosses_cleared"] as Array).size(), "version 4: runs, best wave, kills and bosses kept")
	_ok(m.level("sharpened_bones") == int(om["ossuary"]["sharpened_bones"]) and m.level("head_start") == 0 and not m.ossuary.has("long_vigil"), "version 4: live rows kept, retired rows gone")
	_ok(m.phylacteries_total == int(om["p2"]["phylacteries_total"]) and m.lichdoms == int(om["p2"]["lichdoms"]) and Masteries.of(m, "warrior") == 1, "version 4: Phylacteries earned, Lichdoms and masteries kept")
	_ok(not m.to_dict().has("farm_ring") and not JSON.stringify(m.to_dict()).contains("automation"), "version 4: the idle fields are gone")
	var again := SaveGame.decode(SaveGame.encode(m, null, 2))
	_ok(not again.is_empty() and (again["meta"] as MetaState).checksum() == m.checksum(), "version 5 re-saves the migrated meta")


## Records `what` as failed unless `cond`.
static func _ok(cond: bool, what: String) -> void:
	if not cond:
		_fails.append(what)
