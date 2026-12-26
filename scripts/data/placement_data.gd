## PlacementData: what makes a cell a choice (docs/ROADMAP.md phase 6; DECISIONS
## PM1-PM7): the marked ground of each stage and the classes that care who
## stands beside them. Data only: Placement (scripts/run/placement.gd) is the
## one reader; Policy scores cells for the bot with it.
class_name PlacementData
extends RefCounted

## Mark id -> row. Every stage has one cell of each, the same cells on both
## grids, so a foe standing on its own one gains the same. Keys (name, sprite,
## desc, tint and rows required):
##   name    — shown name.
##   sprite  — ground art key (assets/sprites/<sprite>.png, SpriteData.FLAT_SIZES).
##   desc    — one-line effect text.
##   tint    — colour of the marked cell (Color).
##   rows    — grid rows it may appear in (0 = front .. BoardData.ROWS-1).
##   attacks — only units with one of these "attack" styles gain from it
##             ("melee" | "shot" | "blast"); absent = every unit.
##   stats   — {key: value}: LoadoutModifiers.STAT_AURAS keys, a fraction each
##             (-0.9..1; "haste" is taken off the attack interval).
##   reach   — reach added (tiles, 0-4).
##   raise   — the first time it falls it stands again at this fraction of its max HP (0-1).
const MARKS: Dictionary = {
	"consecrated": {"name": "Consecrated Ground", "sprite": "marks/consecrated", "desc": "Whoever starts here: +30% damage, -25% HP",
		"tint": Color(1.0, 0.95, 0.7), "rows": [0, 1], "stats": {"damage": 0.3, "hp": -0.25}},  # TUNING (not in GDD)
	"tomb": {"name": "High Tomb", "sprite": "marks/tomb", "desc": "A shooter or caster starting here: +1.5 range, +15% damage",
		"tint": Color(0.6, 0.65, 1.0), "rows": [1, 2], "attacks": ["shot", "blast"], "stats": {"damage": 0.15}, "reach": 1.5},  # TUNING (not in GDD)
	"grave": {"name": "Open Grave", "sprite": "marks/grave", "desc": "Whoever starts here rises once at 35% HP when it falls",
		"tint": Color(0.3, 0.9, 0.65), "rows": [0, 1], "raise": 0.35},  # TUNING (not in GDD)
}

## Enemy ranks that gain nothing from a mark (a boss that rises again would be a second boss).
const NO_MARK_RANKS: Array[String] = ["miniboss", "boss"]  # TUNING (not in GDD)

## Every foe's HP and damage multiplier: a placed army is stronger than an unplaced one, so the foes answer
## it and runs stay as long as before placement (docs/BALANCE.md "Placement"). Range 1-1.5.
const FOE_MULT: float = 1.1  # TUNING (not in GDD)

## The four cells beside a cell (col, row offsets): left, right, in front, behind.
const BESIDE: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]  # TUNING (not in GDD)

## Class id (UnitData.UNITS) -> how it takes its neighbours; an evolved unit
## keeps its class's row, a class without a row does not care. Keys (desc
## required, then "self" and / or "give"):
##   desc  — one-line text of the unit card.
##   alone — true: "self" counts once, and only with nobody beside it.
##   who   — whom "self" counts, {UnitData row key ("role"): value}; absent = anyone.
##   max   — most neighbours "self" counts (1-4; not with "alone").
##   self  — {key: value} it gains per counted neighbour (LoadoutModifiers.STAT_AURAS keys, fractions -0.9..1).
##   give  — {key: value} every unit beside it gets: the same keys, plus "ward"
##           (a barrier at the start, fraction of its max HP, 0-1).
const NEIGHBOURS: Dictionary = {
	"warrior": {"desc": "Beside a frontline unit: +5% armour each, up to 2",
		"who": {"role": "frontline"}, "max": 2, "self": {"armour": 0.05}},  # TUNING (not in GDD)
	"archer": {"desc": "Beside a ranged unit: attacks 7% faster each, up to 2",
		"who": {"role": "ranged"}, "max": 2, "self": {"haste": 0.07}},  # TUNING (not in GDD)
	"mage": {"desc": "Beside a caster: Rites fill 15% faster each, up to 2",
		"who": {"role": "caster"}, "max": 2, "self": {"rite": 0.15}},  # TUNING (not in GDD)
	"bone_hound": {"desc": "Beside a skirmisher: +10% damage each, up to 2",
		"who": {"role": "skirmisher"}, "max": 2, "self": {"damage": 0.1}},  # TUNING (not in GDD)
	"mender": {"desc": "Units beside it have +8% HP",
		"give": {"hp": 0.08}},  # TUNING (not in GDD)
	"warder": {"desc": "Units beside it start with a barrier of 8% HP",
		"give": {"ward": 0.08}},  # TUNING (not in GDD)
	"rogue": {"desc": "With nobody beside it: +20% damage",
		"alone": true, "self": {"damage": 0.2}},  # TUNING (not in GDD)
	"gargoyle": {"desc": "With nobody beside it: +20% HP",
		"alone": true, "self": {"hp": 0.2}},  # TUNING (not in GDD)
	"corpse_catapult": {"desc": "With nobody beside it: +20% damage",
		"alone": true, "self": {"damage": 0.2}},  # TUNING (not in GDD)
	"banshee": {"desc": "With nobody beside it: Rites fill 25% faster",
		"alone": true, "self": {"rite": 0.25}},  # TUNING (not in GDD)
	"abomination": {"desc": "Its stench: +8% HP for each unit beside it, up to 3, and they deal 10% less damage",
		"max": 3, "self": {"hp": 0.08}, "give": {"damage": -0.1}},  # TUNING (not in GDD)
	"frost_wraith": {"desc": "Its cold: Rites fill 12% faster for each unit beside it, up to 3, and they attack 8% slower",
		"max": 3, "self": {"rite": 0.12}, "give": {"haste": -0.08}},  # TUNING (not in GDD)
}
