## CommanderData: the Commanders (GDD §8.1), Necropathy's playable
## necromancers. One is picked per descent (MetaState.commander, between
## descents, like difficulty); he stands behind the back row and never fights,
## and brings ONE aura from his Necropathy perk. Every aura key has one reader
## (LoadoutModifiers for the run layer, Auras for the sim). All 54 of
## Necropathy's characters are here (DECISIONS N1): the base twelve open by
## wave milestones, Soul Ash and Act I bosses; each later act's three open on
## that act's three bosses (as their spells did in Necropathy). Data only, no logic.
class_name CommanderData
extends RefCounted

## Commander id -> row. Keys:
##   name   — shown name.
##   sprite — SpriteData key of his art (assets/sprites/<key>.png + _walk strip).
##   perk   — his Necropathy perk's name (shown with the aura).
##   desc   — one-line aura text.
##   aura   — {key: value}, exactly one key:
##            "bone"        +fraction of Bone per round (0-1)                -> LoadoutModifiers.bone_mult()
##            "reassemble"  extra Bone-kinship reassemblies per unit (0-3)   -> Auras.setup()
##            "clergy_ward" Clergy heals also ward for this fraction (0-2)   -> Auras.on_heal()
##            "kill_dmg"    +damage fraction per enemy death this wave (0-0.1) -> Auras.dmg_mult()
##            "contagion"   harmful statuses spread to one foe within this many tiles (0-6) -> Auras.on_status()
##            "front_hp"    +HP fraction for front-row units (0-1)            -> LoadoutModifiers.hp_mult()
##            Unit-stat auras (DECISIONS N1), all read by LoadoutModifiers.apply_aura() from
##            Descent.sim_board(), on the units the row's "for" names:
##            "hp"          +HP fraction (0-1)                    -> entry hp_mult
##            "damage"      +damage fraction (0-1)                -> entry dmg_mult
##            "haste"       attack interval x (1 - value) (0-0.5) -> entry rate_mult
##            "crit"        +crit chance (0-0.5)                  -> entry crit_add
##            "armour"      +armour fraction (0-0.3)              -> entry armour_add
##            "rite"        +Rite charge fraction (0-1)           -> entry rite_gain
##            Fight auras (DECISIONS N1):
##            "status_time" harmful statuses the undead inflict last this fraction longer (0-1) -> Auras.status_time()
##            "boss_dmg"    +damage fraction to elites, minibosses and bosses (0-1)              -> Auras.dmg_mult()
##   for    — optional, unit-stat auras only: which units get it. Absent = every unit;
##            {"kinship": SynergyData kinship id} or {"role": UnitData role} (an evolved
##            unit counts as its base class).
##   unlock — Unlocks.met() condition: {} = open from the start, {"wave": N},
##            {"boss": EnemyData kind}, {"ash": Soul Ash price} (bought once).
const COMMANDERS: Dictionary = {
	"gravecaller": {"name": "The Gravecaller", "sprite": "player/necromancer", "perk": "Balanced",
		"desc": "+10% Bone every round", "aura": {"bone": 0.1}, "unlock": {}},  # GDD §8.1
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
	"umbral_warden": {"name": "The Umbral Warden", "sprite": "player/umbral_warden", "perk": "Eclipsed Guard",
		"desc": "All units +6% armour", "aura": {"armour": 0.06}, "unlock": {"boss": "alaric"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"voidcaller": {"name": "The Voidcaller", "sprite": "player/voidcaller", "perk": "Echoing Dark",
		"desc": "Casters +20% damage", "aura": {"damage": 0.2}, "for": {"role": "caster"}, "unlock": {"wave": 15}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"doomsayer": {"name": "The Doomsayer", "sprite": "player/doomsayer", "perk": "Ill Omen",
		"desc": "+12% damage to elites, minibosses and bosses", "aura": {"boss_dmg": 0.12}, "unlock": {"boss": "vael"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"soulbinder": {"name": "The Soulbinder", "sprite": "player/soulbinder", "perk": "Conductor",
		"desc": "Spirit kinship +20% damage", "aura": {"damage": 0.2}, "for": {"kinship": "spirit"}, "unlock": {"wave": 45}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"wither_witch": {"name": "The Wither Witch", "sprite": "player/wither_witch", "perk": "Creeping Rot",
		"desc": "Flesh kinship +20% damage", "aura": {"damage": 0.2}, "for": {"kinship": "flesh"}, "unlock": {"ash": 80}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"grave_herald": {"name": "The Grave Herald", "sprite": "player/grave_herald", "perk": "Restless",
		"desc": "All units +15% Rite charge", "aura": {"rite": 0.15}, "unlock": {"wave": 90}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"marooned_quartermaster": {"name": "The Marooned Quartermaster", "sprite": "player/marooned_quartermaster", "perk": "Spare Shot",
		"desc": "Ranged units attack 12% faster", "aura": {"haste": 0.12}, "for": {"role": "ranged"}, "unlock": {"boss": "crow"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"corsair_queen": {"name": "The Corsair Queen", "sprite": "player/corsair_queen", "perk": "Queen's Ransom",
		"desc": "+12% Bone per win", "aura": {"bone": 0.12}, "unlock": {"boss": "marrec"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"ghost_helmsman": {"name": "The Ghost Helmsman", "sprite": "player/ghost_helmsman", "perk": "Second Anchor",
		"desc": "Frontline units +8% armour", "aura": {"armour": 0.08}, "for": {"role": "frontline"}, "unlock": {"boss": "vandermere"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"moon_huntress": {"name": "The Moon-Cursed Huntress", "sprite": "player/moon_huntress", "perk": "Hunter's Moon",
		"desc": "Skirmishers +15% damage", "aura": {"damage": 0.15}, "for": {"role": "skirmisher"}, "unlock": {"boss": "vargr"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"hedge_witch": {"name": "The Hedge Witch", "sprite": "player/hedge_witch", "perk": "Hedge Lore",
		"desc": "Statuses your units inflict last 20% longer", "aura": {"status_time": 0.2}, "unlock": {"boss": "isolde"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"dhampir": {"name": "The Dhampir", "sprite": "player/dhampir", "perk": "Half-Blood",
		"desc": "Flesh kinship +25% HP", "aura": {"hp": 0.25}, "for": {"kinship": "flesh"}, "unlock": {"boss": "carmilla"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"undertaker": {"name": "The Undertaker", "sprite": "player/undertaker", "perk": "Last Ride",
		"desc": "Skirmishers attack 15% faster", "aura": {"haste": 0.15}, "for": {"role": "skirmisher"}, "unlock": {"boss": "don_marrow"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"fallen_sergeant": {"name": "The Fallen Sergeant", "sprite": "player/fallen_sergeant", "perk": "Sapper's Hands",
		"desc": "Siege units +25% damage", "aura": {"damage": 0.25}, "for": {"role": "siege"}, "unlock": {"boss": "harrow"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"revenant_heroine": {"name": "The Revenant Heroine", "sprite": "player/revenant_heroine", "perk": "Back From the Dead",
		"desc": "Champions kinship +25% HP", "aura": {"hp": 0.25}, "for": {"kinship": "champions"}, "unlock": {"boss": "paragon"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"grave_kunoichi": {"name": "The Grave Kunoichi", "sprite": "player/grave_kunoichi", "perk": "Many Faces",
		"desc": "Skirmishers +10% armour", "aura": {"armour": 0.1}, "for": {"role": "skirmisher"}, "unlock": {"boss": "kage"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"ronin_revenant": {"name": "The Ronin Revenant", "sprite": "player/ronin_revenant", "perk": "Unbowed Banner",
		"desc": "All units attack 6% faster", "aura": {"haste": 0.06}, "unlock": {"boss": "shogun"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"shrine_maiden": {"name": "The Shrine Maiden of Night", "sprite": "player/shrine_maiden", "perk": "Night Prayer",
		"desc": "Casters attack 15% faster", "aura": {"haste": 0.15}, "for": {"role": "caster"}, "unlock": {"boss": "amaterasu"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"rune_seer": {"name": "The Rune-Seer", "sprite": "player/rune_seer", "perk": "Rune of Binding",
		"desc": "Constructs kinship +10% armour", "aura": {"armour": 0.1}, "for": {"kinship": "constructs"}, "unlock": {"boss": "hrimgar"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"shield_maiden_hero": {"name": "The Shield-Maiden", "sprite": "player/shield_maiden_hero", "perk": "Shield-Sister",
		"desc": "Frontline units +20% HP", "aura": {"hp": 0.2}, "for": {"role": "frontline"}, "unlock": {"boss": "sigrun"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"berserker_hero": {"name": "The Berserker", "sprite": "player/berserker_hero", "perk": "Bear-Shirt",
		"desc": "Frontline units +15% damage", "aura": {"damage": 0.15}, "for": {"role": "frontline"}, "unlock": {"boss": "odin"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"the_embalmer": {"name": "The Embalmer", "sprite": "player/the_embalmer", "perk": "Linen Ward",
		"desc": "All units +8% HP", "aura": {"hp": 0.08}, "unlock": {"boss": "anubis"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"lion_priestess": {"name": "The Lion-Priestess", "sprite": "player/lion_priestess", "perk": "Lioness's Gaze",
		"desc": "Ranged units +15% damage", "aura": {"damage": 0.15}, "for": {"role": "ranged"}, "unlock": {"boss": "sekhmet"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"pharaohs_shade": {"name": "The Pharaoh's Shade", "sprite": "player/pharaohs_shade", "perk": "Crook and Flail",
		"desc": "All units +4% crit chance", "aura": {"crit": 0.04}, "unlock": {"boss": "osiris"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"doomed_prophetess": {"name": "The Doomed Prophetess", "sprite": "player/doomed_prophetess", "perk": "Foretold Fall",
		"desc": "+15% damage to elites, minibosses and bosses", "aura": {"boss_dmg": 0.15}, "unlock": {"boss": "achilles"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"oathbreaker": {"name": "The Oathbreaker", "sprite": "player/oathbreaker", "perk": "Kinslayer",
		"desc": "Champions kinship +20% damage", "aura": {"damage": 0.2}, "for": {"kinship": "champions"}, "unlock": {"boss": "zeus"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"ferrywoman": {"name": "The Ferrywoman", "sprite": "player/ferrywoman", "perk": "Ferry of Souls",
		"desc": "Spirit kinship +25% HP", "aura": {"hp": 0.25}, "for": {"kinship": "spirit"}, "unlock": {"boss": "hades"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"furnace_priest": {"name": "The Furnace Priest", "sprite": "player/furnace_priest", "perk": "Stoker",
		"desc": "Siege units attack 15% faster", "aura": {"haste": 0.15}, "for": {"role": "siege"}, "unlock": {"boss": "moloch"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"succubus_queen": {"name": "The Succubus Queen", "sprite": "player/succubus_queen", "perk": "Heartbreaker",
		"desc": "Statuses your units inflict last 25% longer", "aura": {"status_time": 0.25}, "unlock": {"boss": "lilith"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"fallen_saint": {"name": "The Fallen Saint", "sprite": "player/fallen_saint", "perk": "Second Fall",
		"desc": "Casters +8% crit chance", "aura": {"crit": 0.08}, "for": {"role": "caster"}, "unlock": {"boss": "morning_star"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"fallen_herald": {"name": "The Fallen Herald", "sprite": "player/fallen_herald", "perk": "Torn Wing",
		"desc": "Frontline units +6% crit chance", "aura": {"crit": 0.06}, "for": {"role": "frontline"}, "unlock": {"boss": "host_seraiel"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"blind_saint": {"name": "The Blind Saint", "sprite": "player/blind_saint", "perk": "Inner Sight",
		"desc": "Clergy kinship +25% HP", "aura": {"hp": 0.25}, "for": {"kinship": "clergy"}, "unlock": {"boss": "host_throne"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"the_unveiled": {"name": "The Unveiled", "sprite": "player/the_unveiled", "perk": "Lifted Veil",
		"desc": "Statuses your units inflict last 30% longer", "aura": {"status_time": 0.3}, "unlock": {"boss": "host_voice"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"brine_widow": {"name": "The Brine Widow", "sprite": "player/brine_widow", "perk": "Riptide",
		"desc": "Flesh kinship attacks 15% faster", "aura": {"haste": 0.15}, "for": {"kinship": "flesh"}, "unlock": {"boss": "merrow"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"heretic_scribe": {"name": "The Heretic Scribe", "sprite": "player/heretic_scribe", "perk": "Illuminated Margins",
		"desc": "Casters +25% Rite charge", "aura": {"rite": 0.25}, "for": {"role": "caster"}, "unlock": {"boss": "archivist"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"tide_widow": {"name": "The Tide Widow", "sprite": "player/tide_widow", "perk": "Drowned Chorus",
		"desc": "Bound kinship +25% HP", "aura": {"hp": 0.25}, "for": {"kinship": "bound"}, "unlock": {"boss": "vhalneth"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"lightning_abbess": {"name": "The Lightning Abbess", "sprite": "player/lightning_abbess", "perk": "Storm Litany",
		"desc": "Ranged units +6% crit chance", "aura": {"crit": 0.06}, "for": {"role": "ranged"}, "unlock": {"boss": "kestrel"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"marionette": {"name": "The Marionette", "sprite": "player/marionette", "perk": "Puppeteer",
		"desc": "Constructs kinship +20% damage", "aura": {"damage": 0.2}, "for": {"kinship": "constructs"}, "unlock": {"boss": "motherboard"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"rust_prophet": {"name": "The Rust Prophet", "sprite": "player/rust_prophet", "perk": "Scrap Prophecy",
		"desc": "Constructs kinship +25% HP", "aura": {"hp": 0.25}, "for": {"kinship": "constructs"}, "unlock": {"boss": "deus_ex_machina"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"broodbound": {"name": "The Broodbound", "sprite": "player/broodbound", "perk": "Swarm Bride",
		"desc": "Each enemy death: +0.8% damage this wave", "aura": {"kill_dmg": 0.008}, "unlock": {"boss": "concord_hive_mother"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"blooded": {"name": "The Blooded", "sprite": "player/blooded", "perk": "First Blood",
		"desc": "All units +6% damage", "aura": {"damage": 0.06}, "unlock": {"boss": "concord_vrask_tal"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"starborn": {"name": "The Starborn", "sprite": "player/starborn", "perk": "Deserter's Signal",
		"desc": "Support units act 15% faster", "aura": {"haste": 0.15}, "for": {"role": "support"}, "unlock": {"boss": "concord_harvester"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"fern_huntress": {"name": "The Fern Huntress", "sprite": "player/fern_huntress", "perk": "Hunter's Mark",
		"desc": "Skirmishers +6% crit chance", "aura": {"crit": 0.06}, "for": {"role": "skirmisher"}, "unlock": {"boss": "prim_scarmaw"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"herd_warden": {"name": "The Herd-Warden", "sprite": "player/herd_warden", "perk": "Lead Bull",
		"desc": "Frontline units attack 10% faster", "aura": {"haste": 0.1}, "for": {"role": "frontline"}, "unlock": {"boss": "prim_ironbrow"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"skywatcher": {"name": "The Skywatcher", "sprite": "player/skywatcher", "perk": "Star Reader",
		"desc": "Siege units +8% crit chance", "aura": {"crit": 0.08}, "for": {"role": "siege"}, "unlock": {"boss": "prim_gravejaw"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"horned_herald": {"name": "The Horned Herald", "sprite": "player/horned_herald", "perk": "Call of the Horn",
		"desc": "Bone kinship +15% damage", "aura": {"damage": 0.15}, "for": {"kinship": "bone"}, "unlock": {"boss": "wild_stag_king"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"changeling_princess": {"name": "The Changeling Princess", "sprite": "player/changeling_princess", "perk": "Many Faces",
		"desc": "Spirit kinship attacks 15% faster", "aura": {"haste": 0.15}, "for": {"kinship": "spirit"}, "unlock": {"boss": "wild_summer_queen"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
	"gravegardener": {"name": "The Gravegardener", "sprite": "player/gravegardener", "perk": "Green Thumb",
		"desc": "Bone kinship +20% HP", "aura": {"hp": 0.2}, "for": {"kinship": "bone"}, "unlock": {"boss": "wild_green_mother"}},  # TUNING (not in GDD) perk -> aura, DECISIONS N1
}

## Commander ids in picker order.
const ORDER: Array[String] = ["gravecaller", "bone_oracle", "fallen_confessor", "carrion_lord", "plague_scholar", "barrow_warden",
	"umbral_warden", "voidcaller", "doomsayer", "soulbinder", "wither_witch", "grave_herald",
	"marooned_quartermaster", "corsair_queen", "ghost_helmsman", "moon_huntress", "hedge_witch", "dhampir",
	"undertaker", "fallen_sergeant", "revenant_heroine", "grave_kunoichi", "ronin_revenant", "shrine_maiden",
	"rune_seer", "shield_maiden_hero", "berserker_hero", "the_embalmer", "lion_priestess", "pharaohs_shade",
	"doomed_prophetess", "oathbreaker", "ferrywoman", "furnace_priest", "succubus_queen", "fallen_saint",
	"fallen_herald", "blind_saint", "the_unveiled", "brine_widow", "heretic_scribe", "tide_widow",
	"lightning_abbess", "marionette", "rust_prophet", "broodbound", "blooded", "starborn",
	"fern_huntress", "herd_warden", "skywatcher", "horned_herald", "changeling_princess", "gravegardener"]  # GDD §8.1; the base twelve, then each act's three in campaign order

## Board offset of the Commander's stand: column and row on the undead grid
## (row ROWS = one cell behind the back row; the view draws him there).
const STAND_CELL: Vector2i = Vector2i(3, 4)  # GDD §8.1 "stands behind your back row"
