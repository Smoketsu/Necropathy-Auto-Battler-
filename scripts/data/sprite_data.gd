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
	# Part I systems: evolved units (EvolutionData) and Commanders (CommanderData), copied from Necropathy.
	"summons/death_knight": 52.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/gravebow": 54.0,  # TUNING (not in GDD) Necropathy art pass size
	"summons/lich": 52.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/bone_colossus": 100.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/shadow_reaper": 48.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/cathedral_horror": 64.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/winter_revenant": 56.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/hellhound": 40.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/keening_lady": 56.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/ossuary_engine": 72.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/bishop": 64.0,  # TUNING (not in GDD) Necropathy art pass size (the halo above the mitre)
	"player/necromancer": 56.0,  # TUNING (not in GDD) ART_BIBLE manifest size (the Gravecaller)
	"player/bone_oracle": 54.0,  # TUNING (not in GDD) Necropathy art pass size
	"player/fallen_confessor": 48.0,  # TUNING (not in GDD) Necropathy art pass size
	"player/carrion_lord": 52.0,  # TUNING (not in GDD) Necropathy art pass size
	"player/plague_scholar": 48.0,  # TUNING (not in GDD) Necropathy art pass size
	"player/barrow_warden": 59.0,  # TUNING (not in GDD) Necropathy art pass size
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
	"projectiles/arrow": 22.0,  # TUNING (not in GDD) art pass: 20 before; the grid art with its outline is 22 px long
	"projectiles/enemy_arrow": 20.0,  # TUNING (not in GDD)
	"projectiles/mage_orb": 22.0,  # TUNING (not in GDD) art pass: 20 before; the grid art with its outline is 22 px long
	"projectiles/priest_bolt": 14.0,  # TUNING (not in GDD)
	"projectiles/shadow_bolt": 22.0,  # TUNING (not in GDD)
	"projectiles/frost_bolt": 22.0,  # TUNING (not in GDD)
	"projectiles/radiant_bolt": 20.0,  # TUNING (not in GDD)
	"projectiles/corpse_boulder": 16.0,  # TUNING (not in GDD) catapult skull boulder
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
