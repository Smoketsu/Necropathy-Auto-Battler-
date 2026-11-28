## Settings: the player's device options (autoload `Settings`; a lean take on
## Gravewatch's): master volume, music volume, Reduce motion (UiMotion becomes instant),
## scientific notation for big numbers (NumFmt, GDD §10.3) and the 8x watch
## speed switch (offered only once Grim Haste is bought). Stored in
## user://settings.cfg (ConfigFile), separate from the progress save: options
## belong to the device, not to a save code. Read under the autotest (so a bad
## file shows in a log) but never written there, and the autotest ignores the
## stored values (its runs must not depend on a player's settings).
## Purely presentation: nothing here reaches the sim.
extends Node

## Emitted after any option changed and was applied.
signal changed

## True under `-- --autotest` (motion instant, nothing written, defaults used).
var autotest: bool = false
## Master volume, linear 0..1 (0 mutes the Master bus).
var volume: float = MenuData.DEFAULT_VOLUME
## Music volume, linear 0..1 (the Music bus, under the master volume; 0 mutes the songs; DECISIONS N2).
var music: float = MenuData.DEFAULT_MUSIC
## True = UI motion is instant (accessibility "Reduce motion"; UiMotion.enabled()).
var reduce_motion: bool = false
## True = numbers past 1000 show as 1.23e4 instead of 12.3K (NumFmt.scientific).
var scientific: bool = false
## True = the speed button also offers 8x (only when the run's meta allows it; MetaModifiers.watch_8x()).
var watch_8x: bool = true
## True = fights cast the ultimate by themselves when the Soul meter is full (the sim's default,
## UltimateData.AUTO_FOES); false = only Cast does (farm, bots and checks always auto-cast).
var auto_ult: bool = true
## True = farm waves resolve without being drawn (Skip animations, GDD §5.4; FarmSkip); the top bar's Skip toggles it.
var skip_farm: bool = false


func _ready() -> void:
	autotest = OS.get_cmdline_user_args().has("--autotest")
	var cfg := ConfigFile.new()
	if cfg.load(MenuData.SETTINGS_PATH) == OK and not autotest:
		volume = clampf(float(cfg.get_value("audio", "volume", volume)), 0.0, 1.0)
		music = clampf(float(cfg.get_value("audio", "music", music)), 0.0, 1.0)
		reduce_motion = bool(cfg.get_value("feel", "reduce_motion", reduce_motion))
		scientific = bool(cfg.get_value("feel", "scientific", scientific))
		watch_8x = bool(cfg.get_value("feel", "watch_8x", watch_8x))
		auto_ult = bool(cfg.get_value("feel", "auto_ult", auto_ult))
		skip_farm = bool(cfg.get_value("feel", "skip_farm", skip_farm))
	_apply()


## Writes the options (skipped under the autotest).
func save_settings() -> void:
	if autotest:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "volume", volume)
	cfg.set_value("audio", "music", music)
	cfg.set_value("feel", "reduce_motion", reduce_motion)
	cfg.set_value("feel", "scientific", scientific)
	cfg.set_value("feel", "watch_8x", watch_8x)
	cfg.set_value("feel", "auto_ult", auto_ult)
	cfg.set_value("feel", "skip_farm", skip_farm)
	cfg.save(MenuData.SETTINGS_PATH)


## Sets option `key` ("volume", "music", "reduce_motion", "scientific", "watch_8x", "auto_ult", "skip_farm") to `value`, applies and saves it.
func set_option(key: String, value: Variant) -> void:
	set(key, value)
	volume = clampf(volume, 0.0, 1.0)
	music = clampf(music, 0.0, 1.0)
	_apply()
	save_settings()
	changed.emit()


## Pushes the options into the engine and the formatter.
func _apply() -> void:
	AudioServer.set_bus_mute(0, volume <= 0.001)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.001)))
	var mb := AudioServer.get_bus_index(Sfx.BUS_MUSIC)  # -1 headless (Sfx makes no buses there).
	if mb >= 0:
		AudioServer.set_bus_mute(mb, music <= 0.001)
		AudioServer.set_bus_volume_db(mb, linear_to_db(maxf(music, 0.001)))
	NumFmt.scientific = scientific
