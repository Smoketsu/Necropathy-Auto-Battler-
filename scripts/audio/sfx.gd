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
## SoundData.SONG_DIR); the same id again, an unknown one, headless or under
## --autotest does nothing. The one music entry point (the top bar's wave label).
func play_music(stage_id: String) -> void:
	if _no_music or stage_id == music_id:
		return
	var path := SoundData.SONG_DIR + stage_id + ".ogg"  # Its song file.
	if not SongData.LOOPS.has(stage_id) or not ResourceLoader.exists(path):
		return
	music_id = stage_id
	var stream := load(path) as AudioStreamOggVorbis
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
