## MenuData: layout, words and timings of the menus around the main screen
## (MenuScreen and its screens in scripts/screen/: the title / pause menu,
## the Ossuary, Settings, the run-over results card, the trials, the Abandon dialog).
## Copied in part from Gravewatch's MenuData (the shared frame, DECISIONS M4
## there). Data only, no logic.
class_name MenuData
extends RefCounted

# --- Portrait (GDD §10.1; DECISIONS P7) -------------------------------------------------------

## Portrait replacements of the layout constants below, read through MenuScreen.lay(key) while the
## window is taller than wide (Orientation): narrower panels and fewer grid columns, so a menu reflows
## to the 720-wide portrait column instead of shrinking its text. Keys: constant name -> value (same type).
const PORTRAIT: Dictionary = {
	"OSSUARY_W": 620.0,  # Ossuary content width (layout px).
	"OSSUARY_NAME_W": 170.0,  # Ossuary row name column (layout px).
	"VAULT_W": 620.0,  # Trials content width (layout px).
	"VAULT_NAME_W": 160.0,  # Trials row name column (layout px).
	"LOADOUT_COLS": 2,  # Loadout card columns.
	"LOADOUT_LIST_H": 760.0,  # Loadout list height (layout px; portrait has the height).
	"CODEX_COLS": 4,  # Codex tile columns.
	"CODEX_LIST_H": 820.0,  # Codex list height (layout px).
	"SETTINGS_LABEL_W": 200.0,  # Settings / Codex record label column (layout px).
	"BOON_CARD": Vector2(600.0, 200.0),  # A boon card (layout px; stacked).
	"SLIDER_W": 260.0,  # Settings slider width (layout px).
}  # TUNING (not in GDD)

# --- Shared frame (MenuScreen) ------------------------------------------------------------

## Margin (layout px) between the screen edge and the header / content / hints.
const SCREEN_MARGIN: float = 12.0  # TUNING (not in GDD)
## Size (layout px) of the header's Back button (and of the matching right column).
const BACK_BUTTON := Vector2(150.0, 48.0)  # TUNING (not in GDD)
## Minimum width (layout px) of the header's title band.
const TITLE_BAND_W: float = 420.0  # TUNING (not in GDD)
## Size (layout px) of the Soul Ash icon in the header pill.
const ASH_ICON: float = 28.0  # TUNING (not in GDD)
## Icon stem of Soul Ash (assets/sprites/icons/<stem>.png).
const ASH_ICON_STEM: String = "soul_ash_small"  # GDD §11.1
## Minimum width (layout px) of the Soul Ash pill.
const ASH_PILL_W: float = 120.0  # TUNING (not in GDD)
## Room (layout px) kept above the content panel for its keystone.
const KEYSTONE_ROOM: float = 12.0  # TUNING (not in GDD)
## Default bottom hint strip of a screen: [[action(s), word], ...].
const DEFAULT_HINTS: Array = [["ui_accept", "Select"], ["ui_cancel", "Back"]]  # TUNING (not in GDD)
## Size (layout px) of a tab button.
const TAB_BUTTON := Vector2(150.0, 44.0)  # TUNING (not in GDD)
## Gap (layout px) between tab buttons.
const TAB_GAP: int = 6  # TUNING (not in GDD)
## Gap (layout px) between rows of a screen.
const ROW_GAP: int = 10  # TUNING (not in GDD)
## Size (layout px) of a nav / menu button (Refund, Descend...).
const NAV_BUTTON := Vector2(170.0, 48.0)  # TUNING (not in GDD)
## CanvasLayer index of the menus and dialogs (above the main screen's layer 0). Range 1-100.
const MENU_LAYER: int = 10  # TUNING (not in GDD)
## Backdrop opacity (0..1) of a menu over the main screen.
const BACKDROP: float = 0.72  # TUNING (not in GDD)
## Backdrop opacity (0..1) of an `overlay` menu (the darker one).
const BACKDROP_OVERLAY: float = 0.86  # TUNING (not in GDD)

# --- Boon picker (BoonScreen; DECISIONS K8) ------------------------------------------------

## Size (layout px) of one boon card.
const BOON_CARD := Vector2(290.0, 250.0)  # TUNING (not in GDD)
## Icon size on a boon card (layout px, square).
const BOON_ICON: float = 56.0  # TUNING (not in GDD)
## Space (layout px) between a boon card's edge and its text.
const BOON_PAD: int = 14  # TUNING (not in GDD)
## Title, the line under it, and that line while several picks wait (%d = picks).
const BOON_TITLE: String = "Choose a Boon"  # TUNING (not in GDD)
const BOON_HINT: String = "It lasts for the whole run"  # See BOON_TITLE.
const BOON_LEFT: String = "%d picks left. They last for the whole run"  # See BOON_TITLE.

# --- Path picker (PathScreen; DECISIONS CG1-CG5) --------------------------------------------

## Title, and the line under it (%d = the wave, then the lives left).
const PATH_TITLE: String = "Choose Your Fight"  # TUNING (not in GDD)
const PATH_HINT: String = "Wave %d. You have %d lives, and a loss still costs one"  # See PATH_TITLE.

# --- Vow picker (VowScreen; DECISIONS KV1-KV7) ------------------------------------------------

## Title (%s = the kinship), the line under it, and the mark on the vow in force.
const VOW_TITLE: String = "%s Vow"  # TUNING (not in GDD)
const VOW_HINT: String = "Pick one. You can swap it between fights, free"  # See VOW_TITLE.
const VOW_KEPT: String = "- In force -"  # See VOW_TITLE.

# --- Title / pause menu ------------------------------------------------------------------

## Title menu buttons in order: [id, word]. "quit" is hidden on the Web build.
const TITLE_ITEMS: Array = [["continue", "Continue"], ["ossuary", "Ossuary"], ["trials", "Trials"], ["codex", "Codex"], ["settings", "Settings"], ["abandon", "Abandon"], ["quit", "Quit"]]  # TUNING (not in GDD)
## Width / height (layout px) of a title menu button.
const TITLE_BUTTON := Vector2(260.0, 48.0)  # TUNING (not in GDD)
## The title screen's name (TITLE tier).
const GAME_TITLE: String = "Ossuary Tactics"  # GDD §1
## The line under it (BODY tier).
const GAME_SUBTITLE: String = "Necropathy"  # GDD §1
## The pause menu's title.
const PAUSE_TITLE: String = "Paused"  # TUNING (not in GDD)
## Lifetime line under the title: best wave, runs ended, Soul Ash ever.
const TITLE_STATS: String = "Best wave %d  ·  Runs %d  ·  Soul Ash earned %s"  # TUNING (not in GDD)
## Confirm before quitting (title, body, confirm word).
const QUIT := ["Quit?", "Progress is saved. The dead will wait.", "Quit"]  # TUNING (not in GDD)

# --- The run (DECISIONS Z1-Z7) ----------------------------------------------------------

## Rail line: the Soul Ash the run's end pays now (%s).
const RUN_ASH: String = "Ends for +%s Soul Ash"  # TUNING (not in GDD)
## Rail line before the run has won a wave.
const RUN_ASH_NONE: String = "Win a wave for Soul Ash"  # TUNING (not in GDD)
## Rail line: the best wave ever (%d).
const RUN_RECORD: String = "Record: wave %d"  # TUNING (not in GDD)
## Results card titles: lives out / abandoned.
const RUN_OVER_TITLE := ["Run Over", "Run Abandoned"]  # TUNING (not in GDD)
## Results card lines.
const RUN_OVER_WORDS: Dictionary = {
	"wave": "Wave %d", "start": "Started at Act %s (wave %d)", "rounds": "%d rounds · bosses beaten: %d",
	"record": "New record", "ash": "+%s Soul Ash", "lichdom": "Lichdom open: +%d Phylacteries (in the Ossuary)",
}  # TUNING (not in GDD)
## Banner when the main save failed to parse and the backup was loaded.
const BACKUP_LOADED: String = "The save was damaged: the backup was loaded."  # TUNING (not in GDD) DECISIONS M1
## The pause menu's Abandon item / its confirm dialog (title, body with the Soul Ash it pays, confirm word).
const ABANDON_ASK := ["Abandon Run?", "The run ends now and pays %s Soul Ash.", "Abandon"]  # TUNING (not in GDD)
## The right rail's Ossuary button word.
const OSSUARY: String = "Ossuary"  # GDD §9.2

# --- Ossuary (GDD §9.2) ------------------------------------------------------------------

## Screen title.
const OSSUARY_TITLE: String = "The Ossuary"  # GDD §9.2
## Width (layout px) of the Ossuary's content column.
const OSSUARY_W: float = 900.0  # TUNING (not in GDD)
## Width (layout px) of a row's name column / level column / buy button.
const OSSUARY_NAME_W: float = 230.0  # TUNING (not in GDD)
## See OSSUARY_NAME_W.
const OSSUARY_LEVEL_W: float = 70.0  # TUNING (not in GDD)
## See OSSUARY_NAME_W.
const OSSUARY_BUY := Vector2(110.0, 44.0)  # TUNING (not in GDD)
## Tab button size (six trees fit the column).
const OSSUARY_TAB := Vector2(140.0, 44.0)  # TUNING (not in GDD)
## Picker button size (difficulty, Oath tier).
const PICKER_BUTTON := Vector2(130.0, 44.0)  # TUNING (not in GDD)
## Oath tier button size.
const OATH_BUTTON := Vector2(56.0, 44.0)  # TUNING (not in GDD)
## Stats whose rows only act when a run begins (RunState.new_run reads them):
## they say "Next run" unless the Ossuary is open between runs.
const NEXT_DESCENT_STATS: Array[String] = ["vanguard", "lives"]  # DECISIONS M6, Z9
## Scale of a row's per_level x level before its desc's %d ("%%" rows default to 100; stat -> scale).
const OSSUARY_SCALE: Dictionary = {}  # TUNING (not in GDD)
## Row texts.
const MAXED: String = "Max"  # TUNING (not in GDD)
## See MAXED.
const NEXT_DESCENT: String = "Next run"  # TUNING (not in GDD)
## Section labels / picker texts.
const DIFFICULTY: String = "Difficulty"  # GDD §9.4
## See DIFFICULTY.
const OATH: String = "Profane Oath"  # GDD §9.2
## Picker multipliers line: enemy x, Soul Ash x.
const PICK_MULTS: String = "Enemies x%.2f  ·  Soul Ash x%.2f"  # GDD §9.4
## Picker line between runs.
const PICK_NOW: String = "Applies to this run."  # DECISIONS V2
## Picker line in a run.
const PICK_LATER: String = "Change it before the next run."  # DECISIONS V2
## Start-act picker section label, its line (a numeral per open act), and the line with only Act I open.
const START_ACT: String = "Start at"  # TUNING (not in GDD) DECISIONS Z6
## See START_ACT (%s = act name, %d = its first wave).
const START_LINE: String = "%s · wave %d"  # TUNING (not in GDD)
## See START_ACT.
const START_NONE: String = "Beat an act's final boss to start a run at the next act."  # TUNING (not in GDD)
## Picker line without a Profane Oath level.
const OATH_NONE: String = "Buy Profane Oath (Oath tree) to swear a tier."  # GDD §9.2
## Nav buttons.
const REFUND: String = "Refund"  # GDD §9.2
## See REFUND.
const DESCEND: String = "Descend"  # TUNING (not in GDD)
## Confirm before Refund all: title, body (%s = Soul Ash back), confirm word.
const REFUND_ASK := ["Refund All?", "Every upgrade returns to level 0 and %s Soul Ash comes back. The Oath tier drops to 0.", "Refund"]  # GDD §9.2
## Refusal shown when a row costs more than the Soul Ash held.
const NO_ASH: String = "Not enough Soul Ash"  # TUNING (not in GDD)

# --- Settings ----------------------------------------------------------------------------

## Settings file (device options; not part of a save code).
const SETTINGS_PATH: String = "user://settings.cfg"  # TUNING (not in GDD)
## Default master volume, linear 0..1.
const DEFAULT_VOLUME: float = 0.8  # TUNING (not in GDD)
## Default music volume (linear 0..1, under the master volume; DECISIONS N2).
const DEFAULT_MUSIC: float = 0.7  # TUNING (not in GDD)
## Screen title.
const SETTINGS_TITLE: String = "Settings"  # TUNING (not in GDD)
## Width (layout px) of a row's label column / of the volume slider.
const SETTINGS_LABEL_W: float = 260.0  # TUNING (not in GDD)
## See SETTINGS_LABEL_W.
const SLIDER_W: float = 320.0  # TUNING (not in GDD)
## Row labels.
const SETTINGS_ROWS: Dictionary = {
	"volume": "Volume", "music": "Music", "reduce_motion": "Reduce motion", "scientific": "Scientific numbers",
	"watch_8x": "8x watch speed", "auto_ult": "Auto ultimate", "save": "Save code", "new_game": "New game",
}  # GDD §10.3 (scientific notation), §5.4 (8x)
## New game button word / confirm dialog (title, body, confirm word).
const NEW_GAME: String = "Wipe"  # TUNING (not in GDD)
## See NEW_GAME.
const NEW_GAME_ASK := ["New Game?", "Every Soul Ash, upgrade, unlock and record is erased. This cannot be undone.", "Wipe"]  # TUNING (not in GDD)

# --- Main screen hooks -------------------------------------------------------------------

## Top bar's menu button word.
const MENU: String = "Menu"  # TUNING (not in GDD)
## Rail button height (Ossuary; layout px).
const RAIL_BUTTON_H: float = 44.0  # TUNING (not in GDD)

## --- Loadout and Codex (Part I screens; DECISIONS W2, W6) ------------------------

## Loadout screen title (Commander, ultimate, relics: picked between runs, GDD §8.1 / §8.3).
const LOADOUT_TITLE: String = "Loadout"  # TUNING (not in GDD)
## The Ossuary / title button that opens it (one word).
const LOADOUT: String = "Loadout"  # TUNING (not in GDD)
## Loadout tabs: [id, word].
const LOADOUT_TABS: Array = [["commander", "Commander"], ["ultimate", "Ultimate"], ["relics", "Relics"]]  # GDD §8
## Loadout card size (a Commander / ultimate / relic; layout px).
const LOADOUT_CARD := Vector2(270.0, 118.0)  # TUNING (not in GDD)
## Cards per row in the Loadout grids. Range 2-4.
const LOADOUT_COLS: int = 3  # TUNING (not in GDD)
## Portrait / icon box on a Loadout card (layout px).
const LOADOUT_ART := Vector2(52.0, 64.0)  # TUNING (not in GDD)
## Height of the Loadout's scrolling card list (layout px; 3 card rows, the 54 Commanders scroll; DECISIONS N1).
const LOADOUT_LIST_H: float = 380.0  # TUNING (not in GDD)
## Loadout lines.
const LOADOUT_WORDS: Dictionary = {
	"pick_now": "Picks apply to this run", "pick_later": "Locked during a run: change before the next",
	"slots": "Relic slots %d/%d", "owned": "Owned", "equip": "Equip", "remove": "Remove", "chosen": "Chosen",
	"none": "None", "pick": "Pick", "summary": "%s · %s · %d relics", "fresh": "Pick your Commander",
}  # TUNING (not in GDD)

## Codex screen title and the title / pause menu entry (GDD §10; DECISIONS W6).
const CODEX: String = "Codex"  # TUNING (not in GDD)
## Codex tabs: [id, word].
const CODEX_TABS: Array = [["units", "Units"], ["evolutions", "Evolutions"], ["commanders", "Commanders"], ["masteries", "Masteries"], ["feats", "Feats"], ["records", "Records"]]  # TUNING (not in GDD)
## Codex tile size (a unit, evolution or Commander; layout px).
const CODEX_TILE := Vector2(136.0, 112.0)  # TUNING (not in GDD)
## Tiles per Codex row. Range 4-9.
const CODEX_COLS: int = 7  # TUNING (not in GDD)
## Portrait box on a Codex tile (layout px).
const CODEX_ART := Vector2(56.0, 56.0)  # TUNING (not in GDD)
## Height of the Codex's scrolling list (layout px; fits 1280 x 720 with the header and hints).
const CODEX_LIST_H: float = 400.0  # TUNING (not in GDD)
## Codex lines.
const CODEX_WORDS: Dictionary = {
	"unknown": "Undiscovered", "kills": "%s kills", "records": ["Best wave", "Runs", "Soul Ash earned",
	"Soul Ash now", "Bosses beaten", "Evolutions found", "Kills", "Lichdoms", "Phylacteries earned", "Last Claim record",
	"Trials won"], "open": "Open",
	"mastery": "Mastery %d/%d", "mastery_next": "%s kills: +%d%%", "mastery_top": "Mastered +%d%%",
	"feat_count": "%d / %d feats earned",
}  # TUNING (not in GDD)

# --- Prestige II screens (GDD §7.4, §9.1, §9.3-§9.5; DECISIONS X1-X8, Z8, Z13) -----------

## Icon stem of a Phylactery (assets/sprites/icons/<stem>.png; the Lich's Phylactery relic art).
const PHYL_ICON_STEM: String = "relic_lichs_phylactery"  # GDD §9.3
## The Ossuary's Lichdom button (one word).
const LICHDOM: String = "Lichdom"  # GDD §9.1
## Past wave 450: the two acts' detail card title.
const CLAIM: String = "Last Claim"  # GDD §7.4
## Confirm before a Lichdom (title, confirm word); the body is LICHDOM_BODY.
const LICHDOM_ASK := ["Lichdom?", "Lichdom"]  # TUNING (not in GDD)
## Lichdom dialog body: Phylacteries now, multiplier before / after, what resets, what stays.
const LICHDOM_BODY: String = "+%d Phylacteries: units x%s -> x%s.\nResets: %s.\nKeeps: %s."  # TUNING (not in GDD)
## Banner after a Lichdom (Phylacteries paid).
const LICHED: String = "A Lich rises: +%d Phylacteries"  # TUNING (not in GDD)
## The trials menu: title and its title-menu word.
const TRIALS_TITLE: String = "Oath Trials"  # TUNING (not in GDD)
## Width (layout px) of the trials' content column.
const VAULT_W: float = 900.0  # TUNING (not in GDD)
## Width (layout px) of a trial row's name column.
const VAULT_NAME_W: float = 200.0  # TUNING (not in GDD)
## Size (layout px) of a trial row button (Play / Claim).
const VAULT_BUTTON := Vector2(120.0, 44.0)  # TUNING (not in GDD)
## Trials words (short lines, one-word buttons).
const VAULT_WORDS: Dictionary = {
	"play": "Play", "claim": "Claim", "won": "Won", "waves": "%d waves",
	"busy": "Finish the wave first", "trial_note": "Fixed boards and seeds: no upgrade applies",
}  # TUNING (not in GDD)
## Trial result dialog: title won / lost, body (waves won, waves, reward), confirm word, cancel word.
const TRIAL_RESULT := ["Trial won", "Trial lost", "%d / %d waves won. %s", "Claim", "Later"]  # TUNING (not in GDD)
