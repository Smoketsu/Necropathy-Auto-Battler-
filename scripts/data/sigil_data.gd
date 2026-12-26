## SigilData: the sigils, Necropathy's horde passives as items a unit holds
## (GDD §8.2). Every sigil gives its holder a stat bonus; an evolution sigil
## (an EvolutionData row names it) on its matching 3-star class triggers the
## evolution instead (and is consumed by it). The 6 global sigils of the GDD
## are the rows marked "global". Effects reach the sim only through
## Descent.sim_board() (Sigils.entry_mods()); sources, slots and pinning in
## Sigils. A later act's evolution sigil is one more row. Every sigil also
## carries a keyword (KEYWORDS) that sleeps until two sigils are forged into
## one (FORGED, DECISIONS SF1-SF6). Data only, no logic.
class_name SigilData
extends RefCounted

## Sigil id -> row. Keys:
##   name   — shown name.
##   icon   — icon art key (assets/sprites/icons/<icon>.png).
##   desc   — one-line effect text on a unit (the evolution is never hinted, GDD §8.2 / Necropathy rule).
##   global — true for the GDD's 6 global sigils (no other meaning).
##   keyword — the KEYWORDS id it brings into a forge (no effect on its own).
##   stats  — the holder's bonus: any of
##            "hp" (+fraction of HP, 0-1), "damage" (+fraction of damage, 0-1),
##            "rate" (basic action interval x, 0.5-1; < 1 = faster),
##            "rite" (+fraction of Rite charge, 0-1), "armour" (+armour fraction, 0-0.3),
##            "area" (fraction of area damage ignored, 0-0.6), "speed" (+fraction of move speed, 0-1),
##            "crit" (+crit chance, 0-0.3), "cap" (+Army Cap while held by any owned unit, 0-2).
const SIGILS: Dictionary = {
	# The six global sigils (GDD §8.2).
	"grave_dominion": {"name": "Grave Dominion", "icon": "grave_dominion", "desc": "+1 Army Cap while held", "global": true, "keyword": "chill",
		"stats": {"cap": 1}},  # GDD §8.2
	"necrotic_vigor": {"name": "Necrotic Vigor", "icon": "necrotic_vigor", "desc": "+25% HP", "global": true, "keyword": "barrier",
		"stats": {"hp": 0.25}},  # GDD §8.2 "+HP"; amount TUNING
	"dark_command": {"name": "Dark Command", "icon": "dark_command", "desc": "+15% attack speed", "global": true, "keyword": "haste",
		"stats": {"rate": 0.87}},  # GDD §8.2 "+attack speed"; amount TUNING
	"soul_recycling": {"name": "Soul Recycling", "icon": "soul_recycling", "desc": "+30% Rite charge", "global": true, "keyword": "chill",
		"stats": {"rite": 0.3}},  # GDD §8.2 "+Rite charge"; amount TUNING
	"unholy_resilience": {"name": "Unholy Resilience", "icon": "unholy_resilience", "desc": "-30% area damage taken", "global": true, "keyword": "barrier",
		"stats": {"area": 0.3}},  # GDD §8.2 "+armour vs area"; amount TUNING
	"bound_souls": {"name": "Bound Souls", "icon": "bound_souls", "desc": "+25% move speed", "global": true, "keyword": "haste",
		"stats": {"speed": 0.25}},  # GDD §8.2 "+move speed"; amount TUNING
	# The other evolution sigils (paired passives of Necropathy's summon evolutions).
	"unholy_precision": {"name": "Unholy Precision", "icon": "unholy_precision", "desc": "+10% crit chance", "global": false, "keyword": "bleed",
		"stats": {"crit": 0.1}},  # TUNING (not in GDD) Necropathy: seeded minion crits
	"forbidden_knowledge": {"name": "Forbidden Knowledge", "icon": "forbidden_knowledge", "desc": "+15% damage", "global": false, "keyword": "bleed",
		"stats": {"damage": 0.15}},  # TUNING (not in GDD)
	"bone_plating": {"name": "Bone Plating", "icon": "bone_plating", "desc": "+8% armour", "global": false, "keyword": "barrier",
		"stats": {"armour": 0.08}},  # TUNING (not in GDD) Necropathy: flat damage off each hit
	"blood_scent": {"name": "Blood Scent", "icon": "blood_scent", "desc": "+10% damage, +15% move speed", "global": false, "keyword": "bleed",
		"stats": {"damage": 0.1, "speed": 0.15}},  # TUNING (not in GDD) Necropathy: fast classes move and attack faster
	"mournsong": {"name": "Mournsong", "icon": "mournsong", "desc": "+20% Rite charge, +10% HP", "global": false, "keyword": "chill",
		"stats": {"rite": 0.2, "hp": 0.1}},  # TUNING (not in GDD)
	"siegecraft": {"name": "Siegecraft", "icon": "siegecraft", "desc": "+15% damage", "global": false, "keyword": "bleed",
		"stats": {"damage": 0.15}},  # TUNING (not in GDD) Necropathy: more damage to structures and elites
	"dark_benediction": {"name": "Dark Benediction", "icon": "dark_benediction", "desc": "+20% HP", "global": false, "keyword": "barrier",
		"stats": {"hp": 0.2}},  # TUNING (not in GDD)
	# Evolution sigils of the act-unlocked classes (Necropathy paired passives).
	"slow_match": {"name": "Slow Match", "icon": "slow_match", "desc": "+15% Rite charge, +5% damage", "global": false, "keyword": "haste",
		"stats": {"rite": 0.15, "damage": 0.05}},  # TUNING (not in GDD) Necropathy: the kegs' fuses
	"thirst_eternal": {"name": "Thirst Eternal", "icon": "thirst_eternal", "desc": "+10% HP, +10% damage", "global": false, "keyword": "bleed",
		"stats": {"hp": 0.1, "damage": 0.1}},  # TUNING (not in GDD) Necropathy: blood drinkers drink deeper
	"grave_masonry": {"name": "Grave Masonry", "icon": "grave_masonry", "desc": "+6% armour, +10% HP", "global": false, "keyword": "barrier",
		"stats": {"armour": 0.06, "hp": 0.1}},  # TUNING (not in GDD) Necropathy: bone built into walls
	"fallen_grace": {"name": "Fallen Grace", "icon": "fallen_grace", "desc": "+8% crit chance, +10% move speed", "global": false, "keyword": "haste",
		"stats": {"crit": 0.08, "speed": 0.1}},  # TUNING (not in GDD) Necropathy: the fallen's dives
	"cold_iron": {"name": "Cold Iron", "icon": "grave_frost", "desc": "+5% armour, +10% damage", "global": false, "keyword": "chill",
		"stats": {"armour": 0.05, "damage": 0.1}},  # TUNING (not in GDD) Necropathy has no Cold Iron icon: Grave Frost's frost rune stands in
	"answering_words": {"name": "Answering Words", "icon": "answering_words", "desc": "+15% HP, +10% Rite charge", "global": false, "keyword": "barrier",
		"stats": {"hp": 0.15, "rite": 0.1}},  # TUNING (not in GDD) Necropathy: the shabti answers its call
	# Evolution sigils of the act units of Acts IV-V and VIII-IX (DECISIONS A8-3, A9-3; Necropathy's paired passives).
	"origin_story": {"name": "Origin Story", "icon": "origin_story", "desc": "+8% damage, +8% crit chance", "global": false, "keyword": "bleed",
		"stats": {"damage": 0.08, "crit": 0.08}},  # TUNING (not in GDD) Necropathy: the Fallen Hero's passive
	"onis_resolve": {"name": "Oni's Resolve", "icon": "onis_resolve", "desc": "+15% HP, +5% armour", "global": false, "keyword": "barrier",
		"stats": {"hp": 0.15, "armour": 0.05}},  # TUNING (not in GDD) Necropathy: the Bound Oni's passive
	"myrmidon_oath": {"name": "Myrmidon Oath", "icon": "myrmidon_oath", "desc": "+8% armour, +10% HP", "global": false, "keyword": "barrier",
		"stats": {"armour": 0.08, "hp": 0.1}},  # TUNING (not in GDD) Necropathy: the Myrmidon Shade's passive (harder shields)
	"sweet_surrender": {"name": "Sweet Surrender", "icon": "sweet_surrender", "desc": "+25% Rite charge", "global": false, "keyword": "chill",
		"stats": {"rite": 0.25}},  # TUNING (not in GDD) Necropathy: the Succubus's passive (longer, more charms)
	"crown_of_horns": {"name": "Crown of Horns", "icon": "crown_of_horns", "desc": "+15% damage", "global": false, "keyword": "bleed",
		"stats": {"damage": 0.15}},  # TUNING (not in GDD) Necropathy: the Archfiend's passive
	# Act X: Necropathy's Turning Bones (the Throne of Bones' paired passive: "the wheel turns faster").
	"turning_bones": {"name": "Turning Bones", "icon": "turning_bones", "desc": "+20% Rite charge, +7% attack speed", "global": false, "keyword": "haste",
		"stats": {"rite": 0.2, "rate": 0.93}},  # TUNING (not in GDD) Necropathy turn_damage / turn_haste: rolls come sooner
	"crushing_depths": {"name": "Crushing Depths", "icon": "salt_of_the_deep", "desc": "+20% HP", "global": false, "keyword": "chill",
		"stats": {"hp": 0.2}},  # TUNING (not in GDD) Necropathy: the Spawn of the Deep's passive (the Leviathan's)
	"overclock": {"name": "Overclock", "icon": "overclock", "desc": "+12% attack speed", "global": false, "keyword": "haste",
		"stats": {"rate": 0.88}},  # TUNING (not in GDD) Necropathy: the Grave Drone's passive
	"recoil_frame": {"name": "Recoil Frame", "icon": "recoil_frame", "desc": "+8% armour", "global": false, "keyword": "haste",
		"stats": {"armour": 0.08}},  # TUNING (not in GDD) Necropathy: the Iron Revenant's passive
	# Evolution sigils of the act units of Acts XIII-XIV (DECISIONS A13-2, A14-2; Necropathy's paired passives).
	"crop_circles": {"name": "Crop Circles", "icon": "crop_circles", "desc": "+25% Rite charge", "global": false, "keyword": "chill",
		"stats": {"rite": 0.25}},  # TUNING (not in GDD) Necropathy: the Ghost Saucer's passive (lifted foes hang longer)
	"petrified_horns": {"name": "Petrified Horns", "icon": "petrified_horns", "desc": "+12% damage, +10% HP", "global": false, "keyword": "bleed",
		"stats": {"damage": 0.12, "hp": 0.1}},  # TUNING (not in GDD) Necropathy: the Bonehorn's passive (harder horns)
	# Act XV: Necropathy's Heartwood ("Deep Roots" there; the World-Root Warden's paired passive: "lashes harder and wider").
	"heartwood": {"name": "Heartwood", "icon": "heartwood", "desc": "+12% damage, +15% Rite charge", "global": false, "keyword": "haste",
		"stats": {"damage": 0.12, "rite": 0.15}},  # TUNING (not in GDD) Necropathy heart_damage +30% at Lv 5, split with lashes coming sooner
}

## Sigil ids in a fixed order (deterministic picks, the UI's inventory order).
const ORDER: Array[String] = ["grave_dominion", "necrotic_vigor", "dark_command", "soul_recycling", "unholy_resilience",
	"bound_souls", "unholy_precision", "forbidden_knowledge", "bone_plating", "blood_scent", "mournsong", "siegecraft",
	"dark_benediction", "slow_match", "thirst_eternal", "grave_masonry", "fallen_grace", "cold_iron", "answering_words",
	"origin_story", "onis_resolve", "myrmidon_oath", "sweet_surrender", "crown_of_horns", "turning_bones",
	"crushing_depths", "overclock", "recoil_frame",
	"crop_circles", "petrified_horns", "heartwood"]  # TUNING (not in GDD) later acts appended in act order

## Keyword id -> row: what a forged sigil adds to its holder. A forged sigil
## gives one level per ingredient of that keyword; a unit's levels add up over
## its forged sigils (1-4). Keys:
##   name    — shown name.
##   desc    — one-line effect; "%d" is its strength (0-1, capped at 1) x "full".
##   full    — the percentage desc shows at strength 1 (statuses: what CombatData gives at full power).
##   per     — strength per level: bleed = share of a blow's damage bled again,
##             chill = the "chill" status' power (0-1), barrier = share of max HP,
##             haste = the "haste" status' power (0-1).
##   seconds — how long the effect lasts (s; 0 = until broken).
## Read by CombatResolver.damage() (bleed, chill), BattleSim._init() (barrier at
## the start, as the entry key "ward_start"), Rites.try_cast() (barrier, haste) and
## CombatResolver.kill() (haste).
const KEYWORDS: Dictionary = {
	"bleed": {"name": "Bleed", "desc": "blows bleed for %d%% of their damage", "full": 100.0, "per": 0.2, "seconds": 3.0},  # TUNING (not in GDD)
	"chill": {"name": "Chill", "desc": "foes it hits attack %d%% slower", "full": 35.0, "per": 0.6, "seconds": 1.5},  # TUNING (not in GDD) of CombatData "chill": move x0.6, interval x1.35
	"barrier": {"name": "Barrier", "desc": "%d%% HP barrier at the start and on each Rite", "full": 100.0, "per": 0.15, "seconds": 0.0},  # TUNING (not in GDD)
	"haste": {"name": "Haste", "desc": "attacks %d%% faster for 4 s after a Rite or a kill", "full": 45.0, "per": 0.7, "seconds": 4.0},  # TUNING (not in GDD) of CombatData "haste"
}

## Forged sigil by its two keywords, "a+b" in KEYWORDS order -> {name, icon}
## (icon as in SIGILS). Its stats are both ingredients' stats together.
const FORGED: Dictionary = {
	"bleed+bleed": {"name": "Open Vein", "icon": "vampiric_rite"},  # TUNING (not in GDD)
	"bleed+chill": {"name": "Winter's Bite", "icon": "flaming_sword"},  # TUNING (not in GDD)
	"bleed+barrier": {"name": "Blood Ward", "icon": "old_blood"},  # TUNING (not in GDD)
	"bleed+haste": {"name": "Blood Frenzy", "icon": "wolf_of_the_red_moon"},  # TUNING (not in GDD)
	"chill+chill": {"name": "Deep Winter", "icon": "seventh_seal"},  # TUNING (not in GDD)
	"chill+barrier": {"name": "Rime Shell", "icon": "grave_ward"},  # TUNING (not in GDD)
	"chill+haste": {"name": "North Wind", "icon": "fleet_shade"},  # TUNING (not in GDD)
	"barrier+barrier": {"name": "Ossuary Wall", "icon": "charnel_bastion"},  # TUNING (not in GDD)
	"barrier+haste": {"name": "War Carapace", "icon": "calcified_hide"},  # TUNING (not in GDD)
	"haste+haste": {"name": "Death March", "icon": "restless_dead"},  # TUNING (not in GDD)
}

## Sigil slots of a unit by stars (index = stars; 1 slot, 3-star units 2).
const SLOTS: Array[int] = [0, 1, 1, 2]  # GDD §8.2

## Fixed sigil of a boss kind's first clear in a run when its EnemyData row
## has no "sigil" key (the acts' boss rows may carry one). A boss with neither
## gets a seeded pick (Sigils.boss_sigil()).
const BOSS_SIGILS: Dictionary = {
	"alaric": "dark_command",  # TUNING (not in GDD) the Warrior's sigil first: Death Knights by Vael
	"vael": "unholy_precision",  # TUNING (not in GDD)
	"seraphine": "dark_benediction",  # TUNING (not in GDD) she is beaten by the clergy she fought
	"odin": "cold_iron",  # TUNING (not in GDD) DECISIONS J5: the Draugr Thane's evolution sigil from the boss that opens the class
	"osiris": "answering_words",  # TUNING (not in GDD) DECISIONS J5: the Ushabti Sentinel's evolution sigil from the boss that opens the class
	"paragon": "origin_story",  # TUNING (not in GDD) DECISIONS A8-3: the Fallen Hero's sigil from the boss that opens it
	"amaterasu": "onis_resolve",  # TUNING (not in GDD) DECISIONS A8-3: the Bound Oni's sigil from the boss that opens it
}

## Chance (0-1) a miniboss wave's first clear in a run drops a random sigil.
const MINIBOSS_CHANCE: float = 1.0  # TUNING (GDD §8.2 said 0.25) DECISIONS SF5: forging needs sigils to forge

## First act (Economy.act_of_wave()) whose shop offers a sigil each roll.
const SHOP_FROM_ACT: int = 1  # TUNING (GDD §8.2 said "from Act IV onward") DECISIONS SF5
## Price of the shop's sigil offer, in tier-5 copies (flat Bone, DECISIONS Z3).
const SHOP_PRICE_TIERS: float = 3.0  # GDD §8.2 "3x a tier 5 price"
