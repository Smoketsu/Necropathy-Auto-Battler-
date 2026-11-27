## Sfx (autoload): plays the sampled sound effects of SoundData through a
## small voice pool on an "SFX" bus. A lean take on Necropathy's Sfx: the
## sampled path only (no synthesizer; a sound without files is silent). The
## bus is created with set_bus_count(), never AudioServer.add_bus() (Godot
## 4.3's Web player inserts an added bus before Master and mutes everything).
## Silent and free headless. Uses wall-clock ms only to rate-limit sounds and
## its own RNG for pitch, never anything gameplay reads.
extends Node

## Name of the effects bus.
const BUS: StringName = &"SFX"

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


func _ready() -> void:
	_silent = DisplayServer.get_name() == "headless"
	if _silent:
		return
	if AudioServer.get_bus_index(BUS) == -1:
		var idx := AudioServer.bus_count  # Index of the new bus (end of the list).
		AudioServer.set_bus_count(idx + 1)
		AudioServer.set_bus_name(idx, BUS)
		AudioServer.set_bus_send(idx, &"Master")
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
