## BattleVfxData: every visual number of the battle view (BattleView,
## UnitSprite, BattleVfx). Most values are Gravewatch's TdVfxData attack-layer
## numbers (its DECISIONS V1-V8: lunges, slash crescents, nudges, impacts),
## kept so fights read the same. Purely visual: nothing here reaches the sim.
## Data only, no logic.
class_name BattleVfxData
extends RefCounted

## Watch speeds the speed button cycles through (x real time).
const WATCH_SPEEDS: Array[float] = [1.0, 2.0, 4.0]  # GDD §5.4 "Watch speed: 1x, 2x, 4x"
## Most sim ticks stepped in one frame (a slow frame drops time instead of spiralling).
const MAX_STEPS_PER_FRAME: int = 12  # TUNING (not in GDD)
## World zoom of the battle view (screen px per arena px, about ARENA_CENTRE):
## the 44 px pixel-art units read better a little larger (the sharp-pixel
## shader keeps fractional scales crisp). Range 1-2.
const WORLD_ZOOM: float = 1.5  # TUNING (not in GDD)
## Floor tile (SpriteData-style key under assets/sprites/), repeated over the arena when
## the stage row has no "floor" (each stage's own tile otherwise).
const FLOOR: String = "tiles/graveyard"  # GDD §11.1 "One arena per act, built from that act's tileset"
## Effect strip id ("fx" event) -> Sfx id played with it ("" / missing = silent).
const FX_SOUNDS: Dictionary = {"corpse_explosion": "corpse_burst"}  # TUNING (not in GDD) kegs, broadsides, blood pools
## Floor tint outside the arena rect (darkened edge bands, no full-screen overlay).
const OUTSIDE_TINT: Color = Color(0.0, 0.0, 0.0, 0.45)  # TUNING (not in GDD)
## Grid cell outline colours: undead side, enemy side.
const CELL_UNDEAD: Color = Color(0.55, 0.45, 0.9, 0.35)  # TUNING (not in GDD) violet base
## See CELL_UNDEAD.
const CELL_ENEMY: Color = Color(0.95, 0.35, 0.35, 0.3)  # TUNING (not in GDD) crimson = enemy
## Fill alpha of a grid cell (0..1).
const CELL_FILL_A: float = 0.06  # TUNING (not in GDD)
## Fill opacity of a marked cell on the undead half; its outline is opaque. Range 0-1.
const MARK_FILL_A: float = 0.34  # TUNING (not in GDD)
## Opacity of a marked cell's fill, outline and art on the enemy half, next to the undead half's. Range 0-1.
const MARK_FOE_A: float = 0.55  # TUNING (not in GDD)
## Height (arena px) the art of a marked cell is drawn at; a cell is BoardData.CELL_PX. Range 16-48.
const MARK_ART_PX: float = 38.0  # TUNING (not in GDD)

# --- Units ---------------------------------------------------------------------------------

## Walk cycle: px of movement per full walk cycle (all strip frames). Range 16-64.
const STRIDE_PX: float = 26.0  # TUNING (not in GDD)
## Hit flash length (s).
const FLASH_TIME: float = 0.09  # TUNING (not in GDD)
## Friendly melee lunge reach (px) at contact; enemies lunge ENEMY_LUNGE_PX.
const LUNGE_PX: float = 9.0  # TUNING (not in GDD) TdVfxData LUNGE_PX
## See LUNGE_PX.
const ENEMY_LUNGE_PX: float = 5.0  # TUNING (not in GDD) TdVfxData ENEMY_LUNGE_PX
## A struck unit's nudge back (px) and length (s).
const NUDGE_PX: float = 2.5  # TUNING (not in GDD) TdVfxData NUDGE_PX / FLINCH_PX
## See NUDGE_PX.
const NUDGE_TIME: float = 0.12  # TUNING (not in GDD)
## Seconds a dead unit takes to fade out.
const DEATH_FADE: float = 0.55  # TUNING (not in GDD) long enough to see it topple
## A killed unit is thrown this far (px) from its killer, this high (px), turning this far (rad).
const DEATH_THROW: float = 20.0  # TUNING (not in GDD)
## See DEATH_THROW.
const DEATH_HOP: float = 9.0  # TUNING (not in GDD)
## See DEATH_THROW.
const DEATH_TURN: float = 1.4  # TUNING (not in GDD)

# --- Swings (UnitSprite: wind-up, strike, hold, recover) ----------------------------------------

## Px a melee unit draws back during its wind-up, before it lunges LUNGE_PX.
const WINDUP_BACK_PX: float = 3.0  # TUNING (not in GDD)
## Share of the wind-up (0-1) spent drawing back; the rest is the rush into contact.
const WINDUP_BACK: float = 0.7  # TUNING (not in GDD)
## Seconds the step back to rest takes after contact and its hit-stop.
const RECOVER_TIME: float = 0.3  # TUNING (not in GDD)
## Seconds of wind-up shown for a blow the sim did not announce (heals, wards).
const QUICK_WINDUP: float = 0.1  # TUNING (not in GDD)
## Hit-stop: seconds attacker and victim freeze on contact, and on a crit or a strong
## counter. Drawing only: the sim never waits.
const HIT_STOP: float = 0.05  # TUNING (not in GDD)
## See HIT_STOP.
const HIT_STOP_STRONG: float = 0.11  # TUNING (not in GDD)
## Px a struck unit rattles from side to side during its hit-stop.
const SHAKE_PX: float = 1.5  # TUNING (not in GDD)
## Nudge multiplier of a crit or a strong counter.
const NUDGE_STRONG: float = 2.4  # TUNING (not in GDD)
## Units without an attack sheet lean instead (rad): back in the wind-up, forward on contact.
const LEAN_BACK: float = 0.2  # TUNING (not in GDD)
## See LEAN_BACK.
const LEAN_STRIKE: float = 0.3  # TUNING (not in GDD)
## Squash (wind-up) and stretch (contact) of those units, as a fraction of their size.
const SQUASH: float = 0.09  # TUNING (not in GDD)
## A unit moving more than this (px a tick) after its blow walks on instead of finishing the recovery.
const WALK_BREAK_PX: float = 1.5  # TUNING (not in GDD)
## Rite cast: hop height (px), stretch (fraction of its height) and length (s).
const CAST_HOP: float = 7.0  # TUNING (not in GDD)
## See CAST_HOP.
const CAST_STRETCH: float = 0.14  # TUNING (not in GDD)
## See CAST_HOP.
const CAST_TIME: float = 0.36  # TUNING (not in GDD)
## Height (px) of a skirmisher's leap over the lines ("leap" event).
const LEAP_PX: float = 46.0  # TUNING (not in GDD)
## HP bar: width (px), height (px), gap above the sprite top (px).
const BAR_W: float = 26.0  # TUNING (not in GDD)
## See BAR_W.
const BAR_H: float = 3.0  # TUNING (not in GDD)
## See BAR_W.
const BAR_GAP: float = 4.0  # TUNING (not in GDD)
## HP bar colours: undead fill, enemy fill, barrier, Rite meter, background.
const BAR_UNDEAD: Color = Color(0.35, 0.9, 0.55)  # TUNING (not in GDD) soul-teal
## See BAR_UNDEAD.
const BAR_ENEMY: Color = Color(0.92, 0.3, 0.3)  # TUNING (not in GDD) crimson
## See BAR_UNDEAD.
const BAR_BARRIER: Color = Color(0.85, 0.9, 1.0)  # TUNING (not in GDD) bone white
## See BAR_UNDEAD.
const BAR_RITE: Color = Color(0.7, 0.45, 1.0)  # TUNING (not in GDD) violet
## See BAR_UNDEAD.
const BAR_BACK: Color = Color(0.0, 0.0, 0.0, 0.6)  # TUNING (not in GDD)

# --- Effects (BattleVfx) ----------------------------------------------------------------------

## Most live effects at once (oldest dropped first).
const CAP: int = 160  # TUNING (not in GDD) Gravewatch cap (Full effects)
## Slash crescent: diameter (px), length (s), core tints (friendly gold-white,
## enemy red), additive rim tints, rim scale, sweep / hold fractions.
const SLASH_D: float = 52.0  # TUNING (not in GDD) TdVfxData SLASH_D 104 for 56 px tower art drawn larger; units are 44 px here
## See SLASH_D.
const ENEMY_SLASH_D: float = 44.0  # TUNING (not in GDD) TdVfxData ENEMY_SLASH_D 66, scaled like SLASH_D
## See SLASH_D.
const SLASH_TIME: float = 0.34  # TUNING (not in GDD) TdVfxData SLASH_TIME
## See SLASH_D.
const SLASH_TINT: Color = Color(1.0, 0.96, 0.72)  # TUNING (not in GDD) gold-white = friendly melee
## See SLASH_D.
const ENEMY_SLASH_TINT: Color = Color(1.0, 0.78, 0.72)  # TUNING (not in GDD) red = enemy blows
## See SLASH_D.
const SLASH_EDGE: Color = Color(1.0, 0.55, 0.15, 0.95)  # TUNING (not in GDD) gold-orange rim
## See SLASH_D.
const ENEMY_SLASH_EDGE: Color = Color(1.0, 0.3, 0.25, 0.95)  # TUNING (not in GDD)
## See SLASH_D.
const SLASH_EDGE_SCALE: float = 1.18  # TUNING (not in GDD)
## See SLASH_D.
const SLASH_SWEEP: float = 0.2  # TUNING (not in GDD)
## See SLASH_D.
const SLASH_HOLD: float = 0.5  # TUNING (not in GDD)
## Hit spark on a struck body: diameter (px), length (s), tint.
const SPARK_D: float = 30.0  # TUNING (not in GDD)
## See SPARK_D.
const SPARK_TIME: float = 0.25  # TUNING (not in GDD)
## See SPARK_D.
const SPARK_TINT: Color = Color(1.0, 0.85, 0.55)  # TUNING (not in GDD)
## Crit spark size multiplier.
const CRIT_MULT: float = 1.7  # TUNING (not in GDD)
## Muzzle flash: diameter (px), length (s), lift above the feet (px).
const MUZZLE_D: float = 26.0  # TUNING (not in GDD)
## See MUZZLE_D.
const MUZZLE_TIME: float = 0.22  # TUNING (not in GDD) TdVfxData MUZZLE_TIME
## See MUZZLE_D.
const MUZZLE_LIFT: float = 10.0  # TUNING (not in GDD)
## Impact burst and splash ring: length (s), ring start / end as fractions of the REAL splash radius.
const IMPACT_TIME: float = 0.45  # TUNING (not in GDD) TdVfxData IMPACT_TIME
## See IMPACT_TIME.
const RING_TIME: float = 0.3  # TUNING (not in GDD) TdVfxData RING_TIME
## See IMPACT_TIME.
const RING_FROM: float = 0.35  # TUNING (not in GDD)
## See IMPACT_TIME.
const RING_TO: float = 1.0  # TUNING (not in GDD) an area hit shows its real radius
## Shot colours by side (impact tints, trails): undead violet-soul, enemy gold-red.
const SHOT_UNDEAD: Color = Color(0.75, 0.55, 1.0)  # TUNING (not in GDD)
## See SHOT_UNDEAD.
const SHOT_ENEMY: Color = Color(1.0, 0.6, 0.35)  # TUNING (not in GDD)
## Shot trail length (px) and width (px) behind a projectile.
const TRAIL_LEN: float = 34.0  # TUNING (not in GDD)
## See TRAIL_LEN.
const TRAIL_W: float = 5.0  # TUNING (not in GDD)
## Shot sprite lift above the ground line (px).
const SHOT_LIFT: float = 12.0  # TUNING (not in GDD)
## Heal soul-thread: tint, length (s), width (px); heal sparkle diameter (px).
const THREAD_TINT: Color = Color(0.45, 1.0, 0.7, 0.95)  # TUNING (not in GDD) TdVfxData THREAD_TINT
## See THREAD_TINT.
const THREAD_TIME: float = 0.6  # TUNING (not in GDD)
## See THREAD_TINT.
const THREAD_W: float = 8.0  # TUNING (not in GDD)
## See THREAD_TINT.
const HEAL_SPARKLE_D: float = 34.0  # TUNING (not in GDD)
## Ward ring: tint, radius (px), length (s).
const WARD_TINT: Color = Color(0.8, 0.88, 1.0, 0.9)  # TUNING (not in GDD)
## See WARD_TINT.
const WARD_R: float = 22.0  # TUNING (not in GDD)
## See WARD_TINT.
const WARD_TIME: float = 0.45  # TUNING (not in GDD)
## Stun ring tint.
const STUN_TINT: Color = Color(1.0, 0.9, 0.35, 0.9)  # TUNING (not in GDD)
## Rite cast: ring tint, ring radius (px), flash diameter (px), length (s).
const RITE_TINT: Color = Color(0.75, 0.5, 1.0, 0.95)  # TUNING (not in GDD)
## See RITE_TINT.
const RITE_R: float = 34.0  # TUNING (not in GDD)
## See RITE_TINT.
const RITE_FLASH_D: float = 56.0  # TUNING (not in GDD)
## See RITE_TINT.
const RITE_TIME: float = 0.5  # TUNING (not in GDD)
## Death burst diameter (px) and length (s).
const DEATH_D: float = 64.0  # TUNING (not in GDD)
## See DEATH_D.
const DEATH_TIME: float = 0.5  # TUNING (not in GDD)

# --- Act I content: statuses, bosses, telegraphs (DECISIONS C11) ---------------------------

## Status marks in priority order: the first active one tints the body and shows its icon.
const STATUS_ORDER: Array[String] = ["charmed", "freeze", "stun", "chill", "stagger", "weaken", "bleed", "swooped", "pinned", "held", "bleeding", "mark", "shieldwall", "sun_ward", "frenzy", "rally", "berserk", "holmgang", "buried", "rooted"]  # TUNING (not in GDD)
## Status -> body tint (components above 1 brighten; Gravewatch TdVfxData.STATUS_TINT).
const STATUS_TINT: Dictionary = {
	"charmed": Color(1.45, 0.7, 1.15),  # TUNING (not in GDD) charm pink: turned against its own side (Acts VIII-IX)
	"freeze": Color(0.55, 0.85, 1.6),  # TUNING (not in GDD) clearly iced
	"stun": Color(1.25, 1.2, 0.8),  # TUNING (not in GDD) dazed gold
	"chill": Color(0.75, 0.92, 1.2),  # TUNING (not in GDD) chilled blue
	"stagger": Color(1.15, 1.0, 0.75),  # TUNING (not in GDD) dusty
	"weaken": Color(1.0, 0.82, 1.15),  # TUNING (not in GDD) Dirge violet
	"bleed": Color(1.3, 0.75, 0.75),  # TUNING (not in GDD)
	"swooped": Color(1.1, 1.0, 1.2),  # TUNING (not in GDD)
	"pinned": Color(1.25, 1.05, 0.7),  # TUNING (not in GDD) Pinned Down: shell-scorched amber
	"held": Color(0.75, 1.2, 1.1),  # TUNING (not in GDD) Anchor and Stone / Broken Guard: sea-teal grip
	"bleeding": Color(1.4, 0.6, 0.65),  # TUNING (not in GDD) Blood in the Water: deep red
	"mark": Color(1.05, 0.75, 1.25),  # TUNING (not in GDD) marked for the archers
	"shieldwall": Color(1.3, 1.2, 0.8),  # TUNING (not in GDD) gold rim of the raised shield
	"sun_ward": Color(1.2, 1.15, 0.9),  # TUNING (not in GDD)
	"frenzy": Color(1.3, 0.95, 0.85),  # TUNING (not in GDD)
	"rally": Color(1.15, 1.0, 0.9),  # TUNING (not in GDD)
	"berserk": Color(1.45, 0.7, 0.6),  # TUNING (not in GDD) Act VI Berserkergang: blood-red rage
	"holmgang": Color(1.3, 1.15, 0.75),  # TUNING (not in GDD) Sigrun in the duel: gold
	"buried": Color(0.8, 0.62, 0.42),  # TUNING (not in GDD) Act XV the Green Mother's Burial: earth brown (Gravewatch burial_tint)
	"rooted": Color(0.85, 1.15, 0.6),  # TUNING (not in GDD) Act XV thickets and roots: moss green (Gravewatch root_tint / warn_tint)
}
## Status -> icon index in td/vfx_status.png (Gravewatch's 7 icons: burning, rot,
## cursed, slowed, frozen, weakened, charmed). A status missing here shows no icon.
const STATUS_ICON: Dictionary = {"bleed": 0, "bleeding": 0, "pinned": 2, "held": 3, "mark": 2, "chill": 3, "freeze": 4, "weaken": 5, "charmed": 6}  # TUNING (not in GDD)
## Status icon art size (texels) and drawn scale.
const STATUS_ICON_PX: int = 9  # TUNING (not in GDD) art size
## See STATUS_ICON_PX.
const STATUS_ICON_SCALE: float = 1.5  # TUNING (not in GDD)
## HP bar width multiplier of a boss / miniboss.
const BOSS_BAR_MULT: float = 2.5  # TUNING (not in GDD)
## Diameter (px) of the frost_shatter burst on a freeze.
const FREEZE_FX_D: float = 44.0  # TUNING (not in GDD)
## Diameter (px) of the boss_death burst.
const BOSS_DEATH_D: float = 150.0  # TUNING (not in GDD)
## Length (s) of a named effect strip played by an "fx" event.
const FX_TIME: float = 0.5  # TUNING (not in GDD)
## Telegraph colours: enemy warnings gold-orange, undead ones (Dirge, Bone Barrage) violet.
const TELE_ENEMY: Color = Color(1.0, 0.55, 0.2, 0.9)  # TUNING (not in GDD) Necropathy's gold warning
## See TELE_ENEMY.
const TELE_FRIEND: Color = Color(0.75, 0.5, 1.0, 0.8)  # TUNING (not in GDD)
## Alpha of a telegraph's fill (it grows to this by the end of the wind-up). Range 0-1.
const TELE_FILL_A: float = 0.35  # TUNING (not in GDD)
## Rays drawn across a cone telegraph (streak quads). Range 3-15.
const TELE_CONE_RAYS: int = 7  # TUNING (not in GDD)
## Height (px) of a lobbed boulder's arc at its middle.
const LOB_ARC: float = 70.0  # TUNING (not in GDD)
## Dash streak: width (px) and time (s).
const DASH_W: float = 14.0  # TUNING (not in GDD)
## See DASH_W.
const DASH_TIME: float = 0.3  # TUNING (not in GDD)

## --- Star pips (GDD §10.3 "Stars show as 1-3 pips under a unit") ---

## SpriteData key of one star pip (tools/ot_ui_art.py).
const PIP_SPRITE: String = "ui/pip_star"  # GDD §11.2 "Star pips"
## Drawn size of a pip (arena px, square). Range 4-12.
const PIP_PX: float = 7.0  # TUNING (not in GDD)
## Gap between pips (arena px). Range 0-4.
const PIP_GAP: float = 1.0  # TUNING (not in GDD)
## Top of the pip row below the unit's position (arena px, + = down). Range 0-16.
const PIP_Y: float = 6.0  # TUNING (not in GDD)
# --- Acts IV-V (DECISIONS A4 / A5) ---------------------------------------------------------
## The Draw's iai cut (Act V): a thin white line through the cut (Gravewatch's
## shogunate LOOK "cut_tint" / "cut_w"), lasting DRAW_TIME, and a white slash on its far end.
const DRAW_TINT: Color = Color(1.0, 1.0, 1.0, 0.95)  # TUNING (not in GDD) Necropathy's white Draw line
## Width (px) of the iai cut line.
const DRAW_W: float = 8.0  # TUNING (not in GDD)
## Seconds the iai cut line shows.
const DRAW_TIME: float = 0.6  # TUNING (not in GDD)
## Px the cut line runs on past both ends.
const DRAW_OVER: float = 40.0  # TUNING (not in GDD)
## Diameter (px) of the white slash at the cut's far end.
const DRAW_SLASH_D: float = 64.0  # TUNING (not in GDD)
## Colour of an act rule's banner text in the status line (the escalation clock's tier).
const RULE_TEXT: Color = Color(1.0, 0.62, 0.3)  # TUNING (not in GDD) crimson-gold = danger
# --- Part I systems (evolved units, ultimates, the Commander) -----------------------------------

## Gold rim at an evolved unit's feet (the td/range_ring mask, flattened): colour, and width as a fraction of the sprite height.
const EVO_RIM: Color = Color(1.4, 1.1, 0.35, 1.0)  # TUNING (not in GDD) gold = evolution (UI colour rule)
## See EVO_RIM.
const EVO_RIM_W: float = 0.9  # TUNING (not in GDD)
## Ultimate cast: diameter (px) and time (s) of its effect strip (effects/<ultimate id>).
const ULT_FX_D: float = 300.0  # TUNING (not in GDD)
## See ULT_FX_D.
const ULT_TIME: float = 0.9  # TUNING (not in GDD)
## Ultimate cast: ring end radius (px) over the army and its colour.
const ULT_RING_R: float = 170.0  # TUNING (not in GDD)
## See ULT_RING_R.
const ULT_TINT: Color = Color(0.62, 0.4, 1.0, 0.9)  # TUNING (not in GDD) player violet (Necropathy ultimate colour)
## The Commander's stand: sprite opacity (he never fights) and the soul-teal pedestal disc colour.
const COMMANDER_ALPHA: float = 1.0  # TUNING (not in GDD)
## See COMMANDER_ALPHA.
const COMMANDER_DISC: Color = Color(0.3, 0.85, 0.75, 0.25)  # TUNING (not in GDD)
## Fx ids that announce the act rule on the main screen (BattleView.announce: a Boarding landing, src -1 = the act rule, not a boss crew).
const RULE_FX: Array[String] = ["tide_splash"]  # TUNING (not in GDD) DECISIONS W5
## Act X Hallowed Light ("shaft" event; DECISIONS A10-1): additive white-cerulean light of a burning shaft.
const SHAFT_TINT: Color = Color(0.85, 0.92, 1.0, 0.5)  # TUNING (not in GDD) Gravewatch host shaft_tint
## The thin pulsing line where a shaft will enter, during its warning.
const SHAFT_WARN_TINT: Color = Color(0.75, 0.88, 1.0, 0.8)  # TUNING (not in GDD) Gravewatch host warn_tint
## Width (px) of that warning line.
const SHAFT_WARN_W: float = 4.0  # TUNING (not in GDD)
## Pulses per second of the warning line.
const SHAFT_WARN_HZ: float = 4.0  # TUNING (not in GDD)
## Seconds a still shaft (a boss's Gate / Gaze, event ticks 0) shows after it burns.
const SHAFT_FLASH_S: float = 0.6  # TUNING (not in GDD)

# --- Acts XIII-XIV: Abduction's lift and the Stampedes' herd (DECISIONS A13-1, A14-1) --------
## Height (px) of the streak a lifted unit leaves going up the tractor beam (CombatResolver.lift()).
const LIFT_PX: float = 120.0  # TUNING (not in GDD)
## Diameter (px) of the beam flash when a unit is lifted or dropped back.
const LIFT_FX_D: float = 56.0  # TUNING (not in GDD)
## Beasts drawn in one herd: offset (px) of each from the lane's centre point (x along the run, y across the lane).
const HERD_OFFSETS: Array[Vector2] = [Vector2(0, -14), Vector2(26, 6), Vector2(-22, 12)]  # TUNING (not in GDD) three abreast, staggered
## Scale of a herd beast's sprite (x its art size). Range 0.4-1.5.
const HERD_SCALE: float = 0.75  # TUNING (not in GDD) a 48 x 56 duckbill drawn 36 x 42 px
## Height (px) of a galloping beast's hop.
const HERD_BOB: float = 4.0  # TUNING (not in GDD)
## Hops per herd segment (one segment is a few ticks of the run).
const HERD_BOUNDS: float = 1.0  # TUNING (not in GDD)
