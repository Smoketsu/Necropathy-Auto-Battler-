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
##   ["wheel", n]           — menus: n mouse-wheel notches down (negative = up) over the middle of the screen.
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
	# QA pass: Acts XI-XV on the main screen, a regular wave and the final boss wave each, preview and mid-fight.
	"acts_qa": [
		["march", false], ["wait", 1.0],
		["jump", 305, "acts1112", 279], ["wait", 0.8], ["shot", "act11_reg_preview"],
		["click", "fight"], ["fighting"], ["wait", 2.5], ["shot", "act11_reg_fight"], ["wait", 4.0], ["shot", "act11_reg_fight2"], ["wait", 5.0], ["shot", "act11_reg_fight3"],
		["idle"], ["wait", 0.5],
		["jump", 330, "acts1112", 302], ["wait", 0.8], ["shot", "act11_boss_preview"],
		["click", "fight"], ["fighting"], ["wait", 2.5], ["shot", "act11_boss_fight"], ["wait", 4.0], ["shot", "act11_boss_fight2"], ["wait", 5.0], ["shot", "act11_boss_fight3"],
		["idle"], ["wait", 0.5],
		["jump", 335, "acts1112", 307], ["wait", 0.8], ["shot", "act12_reg_preview"],
		["click", "fight"], ["fighting"], ["wait", 2.5], ["shot", "act12_reg_fight"], ["wait", 4.0], ["shot", "act12_reg_fight2"], ["wait", 5.0], ["shot", "act12_reg_fight3"],
		["idle"], ["wait", 0.5],
		["jump", 360, "acts1112", 329], ["wait", 0.8], ["shot", "act12_boss_preview"],
		["click", "fight"], ["fighting"], ["wait", 2.5], ["shot", "act12_boss_fight"], ["wait", 4.0], ["shot", "act12_boss_fight2"], ["wait", 5.0], ["shot", "act12_boss_fight3"],
		["idle"], ["wait", 0.5],
		["jump", 365, "acts1314", 333], ["wait", 0.8], ["shot", "act13_reg_preview"],
		["click", "fight"], ["fighting"], ["wait", 2.5], ["shot", "act13_reg_fight"], ["wait", 4.0], ["shot", "act13_reg_fight2"], ["wait", 5.0], ["shot", "act13_reg_fight3"],
		["idle"], ["wait", 0.5],
		["jump", 390, "acts1314", 356], ["wait", 0.8], ["shot", "act13_boss_preview"],
		["click", "fight"], ["fighting"], ["wait", 2.5], ["shot", "act13_boss_fight"], ["wait", 4.0], ["shot", "act13_boss_fight2"], ["wait", 5.0], ["shot", "act13_boss_fight3"],
		["idle"], ["wait", 0.5],
		["jump", 395, "acts1314", 361], ["wait", 0.8], ["shot", "act14_reg_preview"],
		["click", "fight"], ["fighting"], ["wait", 2.5], ["shot", "act14_reg_fight"], ["wait", 4.0], ["shot", "act14_reg_fight2"], ["wait", 5.0], ["shot", "act14_reg_fight3"],
		["idle"], ["wait", 0.5],
		["jump", 420, "acts1314", 383], ["wait", 0.8], ["shot", "act14_boss_preview"],
		["click", "fight"], ["fighting"], ["wait", 2.5], ["shot", "act14_boss_fight"], ["wait", 4.0], ["shot", "act14_boss_fight2"], ["wait", 5.0], ["shot", "act14_boss_fight3"],
		["idle"], ["wait", 0.5],
		["jump", 425, "act15", 387], ["wait", 0.8], ["shot", "act15_reg_preview"],
		["click", "fight"], ["fighting"], ["wait", 2.5], ["shot", "act15_reg_fight"], ["wait", 4.0], ["shot", "act15_reg_fight2"], ["wait", 5.0], ["shot", "act15_reg_fight3"],
		["idle"], ["wait", 0.5],
		["jump", 450, "act15", 410], ["wait", 0.8], ["shot", "act15_boss_preview"],
		["click", "fight"], ["fighting"], ["wait", 2.5], ["shot", "act15_boss_fight"], ["wait", 4.0], ["shot", "act15_boss_fight2"], ["wait", 5.0], ["shot", "act15_boss_fight3"],
		["idle"], ["wait", 0.5],
		["quit"],
	],
	# QA pass, long fights: levels set so the army and the wave are about even, shots every few seconds (abductions, herds, thralls, the Last Claim).
	"acts_qa_long": [
		["march", false], ["wait", 1.0],
		["jump", 306, "acts1112", 257], ["wait", 0.8], ["click", "fight"], ["fighting"],
		["wait", 3.0], ["shot", "long11_0"],
		["wait", 3.0], ["shot", "long11_1"],
		["wait", 3.0], ["shot", "long11_2"],
		["wait", 3.0], ["shot", "long11_3"],
		["wait", 3.0], ["shot", "long11_4"],
		["wait", 3.0], ["shot", "long11_5"],
		["wait", 3.0], ["shot", "long11_6"],
		["idle"], ["wait", 0.5],
		["jump", 366, "acts1314", 310], ["wait", 0.8], ["click", "fight"], ["fighting"],
		["wait", 3.0], ["shot", "long13_0"],
		["wait", 3.0], ["shot", "long13_1"],
		["wait", 3.0], ["shot", "long13_2"],
		["wait", 3.0], ["shot", "long13_3"],
		["wait", 3.0], ["shot", "long13_4"],
		["wait", 3.0], ["shot", "long13_5"],
		["wait", 3.0], ["shot", "long13_6"],
		["idle"], ["wait", 0.5],
		["jump", 396, "acts1314", 336], ["wait", 0.8], ["click", "fight"], ["fighting"],
		["wait", 3.0], ["shot", "long14_0"],
		["wait", 3.0], ["shot", "long14_1"],
		["wait", 3.0], ["shot", "long14_2"],
		["wait", 3.0], ["shot", "long14_3"],
		["wait", 3.0], ["shot", "long14_4"],
		["wait", 3.0], ["shot", "long14_5"],
		["wait", 3.0], ["shot", "long14_6"],
		["idle"], ["wait", 0.5],
		["jump", 450, "act15", 384], ["wait", 0.8], ["click", "fight"], ["fighting"],
		["wait", 3.0], ["shot", "long15_0"],
		["wait", 3.0], ["shot", "long15_1"],
		["wait", 3.0], ["shot", "long15_2"],
		["wait", 3.0], ["shot", "long15_3"],
		["wait", 3.0], ["shot", "long15_4"],
		["wait", 3.0], ["shot", "long15_5"],
		["wait", 3.0], ["shot", "long15_6"],
		["idle"], ["wait", 0.5],
		["quit"],
	],
	# QA pass, boss fights with the army a little weaker (rule events past 6 s: stampedes, abductions, Last Day).
	"acts_qa_boss": [
		["march", false], ["wait", 1.0],
		["jump", 400, "acts1314", 332], ["wait", 0.8], ["click", "fight"], ["fighting"],
		["wait", 2.5], ["shot", "boss14a_0"],
		["wait", 2.5], ["shot", "boss14a_1"],
		["wait", 2.5], ["shot", "boss14a_2"],
		["wait", 2.5], ["shot", "boss14a_3"],
		["wait", 2.5], ["shot", "boss14a_4"],
		["wait", 2.5], ["shot", "boss14a_5"],
		["wait", 2.5], ["shot", "boss14a_6"],
		["wait", 2.5], ["shot", "boss14a_7"],
		["idle"], ["wait", 0.5],
		["jump", 420, "acts1314", 349], ["wait", 0.8], ["click", "fight"], ["fighting"],
		["wait", 2.5], ["shot", "boss14b_0"],
		["wait", 2.5], ["shot", "boss14b_1"],
		["wait", 2.5], ["shot", "boss14b_2"],
		["wait", 2.5], ["shot", "boss14b_3"],
		["wait", 2.5], ["shot", "boss14b_4"],
		["wait", 2.5], ["shot", "boss14b_5"],
		["wait", 2.5], ["shot", "boss14b_6"],
		["wait", 2.5], ["shot", "boss14b_7"],
		["idle"], ["wait", 0.5],
		["jump", 390, "acts1314", 323], ["wait", 0.8], ["click", "fight"], ["fighting"],
		["wait", 2.5], ["shot", "boss13b_0"],
		["wait", 2.5], ["shot", "boss13b_1"],
		["wait", 2.5], ["shot", "boss13b_2"],
		["wait", 2.5], ["shot", "boss13b_3"],
		["wait", 2.5], ["shot", "boss13b_4"],
		["wait", 2.5], ["shot", "boss13b_5"],
		["wait", 2.5], ["shot", "boss13b_6"],
		["wait", 2.5], ["shot", "boss13b_7"],
		["idle"], ["wait", 0.5],
		["jump", 330, "acts1112", 270], ["wait", 0.8], ["click", "fight"], ["fighting"],
		["wait", 2.5], ["shot", "boss11b_0"],
		["wait", 2.5], ["shot", "boss11b_1"],
		["wait", 2.5], ["shot", "boss11b_2"],
		["wait", 2.5], ["shot", "boss11b_3"],
		["wait", 2.5], ["shot", "boss11b_4"],
		["wait", 2.5], ["shot", "boss11b_5"],
		["wait", 2.5], ["shot", "boss11b_6"],
		["wait", 2.5], ["shot", "boss11b_7"],
		["idle"], ["wait", 0.5],
		["jump", 360, "acts1112", 296], ["wait", 0.8], ["click", "fight"], ["fighting"],
		["wait", 2.5], ["shot", "boss12b_0"],
		["wait", 2.5], ["shot", "boss12b_1"],
		["wait", 2.5], ["shot", "boss12b_2"],
		["wait", 2.5], ["shot", "boss12b_3"],
		["wait", 2.5], ["shot", "boss12b_4"],
		["wait", 2.5], ["shot", "boss12b_5"],
		["wait", 2.5], ["shot", "boss12b_6"],
		["wait", 2.5], ["shot", "boss12b_7"],
		["idle"], ["wait", 0.5],
		["quit"],
	],
	# QA pass: the menus with the full content (Codex tabs scrolled, Loadout, Ossuary, Vault, Settings).
	"menus_qa": [
		["march", false], ["wait", 1.0],
		["jump", 331, "acts1112", 100], ["ever", 450], ["phyl", 5], ["meta_ash", 99999], ["wait", 0.6],
		["click", "menu"], ["wait", 0.8], ["shot", "menu_title"],
		["click", "button:Codex"], ["wait", 0.8],
		["click", "button:Units"], ["wait", 0.5], ["shot", "codex_units"], ["wheel", 6], ["wait", 0.4], ["shot", "codex_units_b"], ["wheel", 12], ["wait", 0.4], ["shot", "codex_units_c"], ["wheel", 40], ["wait", 0.4], ["shot", "codex_units_end"],
		["click", "button:Evolutions"], ["wait", 0.5], ["shot", "codex_evolutions"], ["wheel", 6], ["wait", 0.4], ["shot", "codex_evolutions_b"], ["wheel", 12], ["wait", 0.4], ["shot", "codex_evolutions_c"], ["wheel", 40], ["wait", 0.4], ["shot", "codex_evolutions_end"],
		["click", "button:Commanders"], ["wait", 0.5], ["shot", "codex_commanders"], ["wheel", 6], ["wait", 0.4], ["shot", "codex_commanders_b"], ["wheel", 12], ["wait", 0.4], ["shot", "codex_commanders_c"], ["wheel", 40], ["wait", 0.4], ["shot", "codex_commanders_end"],
		["click", "button:Masteries"], ["wait", 0.5], ["shot", "codex_masteries"], ["wheel", 6], ["wait", 0.4], ["shot", "codex_masteries_b"], ["wheel", 12], ["wait", 0.4], ["shot", "codex_masteries_c"], ["wheel", 40], ["wait", 0.4], ["shot", "codex_masteries_end"],
		["click", "button:Feats"], ["wait", 0.5], ["shot", "codex_feats"], ["wheel", 6], ["wait", 0.4], ["shot", "codex_feats_b"], ["wheel", 12], ["wait", 0.4], ["shot", "codex_feats_c"], ["wheel", 40], ["wait", 0.4], ["shot", "codex_feats_end"],
		["click", "button:Records"], ["wait", 0.5], ["shot", "codex_records"], ["wheel", 6], ["wait", 0.4], ["shot", "codex_records_b"], ["wheel", 12], ["wait", 0.4], ["shot", "codex_records_c"], ["wheel", 40], ["wait", 0.4], ["shot", "codex_records_end"],
		["press", KEY_ESCAPE], ["wait", 0.8],
		["click", "menu"], ["wait", 0.8], ["click", "button:Settings"], ["wait", 0.8], ["shot", "settings"],
		["press", KEY_ESCAPE], ["wait", 0.8],
		["click", "menu"], ["wait", 0.8], ["click", "button:Vault"], ["wait", 0.8], ["shot", "vault"], ["click", "button:Trials"], ["wait", 0.5], ["shot", "vault_trials"],
		["press", KEY_ESCAPE], ["wait", 0.8],
		["click", "ossuary"], ["wait", 1.0], ["shot", "ossuary"], ["wheel", 10], ["wait", 0.4], ["shot", "ossuary_b"],
		["click", "button:Loadout"], ["wait", 1.0], ["shot", "loadout"], ["click", "button:Relics"], ["wait", 0.5], ["shot", "loadout_relics"],
		["click", "button:Ultimate"], ["wait", 0.5], ["shot", "loadout_ultimate"],
		["quit"],
	],
	# QA: the right rail with the endgame row and a two-line boss name.
	"rail_qa": [
		["march", false], ["wait", 1.0],
		["jump", 331, "acts1112", 100], ["ever", 450], ["phyl", 5], ["wait", 0.8], ["shot", "rail_331"],
		["jump", 351, "acts1112", 100], ["wait", 0.8], ["shot", "rail_351"],
		["quit"],
	],
	# QA: the Codex's Units tab (long unit names).
	"codex_qa": [
		["march", false], ["wait", 1.0], ["ever", 450], ["click", "menu"], ["wait", 0.8], ["click", "button:Codex"], ["wait", 0.8],
		["shot", "codex_units"], ["wheel", 10], ["wait", 0.4], ["shot", "codex_units_b"],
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
