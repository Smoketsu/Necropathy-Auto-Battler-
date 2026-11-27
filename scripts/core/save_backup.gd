## SaveBackup: the save code behind Settings -> Save code (copied from Gravewatch,
## itself from Necropathy, and pointed at SaveGame's JSON file). A save code is the
## whole progress file (SaveGame.path: MetaState and the descent) gzipped and written
## as base64 behind SaveBackupData.CODE_PREFIX, so it moves between browsers and
## devices (iPhone Safari forgets an embedded page's storage). Device options are
## not part of it.
##   * Web build: Backup tries the browser clipboard and falls back to a native
##     prompt box showing the code; Restore reads a native prompt box.
##   * Desktop: the system clipboard.
## Restoring validates the code (prefix, base64, gzip, SaveGame.decode()) before
## anything is written, writes it like SaveGame.write() (temp file + rename), and
## the caller reloads through SaveGame.load_save(), the one load path. Never under
## the autotest (SaveGame.can_write() is false there). Static helpers, no gameplay.
class_name SaveBackup
extends RefCounted


## The save file's text as a save code ("" when there is no save file yet). The
## caller saves first so the code holds what is in memory.
static func export_code() -> String:
	if not FileAccess.file_exists(SaveGame.path):
		return ""
	var raw := FileAccess.get_file_as_bytes(SaveGame.path)  # The save file's bytes (JSON text).
	if raw.is_empty():
		return ""
	return SaveBackupData.CODE_PREFIX + Marshalls.raw_to_base64(raw.compress(FileAccess.COMPRESSION_GZIP))


## Decodes `code` into the save file's text, or "" when it is not a valid save code
## (wrong prefix, bad base64 or gzip, not a save SaveGame.decode() accepts).
static func decode(code: String) -> String:
	var c := code.strip_edges().replace(" ", "").replace("\n", "").replace("\r", "")  # Pasted code, whitespace removed.
	if not c.begins_with(SaveBackupData.CODE_PREFIX):
		return ""
	var b64 := c.substr(SaveBackupData.CODE_PREFIX.length())  # The base64 part.
	# Checked first: the engine's decoder logs an error for text that is not base64.
	var re := RegEx.create_from_string("^[A-Za-z0-9+/]+={0,2}$")  # Base64 alphabet with padding.
	if b64.length() % 4 != 0 or re.search(b64) == null:
		return ""
	var packed := Marshalls.base64_to_raw(b64)  # Gzipped bytes.
	if packed.is_empty():
		return ""
	var raw := packed.decompress_dynamic(SaveBackupData.MAX_SAVE_BYTES, FileAccess.COMPRESSION_GZIP)  # JSON bytes.
	if raw.is_empty():
		return ""
	var text := raw.get_string_from_utf8()  # The save file's text.
	return text if not SaveGame.decode(text).is_empty() else ""


## Replaces the save file with the save in `code` (the caller reloads it). Returns OK,
## ERR_INVALID_DATA for a code that is not a save, ERR_UNAVAILABLE when saving is off
## (the autotest), or the file error.
static func import_code(code: String) -> Error:
	if not SaveGame.can_write():
		return ERR_UNAVAILABLE
	return write_text(decode(code))


## Writes save text `text` over SaveGame.path (temp file + rename). ERR_INVALID_DATA for "".
static func write_text(text: String) -> Error:
	if text == "":
		return ERR_INVALID_DATA
	var tmp := SaveGame.path + ".tmp"  # Written first, then renamed over the save.
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(text)
	f.close()
	return DirAccess.rename_absolute(tmp, SaveGame.path)


## Hands `code` to the player: the clipboard, or (Web build, clipboard refused) a native
## prompt box showing the code. Web build: copied_on_web() reports the answer a moment later.
static func give_to_player(code: String) -> void:
	if OS.has_feature("web"):
		var js := "(function (c, m) { window.__otCopied = 0; try { if (navigator.clipboard && navigator.clipboard.writeText) { navigator.clipboard.writeText(c).then(function () { window.__otCopied = 1; }, function () { window.prompt(m, c); window.__otCopied = 2; }); return; } } catch (e) {} window.prompt(m, c); window.__otCopied = 2; })(%s, %s)" % [JSON.stringify(code), JSON.stringify(SaveBackupData.PROMPT_COPY)]
		JavaScriptBridge.eval(js, true)
	else:
		DisplayServer.clipboard_set(code)


## Web build: 1 when give_to_player()'s clipboard write succeeded, 2 when the prompt box
## showed the code instead, 0 while the browser has not answered. Desktop: always 1.
static func copied_on_web() -> int:
	if not OS.has_feature("web"):
		return 1
	var v: Variant = JavaScriptBridge.eval("window.__otCopied || 0", true)
	return int(v) if typeof(v) == TYPE_INT or typeof(v) == TYPE_FLOAT else 0


## Asks the player for a save code: a native prompt box on the Web build, the system
## clipboard on desktop. "" when nothing was given.
static func ask_player() -> String:
	if OS.has_feature("web"):
		var v: Variant = JavaScriptBridge.eval("window.prompt(%s, '') || ''" % JSON.stringify(SaveBackupData.PROMPT_PASTE), true)
		return String(v) if typeof(v) == TYPE_STRING else ""
	return DisplayServer.clipboard_get()
