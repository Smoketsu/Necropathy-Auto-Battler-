## MetaCheck: the meta layer's self-check (`-- --autotest --meta-check --meta-save`).
## Asserts: an empty MetaState changes nothing in a run; save -> load keeps
## both checksums (and measures the time away); a corrupted main file falls
## back to the backup; a version-1 save migrates; a Reckoning resets exactly
## the descent and keeps the MetaState (plus the Soul Ash it pays); the offline
## estimate is capped (Long Vigil raises the cap); refund-all returns every
## Soul Ash spent; ever-reached waves open unlocks. The file checks write only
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
		RunBot.turn(s)
		Descent.play(s)
	_ok(m.best_wave_ever == s.best_wave and m.best_wave_ever > 0, "best wave ever tracked")
	# Refund-all returns every Soul Ash spent.
	var r := MetaState.from_dict(m.to_dict())
	var spent := 500 - r.soul_ash  # Spent on the six rows above.
	_ok(Ossuary.refund_all(r) == spent and r.soul_ash == 500 and r.ossuary.is_empty(), "refund-all returns %d" % spent)
	# Offline: capped at 12 h, Long Vigil +2 h per level.
	var o := MetaState.new()
	for i in MetaData.FARM_RING + 3:
		Offline.record(o, 400, 10, true)  # 20 s + the pause per fight, 10 Bone.
	_ok(o.farm_ring.size() == MetaData.FARM_RING, "farm ring keeps the last %d" % MetaData.FARM_RING)
	var est := Offline.estimate(MetaModifiers.of(o), 100 * 3600)
	_ok(bool(est["capped"]) and int(est["counted_s"]) == MetaData.OFFLINE_CAP_S, "offline capped at 12 h")
	_ok(int(est["waves"]) == MetaData.OFFLINE_CAP_S / 22 and float(est["bone"]) == float(est["waves"]) * 10.0, "offline waves / Bone from the ring")
	o.ossuary["long_vigil"] = 2
	_ok(int(Offline.estimate(MetaModifiers.of(o), 100 * 3600)["counted_s"]) == MetaData.OFFLINE_CAP_S + 4 * 3600, "Long Vigil raises the cap")
	_ok(int(Offline.estimate(MetaModifiers.of(o), 3600)["counted_s"]) == 3600 and not bool(Offline.estimate(MetaModifiers.of(o), 3600)["capped"]), "uncapped short absence")
	# Reckoning: refused below the opening wave; resets the descent, keeps the meta.
	var fresh := RunState.new_run(3, MetaModifiers.of(MetaState.new()))
	_ok(Prestige.reckon(fresh) == null, "no Reckoning before wave %d" % MetaData.RECKON_WAVE)
	s.best_wave = maxi(s.best_wave, 40)
	var before := m.to_dict()
	var pv := Prestige.preview(s)
	_ok(int(pv["next_wave"]) == 50 and int(pv["adds"]) > 0, "preview: next stage adds Soul Ash")
	var n := Prestige.reckon(s)
	_ok(n != null and m.soul_ash == int(before["soul_ash"]) + int(pv["ash"]) and m.reckonings == 1, "Reckoning pays the preview")
	_ok(n != null and n.wave == 1 and n.best_wave == 0 and n.bone == ShopData.START_BONE and n.units.is_empty()
			and n.class_levels.is_empty() and n.necro_level == 1 and n.fights == 0 and not n.farm, "Reckoning resets the descent")
	_ok(m.ossuary == before["ossuary"] and m.bosses_cleared == before["bosses_cleared"] and m.kills == before["kills"]
			and m.farm_ring == before["farm_ring"], "Reckoning keeps the meta")
	_ok(n != null and n.meta.state == m, "the new descent reads the same meta")
	# Unlocks: a wave reached in an earlier descent stays open.
	var u := RunState.new_run(9, MetaModifiers.of(MetaState.new()))
	_ok(not Shop.unlocked(u, "corpse_catapult"), "catapult closed at the start")
	u.meta.state.best_wave_ever = 27
	_ok(Shop.unlocked(u, "corpse_catapult"), "catapult open from an earlier descent's wave 27")
	# Migration: a version-1 save (Soul Ash as "ash").
	var v1 := '{"version": 1, "saved_at": 100, "meta": {"ash": 42, "ossuary": {"grave_tithe": 2}}, "run": {}}'
	var d := SaveGame.decode(v1)
	_ok(not d.is_empty() and (d["meta"] as MetaState).soul_ash == 42 and (d["meta"] as MetaState).level("grave_tithe") == 2
			and d["run"] == null, "version 1 migrates")
	_ok(SaveGame.decode("{not json").is_empty() and SaveGame.decode('{"version": 99, "meta": {}}').is_empty(), "bad / newer saves refused")
	# Huge numbers (DECISIONS O1-O3): a save with 1e25 Bone (and huge paid / reserve / ring values) encodes and
	# decodes exactly, keeps both checksums, and a version-3 save's overflowed (negative) Bone is repaired to 0.
	var hm := MetaState.from_dict(m.to_dict())
	hm.auto_reserve = 3.0e22
	hm.farm_ring.append([900, 7.77e40, 1])
	var hr := RunState.from_dict(n.to_dict())
	hr.bone = 1e25
	hr.bone_earned = 1.2345678901234567e30
	hr.add_unit("warrior", 1, 4.4e19, 0)
	var hd := SaveGame.decode(SaveGame.encode(hm, hr, 1))
	_ok(not hd.is_empty() and (hd["run"] as RunState).bone == 1e25 and (hd["run"] as RunState).checksum() == hr.checksum()
			and (hd["meta"] as MetaState).checksum() == hm.checksum() and (hd["meta"] as MetaState).auto_reserve == 3.0e22, "1e25 Bone save round trip")
	var v3 := SaveGame.decode('{"version": 3, "saved_at": 5, "meta": {}, "run": %s}' % JSON.stringify(n.to_dict()).replace('"bone":10,', '"bone":-9223372036854775808,'))
	_ok(not v3.is_empty() and (v3["run"] as RunState).bone == 0.0, "version 3 -> 4 repairs an overflowed Bone")
	_files(m, n)
	_fails.append_array(Part1Check.meta_checks())  # Reliquary pin, Commander auras, relics.
	_fails.append_array(EndgameCheck.run())  # Lichdom, automation, masteries, farm skip, Last Claim, trials, achievements.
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
			and (back["run"] as RunState).checksum() == run.checksum() and int(back["away_s"]) == 500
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


## Records `what` as failed unless `cond`.
static func _ok(cond: bool, what: String) -> void:
	if not cond:
		_fails.append(what)
