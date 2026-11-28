## ScreenDemoData: scripted-input runs of the main screen (ScreenDemo,
## `--screen-demo=<id>`), used to play and screenshot the real screen under
## xvfb with real mouse events (README "Main screen"). Data only, no logic.
##
## A script is an Array of steps, each [op, arg1, arg2]:
##   ["wait", s]            — wait s real seconds.
##   ["click", target]      — move the mouse there, press and release the left button.
##   ["drag", from, to]     — press on `from`, move in DRAG_STEPS steps, release on `to`.
##   ["hover", target]      — move the mouse there (the detail card shows).
##   ["key", action]        — press and release the first key of a ScreenData.ACTIONS action.
##   ["press", keycode]     — press and release a raw key (Key; menus: KEY_RIGHT, KEY_ENTER).
##   ["jump", w, board, lv] — demos only: the board becomes TEST_BOARDS[board] at 3 stars (one unit
##                            evolved), classes at level lv, the next fight wave w (late-act screenshots).
##   ["loadout", cmd, ult]  — demos only: the MetaState's Commander and ultimate (ScreenDemo._part1()).
##   ["grant", sigil] / ["know", evolution] / ["unevolve"] / ["bone", n] / ["relic", id] / ["meta_ash", n]
##                          — demos only: a sigil in the inventory, a recipe found, no evolutions, the Bone,
##                            a relic owned and equipped, the Soul Ash.
##   ["best_wave", n]       — raise the descent's best wave to n (a screenshot shortcut to open the Reckoning; demos only).
##   ["idle"]               — wait until between fights with the next formation shown.
##   ["fighting"]           — wait until a fight is being stepped.
##   ["until_wave", n]      — wait until the next fight is wave n or later.
##   ["bot", on]            — RunBot plays every turn before a fight (bool).
##   ["fast", on]           — fast-forward fights and pauses (bool).
##   ["fast_to", n]         — fast-forward until the first fight of wave n or later, which plays at normal speed.
##   ["march", on]          — set March On (bool) through its button if it differs.
##   ["shot", name]         — save the screen to <--screen-shots dir>/<name>.png.
##   ["quit"]               — quit (exit 0).
## Targets: MainScreen.target_rect() names ("offer:0", "slot:2", "cell:3,0", "class:0", "reroll", "unit:warrior",
## "tab:sigils", "sigil:0", "held:0", "sigil_buy", "pin", "cast", "auto", ...) or "button:<text>" (a menu button).
class_name ScreenDemoData
extends RefCounted

## Mouse-move events of a drag (frames). Range 4-60.
const DRAG_STEPS: int = 12  # TUNING (not in GDD)
## Longest any wait step may block before the demo gives up and quits (s). Range 10-3600.
const WAIT_CAP_S: float = 900.0  # TUNING (not in GDD)
## Seconds a "shot" step holds when no screenshot folder is given (the Web build: "DEMO at <name>" on the
## console, then this pause so a browser driver can take the picture). Range 0.2-5.
const WEB_SHOT_HOLD_S: float = 1.0  # TUNING (not in GDD)

## Seconds between progress lines while a step blocks. Range 1-60.
const PROGRESS_S: float = 5.0  # TUNING (not in GDD)

## Script id -> steps.
const SCRIPTS: Dictionary = {
	# The whole loop by hand, then the bot to Sir Alaric: buy, place by drag and by tap,
	# merge, fight, level a class, reroll, sell by drag, lose and farm, push, the boss.
	"tour": [
		["march", false],
		["wait", 1.0],
		["shot", "1_fresh"],
		["click", "offer:0"], ["wait", 0.3],
		["click", "offer:1"], ["wait", 0.3],
		["click", "offer:2"], ["wait", 0.3],
		["drag", "slot:0", "cell:3,0"], ["wait", 0.3],
		["click", "slot:1"], ["wait", 0.2], ["click", "cell:3,3"], ["wait", 0.3],
		["key", "ot_reroll"], ["wait", 0.3],
		["drag", "slot:2", "cell:2,3"], ["wait", 0.3],
		["hover", "cell:3,0"], ["wait", 0.4],
		["shot", "2_placed"],
		["click", "fight"], ["fighting"], ["wait", 2.5],
		["shot", "3_fight"],
		["idle"], ["wait", 0.5],
		["key", "ot_buy_1"], ["wait", 0.2], ["key", "ot_buy_2"], ["wait", 0.2],
		["click", "class:0"], ["wait", 0.3],
		["click", "reroll"], ["wait", 0.3],
		["drag", "slot:0", "offer:2"], ["wait", 0.4],
		["hover", "class:0"], ["wait", 0.3],
		["shot", "4_shop"],
		["march", true],
		["bot", true], ["fast_to", 10],
		["fighting"], ["hover", "cell:6,0"], ["wait", 2.5],
		["shot", "5_alaric"],
		["fast", true], ["until_wave", 11], ["fast", false], ["idle"], ["wait", 0.4],
		["hover", "offer:0"], ["wait", 0.3],
		["shot", "6_after_alaric"],
		["hover", "cell:6,0"],
		["fast", true], ["until_wave", 13], ["fast", false],
		["idle"], ["click", "pause"], ["wait", 0.5],
		["shot", "7_paused"],
		["quit"],
	],
	# Late acts on the main screen (DECISIONS J4): Act II's Captain Crow and Act V's Kage
	# with the act-unlocked classes and an evolved unit, previews and fights (floors, labels, bosses).
	"acts": [
		["march", false], ["wait", 1.0],
		["jump", 40, "unlocks", 30], ["wait", 0.8], ["hover", "cell:2,0"], ["wait", 0.4],
		["shot", "act2_preview"],
		["click", "fight"], ["fighting"], ["wait", 3.0],
		["shot", "act2_fight"],
		["idle"], ["wait", 0.5],
		["jump", 130, "acts45", 80], ["wait", 0.8],
		["shot", "act5_preview"],
		["click", "fight"], ["fighting"], ["wait", 3.0],
		["shot", "act5_fight"],
		["idle"], ["wait", 0.5],
		["jump", 100, "acts45", 75], ["wait", 0.8],
		["click", "fight"], ["fighting"], ["wait", 4.0],
		["shot", "act4_fight"],
		["quit"],
	],
	# Acts VII and IX on the main screen (DECISIONS J5): Rebirth's Whelp and the Inferno's Morning Star
	# with the Acts VI-IX classes and evolved units (floors, labels, bosses, act-rule banners).
	"acts_late": [
		["march", false], ["wait", 1.0],
		["jump", 205, "acts67", 80], ["wait", 0.8], ["shot", "act7_preview"],
		["click", "fight"], ["fighting"], ["wait", 3.0], ["shot", "act7_fight"],
		["idle"], ["wait", 0.5],
		["jump", 270, "acts89", 80], ["wait", 0.8], ["shot", "act9_preview"],
		["click", "fight"], ["fighting"], ["wait", 3.0], ["shot", "act9_fight"],
		["quit"],
	],
	# Part I panels (DECISIONS W1-W8): the Commander box with a manual Cast, the sigil tab, equip by
	# tap-then-tap, evolve by sigil (the gold flourish), unequip, drag a sigil, the Act IV shop sigil,
	# the act-rule banners, the Loadout and the Codex.
	"part1": [
		["march", false], ["wait", 1.0],
		["loadout", "fallen_confessor", "dread_rally"],
		["jump", 40, "unlocks", 30], ["unevolve"],
		["grant", "dark_command"], ["grant", "necrotic_vigor"], ["grant", "bone_plating"], ["know", "death_knight"],
		["wait", 0.5], ["click", "tab:sigils"], ["wait", 0.4],
		["hover", "sigil:0"], ["wait", 0.4],
		["shot", "p1_sigils"],
		["click", "sigil:1"], ["wait", 0.2], ["click", "unit:warrior"], ["wait", 0.25],
		["shot", "p1_evolve"],
		["wait", 1.0], ["click", "sigil:0"], ["wait", 0.2], ["click", "unit:archer"], ["wait", 0.4],
		["click", "held:0"], ["wait", 0.4],
		["drag", "sigil:0", "unit:mender"], ["wait", 0.5],
		["hover", "unit:mender"], ["wait", 0.4],
		["shot", "p1_equipped"],
		["click", "auto"], ["wait", 0.3],
		["click", "fight"], ["fighting"], ["wait", 6.0],
		["hover", "cast"], ["wait", 0.3],
		["shot", "p1_meter"],
		["click", "cast"], ["wait", 0.6],
		["shot", "p1_cast"],
		["click", "auto"],
		["idle"], ["wait", 0.5],
		["jump", 100, "acts45", 75], ["bone", 900000], ["click", "reroll"], ["wait", 0.5],
		["click", "tab:sigils"], ["wait", 0.3],
		["shot", "p1_shop_sigil"],
		["click", "sigil_buy"], ["wait", 0.3],
		["click", "fight"], ["fighting"], ["wait", 1.2],
		["shot", "p1_rule_banner"],
		["idle"], ["wait", 0.3],
		["meta_ash", 120], ["click", "ossuary"], ["wait", 1.0],
		["click", "button:Loadout"], ["wait", 1.0],
		["shot", "p1_loadout"],
		["click", "button:Relics"], ["wait", 0.5],
		["shot", "p1_relics"],
		["press", KEY_ESCAPE], ["wait", 0.8], ["press", KEY_ESCAPE], ["wait", 0.8],
		["click", "menu"], ["wait", 0.8], ["click", "button:Codex"], ["wait", 0.8],
		["shot", "p1_codex"],
		["click", "button:Evolutions"], ["wait", 0.5],
		["shot", "p1_codex_evolutions"],
		["quit"],
	],
	# The 54 Commanders (DECISIONS N1) and the Music slider (N2): the Loadout's scrolling Commander list (top, then keyed down to the
	# end), the Codex's Commanders tab and the Settings screen.
	"commanders": [
		["march", false], ["wait", 1.0],
		["meta_ash", 120], ["click", "ossuary"], ["wait", 1.0],
		["click", "button:Loadout"], ["wait", 1.0],
		["shot", "cmd_loadout_top"],
		["press", KEY_DOWN], ["press", KEY_DOWN], ["press", KEY_DOWN], ["press", KEY_DOWN], ["press", KEY_DOWN],
		["press", KEY_DOWN], ["press", KEY_DOWN], ["press", KEY_DOWN], ["press", KEY_DOWN], ["press", KEY_DOWN],
		["press", KEY_DOWN], ["press", KEY_DOWN], ["press", KEY_DOWN], ["press", KEY_DOWN], ["press", KEY_DOWN],
		["press", KEY_DOWN], ["press", KEY_DOWN], ["press", KEY_DOWN], ["press", KEY_DOWN], ["press", KEY_DOWN],
		["wait", 0.6], ["shot", "cmd_loadout_end"],
		["press", KEY_ESCAPE], ["wait", 0.8], ["press", KEY_ESCAPE], ["wait", 0.8],
		["click", "menu"], ["wait", 0.8], ["click", "button:Codex"], ["wait", 0.8],
		["click", "button:Commanders"], ["wait", 0.6],
		["shot", "cmd_codex"],
		["press", KEY_ESCAPE], ["wait", 0.8],
		["click", "menu"], ["wait", 0.8], ["click", "button:Settings"], ["wait", 0.8],
		["shot", "music_settings"],  # The Music slider row (DECISIONS N2).
		["quit"],
	],
	# Prestige II (DECISIONS X1-X8): the rail's Lichdom button and its dialog, the Vault (buy automation, the
	# trials list), an Oath trial on the board and its claim, the Last Claim's entry and a two-act wave, Skip
	# animations' readout, the Codex's Masteries and Feats.
	"endgame": [
		["march", false], ["wait", 1.0],
		["jump", 151, "acts67", 80], ["ever", 150], ["mastery", "warrior", 2], ["mastery", "archer", 1], ["wait", 0.6],
		["hover", "lichdom"], ["wait", 0.3],
		["shot", "eg_rail_lichdom"],
		["click", "lichdom"], ["wait", 1.0],
		["shot", "eg_lichdom_dialog"],
		["press", KEY_RIGHT], ["wait", 0.2], ["press", KEY_ENTER], ["wait", 1.5],
		["click", "button:1"], ["wait", 0.4], ["click", "button:1"], ["wait", 0.6],
		["shot", "eg_vault"],
		["click", "button:Trials"], ["wait", 0.6],
		["shot", "eg_trials"],
		["press", KEY_ESCAPE], ["wait", 0.8],
		["trial", "tide_and_blade"], ["wait", 2.5],
		["shot", "eg_trial_fight"],
		["fast", true], ["no_trial"], ["fast", false], ["wait", 1.0],
		["shot", "eg_trial_claim"],
		["press", KEY_RIGHT], ["wait", 0.2], ["press", KEY_ENTER], ["wait", 1.0],
		["jump", 301, "acts89", 140], ["ever", 300], ["wait", 0.6],
		["shot", "eg_claim_rail"],
		["click", "claim"], ["wait", 0.8], ["click", "fight"], ["fighting"], ["wait", 2.5],
		["shot", "eg_claim_fight"],
		["idle"], ["wait", 0.5],
		["jump", 41, "default", 30], ["farm", true], ["wait", 0.4], ["click", "skip"], ["wait", 2.5],
		["shot", "eg_skipping"],
		["click", "skip"], ["wait", 0.8],
		["click", "menu"], ["wait", 0.8], ["click", "button:Codex"], ["wait", 0.8], ["click", "button:Masteries"], ["wait", 0.5],
		["shot", "eg_codex_masteries"],
		["click", "button:Feats"], ["wait", 0.5],
		["shot", "eg_codex_feats"],
		["quit"],
	],
	# The rail's Reckon button and its confirm dialog (Cancel focused)
	# (best wave raised to 40 by the demo shortcut), confirm, and the Ossuary between descents.
	"reckon": [
		["march", false], ["wait", 1.0], ["best_wave", 40], ["wait", 0.5],
		["shot", "reckon_rail"],
		["click", "reckon"], ["wait", 1.0],
		["shot", "reckon_dialog"],
		["press", KEY_RIGHT], ["wait", 0.3], ["press", KEY_ENTER], ["wait", 1.5],
		["shot", "reckon_ossuary"],
		["quit"],
	],
}
