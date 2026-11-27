## CommanderData: the Commanders (GDD §8.1), Necropathy's playable
## necromancers. One is picked per descent (MetaState.commander, between
## descents, like difficulty); he stands behind the back row and never fights,
## and brings ONE aura from his Necropathy perk. Every aura key has one reader
## (LoadoutModifiers for the run layer, Auras for the sim). The other 48
## Commanders are rows here with an existing aura key, or a new key and its
## one reader. Data only, no logic.
class_name CommanderData
extends RefCounted

## Commander id -> row. Keys:
##   name   — shown name.
##   sprite — SpriteData key of his art (assets/sprites/<key>.png + _walk strip).
##   perk   — his Necropathy perk's name (shown with the aura).
##   desc   — one-line aura text.
##   aura   — {key: value}, exactly one key:
##            "bone"        +fraction of Bone per win (0-1)                  -> LoadoutModifiers.bone_mult()
##            "reassemble"  extra Bone-kinship reassemblies per unit (0-3)   -> Auras.setup()
##            "clergy_ward" Clergy heals also ward for this fraction (0-2)   -> Auras.on_heal()
##            "kill_dmg"    +damage fraction per enemy death this wave (0-0.1) -> Auras.dmg_mult()
##            "contagion"   harmful statuses spread to one foe within this many tiles (0-6) -> Auras.on_status()
##            "front_hp"    +HP fraction for front-row units (0-1)            -> LoadoutModifiers.hp_mult()
##   unlock — Unlocks.met() condition: {} = open from the start, {"wave": N},
##            {"boss": EnemyData kind}, {"ash": Soul Ash price} (bought once).
const COMMANDERS: Dictionary = {
	"gravecaller": {"name": "The Gravecaller", "sprite": "player/necromancer", "perk": "Balanced",
		"desc": "+10% Bone per win", "aura": {"bone": 0.1}, "unlock": {}},  # GDD §8.1
	"bone_oracle": {"name": "The Bone Oracle", "sprite": "player/bone_oracle", "perk": "Ossuary Ward",
		"desc": "Bone kinship reassembles one extra time", "aura": {"reassemble": 1}, "unlock": {"wave": 30}},  # GDD §8.1
	"fallen_confessor": {"name": "The Fallen Confessor", "sprite": "player/fallen_confessor", "perk": "Stolen Grace",
		"desc": "Clergy heals also ward", "aura": {"clergy_ward": 0.5}, "unlock": {"boss": "seraphine"}},  # GDD §8.1; 50% TUNING
	"carrion_lord": {"name": "The Carrion Lord", "sprite": "player/carrion_lord", "perk": "Grave Harvest",
		"desc": "Each enemy death: +1% damage this wave", "aura": {"kill_dmg": 0.01}, "unlock": {"wave": 60}},  # GDD §8.1
	"plague_scholar": {"name": "The Plague Scholar", "sprite": "player/plague_scholar", "perk": "Contagion",
		"desc": "Status effects spread to one nearby foe", "aura": {"contagion": 3.0}, "unlock": {"ash": 60}},  # GDD §8.1; radius and price TUNING
	"barrow_warden": {"name": "The Barrow Warden", "sprite": "player/barrow_warden", "perk": "Stonebone",
		"desc": "Front row +20% HP", "aura": {"front_hp": 0.2}, "unlock": {"boss": "hrimgar"}},  # GDD §8.1
}

## Commander ids in picker order.
const ORDER: Array[String] = ["gravecaller", "bone_oracle", "fallen_confessor", "carrion_lord", "plague_scholar", "barrow_warden"]  # GDD §8.1

## Board offset of the Commander's stand: column and row on the undead grid
## (row ROWS = one cell behind the back row; the view draws him there).
const STAND_CELL: Vector2i = Vector2i(3, 4)  # GDD §8.1 "stands behind your back row"
