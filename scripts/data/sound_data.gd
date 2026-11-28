## SoundData: the sampled sound effects (Necropathy's Kenney CC0-based takes,
## copied from assets/audio/sfx/) and how each plays. A sound id's takes are
## <id>.ogg, <id>_2.ogg, ... in SFX_DIR (Sfx picks one per play). Row keys
## follow Necropathy's SoundData.SOUNDS. Data only, no logic.
class_name SoundData
extends RefCounted

## Folder of the sampled takes.
const SFX_DIR: String = "res://assets/audio/sfx/"
## Folder of the stage songs (GDD §11.1; Necropathy's sampled songs, copied unchanged): <stage id>.ogg,
## looped from SongData.LOOPS (the intro plays once). DECISIONS N2.
const SONG_DIR: String = "res://assets/audio/music/"
## Volume (dB) of the song players on the Music bus (Gravewatch's value). Range -30..0.
const SONG_DB: float = -9.0  # TUNING (not in GDD)
## Seconds of the crossfade between two songs (the old fades out while the new fades in). Range 0.2-5.
const SONG_FADE_S: float = 1.5  # TUNING (not in GDD)
## Web build (DECISIONS Q1): the songs are left out of index.pck and fetched one at a time from
## this folder, relative to the page (build/web/music/<stage id>.ogg, copied by tools/web_music.sh).
const SONG_WEB_DIR: String = "music/"  # TUNING (not in GDD)
## Web: fetched songs kept in memory (the newest; ~0.6 MB each, so ~2 MB). Range 1-5.
const SONG_WEB_CACHE: int = 3  # TUNING (not in GDD)
## Web: seconds before a song fetch gives up (the previous song keeps playing). Range 5-120.
const SONG_WEB_TIMEOUT: float = 30.0  # TUNING (not in GDD)
## Voices (AudioStreamPlayers) shared by all sounds. Range 4-32.
const MAX_VOICES: int = 12  # TUNING (not in GDD)

## Sound id -> row:
##   volume_db    — playback volume (dB, typically -30..0).
##   max_voices   — most copies of this sound playing at once (the oldest is cut).
##   min_interval — ms before the same sound may start again (cheap rejection).
##   pitch_var    — random pitch spread per play (+- fraction, 0..0.5).
## Values are Necropathy's (scripts/data/sound_data.gd).
const SOUNDS: Dictionary = {
	"enemy_hit": {"volume_db": -23.0, "max_voices": 4, "min_interval": 30, "pitch_var": 0.18},  # TUNING (not in GDD)
	"enemy_death": {"volume_db": -20.0, "max_voices": 4, "min_interval": 40, "pitch_var": 0.15},  # TUNING (not in GDD)
	"summon_death": {"volume_db": -17.0, "max_voices": 3, "min_interval": 80, "pitch_var": 0.12},  # TUNING (not in GDD)
	"spear_cast": {"volume_db": -22.0, "max_voices": 3, "min_interval": 60, "pitch_var": 0.12},  # TUNING (not in GDD)
	"mage_burst": {"volume_db": -18.0, "max_voices": 3, "min_interval": 70, "pitch_var": 0.1},  # TUNING (not in GDD)
	"priest_ward": {"volume_db": -17.0, "max_voices": 1, "min_interval": 150, "pitch_var": 0.0},  # TUNING (not in GDD)
	# Main screen (GDD §10): shop, levels, results. Necropathy's UI takes and volumes.
	"purchase": {"volume_db": -13.0, "max_voices": 1, "min_interval": 90, "pitch_var": 0.0},  # TUNING (not in GDD) buy
	"denied": {"volume_db": -15.0, "max_voices": 1, "min_interval": 90, "pitch_var": 0.03},  # TUNING (not in GDD) a refused action
	"ui_tick": {"volume_db": -25.0, "max_voices": 2, "min_interval": 45, "pitch_var": 0.02},  # TUNING (not in GDD) toggles, moves
	"ui_confirm": {"volume_db": -17.0, "max_voices": 2, "min_interval": 60, "pitch_var": 0.0},  # TUNING (not in GDD) a won wave
	"level_up": {"volume_db": -11.0, "max_voices": 1, "min_interval": 200, "pitch_var": 0.0},  # TUNING (not in GDD) class / Necromancer Level
	"summon_rise": {"volume_db": -19.0, "max_voices": 2, "min_interval": 150, "pitch_var": 0.05},  # TUNING (not in GDD) a merge, a unit placed
	"boss_arrive": {"volume_db": -9.0, "max_voices": 1, "min_interval": 1000, "pitch_var": 0.0},  # TUNING (not in GDD) a boss wave starts
	"chest_open": {"volume_db": -9.0, "max_voices": 1, "min_interval": 300, "pitch_var": 0.0},  # TUNING (not in GDD) boss cleared, class unlocked
	"player_death": {"volume_db": -7.0, "max_voices": 1, "min_interval": 1000, "pitch_var": 0.0},  # TUNING (not in GDD) a lost wave
	"panel_open": {"volume_db": -23.0, "max_voices": 1, "min_interval": 80, "pitch_var": 0.04},  # TUNING (not in GDD) a menu opens (UiMotion)
	"panel_close": {"volume_db": -25.0, "max_voices": 1, "min_interval": 80, "pitch_var": 0.04},  # TUNING (not in GDD) a menu closes (UiMotion)
	"corpse_burst": {"volume_db": -16.0, "max_voices": 2, "min_interval": 90, "pitch_var": 0.1},  # TUNING (not in GDD) kegs, broadsides, blood pools
	"rogue_dash": {"volume_db": -20.0, "max_voices": 2, "min_interval": 80, "pitch_var": 0.1},  # TUNING (not in GDD) dashes, leaps, lunges, hooks
}
