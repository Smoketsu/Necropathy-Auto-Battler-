## Sfx (autoload): plays the sampled sound effects of SoundData through a
## small voice pool on an "SFX" bus. A lean take on Necropathy's Sfx: the
## sampled path only (no synthesizer; a sound without files is silent). The
## bus is created with set_bus_count(), never AudioServer.add_bus() (Godot
## 4.3's Web player inserts an added bus before Master and mutes everything).
## Silent and free headless. Uses wall-clock ms only to rate-limit sounds and
## its own RNG for pitch, never anything gameplay reads.
## Music (GDD §11.1, DECISIONS N2): play_music(stage id) crossfades to that
## stage's song (SoundData.SONG_DIR, looped from SongData.LOOPS) on a "Music"
## bus, also made with set_bus_count(); Settings sets its volume. Nothing is
## loaded or played headless or under --autotest.
## Songs on demand (DECISIONS Q1, Gravewatch's P1): the Web build has no songs in index.pck;
## _songs_fetched() is the one switch, and a stage's song is fetched from SoundData.SONG_WEB_DIR
## beside the page (HTTPRequest -> AudioStreamOggVorbis.load_from_buffer()) while the previous
## song keeps playing (silence before the first); the last SONG_WEB_CACHE songs stay in memory, a
## failed fetch keeps the previous song and is tried again on the next stage change.
extends Node

## Name of the effects bus.
const BUS: StringName = &"SFX"
## Name of the music bus (its volume is Settings.music).
const BUS_MUSIC: StringName = &"Music"

## Sound id -> Array of AudioStreams (its takes).
var _takes: Dictionary = {}
## The voice pool.
var _voices: Array[AudioStreamPlayer] = []
## Sound id -> wall-clock ms of its last start (rate limit).
var _last: Dictionary = {}
## Pitch / take randomness (audio only, never gameplay).
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
## True headless: play() does nothing.
var _silent: bool = false
## True headless or under --autotest: play_music() does nothing.
var _no_music: bool = false
## The two song players (crossfade: the current one fades in, the other out).
var _songs: Array[AudioStreamPlayer] = []
## Linear gain (0..1) of each song player, on top of SoundData.SONG_DB.
var _gains: Array[float] = [0.0, 0.0]
## Index in _songs of the player of the current song.
var _cur: int = 0
## Stage id of the current song ("" = none).
var music_id: String = ""
## Web (DECISIONS Q1): the request that fetches a song beside the page (null off the Web / headless).
var _http: HTTPRequest = null
## Web: stage id whose song _http is fetching ("" = none in flight).
var _fetching: String = ""
## Web: stage id whose last fetch failed ("" = none); not asked again until another stage is.
var _failed: String = ""
## Web: stage ids of the fetched songs kept in memory, oldest first (at most SoundData.SONG_WEB_CACHE).
var _cache_order: Array[String] = []
## Web: stage id -> its fetched AudioStreamOggVorbis (the songs in _cache_order).
var _cache: Dictionary = {}


func _ready() -> void:
	_silent = DisplayServer.get_name() == "headless"
	_no_music = _silent or OS.get_cmdline_user_args().has("--autotest")
	if _silent:
		return
	process_mode = Node.PROCESS_MODE_ALWAYS  # Fades run while a menu pauses the tree.
	for b: StringName in [BUS, BUS_MUSIC]:
		if AudioServer.get_bus_index(b) == -1:
			var idx := AudioServer.bus_count  # Index of the new bus (end of the list).
			AudioServer.set_bus_count(idx + 1)
			AudioServer.set_bus_name(idx, b)
			AudioServer.set_bus_send(idx, &"Master")
	for i in 2:
		var sp := AudioStreamPlayer.new()
		sp.bus = BUS_MUSIC
		sp.volume_db = -80.0
		add_child(sp)
		_songs.append(sp)
	if _songs_fetched() and not _no_music:
		_http = HTTPRequest.new()
		_http.timeout = SoundData.SONG_WEB_TIMEOUT
		_http.request_completed.connect(_on_song_fetched)
		add_child(_http)
	for id: String in SoundData.SOUNDS:
		var list: Array = []  # This sound's takes.
		var path := SoundData.SFX_DIR + id + ".ogg"  # Next take's file.
		while ResourceLoader.exists(path):
			list.append(load(path))
			path = SoundData.SFX_DIR + "%s_%d.ogg" % [id, list.size() + 1]
		_takes[id] = list
	for i in SoundData.MAX_VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = BUS
		add_child(p)
		_voices.append(p)


## Plays sound `id` (a SoundData.SOUNDS key; unknown or file-less ids are silent).
func play(id: String) -> void:
	if _silent or not SoundData.SOUNDS.has(id) or (_takes.get(id, []) as Array).is_empty():
		return
	var row: Dictionary = SoundData.SOUNDS[id]
	var now := Time.get_ticks_msec()  # Rate limit clock (audio only).
	if now - int(_last.get(id, -100000)) < int(row["min_interval"]):
		return
	var same := 0  # Copies of this sound playing.
	var voice: AudioStreamPlayer = null  # Voice to use.
	for p: AudioStreamPlayer in _voices:
		if p.playing and p.get_meta("id", "") == id:
			same += 1
		elif not p.playing and voice == null:
			voice = p
	if same >= int(row["max_voices"]) or voice == null:
		return
	_last[id] = now
	var takes: Array = _takes[id]
	voice.stream = takes[_rng.randi() % takes.size()]
	voice.volume_db = float(row["volume_db"])
	var pv := float(row["pitch_var"])  # Pitch spread.
	voice.pitch_scale = 1.0 + _rng.randf_range(-pv, pv)
	voice.set_meta("id", id)
	voice.play()


## Crossfades to stage `stage_id`'s song (a SongData.LOOPS key with a file in
## SoundData.SONG_DIR, or beside the page on the Web); the same id again, an unknown one, headless
## or under --autotest does nothing. The one music entry point (the top bar's wave label).
func play_music(stage_id: String) -> void:
	if _no_music or not SongData.LOOPS.has(stage_id):
		return
	if stage_id == music_id:
		if _http != null and _fetching != "":
			_http.cancel_request()  # Back on the playing stage: drop the other stage's fetch.
			_fetching = ""
		return
	if not _songs_fetched():
		var path := SoundData.SONG_DIR + stage_id + ".ogg"  # Its song file.
		if ResourceLoader.exists(path):
			_put_song(stage_id, load(path) as AudioStreamOggVorbis)
		return
	if stage_id == _fetching or stage_id == _failed:
		return
	_failed = ""
	if _cache.has(stage_id):
		_put_song(stage_id, _cache[stage_id])
		return
	_http.cancel_request()
	var url := String(JavaScriptBridge.eval("new URL('%s', document.baseURI).href" % (SoundData.SONG_WEB_DIR + stage_id + ".ogg"), true))  # Absolute URL of the file.
	_fetching = stage_id if _http.request(url) == OK else ""


## THE one place that decides where the songs come from (DECISIONS Q1): the Web build fetches
## them from SoundData.SONG_WEB_DIR beside the page (they are not in index.pck, so a phone never
## holds all 45); every other build loads them from SONG_DIR.
static func _songs_fetched() -> bool:
	return OS.has_feature("web")


## Web: a song fetch finished. A good file is cached and crossfaded in; anything else keeps the
## previous song (one line) and is not asked again until the stage changes.
func _on_song_fetched(result: int, code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var stage_id := _fetching  # The stage the file belongs to.
	_fetching = ""
	var stream: AudioStreamOggVorbis = null  # The decoded song (null = bad answer).
	if result == HTTPRequest.RESULT_SUCCESS and code == 200 and not body.is_empty():
		stream = AudioStreamOggVorbis.load_from_buffer(body)
	if stream == null:
		_failed = stage_id
		print("[audio] song %s: not fetched (result %d, HTTP %d); the previous song plays" % [stage_id, result, code])
		return
	_cache[stage_id] = stream
	_cache_order.append(stage_id)
	if _cache_order.size() > SoundData.SONG_WEB_CACHE:
		_cache.erase(_cache_order.pop_front())
	print("[audio] song %s: %d KB fetched" % [stage_id, body.size() / 1024])
	_put_song(stage_id, stream)


## Puts `stream` (stage `stage_id`'s song; null = nothing happens) on the other player and
## crossfades to it; its intro plays once, then it loops from SongData.LOOPS (DECISIONS N2).
func _put_song(stage_id: String, stream: AudioStreamOggVorbis) -> void:
	if stream == null:
		return
	music_id = stage_id
	stream.loop = true
	stream.loop_offset = float(SongData.LOOPS[stage_id])
	_cur = 1 - _cur
	var sp := _songs[_cur]
	sp.stream = stream
	_gains[_cur] = 0.0
	sp.volume_db = -80.0
	sp.play()


## Moves each song player's gain toward 1 (the current one) or 0 (the other)
## over SoundData.SONG_FADE_S; a silent old player stops and drops its stream.
func _process(delta: float) -> void:
	if _songs.is_empty():
		return
	var step := delta / SoundData.SONG_FADE_S  # Gain change this frame.
	for i in 2:
		var sp := _songs[i]
		if not sp.playing:
			continue
		_gains[i] = move_toward(_gains[i], 1.0 if i == _cur else 0.0, step)
		if _gains[i] <= 0.0 and i != _cur:
			sp.stop()
			sp.stream = null
			continue
		sp.volume_db = SoundData.SONG_DB + linear_to_db(maxf(_gains[i], 0.0001))


## Drops the songs at quit (no stream left in use at exit).
func _exit_tree() -> void:
	for sp: AudioStreamPlayer in _songs:
		sp.stop()
		sp.stream = null
