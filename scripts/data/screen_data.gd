## ScreenData: the main screen's layout, timings, colours, words and key
## bindings (GDD §10). Every area is a Rect2 in the 1280 x 720 layout, so a
## later portrait / phone layout is another set of rects here, not new code.
## Read by MainScreen and its panels (scripts/screen/). Data only, no logic.
class_name ScreenData
extends RefCounted

## --- Areas (layout px; GDD §10.1 landscape) ---------------------------------

## The layout every rect below lives in; MainScreen centres it in a wider view.
const LAYOUT: Vector2 = Vector2(1280, 720)  # GDD §10.1
## Phone thumb column (TouchRail) beside the layout, in the spare width a
## phone's wide screen leaves: width, gap, button height (84 layout px is about
## 45 CSS px at 844 x 390), and its buttons top to bottom (DECISIONS V5).
const TOUCH_RAIL_W: float = 132.0  # TUNING (not in GDD)
## See TOUCH_RAIL_W.
const TOUCH_RAIL_GAP: float = 8.0  # TUNING (not in GDD)
## See TOUCH_RAIL_W.
const TOUCH_RAIL_BUTTON_H: float = 84.0  # TUNING (not in GDD)
## See TOUCH_RAIL_W. Ids: fight, speed, pause, reroll, lock, level, menu.
const TOUCH_RAIL_ITEMS: Array[String] = ["fight", "speed", "pause", "reroll", "lock", "level", "menu"]  # TUNING (not in GDD)

## Top bar: wave label, banner, lives, Bone and income, Fight / speed / March / pause.
const TOP: Rect2 = Rect2(8, 6, 1264, 52)  # GDD §10.1
## Left rail: kinship and Bond tracker.
const LEFT: Rect2 = Rect2(8, 64, 180, 648)  # GDD §10.1
## Centre: the battle view (both grids), clipped to this rect.
const CENTRE: Rect2 = Rect2(196, 64, 888, 432)  # GDD §10.1
## Right rail: next boss preview and the empty Commander slot.
const RIGHT: Rect2 = Rect2(1092, 64, 180, 432)  # GDD §10.1
## Bench row (9 slots) with the Army Cap readout.
const BENCH: Rect2 = Rect2(196, 504, 700, 88)  # GDD §10.1
## Shop row: 5 offers, then the Reroll / Lock / Level column. Also the sell drop zone.
const SHOP: Rect2 = Rect2(196, 598, 700, 114)  # GDD §10.1
## Class-level panel (owned classes, one Level button each).
const CLASSES: Rect2 = Rect2(904, 504, 368, 208)  # GDD §10.1

## --- Centre (the battle view inside CENTRE) ---------------------------------

## Screen px per arena px inside the centre (both grids, 544 x 336 arena px, must fit). Range 0.8-1.5.
const VIEW_ZOOM: float = 1.2  # TUNING (not in GDD)
## Where BoardData.ARENA_CENTRE lands, in CENTRE-local px.
const VIEW_CENTRE: Vector2 = Vector2(444, 222)  # TUNING (not in GDD)

## Army Cap readout position inside CENTRE (layout px).
const ARMY_LABEL_POS: Vector2 = Vector2(10, 4)  # TUNING (not in GDD)

## --- Bench and shop ---------------------------------------------------------

## Bench slot size (layout px).
const SLOT_SIZE: Vector2 = Vector2(72, 72)  # TUNING (not in GDD)
## Gap between bench slots (layout px).
const SLOT_GAP: float = 4.0  # TUNING (not in GDD)
## Shop offer card size (layout px).
const OFFER_SIZE: Vector2 = Vector2(108, 106)  # TUNING (not in GDD)
## Gap between offer cards (layout px).
const OFFER_GAP: float = 6.0  # TUNING (not in GDD)
## Height of the Reroll / Lock / Level buttons (layout px).
const SHOP_BUTTON_H: float = 34.0  # TUNING (not in GDD)
## Unit art box inside a bench slot / offer card (layout px, square).
const UNIT_ICON_PX: float = 40.0  # TUNING (not in GDD)
## Top of the unit icon inside a bench slot (layout px).
const BENCH_ICON_TOP: float = 8.0  # TUNING (not in GDD)
## Px the gold ring of an evolved unit reaches past its icon box (bench, sitting-out cells). Range 0-8.
const EVO_RING_GROW: float = 3.0  # TUNING (not in GDD) gold = evolution (UI colour rule)
## Bench star pip size and gap (layout px).
const BENCH_PIP_PX: float = 14.0  # TUNING (not in GDD)
## See BENCH_PIP_PX.
const BENCH_PIP_GAP: float = 2.0  # TUNING (not in GDD)
## Top of the pip row above a bench slot's bottom edge (layout px).
const BENCH_PIP_BOTTOM: float = 20.0  # TUNING (not in GDD)
## Small icon (kinship, Bone, class row) size (layout px).
const SMALL_ICON_PX: float = 18.0  # TUNING (not in GDD)
## Class-panel row icon size (layout px).
const CLASS_ICON_PX: float = 32.0  # TUNING (not in GDD)
## Tier colours of the shop (index = tier 1..5; index 0 unused): bone, moss, steel, violet, amber.
const TIER_COLOURS: Array[Color] = [Color.WHITE, Color(0.78, 0.74, 0.66), Color(0.45, 0.78, 0.42),
		Color(0.42, 0.62, 0.95), Color(0.74, 0.45, 0.95), Color(0.98, 0.62, 0.22)]  # TUNING (not in GDD)

## The watch speed Grim Haste adds (GDD §5.4 "8x after a Soul Ash upgrade"; MetaModifiers.watch_8x()).
const WATCH_8X: float = 8.0  # GDD §5.4

## Bone value label width (layout px; holds "999.9K").
const BONE_LABEL_W: float = 64.0  # TUNING (not in GDD)
## Space added to a chip button's text + chip width (its frame margins and a gap; layout px).
const CHIP_BUTTON_PAD: float = 30.0  # TUNING (not in GDD)
## Chip inset from a button's right edge (layout px).
const CHIP_INSET: float = 8.0  # TUNING (not in GDD)
## Class-panel Level button width (layout px).
const CLASS_BUTTON_W: float = 70.0  # TUNING (not in GDD)
## Gap between top-bar items (layout px).
const TOP_GAP: float = 6.0  # TUNING (not in GDD)
## Detail card width (layout px).
const DETAIL_W: float = 250.0  # TUNING (not in GDD)
## Detail card inner padding taken from the line width (layout px).
const DETAIL_PAD: float = 24.0  # TUNING (not in GDD)
## Gap between the detail card and what it describes (layout px).
const DETAIL_GAP: float = 8.0  # TUNING (not in GDD)
## Tracker row height (left rail, layout px).
const RAIL_ROW_H: float = 28.0  # TUNING (not in GDD)
## A kinship with more classes than this lists them in running text on its card, not one a line. Range 4-12.
const KIN_LIST_MAX: int = 8  # TUNING (not in GDD)
## Bond row height in the left rail (two lines: long Bond names wrap, never cut; layout px).
const RAIL_BOND_ROW_H: float = 44.0  # TUNING (not in GDD) DECISIONS V6
## Class-panel row height (layout px).
const CLASS_ROW_H: float = 40.0  # TUNING (not in GDD)
## Longest class-panel stats line (characters) that fits beside the icon and the Level
## button at the body tier; a longer one (late-game scientific numbers, two stats)
## shows its first stat only, the full values in the row's tooltip (DECISIONS O4). Range 16-40.
const CLASS_STATS_MAX_CHARS: int = 24  # TUNING (not in GDD)
## Boss portrait box (right rail, layout px).
const BOSS_BOX: Vector2 = Vector2(150, 130)  # TUNING (not in GDD)

## --- Colour meaning (owner rule; the UI kit's palette) -----------------------

## Gold: selection, victory, evolution.
const GOLD: Color = Color(1.0, 0.84, 0.4)  # TUNING (not in GDD)
## Crimson: danger, defeat, cannot afford.
const CRIMSON: Color = Color(0.95, 0.35, 0.35)  # TUNING (not in GDD)
## Soul-teal: affordable, new, focused.
const SOUL: Color = Color(0.35, 1.0, 0.65)  # TUNING (not in GDD)
## Dim text (inactive rows).
const DIM: Color = Color(0.5, 0.46, 0.56)  # TUNING (not in GDD)
## Alpha of an inactive (greyed) tracker icon. Range 0-1.
const INACTIVE_ALPHA: float = 0.35  # TUNING (not in GDD)

## --- Art ----------------------------------------------------------------------

## Kinship id -> icon (assets/sprites/icons/<id>.png, reused Necropathy passive art; GDD §11.2).
const KINSHIP_ICONS: Dictionary = {
	"bone": "bone_plating", "constructs": "grave_masonry", "flesh": "grave_flesh", "spirit": "spirit_binding",
	"champions": "trophy_rack", "clergy": "dark_benediction", "bound": "bound_souls", "turncoats": "crown_of_horns",
}  # GDD §11.2 "could crop from existing summon icons"
## Bond id -> icon (Necropathy's synergy badges).
const BOND_ICONS: Dictionary = {
	"shieldwall_of_the_damned": "syn_shieldwall", "volley_of_the_fallen": "syn_volley",
	"march_of_the_deathless": "syn_deathless", "the_unholy_host": "syn_unholy_host",
	"flesh_rampart": "syn_flesh_rampart", "killing_field": "syn_killing_field",
	"death_from_above": "syn_death_from_above", "the_wild_hunt": "syn_wild_hunt", "cold_blood": "syn_cold_blood",
	"shatterfall": "syn_shatterfall", "requiem": "syn_requiem", "baying_of_the_damned": "syn_baying",
	"the_charnel_menagerie": "syn_charnel_menagerie", "bone_bastion": "syn_bone_bastion",
	"pinned_down": "syn_pinned_down", "anchor_and_stone": "syn_anchor_and_stone", "broken_guard": "syn_broken_guard",
	"searchlight": "syn_searchlight", "carrion_swarm": "syn_carrion_swarm", "fallen_choir": "syn_fallen_choir",
	"black_ice": "syn_black_ice", "blood_in_the_water": "syn_blood_in_the_water", "aegis_of_tartarus": "syn_aegis_of_tartarus",
	"the_unhallowed_legion": "syn_unhallowed_legion", "the_rain_of_ruin": "syn_rain_of_ruin",  # DECISIONS B4 (tools/ot_bond_badges.py)
}  # GDD §11.1
## Icon of the Bone currency.
const BONE_ICON: String = "bone_reserve"  # GDD §11.1
## Radius of a bead on the edge two neighbours share (Placement.links(); fraction of a cell). Beads, because HP bars are
## green and red bars already. Range 0-0.3.
const LINK_R: float = 0.1  # TUNING (not in GDD)
## With a unit picked up: radius of the corner beads on a cell where a neighbour would help or hurt (fraction of a cell). Range 0-0.3.
const HINT_R: float = 0.08  # TUNING (not in GDD)
## Dark rim round a bead (layout px). Range 0-4.
const BEAD_RIM: float = 2.0  # TUNING (not in GDD)
## Board cell overlays (SpriteData keys, tools/ot_ui_art.py): hover / focus, selected, legal drop, refused.
const CELL_HOVER: String = "ui/cell_hover"  # GDD §11.2 "Grid cell overlay"
## See CELL_HOVER.
const CELL_SELECT: String = "ui/cell_select"  # GDD §11.2
## See CELL_HOVER.
const CELL_VALID: String = "ui/cell_valid"  # GDD §11.2
## See CELL_HOVER.
const CELL_INVALID: String = "ui/cell_invalid"  # GDD §11.2

## --- Timing (real seconds; UI motion never touches the sim) ------------------

## A banner's time in the top bar (s). Range 0.6-4.
const BANNER_S: float = 1.6  # TUNING (not in GDD)
## A refusal's time in the top bar (s). Range 0.6-3.
const REFUSAL_S: float = 1.2  # TUNING (not in GDD)
## Bone counter count-up time (s). Range 0-2.
const COUNT_UP_S: float = 0.6  # TUNING (not in GDD)
## After a fight, the finished battle stays on screen this long (view s) before
## the next formation is previewed (inside the March On pause). Range 0-2.
const RESULT_HOLD_S: float = 0.9  # TUNING (not in GDD)
## Banner pop: start scale and its time back to 1 (s).
const BANNER_POP: float = 1.25  # TUNING (not in GDD)
## See BANNER_POP.
const BANNER_POP_S: float = 0.18  # TUNING (not in GDD)
## Seconds a gamepad's sell button must be held (GDD §10.2 "Hold B"). Range 0.2-1.5.
const SELL_HOLD_S: float = 0.5  # TUNING (not in GDD)
## Ticks per frame of the headless screen check (--screen-check). Range 100-100000.
const CHECK_TICKS_PER_FRAME: int = 4000  # TUNING (not in GDD)
## Ticks after the Soul meter fills at which the screen check's manual Cast fires. Range 0-200.
const CHECK_CAST_DELAY: int = 5  # TUNING (not in GDD)
## Waves and board star counts the screen check probes for a fight whose Soul meter fills mid-fight (the manual Cast).
const CHECK_CAST_WAVES: Array[int] = [2, 5, 8, 12, 15, 20]  # TUNING (not in GDD)
## See CHECK_CAST_WAVES (1-3 stars).
const CHECK_CAST_STARS: Array[int] = [1, 2, 3]  # TUNING (not in GDD)
## Default fights of --screen-check (a whole run ends long before: it plays to its results card). Range 1-1000.
const CHECK_FIGHTS: int = 200  # TUNING (not in GDD)

## --- Controls (GDD §10.2) -------------------------------------------------------

## Action -> [keyboard keys (Key), pad buttons (JoyButton)], added to the InputMap at
## startup. Arrows / D-pad and Enter / A are Godot's own ui_* actions (focus and press).
const ACTIONS: Dictionary = {
	"ot_buy_1": [[KEY_1], []], "ot_buy_2": [[KEY_2], []], "ot_buy_3": [[KEY_3], []],
	"ot_buy_4": [[KEY_4], []], "ot_buy_5": [[KEY_5], []],  # GDD §10.2
	"ot_reroll": [[KEY_R], [JOY_BUTTON_X]],  # GDD §10.2
	"ot_lock": [[KEY_L], [JOY_BUTTON_Y]],  # GDD §10.2
	"ot_sell": [[KEY_S], [JOY_BUTTON_B]],  # GDD §10.2 (the pad's B must be held, SELL_HOLD_S)
	"ot_pause": [[KEY_SPACE], [JOY_BUTTON_START]],  # GDD §10.2
	"ot_speed": [[KEY_TAB], [JOY_BUTTON_RIGHT_SHOULDER]],  # GDD §10.2
	"ot_fight": [[KEY_F], [JOY_BUTTON_LEFT_SHOULDER]],  # TUNING (not in GDD) start the next wave now
	"ot_ult": [[KEY_U], [JOY_BUTTON_LEFT_STICK]],  # TUNING (not in GDD) cast the ultimate (GDD §8.1 "ultimate button")
	"ot_menu": [[KEY_ESCAPE], [JOY_BUTTON_BACK]],  # TUNING (not in GDD) the title / pause menu (Esc first clears a selection)
}

## --- Words (one-word buttons, few words) -----------------------------------------

## Button and banner words.
const WORDS: Dictionary = {
	"fight": "Fight", "pause": "Pause", "resume": "Resume", "march": "March",
	"reroll": "Reroll", "lock": "Lock", "unlock": "Locked", "level": "Level", "sold": "Sold", "sell": "Sell",
	"victory": "Victory", "defeat": "Defeat", "dawn": "Dawn breaks",
	"no_bone": "Not enough Bone", "bench_full": "Bench full", "cap": "Army Cap full: raise the Level",
	"locked_board": "Board locked until the wave ends", "empty_board": "Place a unit first", "top": "Top level",
	"sold_out": "None left", "place_hint": "Place, then Fight",
	"sits_out": "Sits out: over the Army Cap", "sigil": "Sigil",
	"trial": "Trial", "trial_busy": "A trial is playing",
	"feat": "Feat: %s", "claim_label": "Last Claim · %s + %s · Wave %d",
	"trial_label": "Trial · %s · %d/%d",
	"lives": "Lives %d/%d", "life_lost": "-%d life", "lives_lost": "-%d lives", "life_back": "+1 life",
	"run_over": "Run over", "over_hint": "Run over: see the results",
	"income_title": "Next round", "income_base": "Base %d", "income_interest": "Interest %d (1 per %d held, max %d)",
	"income_streak": "%s streak: +%d", "boon": "Choose a boon first", "boon_hint": "A boon waits: press Fight to choose",
	"path": "Choose your fight first", "path_hint": "Two fights wait: press Fight to choose", "vow": "Choose a vow first", "vow_hint": "A kinship is at full strength: press Fight to choose its vow", "vow_none": "Choose a vow", "vow_got": "%s: %s", "vow_fight": "Vows change between fights",
	"path_paid": "Cursed Ground pays %s",
	"path_board": "Cursed Ground: wave %d\nWin: %s", "boon_got": "Boon: %s", "boons": "Boons", "bonds": "Bonds",
	"scout": "Foes:\n%s", "scout_best": "%s blows hit hardest", "blows": "%s blows",
	"mark_unit": "%s: %s", "mark_none": "%s does nothing for it", "mark_both": "Foes on theirs gain it too, except bosses",
	"link_hint": "Green bead: a neighbour helps. Red bead: one is in the way.",
	"strong_on": ", strong on %s", "body": "%s body: %s", "weak_to": "weak to %s", "resists": "resists %s",
	"recap_none": "After a fight: who did what", "recap_row": "%s dealt · %s taken", "recap_heal": " · %s healed",
	"recap_foe": "Most harm from %s: %s", "leaps": "Leaps to the back line from row 2 on",
	"income_win": "Win +%d", "income_bonus": "Grave Tithe +%d", "income_total": "+%d, or +%d with a win",
}

## Stat key (RunState.class_preview()) -> its short name in the class panel.
const STAT_SHORT: Dictionary = {"hp": "HP", "damage": "DMG", "heal": "Heal", "ward": "Ward"}  # GDD §10.3

## Rite id -> one line for the unit card (what UnitData's Rite does; DECISIONS D8, C1).
const RITE_TEXT: Dictionary = {
	"shield_bash": "Shield Bash: double blow, stuns 1 s",
	"volley": "Volley: 3 arrows at the best targets",
	"soul_nova": "Soul Nova: a blast around its target",
	"mass_mend": "Mass Mend: heals every wounded ally near",
	"bulwark": "Bulwark: barriers on allies near",
	"pack_hunt": "Pack Hunt: the pack frenzies on one prey",
	"dash_strike": "Dash Strike: leaps in, bleeds its prey",
	"stomp": "Stomp: hits and staggers foes around it",
	"swoop": "Swoop: lands deep in the enemy lines",
	"deep_freeze": "Deep Freeze: freezes chilled foes",
	"dirge": "Dirge: a wail that weakens foes",
	"bone_barrage": "Bone Barrage: a boulder on the densest pack",
}  # GDD §3.4 (Rites; DECISIONS D8, C1)

## --- Big numbers (GDD §10.3) ---------------------------------------------------

## Short suffixes by power of 1000 (index 1 = thousands); past the last, scientific (1.2e12).
const NUM_SUFFIXES: Array[String] = ["", "K", "M", "B"]  # GDD §10.3 "1.2K, 3.4M, 5.6B, then 1.2e12"

## --- Part I panels: Commander box, sigils, act rules (DECISIONS W1-W8) ----------

## Boss portrait height in the right rail once the Commander box shares it (layout px; width from BOSS_BOX).
const BOSS_BOX_SHORT: float = 80.0  # TUNING (not in GDD) DECISIONS W1
## Lines a long boss name may wrap to in the right rail before it is cut (its full name is the tooltip). Range 1-3.
const BOSS_NAME_LINES: int = 2  # TUNING (not in GDD) DECISIONS W1
## Commander portrait box in the right rail (layout px).
const COMMANDER_BOX: Vector2 = Vector2(40, 44)  # TUNING (not in GDD)
## Soul meter height (layout px).
const SOUL_BAR_H: float = 12.0  # TUNING (not in GDD)
## Height of the Cast / Auto buttons under the Soul meter (layout px).
const ULT_BUTTON_H: float = 34.0  # TUNING (not in GDD)
## Width of the Auto toggle beside Cast (layout px).
const AUTO_BUTTON_W: float = 58.0  # TUNING (not in GDD)
## Soul meter fill colours: filling (violet) and full (soul-teal, ready to cast).
const SOUL_FILL: Color = Color(0.55, 0.4, 0.9)  # TUNING (not in GDD)
## See SOUL_FILL.
const SOUL_FULL: Color = Color(0.35, 1.0, 0.65)  # TUNING (not in GDD) soul-teal = ready (colour rule)

## Class-panel tab button height ("Levels" / "Sigils"; layout px).
const PANEL_TAB_H: float = 26.0  # TUNING (not in GDD)
## Class-panel tab button width (layout px).
const PANEL_TAB_W: float = 92.0  # TUNING (not in GDD)
## A sigil chip (inventory, a unit's slots, the shop offer; layout px, square).
const SIGIL_PX: float = 40.0  # TUNING (not in GDD)
## Icon inside a sigil chip (layout px, square).
const SIGIL_ICON_PX: float = 28.0  # TUNING (not in GDD)
## Gap between sigil chips (layout px).
const SIGIL_GAP: float = 4.0  # TUNING (not in GDD)
## Small sigil marks drawn on a bench slot's top-right corner, one per held sigil (layout px).
const SIGIL_MARK_PX: float = 14.0  # TUNING (not in GDD)
## Buy / Pin button width in the sigil panel (layout px).
const SIGIL_BUTTON_W: float = 84.0  # TUNING (not in GDD)

## Evolution flourish on the unit's slot: real seconds, and how far the gold ring grows (x the slot size).
const EVO_FLOURISH_S: float = 0.7  # TUNING (not in GDD) DECISIONS W3
## See EVO_FLOURISH_S. Range 1-3.
const EVO_FLOURISH_GROW: float = 1.8  # TUNING (not in GDD)

## Act-rule banners: shown at most once per fight per text, for this long (s).
const RULE_BANNER_S: float = 1.2  # TUNING (not in GDD) DECISIONS W5
## Rule banner colour (violet base: information, not danger).
const RULE_COLOUR: Color = Color(0.78, 0.66, 1.0)  # TUNING (not in GDD)

## Part I words (one-word buttons, short lines).
const PART1_WORDS: Dictionary = {
	"recap": "Fight",
	"army": "Army", "top_star": "Max", "copies": "Copies owned / copies of the next star", "sigils": "Sigils", "buy": "Buy", "forge": "Forge", "forged": "Forged: %s", "full_forge": "Slots full: forge it?", "carries": "Forged, it adds %s", "pin": "Pin", "unpin": "Unpin", "cast": "Cast", "auto": "Auto",
	"no_commander": "No Commander", "pick_hint": "Pick one in the Ossuary", "no_ultimate": "No ultimate",
	"pick_unit": "Select a unit for its slots", "no_sigils": "Inventory empty: bosses drop sigils",
	"offer": "Shop sigil", "evolved": "Evolved: %s", "equipped": "%s on %s", "unequipped": "%s back",
	"not_full": "Soul meter not full", "between": "Only in a fight", "pinned": "Pinned into the next run",
	"global": "Global sigil", "evolves": "With %s: %s at 3 stars", "slots": "Sigils %d/%d", "ready": "%s ready",
	"auto_on": "Auto casts when full", "auto_off": "Cast by hand", "rule": "Act rule",
}
## Tint of a locked / unknown portrait (a dark silhouette; Codex, pickers).
const SILHOUETTE: Color = Color(0, 0, 0, 0.85)  # TUNING (not in GDD)
## z_index of the detail card (above the battle view's bars, z 2-4, and its effects).
const DETAIL_Z: int = 20  # TUNING (not in GDD)
## Width of the readouts at the board's top-left (layout px): they wrap in the gutter beside the grid.
const SCOUT_W: float = 108.0  # TUNING (not in GDD)
## Farthest (arena px) from a foe the pointer may be to show its card between fights. Range 10-60.
const FOE_PICK_PX: float = 30.0  # TUNING (not in GDD)
## Boon icons per line in the kin rail, and their size (layout px).
const BOON_COLS: int = 5  # TUNING (not in GDD)
const BOON_ICON_PX: float = 28.0  # See BOON_COLS.
## Horizontal padding inside a rail panel (its frame margins; layout px).
const RAIL_PAD: float = 20.0  # TUNING (not in GDD)
## Share of a wrapped line's width a word-wrapped name may fill (word breaks waste the rest). Range 0.5-1.
const WRAP_SLACK: float = 0.8  # TUNING (not in GDD)

## --- Portrait (GDD §10.1 "In portrait the enemy grid sits above yours, the rails collapse into tabs,
## and the shop opens as a drawer"; DECISIONS P1-P8) ------------------------------------------------
## The second set of rects: MainScreen lays the same panels out in a 720-wide column (centred when the
## visible area is wider) whose height is the visible height (at least P_LAYOUT.y): top bar, the board
## (the battle view turned so the enemy grid is on top), the bench, the tab bar at the bottom, and a
## drawer above the bench showing one of the shop row / kinships / boss rail / class panel.

## Portrait design size (layout px): the root's stretch size while the window is taller than wide
## (Orientation). 720 layout px across is about 390 CSS px on a 390 x 844 phone (1 layout px = 0.54 CSS px,
## the phone-landscape scale).
const P_LAYOUT: Vector2 = Vector2(720, 1280)  # TUNING (not in GDD) DECISIONS P1
## Side gutter and the gap between portrait areas (layout px).
const P_MARGIN: float = 8.0  # TUNING (not in GDD)
## See P_MARGIN.
const P_GAP: float = 6.0  # TUNING (not in GDD)
## Top bar height in portrait (three rows: wave + Bone + Menu, the banner line, the flow buttons; layout px).
const P_TOP_H: float = 200.0  # TUNING (not in GDD)
## Bench row height in portrait (layout px; the 9 slots fit the 704 px width).
const P_BENCH_H: float = 92.0  # TUNING (not in GDD)
## Tab bar height at the bottom (layout px).
const P_TABS_H: float = 86.0  # TUNING (not in GDD)
## Touch-sized button height in portrait (layout px; 72 is about 39-44 CSS px on 390-430 px wide phones).
const P_BUTTON_H: float = 72.0  # TUNING (not in GDD) about 44 CSS px
## Arena px the turned board must show: across the screen (the sim's y: both grids' 7 cells and a margin)
## and down it (the sim's x: both grids, no man's land and a margin). The zoom is the largest that fits.
const P_VIEW_SHOW: Vector2 = Vector2(380, 610)  # TUNING (not in GDD)
## Most screen px per arena px of the turned board (a tablet's tall board stops growing here). Range 1-4.
const P_VIEW_ZOOM_MAX: float = 2.4  # TUNING (not in GDD)
## Tab ids left to right: the shop row, the kinship / Bond tracker, the boss rail (the run's Soul Ash, Ossuary,
## Commander, Soul meter, Cast), the army and sigils.
const P_TABS: Array[String] = ["shop", "kin", "boss", "classes"]  # GDD §10.1 "the rails collapse into tabs"
## Drawer height per tab (layout px; the drawer sits above the bench and covers the lower board).
const P_DRAWER_H: Dictionary = {"shop": 214.0, "kin": 620.0, "boss": 520.0, "classes": 460.0}  # TUNING (not in GDD)
## z_index of an open portrait drawer: above the board's raised bars and effects (z 2-4), under the detail card (DETAIL_Z).
const P_DRAWER_Z: int = 10  # TUNING (not in GDD)
## Class-panel tab height in portrait (Levels / Sigils; layout px, touch-sized).
const P_PANEL_TAB_H: float = 56.0  # TUNING (not in GDD)
## Portrait words: tab labels (one word each) and the tab bar's line while a unit is dragged (it is the sell zone).
const P_WORDS: Dictionary = {"shop": "Shop", "kin": "Kin", "boss": "Boss", "classes": "Army", "sell": "Drop to sell"}  # TUNING (not in GDD)
