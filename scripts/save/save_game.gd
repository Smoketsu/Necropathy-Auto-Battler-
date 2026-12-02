## SaveGame: the one save file (GDD §12.1): JSON in user:// holding the
## MetaState, the current RunState (a run in progress, or an ended run whose
## results card is still up) and the wall-clock time of the save, with a
## `version` field and migrate() from day one. Before each overwrite the old
## main file is copied to the backup slot; a main file that fails to parse is
## replaced by the backup on load. Writes go to a temp file, then a rename.
## Never touches user:// under `--autotest` unless `--meta-save` is passed.
## Wall-clock time is read ONLY here (the save stamp); the sim never sees it.
class_name SaveGame
extends RefCounted

## Main file path (MetaData.SAVE_PATH; the meta-check points it elsewhere).
static var path: String = MetaData.SAVE_PATH
## Backup file path (MetaData.BACKUP_PATH; the meta-check points it elsewhere).
static var backup_path: String = MetaData.BACKUP_PATH


## True when saving / loading may touch user:// (not under --autotest unless --meta-save).
static func can_write() -> bool:
	var args := OS.get_cmdline_user_args()
	return not args.has("--autotest") or args.has("--meta-save")


## Wall-clock seconds now (Unix time; the only clock read of the meta layer).
static func now() -> int:
	return int(Time.get_unix_time_from_system())


## The save text for `meta` and `run` (null = no run) stamped `saved_at` (Unix s).
static func encode(meta: MetaState, run: RunState, saved_at: int) -> String:
	return JSON.stringify({"version": MetaData.SAVE_VERSION, "saved_at": saved_at, "meta": meta.to_dict(),
			"run": run.to_dict() if run != null else {}})


## Brings a parsed save Dictionary up to MetaData.SAVE_VERSION (in place) and
## returns it. Version 1 -> 2: meta "ash" renamed "soul_ash"; the lifetime and
## farm sections appear (MetaState defaults fill them). Version 2 -> 3: the
## prestige-II block "p2" starts empty (MetaState defaults). Version 3 -> 4
## (DECISIONS O3): Bone amounts become floats (Economy.to_save() data); an old
## int that had overflowed int64 into a negative number is repaired to 0.
## Version 4 -> 5 (DECISIONS Z11, the idle loop retired): the in-progress
## descent is dropped (a run never resumes across the change); "reckonings"
## becomes "runs"; the retired Ossuary rows (MetaData.RETIRED_ROWS) and levels
## above a row's new top are refunded in Soul Ash; the farm ring, automation,
## formation memory and Phylacteries in hand are dropped (Phylacteries EARNED,
## the multiplier, are kept).
static func migrate(d: Dictionary) -> Dictionary:
	var v := int(d.get("version", 1))
	if v < 2:
		var m: Dictionary = d.get("meta", {})
		if m.has("ash"):
			m["soul_ash"] = m["ash"]
			m.erase("ash")
		d["meta"] = m
		v = 2
	if v < 3:  # Version 2 -> 3: the prestige-II block; a version-2 player keeps every Phylactery field at its default.
		var m3: Dictionary = d.get("meta", {})
		m3.erase("p2")
		d["meta"] = m3
		v = 3
	if v < 4:  # Version 3 -> 4: overflowed (negative) Bone ints are repaired to 0; the rest read as floats.
		var r: Dictionary = d.get("run", {})
		for k: String in ["bone", "bone_earned", "bone_spent"]:
			if r.has(k):
				r[k] = Economy.from_save(r[k])
		for u in r.get("units", []):
			if u is Dictionary and (u as Dictionary).has("paid"):
				u["paid"] = Economy.from_save(u["paid"])
		v = 4
	if v < 5:  # Version 4 -> 5: the idle loop's run and fields go; meta progress stays.
		d["run"] = {}
		var m5: Dictionary = d.get("meta", {})
		m5["runs"] = int(m5.get("reckonings", 0))
		m5.erase("reckonings")
		m5.erase("farm_ring")
		var oss: Dictionary = m5.get("ossuary", {})
		var back := 0  # Soul Ash refunded.
		for id: String in oss.keys():
			var lv := int(oss[id])
			if MetaData.RETIRED_ROWS.has(id):
				var r: Array = MetaData.RETIRED_ROWS[id]
				for l in range(1, lv + 1):
					back += ceili(float(r[0]) * pow(float(r[1]), float(l - 1)) - 0.000001)
				oss.erase(id)
			elif OssuaryData.ROWS.has(id) and lv > int(OssuaryData.ROWS[id]["max_level"]):
				for l in range(int(OssuaryData.ROWS[id]["max_level"]) + 1, lv + 1):
					back += Ossuary.price(id, l)
				oss[id] = int(OssuaryData.ROWS[id]["max_level"])
		m5["ossuary"] = oss
		m5["soul_ash"] = int(m5.get("soul_ash", 0)) + back
		d["meta"] = m5
		v = 5
	d["version"] = v
	return d


## Parses save text: {"meta": MetaState, "run": RunState or null, "saved_at": int}
## or {} when it is not a valid save (bad JSON, missing meta, newer version).
static func decode(text: String) -> Dictionary:
	var j := JSON.new()  # Instance parse: a bad file is a return code, not an engine error line.
	if j.parse(text) != OK:
		return {}
	var parsed: Variant = j.data
	if not (parsed is Dictionary) or not (parsed as Dictionary).has("meta"):
		return {}
	var d := migrate(parsed as Dictionary)
	if int(d["version"]) > MetaData.SAVE_VERSION:
		return {}
	var meta := MetaState.from_dict(d["meta"])
	var run: RunState = null
	var rd: Dictionary = d.get("run", {})
	if not rd.is_empty():
		run = RunState.from_dict(rd)
		run.meta = MetaModifiers.of(meta)
	return {"meta": meta, "run": run, "saved_at": int(d.get("saved_at", 0))}


## Writes `meta` and `run` (null = no run) now. The current main file
## goes to the backup slot first. Returns OK, or ERR_UNAVAILABLE when can_write() is false.
static func save(meta: MetaState, run: RunState) -> Error:
	if not can_write():
		return ERR_UNAVAILABLE
	return write(meta, run, now())


## Writes the save with stamp `saved_at` (no can_write() check; save() and the meta-check use it).
static func write(meta: MetaState, run: RunState, saved_at: int) -> Error:
	if FileAccess.file_exists(path) and not decode(FileAccess.get_file_as_string(path)).is_empty():
		DirAccess.copy_absolute(path, backup_path)
	var tmp := path + ".tmp"  # Written first, then renamed over the main file.
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(encode(meta, run, saved_at))
	f.close()
	return DirAccess.rename_absolute(tmp, path)


## Loads the save: {"meta", "run" (or null), "saved_at", "from_backup": bool}; {} when there is no save (or
## can_write() is false: the caller starts fresh with MetaState.new()).
static func load_save() -> Dictionary:
	if not can_write():
		return {}
	return read(now())


## Reads the main file, else the backup; `at` = now (Unix s; kept for the callers, unused since offline progress is gone).
static func read(_at: int) -> Dictionary:
	var from_backup := false
	var d: Dictionary = decode(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else {}
	if d.is_empty() and FileAccess.file_exists(backup_path):
		d = decode(FileAccess.get_file_as_string(backup_path))
		from_backup = not d.is_empty()
	if d.is_empty():
		return {}
	d["from_backup"] = from_backup
	return d
