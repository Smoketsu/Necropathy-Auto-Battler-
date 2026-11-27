## SpriteData: on-screen sizes for the optional sprite art (docs/art/ART_BIBLE.md).
## A sprite key is "<category>/<id>", matching res://assets/sprites/<category>/<id>.png.
## When a PNG exists, SpriteBank draws it instead of the code-drawn glyph, scaled
## so its height (in world px) is the value below. Keys without a file keep
## their glyph, so art can be added one piece at a time. Data only, no logic.
## The main-menu diorama's art (assets/sprites/menu/) needs no entry here: it
## is drawn through EnvironmentArt.texture(), always as grid art at its texel
## size (MenuBackdropData, docs/art/ART_BIBLE.md "Menu diorama").
class_name SpriteData
extends RefCounted

## Root folder of the in-game sprite PNGs (prepared by tools/prepare_sprite.py).
const ROOT: String = "res://assets/sprites/"

## Grid art (the true pixel-art pass): screen px per art px at the 1280x720
## layout, an integer. Owner decision (GDD §15.0 "Art pass grid: 1 art px = 1
## screen px"): 1, so the necromancer is a 56 art px drawing shown at 56 px
## (at 2 the 28 px version lost its skull pauldrons and staff skull). Storage
## contract with tools/prepare_sprite.py: a grid-art PNG for key K is exactly
## HEIGHTS[K] / ART_SCALE texels tall (every HEIGHTS value is even) and
## SpriteBank draws it ART_SCALE times its texel size through the sharp-pixel
## shader (SHARP_SHADER). A PNG taller than HEIGHTS[K] is a legacy placeholder
## (stored at 3x) and is still scaled smoothly to HEIGHTS[K].
const ART_SCALE: int = 1  # TUNING (not in GDD) GDD §15.0 "Art pass grid": 1 art px = 1 screen px (was 2)

## Shader that draws grid art sharp at any screen scale (crisp pixels, edges
## blended over SHARP_EDGE_SOFTNESS screen px; see the shader header).
const SHARP_SHADER: String = "res://scripts/fx/sharp_pixel.gdshader"

## Width (screen px, 0-1) of the blend at each art-pixel edge in the sharp-pixel
## shader: 0 = nearest (uneven pixels at fractional scales such as a 1080p
## window), 1 = soft. Owner pick from 1080p renders: 0.5 ("C2").
const SHARP_EDGE_SOFTNESS: float = 0.5  # TUNING (not in GDD) owner choice, 1080p comparison

## On-screen height in world px per sprite key (Necropathy ART_BIBLE.md manifest
## sizes). Ossuary Tactics copies only the keys whose art it has copied; a later
## agent adds a row here when it copies a unit's PNGs (missing keys draw at
## DEFAULT_HEIGHT, missing files draw nothing).
## Every value is even, so grid art is HEIGHTS / ART_SCALE whole art px tall
## (with ART_SCALE 1, the art px height equals this value).
const HEIGHTS: Dictionary = {
	"summons/warrior": 44.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/archer": 44.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/mage": 46.0,  # TUNING (not in GDD) art pass: 44 before; the orb staff rises above the hood (body ~44)
	"summons/mender": 52.0,  # TUNING (not in GDD) art pass: 44 before; the halo floats above the hood (body ~44)
	"summons/warder": 48.0,  # TUNING (not in GDD) art pass: 44 before; the ward sigil is raised above the hood (body ~44)
	"enemies/recruit": 50.0,  # TUNING (not in GDD) art pass: 40 before; his spear rises above the helmet, so 50 gives a ~40 px body (fodder tier)
	"enemies/footman": 48.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"enemies/archer": 50.0,  # TUNING (not in GDD) art pass: 40 before; the longbow rises above the hood (body ~40)
	"enemies/chaplain": 42.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"enemies/purifier": 44.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"enemies/templar": 78.0,  # TUNING (not in GDD) art pass: 52 before; the upright lance rises well above the helm (body ~52)
	"summons/bone_hound": 32.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/rogue": 44.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/abomination": 88.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/gargoyle": 56.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/frost_wraith": 48.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/banshee": 48.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/corpse_catapult": 56.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"enemies/shieldbearer": 56.0,  # TUNING (not in GDD) Gravewatch art pass size
	"enemies/banner_bearer": 84.0,  # TUNING (not in GDD) Gravewatch art pass size (the banner rises far above the head)
	"enemies/halberdier": 60.0,  # TUNING (not in GDD) Gravewatch art pass size
	"enemies/battle_sister": 52.0,  # TUNING (not in GDD) Gravewatch art pass size
	"enemies/sanctified_sentinel": 72.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"enemies/radiant_inquisitor": 68.0,  # TUNING (not in GDD) Gravewatch art pass size
	"enemies/high_confessor": 64.0,  # TUNING (not in GDD) Gravewatch art pass size
	"enemies/sun_paladin": 70.0,  # TUNING (not in GDD) Gravewatch art pass size
	"enemies/inquisitor": 64.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"enemies/cathedral_guardian": 140.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"bosses/alaric_windup": 177.0,  # TUNING (not in GDD) boss attack pose (hammer raised overhead; BossPoseData)
	"bosses/alaric_charge": 117.0,  # TUNING (not in GDD) boss attack pose (shoulder charge)
	"bosses/alaric_strike": 108.0,  # TUNING (not in GDD) boss attack pose (hammer slammed down)
	"bosses/vael_windup": 133.0,  # TUNING (not in GDD) boss attack pose (flaming sword raised)
	"bosses/vael_guard": 104.0,  # TUNING (not in GDD) boss attack pose (Shieldwall crouch)
	"bosses/vael_strike": 118.0,  # TUNING (not in GDD) boss attack pose (cleave follow-through)
	"bosses/seraphine_cast": 156.0,  # TUNING (not in GDD) boss attack pose (relic staff raised)
	"bosses/alaric": 120.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"bosses/vael": 120.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"bosses/seraphine": 130.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	# --- Acts II-III (Gravewatch art pass sizes) and their unit unlocks ---
	"corsair/deckhand": 40.0,  # TUNING (not in GDD) a DECKHAND, male; walk strip
	"corsair/musketeer": 42.0,  # TUNING (not in GDD) a MUSKETEER, male; walk strip
	"corsair/powder_runner": 40.0,  # TUNING (not in GDD) a POWDER RUNNER, male; walk strip
	"corsair/swashbuckler": 44.0,  # TUNING (not in GDD) a SWASHBUCKLER, female; walk strip; bust rig + idle strip
	"corsair/grappler": 42.0,  # TUNING (not in GDD) a GRAPPLER, male; walk strip
	"corsair/gunnery_mate": 42.0,  # TUNING (not in GDD) a GUNNERY MATE, female; walk strip; bust rig + idle strip
	"corsair/boatswain": 42.0,  # TUNING (not in GDD) a BOATSWAIN, male; walk strip
	"corsair/voodoo_navigator": 44.0,  # TUNING (not in GDD) a VOODOO NAVIGATOR, female; walk strip; bust rig + idle strip
	"corsair/boarding_bruiser": 56.0,  # TUNING (not in GDD) a BOARDING BRUISER, male; walk strip
	"corsair/hull_crab": 44.0,  # TUNING (not in GDD) a GIANT HULL CRAB, creature (a hover still: 2 empty rows above and below the art for the bob; hover strip)
	"corsair/sea_serpent": 56.0,  # TUNING (not in GDD) a SEA SERPENT, creature (a hover still: 2 empty rows above and below the art for the bob; hover strip)
	"corsair/bosun_gorran": 64.0,  # TUNING (not in GDD) BOSUN GORRAN, male; walk strip
	"corsair/old_hollow_eye": 76.0,  # TUNING (not in GDD) OLD HOLLOW-EYE, creature (a hover still: 2 empty rows above and below the art for the bob; hover strip)
	"corsair/ghost_bosun": 48.0,  # TUNING (not in GDD) THE GHOST BOSUN, male; walk strip
	"corsair/crow": 88.0,  # TUNING (not in GDD) CAPTAIN EZEKIEL CROW, male; walk strip
	"corsair/crow_strike": 86.0,  # TUNING (not in GDD) boss attack pose (strike: swinging his cutlass in a wide slash across his body; BossPoseData 3): body as tall as the still; the pose sets the height
	"corsair/marrec": 92.0,  # TUNING (not in GDD) ADMIRAL ISABEAU MARREC, female; walk strip; bust rig + idle strip
	"corsair/marrec_strike": 94.0,  # TUNING (not in GDD) boss attack pose (strike: bringing his sabre down in a hard overhead chop; BossPoseData 3): body as tall as the still; the pose sets the height
	"corsair/vandermere": 100.0,  # TUNING (not in GDD) CAPTAIN CORNELIUS VANDERMERE, male (a hover still: 2 empty rows above and below the art for the bob; hover strip)
	"corsair/vandermere_strike": 87.0,  # TUNING (not in GDD) boss attack pose (strike: a ghostly arm and spectral cutlass lunging forward out of the helm in a stab; BossPoseData 3): body as tall as the still; the pose sets the height
	"court/blood_thrall": 30.0,  # TUNING (not in GDD) fodder: a hunched, bitten servant in torn peasant clothes, body ~30
	"court/vampire_bat": 22.0,  # TUNING (not in GDD) fodder flier: body ~20 + two empty rows on top for the hover bob, the wings spread wide
	"court/blood_knight": 54.0,  # TUNING (not in GDD) soldier tier: body ~50, the crest above, the halberd held upright
	"court/werewolf": 52.0,  # TUNING (not in GDD) heavy tier, human hunter form: body ~48, the crossbow held forward
	"court/werewolf_beast": 84.0,  # TUNING (not in GDD) heavy tier, the transformed beast (Demon Brute 84): hunched, the ears and claws
	"court/vampire_noble": 56.0,  # TUNING (not in GDD) elite tier, female (figure redesign at the approved level; 56 as the succubus): body ~52, the high collar above; she glides, the bust and hip box sway in the glide strip
	"court/ghoul": 38.0,  # TUNING (not in GDD) pack fodder: a gaunt grey corpse-eater, hunched and walking, big head carried forward (raised 30 -> 38 so its face reads)
	"court/old_greymane": 96.0,  # TUNING (not in GDD) miniboss tier: a huge grey-maned wolf-man (the werewolf beast 84), the scarred mane above
	"court/crimson_witch": 52.0,  # TUNING (not in GDD) support tier, female (figure redesign): body ~44, the pointed hat above; bust rig, idle strip
	"court/bloated_thrall": 60.0,  # TUNING (not in GDD) heavy tier: a vast pale belly on short legs
	"court/bog_mother": 110.0,  # TUNING (not in GDD) miniboss tier (the Gatekeeper 108), female: a vast drowned witch, the root crown above; she glides (wades)
	"court/chiropteran": 50.0,  # TUNING (not in GDD) elite tier, male bat-man: body ~44, the wings spread wide and the ears above (it glides)
	"court/chiropteran_king": 96.0,  # TUNING (not in GDD) miniboss tier (the Fallen Seraph General 92): a giant bat-man, the bone crown and the wings above
	"bosses/vargr": 120.0,  # TUNING (not in GDD) boss tier: the black wolf king, red cloak and iron crown (Moloch 124)
	"bosses/vargr_strike": 100.0,  # TUNING (not in GDD) boss attack pose (strike: mid-lunge; BossPoseData 3): body as tall as the still; the pose sets the height
	"bosses/isolde": 104.0,  # TUNING (not in GDD) boss tier, female (figure redesign): body ~86, the tall hat with its crescent above (Lilith 112); her sisters wear it tinted
	"bosses/isolde_strike": 94.0,  # TUNING (not in GDD) boss attack pose (strike: thrusting one hand forward and casting a hex; BossPoseData 3): body as tall as the still; the pose sets the height
	"bosses/carmilla": 64.0,  # TUNING (not in GDD) boss tier, female (the figure style at its limit, the Countess's 56 and up): body ~58, the crown above; she glides, the bust and hip box sway in the glide strip
	"bosses/carmilla_strike": 57.0,  # TUNING (not in GDD) boss attack pose (strike: one clawed hand raked forward in a vicious swipe; BossPoseData 3): body as tall as the still; the pose sets the height
	"bosses/elder": 120.0,  # TUNING (not in GDD) boss tier, bigger: the first vampire, hunched, the great bat wings above
	"bosses/elder_vampire": 120.0,  # TUNING (not in GDD) boss tier, the Elder's first form: a tall regal vampire lord in a long black coat, no wings (the bat-winged "bosses/elder" is his second form)
	"summons/powder_wraith": 44.0,  # TUNING (not in GDD) a POWDER WRAITH, undead skeleton; walk strip
	"summons/blood_spawn": 40.0,  # TUNING (not in GDD) a light summon (Rogue 38): a gaunt crouching brawler
	"summons/fallen_seraph": 52.0,  # TUNING (not in GDD) ART_BIBLE manifest size (body ~46, the halo above)
	"summons/bone_golem": 80.0,  # TUNING (not in GDD) lead brief 72-80; one huge skull for a torso on stumpy legs (84 wide, wave 2 art review), drawn up to x1.25 by Ossuary Hunger
}

## Height (world px) used for a key missing from HEIGHTS.
const DEFAULT_HEIGHT: float = 44.0  # TUNING (not in GDD)

## Vertical offset of the sprite's centre, as a fraction of its height: the
## glyph origin is roughly the unit's body centre, so the sprite sits a little
## higher than its feet (negative = up).
const CENTER_OFFSET: float = -0.12  # TUNING (not in GDD)

## Multiplier applied to the sprite's colour during a hit flash (values above 1
## brighten it towards white; dark outlines stay dark).
const FLASH_MODULATE: Color = Color(2.6, 2.6, 2.6, 1.0)  # TUNING (not in GDD)

## Fraction of an icon box's size that a sprite fills when drawn as a HUD /
## card icon (SpriteBank.icon_cap).
const ICON_FILL: float = 0.9  # TUNING (not in GDD)

## Longest side (world px) of flat sprites drawn by SpriteBank.draw_flat():
## projectiles (art pointing right), orbs and the pickups (drawn centred,
## unrotated). Keys "projectiles/<id>" and "pickups/<id>", plus the flat
## markers, overlays and corpses of the placeholder art batch ("markers/",
## "overlays/", "decals/corpse*", "ui/rotate_phone"). Grid art is stored
## at exactly this longest side (or less) and drawn 1:1.
const FLAT_SIZES: Dictionary = {
	"ui/cell_hover": 48.0,  # TUNING (not in GDD) main screen cell overlays, at art size (tools/ot_ui_art.py)
	"ui/cell_select": 48.0,  # TUNING (not in GDD)
	"ui/cell_valid": 48.0,  # TUNING (not in GDD)
	"ui/cell_invalid": 48.0,  # TUNING (not in GDD)
	"ui/pip_star": 7.0,  # TUNING (not in GDD) main screen star pip, at its art size
	"projectiles/arrow": 22.0,  # TUNING (not in GDD) art pass: 20 before; the grid art with its outline is 22 px long
	"projectiles/enemy_arrow": 20.0,  # TUNING (not in GDD)
	"projectiles/mage_orb": 22.0,  # TUNING (not in GDD) art pass: 20 before; the grid art with its outline is 22 px long
	"projectiles/priest_bolt": 14.0,  # TUNING (not in GDD)
	"projectiles/shadow_bolt": 22.0,  # TUNING (not in GDD)
	"projectiles/frost_bolt": 22.0,  # TUNING (not in GDD)
	"projectiles/radiant_bolt": 20.0,  # TUNING (not in GDD)
	"projectiles/corpse_boulder": 16.0,  # TUNING (not in GDD) catapult skull boulder
	"projectiles/seraph_feather": 14.0,  # TUNING (not in GDD) one black feather blade of the Fallen Seraph's feather ring (SeraphGlyphs.draw_ring())
	"projectiles/mortar_shell": 12.0,  # TUNING (not in GDD) the Mortar Walker's lobbed shell, 12 x 12 (mortar "art")
	"corsair/grapple_hook": 16.0,  # TUNING (not in GDD) a GRAPPLING HOOK, an object
	"corsair/cursed_coin": 12.0,  # TUNING (not in GDD) Marrec's cursed coin, 12 x 12 (Pillow, the act's brass ramp)
}
## Longest side (px) for a flat sprite key missing from FLAT_SIZES.
const DEFAULT_FLAT_SIZE: float = 20.0  # TUNING (not in GDD)
## Fraction of an icon box that icon art (assets/sprites/icons/) fills.
const ICON_ART_FILL: float = 0.92  # TUNING (not in GDD)

## Icon art (assets/sprites/icons/) no taller than this (px) is grid pixel art
## (the art pass's 32x32 badge icons, which carry their own badge and border):
## SpriteBank draws it filling the whole icon box through the sharp-pixel shader,
## and Glyphs.draw_icon() skips its code-drawn backdrop. Taller icon art is a
## legacy placeholder, drawn smooth at ICON_ART_FILL inside the code backdrop.
const ICON_GRID_MAX_PX: int = 64  # TUNING (not in GDD) art pass: icons are 32x32 art px

## Drop-shadow ellipse under a sprite: width as a fraction of the sprite height.
const SHADOW_WIDTH: float = 0.55  # TUNING (not in GDD)
## Drop-shadow ellipse height as a fraction of its width.
const SHADOW_SQUASH: float = 0.35  # TUNING (not in GDD)
## Drop-shadow opacity (0-1).
const SHADOW_ALPHA: float = 0.35  # TUNING (not in GDD)
## Size (texels) of the shared white disc texture (SpriteBank.disc()) that drop
## shadows and volley glows are drawn with: one textured rect each, which the 2D
## renderer batches, where a draw_circle is a 64-point polygon whose GPU buffers
## Godot rebuilds on every redraw (GDD §15.0 "Disc texture for shadows and glows").
const DISC_PX: int = 64  # TUNING (not in GDD) mobile
