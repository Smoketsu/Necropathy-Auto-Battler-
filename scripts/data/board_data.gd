## BoardData: the placement grids, the arena they sit in, and the fixed test
## boards the M1 prototype fights with (GDD §2.1, §5, §13.3 "Grid size").
## The grid is for placement only (DECISIONS D2): units start on cell centres,
## then fight in continuous space. Logic (cell -> arena px) lives in
## BattleSim.cell_pos(); this file holds data only.
##
## Coordinates: arena px (the battle view draws them zoomed by
## BattleVfxData.WORLD_ZOOM around ARENA_CENTRE). The undead grid is on the left facing right (+x), the enemy grid
## mirrored on the right. A cell is Vector2i(col, row): col 0..COLS-1 runs top
## to bottom, row 0..ROWS-1 runs from the front (row 0 = the GDD's "row 1",
## nearest the enemy) to the back.
class_name BoardData
extends RefCounted

## Columns per grid (cells side by side along the front). Range 3-9.
const COLS: int = 7  # GDD §2.1 (7 x 4; DECISIONS D1)
## Rows per grid (depth, front to back). Range 2-6.
const ROWS: int = 4  # GDD §2.1 (7 x 4; DECISIONS D1)
## Size of one placement cell (px, square). Must hold a 44 px sprite. Range 40-72.
const CELL_PX: float = 48.0  # TUNING (not in GDD)
## Necropathy's range unit: px per "tile" of unit range (UnitData "range"). Range fixed.
const TILE_PX: float = 32.0  # GDD §3.4 "Range converts at Necropathy's 32 px per tile"

## Arena centre (px): the middle of no-man's land between the two front rows.
const ARENA_CENTRE: Vector2 = Vector2(640.0, 400.0)  # TUNING (not in GDD)
## Gap between the two grids' front edges (px). Range 64-320.
const NO_MANS_LAND_PX: float = 160.0  # TUNING (not in GDD)
## Playable rectangle (px): units are clamped inside it every tick. Sized to
## what the battle view shows at BattleVfxData.WORLD_ZOOM under the top bar.
const ARENA_RECT: Rect2 = Rect2(220.0, 196.0, 840.0, 410.0)  # TUNING (not in GDD)

## Fixed test boards for the M1 prototype and the autotest (--board=<name>):
## name -> Array of board entries, each a Dictionary:
##   kind — UnitData.UNITS id (String).
##   cell — Vector2i(col 0..COLS-1, row 0..ROWS-1; row 0 = front).
##   mult — optional stat multiplier for HP and damage (float, default 1.0;
##          later milestones put stars x levels x Soul Ash here).
##   stars — optional board stars 1..3 (int, default 1; GDD §3.3). Only Bonds
##          read it (both classes at SynergyData.BOND_STARS); the run layer's
##          merge fills it, and folds the stars' stat bonus into `mult` itself.
const TEST_BOARDS: Dictionary = {
	# A fresh run's Army Cap: three tier-1 units (waves 1-3 must be winnable; DECISIONS C10).
	"starter": [
		{"kind": "warrior", "cell": Vector2i(3, 0)},
		{"kind": "warrior", "cell": Vector2i(4, 0)},
		{"kind": "archer", "cell": Vector2i(3, 3)},
	],  # TUNING (not in GDD)
	# The twelve base classes, one each, at one star (kinships only).
	"menagerie": [
		{"kind": "bone_hound", "cell": Vector2i(1, 0)},
		{"kind": "warrior", "cell": Vector2i(2, 0)},
		{"kind": "abomination", "cell": Vector2i(3, 0)},
		{"kind": "gargoyle", "cell": Vector2i(4, 0)},
		{"kind": "rogue", "cell": Vector2i(5, 0)},
		{"kind": "warder", "cell": Vector2i(3, 1)},
		{"kind": "mage", "cell": Vector2i(2, 2)},
		{"kind": "banshee", "cell": Vector2i(3, 2)},
		{"kind": "frost_wraith", "cell": Vector2i(4, 2)},
		{"kind": "archer", "cell": Vector2i(1, 3)},
		{"kind": "corpse_catapult", "cell": Vector2i(3, 3)},
		{"kind": "mender", "cell": Vector2i(5, 3)},
	],  # TUNING (not in GDD)
	# Top kinship tiers (DECISIONS KV1-KV7; demo "vows"): three Spirit classes, the Mage first so the demo evolves it
	# (counts 2: Spirit 4), and two Turncoats.
	"vows": [
		{"kind": "mage", "cell": Vector2i(2, 3)},
		{"kind": "banshee", "cell": Vector2i(3, 3)},
		{"kind": "frost_wraith", "cell": Vector2i(4, 3)},
		{"kind": "warrior", "cell": Vector2i(2, 0)},
		{"kind": "abomination", "cell": Vector2i(3, 0)},
		{"kind": "powder_wraith", "cell": Vector2i(1, 0)},
		{"kind": "blood_spawn", "cell": Vector2i(4, 0)},
	],  # TUNING (not in GDD)
	# The four act-unlocked classes (Powder Wraith, Blood Spawn, Bone Golem, Fallen Seraph) beside a core.
	"unlocks": [
		{"kind": "bone_golem", "cell": Vector2i(3, 0)},
		{"kind": "warrior", "cell": Vector2i(2, 0)},
		{"kind": "blood_spawn", "cell": Vector2i(4, 0)},
		{"kind": "powder_wraith", "cell": Vector2i(1, 1)},
		{"kind": "powder_wraith", "cell": Vector2i(5, 1)},
		{"kind": "fallen_seraph", "cell": Vector2i(3, 2)},
		{"kind": "mender", "cell": Vector2i(2, 3)},
		{"kind": "archer", "cell": Vector2i(4, 3)},
	],  # TUNING (not in GDD)
	# The same twelve at two stars (x1.8, GDD §3.3): 13 of the 14 Bonds on (no Golem yet).
	"bonds": [
		{"kind": "bone_hound", "cell": Vector2i(1, 0), "stars": 2, "mult": 1.8},
		{"kind": "warrior", "cell": Vector2i(2, 0), "stars": 2, "mult": 1.8},
		{"kind": "abomination", "cell": Vector2i(3, 0), "stars": 2, "mult": 1.8},
		{"kind": "gargoyle", "cell": Vector2i(4, 0), "stars": 2, "mult": 1.8},
		{"kind": "rogue", "cell": Vector2i(5, 0), "stars": 2, "mult": 1.8},
		{"kind": "warder", "cell": Vector2i(3, 1), "stars": 2, "mult": 1.8},
		{"kind": "mage", "cell": Vector2i(2, 2), "stars": 2, "mult": 1.8},
		{"kind": "banshee", "cell": Vector2i(3, 2), "stars": 2, "mult": 1.8},
		{"kind": "frost_wraith", "cell": Vector2i(4, 2), "stars": 2, "mult": 1.8},
		{"kind": "archer", "cell": Vector2i(1, 3), "stars": 2, "mult": 1.8},
		{"kind": "corpse_catapult", "cell": Vector2i(3, 3), "stars": 2, "mult": 1.8},
		{"kind": "mender", "cell": Vector2i(5, 3), "stars": 2, "mult": 1.8},
	],  # TUNING (not in GDD)
	# The bonds board with the Acts IV-V classes swapped in (a Bound Oni for the
	# Warrior, a Fallen Hero for the Gargoyle): their Rites in a real fight.
	"acts45": [
		{"kind": "bone_hound", "cell": Vector2i(1, 0), "stars": 2, "mult": 1.8},
		{"kind": "bound_oni", "cell": Vector2i(2, 0), "stars": 2, "mult": 1.8},
		{"kind": "abomination", "cell": Vector2i(3, 0), "stars": 2, "mult": 1.8},
		{"kind": "fallen_hero", "cell": Vector2i(4, 0), "stars": 2, "mult": 1.8},
		{"kind": "rogue", "cell": Vector2i(5, 0), "stars": 2, "mult": 1.8},
		{"kind": "warder", "cell": Vector2i(3, 1), "stars": 2, "mult": 1.8},
		{"kind": "mage", "cell": Vector2i(2, 2), "stars": 2, "mult": 1.8},
		{"kind": "banshee", "cell": Vector2i(3, 2), "stars": 2, "mult": 1.8},
		{"kind": "frost_wraith", "cell": Vector2i(4, 2), "stars": 2, "mult": 1.8},
		{"kind": "archer", "cell": Vector2i(1, 3), "stars": 2, "mult": 1.8},
		{"kind": "corpse_catapult", "cell": Vector2i(3, 3), "stars": 2, "mult": 1.8},
		{"kind": "mender", "cell": Vector2i(5, 3), "stars": 2, "mult": 1.8},
	],  # TUNING (not in GDD)
	# Acts VI-VII's classes (Draugr Thane, Ushabti Sentinel) on the front with the Part I act classes.
	"acts67": [
		{"kind": "draugr_thane", "cell": Vector2i(1, 0), "stars": 2, "mult": 1.8},
		{"kind": "ushabti_sentinel", "cell": Vector2i(2, 0), "stars": 2, "mult": 1.8},
		{"kind": "bone_golem", "cell": Vector2i(3, 0), "stars": 2, "mult": 1.8},
		{"kind": "ushabti_sentinel", "cell": Vector2i(4, 0), "stars": 2, "mult": 1.8},
		{"kind": "draugr_thane", "cell": Vector2i(5, 0), "stars": 2, "mult": 1.8},
		{"kind": "blood_spawn", "cell": Vector2i(2, 1), "stars": 2, "mult": 1.8},
		{"kind": "powder_wraith", "cell": Vector2i(4, 1), "stars": 2, "mult": 1.8},
		{"kind": "warder", "cell": Vector2i(3, 1), "stars": 2, "mult": 1.8},
		{"kind": "fallen_seraph", "cell": Vector2i(3, 2), "stars": 2, "mult": 1.8},
		{"kind": "mage", "cell": Vector2i(2, 2), "stars": 2, "mult": 1.8},
		{"kind": "archer", "cell": Vector2i(4, 2), "stars": 2, "mult": 1.8},
		{"kind": "mender", "cell": Vector2i(3, 3), "stars": 2, "mult": 1.8},
	],  # TUNING (not in GDD)
	# Acts XI-XII's classes (Spawn of the Deep, Grave Drone, Iron Revenant), each also
	# evolved (Leviathan, Wraith Drone, Deus Revenant): their Rites in a real fight.
	"acts1112": [
		{"kind": "warrior", "cell": Vector2i(1, 0), "stars": 2, "mult": 1.8},
		{"kind": "spawn_of_the_deep", "cell": Vector2i(2, 0), "stars": 2, "mult": 1.8},
		{"kind": "spawn_of_the_deep", "cell": Vector2i(3, 0), "stars": 3, "mult": 3.2, "evo": "leviathan"},
		{"kind": "abomination", "cell": Vector2i(4, 0), "stars": 2, "mult": 1.8},
		{"kind": "warrior", "cell": Vector2i(5, 0), "stars": 2, "mult": 1.8},
		{"kind": "warder", "cell": Vector2i(3, 1), "stars": 2, "mult": 1.8},
		{"kind": "grave_drone", "cell": Vector2i(2, 2), "stars": 2, "mult": 1.8},
		{"kind": "grave_drone", "cell": Vector2i(4, 2), "stars": 3, "mult": 3.2, "evo": "wraith_drone"},
		{"kind": "mage", "cell": Vector2i(3, 2), "stars": 2, "mult": 1.8},
		{"kind": "iron_revenant", "cell": Vector2i(1, 3), "stars": 2, "mult": 1.8},
		{"kind": "mender", "cell": Vector2i(3, 3), "stars": 2, "mult": 1.8},
		{"kind": "iron_revenant", "cell": Vector2i(5, 3), "stars": 3, "mult": 3.2, "evo": "deus_revenant"},
	],  # TUNING (not in GDD)
	# The acts45 board with the Acts VIII-IX classes in (Myrmidon Shades for the Hound
	# and Rogue, an Archfiend for the Abomination, a Succubus for the Archer) and the
	# Acts IV-V classes evolved (Black Paragon, Oni Lord): their Rites in a real fight.
	"acts89": [
		{"kind": "myrmidon_shade", "cell": Vector2i(1, 0), "stars": 2, "mult": 1.8},
		{"kind": "bound_oni", "cell": Vector2i(2, 0), "stars": 3, "mult": 3.2, "evo": "oni_lord"},
		{"kind": "archfiend", "cell": Vector2i(3, 0), "stars": 2, "mult": 1.8},
		{"kind": "fallen_hero", "cell": Vector2i(4, 0), "stars": 3, "mult": 3.2, "evo": "black_paragon"},
		{"kind": "myrmidon_shade", "cell": Vector2i(5, 0), "stars": 3, "mult": 3.2, "evo": "legion_of_tartarus"},
		{"kind": "warder", "cell": Vector2i(3, 1), "stars": 2, "mult": 1.8},
		{"kind": "mage", "cell": Vector2i(2, 2), "stars": 2, "mult": 1.8},
		{"kind": "banshee", "cell": Vector2i(3, 2), "stars": 2, "mult": 1.8},
		{"kind": "frost_wraith", "cell": Vector2i(4, 2), "stars": 2, "mult": 1.8},
		{"kind": "succubus", "cell": Vector2i(1, 3), "stars": 3, "mult": 3.2, "evo": "lilim_matriarch"},
		{"kind": "succubus", "cell": Vector2i(3, 3), "stars": 2, "mult": 1.8},
		{"kind": "archfiend", "cell": Vector2i(5, 3), "stars": 3, "mult": 3.2, "evo": "prince_of_hell"},
	],  # TUNING (not in GDD)
	# The bonds board with Act X's class swapped in: a Bound Ophan for the Rogue
	# and a Throne of Bones (its 3-star evolution) for the Bone Hound.
	"act10": [
		{"kind": "bound_ophan", "cell": Vector2i(1, 0), "stars": 3, "evo": "throne_of_bones", "mult": 1.8},
		{"kind": "warrior", "cell": Vector2i(2, 0), "stars": 2, "mult": 1.8},
		{"kind": "abomination", "cell": Vector2i(3, 0), "stars": 2, "mult": 1.8},
		{"kind": "gargoyle", "cell": Vector2i(4, 0), "stars": 2, "mult": 1.8},
		{"kind": "bound_ophan", "cell": Vector2i(5, 0), "stars": 2, "mult": 1.8},
		{"kind": "warder", "cell": Vector2i(3, 1), "stars": 2, "mult": 1.8},
		{"kind": "mage", "cell": Vector2i(2, 2), "stars": 2, "mult": 1.8},
		{"kind": "banshee", "cell": Vector2i(3, 2), "stars": 2, "mult": 1.8},
		{"kind": "frost_wraith", "cell": Vector2i(4, 2), "stars": 2, "mult": 1.8},
		{"kind": "archer", "cell": Vector2i(1, 3), "stars": 2, "mult": 1.8},
		{"kind": "corpse_catapult", "cell": Vector2i(3, 3), "stars": 2, "mult": 1.8},
		{"kind": "mender", "cell": Vector2i(5, 3), "stars": 2, "mult": 1.8},
	],  # TUNING (not in GDD)
	# The acts89 board with the Acts XIII-XIV classes in (Bonehorns for the
	# Myrmidon Shades, Ghost Saucers for the Succubi) and both evolved once
	# (Fossil Tyrant, Black Mothership): their Rites in a real fight.
	"acts1314": [
		{"kind": "bonehorn", "cell": Vector2i(1, 0), "stars": 2, "mult": 1.8},
		{"kind": "bound_oni", "cell": Vector2i(2, 0), "stars": 3, "mult": 3.2, "evo": "oni_lord"},
		{"kind": "archfiend", "cell": Vector2i(3, 0), "stars": 2, "mult": 1.8},
		{"kind": "fallen_hero", "cell": Vector2i(4, 0), "stars": 3, "mult": 3.2, "evo": "black_paragon"},
		{"kind": "bonehorn", "cell": Vector2i(5, 0), "stars": 3, "mult": 3.2, "evo": "fossil_tyrant"},
		{"kind": "warder", "cell": Vector2i(3, 1), "stars": 2, "mult": 1.8},
		{"kind": "mage", "cell": Vector2i(2, 2), "stars": 2, "mult": 1.8},
		{"kind": "banshee", "cell": Vector2i(3, 2), "stars": 2, "mult": 1.8},
		{"kind": "frost_wraith", "cell": Vector2i(4, 2), "stars": 2, "mult": 1.8},
		{"kind": "ghost_saucer", "cell": Vector2i(1, 3), "stars": 3, "mult": 3.2, "evo": "black_mothership"},
		{"kind": "ghost_saucer", "cell": Vector2i(3, 3), "stars": 2, "mult": 1.8},
		{"kind": "archfiend", "cell": Vector2i(5, 3), "stars": 3, "mult": 3.2, "evo": "prince_of_hell"},
	],  # TUNING (not in GDD)
	# The bonds board with Act XV's class swapped in: a World-Root Warden (the Ossuary
	# Oak's 3-star evolution) for the Abomination and an Ossuary Oak for the Gargoyle.
	"act15": [
		{"kind": "ossuary_oak", "cell": Vector2i(3, 0), "stars": 3, "evo": "world_root_warden", "mult": 1.8},
		{"kind": "warrior", "cell": Vector2i(2, 0), "stars": 2, "mult": 1.8},
		{"kind": "bound_ophan", "cell": Vector2i(1, 0), "stars": 2, "mult": 1.8},
		{"kind": "ossuary_oak", "cell": Vector2i(4, 0), "stars": 2, "mult": 1.8},
		{"kind": "warrior", "cell": Vector2i(5, 0), "stars": 2, "mult": 1.8},
		{"kind": "warder", "cell": Vector2i(3, 1), "stars": 2, "mult": 1.8},
		{"kind": "mage", "cell": Vector2i(2, 2), "stars": 2, "mult": 1.8},
		{"kind": "banshee", "cell": Vector2i(3, 2), "stars": 2, "mult": 1.8},
		{"kind": "frost_wraith", "cell": Vector2i(4, 2), "stars": 2, "mult": 1.8},
		{"kind": "archer", "cell": Vector2i(1, 3), "stars": 2, "mult": 1.8},
		{"kind": "corpse_catapult", "cell": Vector2i(3, 3), "stars": 2, "mult": 1.8},
		{"kind": "mender", "cell": Vector2i(5, 3), "stars": 2, "mult": 1.8},
	],  # TUNING (not in GDD)
	# Five base classes, eight units: a three-Warrior front, casters behind.
	# The later-class Bonds (DECISIONS B1-B6), three boards so the autotest's synergy
	# line shows all eleven and the on / off lift can be measured (--bonds-off=).
	# later_a: Pinned Down, Anchor and Stone, Broken Guard, Carrion Swarm (+ Killing Field, Flesh Rampart).
	"later_a": [
		{"kind": "spawn_of_the_deep", "cell": Vector2i(1, 0), "stars": 2, "mult": 1.8},
		{"kind": "warrior", "cell": Vector2i(2, 0), "stars": 2, "mult": 1.8},
		{"kind": "bound_oni", "cell": Vector2i(3, 0), "stars": 2, "mult": 1.8},
		{"kind": "warrior", "cell": Vector2i(4, 0), "stars": 2, "mult": 1.8},
		{"kind": "abomination", "cell": Vector2i(5, 0), "stars": 2, "mult": 1.8},
		{"kind": "warder", "cell": Vector2i(3, 1), "stars": 2, "mult": 1.8},
		{"kind": "grave_drone", "cell": Vector2i(2, 2), "stars": 2, "mult": 1.8},
		{"kind": "archer", "cell": Vector2i(3, 2), "stars": 2, "mult": 1.8},
		{"kind": "grave_drone", "cell": Vector2i(4, 2), "stars": 2, "mult": 1.8},
		{"kind": "iron_revenant", "cell": Vector2i(1, 3), "stars": 2, "mult": 1.8},
		{"kind": "corpse_catapult", "cell": Vector2i(3, 3), "stars": 2, "mult": 1.8},
		{"kind": "mender", "cell": Vector2i(5, 3), "stars": 2, "mult": 1.8},
	],  # TUNING (not in GDD)
	# later_b: Searchlight, Fallen Choir, Black Ice, Blood in the Water, Aegis of Tartarus, the Rain of Ruin.
	"later_b": [
		{"kind": "myrmidon_shade", "cell": Vector2i(1, 0), "stars": 2, "mult": 1.8},
		{"kind": "gargoyle", "cell": Vector2i(2, 0), "stars": 2, "mult": 1.8},
		{"kind": "blood_spawn", "cell": Vector2i(3, 0), "stars": 2, "mult": 1.8},
		{"kind": "rogue", "cell": Vector2i(4, 0), "stars": 2, "mult": 1.8},
		{"kind": "myrmidon_shade", "cell": Vector2i(5, 0), "stars": 2, "mult": 1.8},
		{"kind": "warder", "cell": Vector2i(3, 1), "stars": 2, "mult": 1.8},
		{"kind": "frost_wraith", "cell": Vector2i(2, 2), "stars": 2, "mult": 1.8},
		{"kind": "banshee", "cell": Vector2i(3, 2), "stars": 2, "mult": 1.8},
		{"kind": "powder_wraith", "cell": Vector2i(4, 2), "stars": 2, "mult": 1.8},
		{"kind": "ghost_saucer", "cell": Vector2i(1, 3), "stars": 2, "mult": 1.8},
		{"kind": "fallen_seraph", "cell": Vector2i(3, 3), "stars": 2, "mult": 1.8},
		{"kind": "grave_drone", "cell": Vector2i(5, 3), "stars": 2, "mult": 1.8},
	],  # TUNING (not in GDD)
	# later_c: the Unhallowed Legion, Winter's Edge (Cold Blood and Shatterfall with a Draugr
	# Thane and no Frost Wraith), the Rain of Ruin.
	"later_c": [
		{"kind": "spawn_of_the_deep", "cell": Vector2i(1, 0), "stars": 2, "mult": 1.8},
		{"kind": "archfiend", "cell": Vector2i(2, 0), "stars": 2, "mult": 1.8},
		{"kind": "draugr_thane", "cell": Vector2i(3, 0), "stars": 2, "mult": 1.8},
		{"kind": "bound_oni", "cell": Vector2i(4, 0), "stars": 2, "mult": 1.8},
		{"kind": "myrmidon_shade", "cell": Vector2i(5, 0), "stars": 2, "mult": 1.8},
		{"kind": "rogue", "cell": Vector2i(3, 1), "stars": 2, "mult": 1.8},
		{"kind": "succubus", "cell": Vector2i(2, 2), "stars": 2, "mult": 1.8},
		{"kind": "mender", "cell": Vector2i(3, 2), "stars": 2, "mult": 1.8},
		{"kind": "corpse_catapult", "cell": Vector2i(4, 2), "stars": 2, "mult": 1.8},
		{"kind": "iron_revenant", "cell": Vector2i(1, 3), "stars": 2, "mult": 1.8},
		{"kind": "ghost_saucer", "cell": Vector2i(3, 3), "stars": 2, "mult": 1.8},
		{"kind": "warder", "cell": Vector2i(5, 3), "stars": 2, "mult": 1.8},
	],  # TUNING (not in GDD)
	"default": [
		{"kind": "warrior", "cell": Vector2i(2, 0)},
		{"kind": "warrior", "cell": Vector2i(3, 0)},
		{"kind": "warrior", "cell": Vector2i(4, 0)},
		{"kind": "warder", "cell": Vector2i(3, 1)},
		{"kind": "mage", "cell": Vector2i(3, 2)},
		{"kind": "archer", "cell": Vector2i(1, 3)},
		{"kind": "archer", "cell": Vector2i(5, 3)},
		{"kind": "mender", "cell": Vector2i(3, 3)},
	],  # TUNING (not in GDD)
	# A small, weak board that should start losing within a few waves.
	"weak": [
		{"kind": "warrior", "cell": Vector2i(3, 0)},
		{"kind": "archer", "cell": Vector2i(3, 3)},
		{"kind": "mender", "cell": Vector2i(4, 3)},
	],  # TUNING (not in GDD)
	# A full twelve-unit board (Necromancer Level 10's Army Cap).
	"full": [
		{"kind": "warrior", "cell": Vector2i(1, 0)},
		{"kind": "warrior", "cell": Vector2i(2, 0)},
		{"kind": "warrior", "cell": Vector2i(3, 0)},
		{"kind": "warrior", "cell": Vector2i(4, 0)},
		{"kind": "warrior", "cell": Vector2i(5, 0)},
		{"kind": "warder", "cell": Vector2i(2, 1)},
		{"kind": "warder", "cell": Vector2i(4, 1)},
		{"kind": "mage", "cell": Vector2i(1, 2)},
		{"kind": "mage", "cell": Vector2i(5, 2)},
		{"kind": "archer", "cell": Vector2i(2, 3)},
		{"kind": "archer", "cell": Vector2i(4, 3)},
		{"kind": "mender", "cell": Vector2i(3, 3)},
	],  # TUNING (not in GDD)
}
