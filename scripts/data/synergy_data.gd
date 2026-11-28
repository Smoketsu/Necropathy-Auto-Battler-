## SynergyData: the seven Kinships (GDD §4.1) and the twenty-five Bonds (GDD §4.2:
## fourteen, plus the eleven later-class Bonds of DECISIONS B1-B6).
## Synergies (scripts/combat/synergies.gd) evaluates a board against these rows
## and applies them inside the sim, each effect key through ONE hook. Every
## class id of the full roster is listed, so classes added later (act units)
## join their kinship by their UnitData row alone; rows naming classes not in
## the game yet simply never switch on. Data only, no logic.
class_name SynergyData
extends RefCounted

## Stars both classes of a Bond need on the board (GDD §4.2 "at ★★ or higher").
const BOND_STARS: int = 2  # GDD §4.2

## Kinship id -> row:
##   name       — display name.
##   classes    — every class id of the kinship (GDD §4.1; UnitData "kinship" must match).
##   thresholds — distinct classes on the board needed for tier 1, 2, ... (duplicates count once).
##   tiers      — one Dictionary of effects per threshold (the highest reached applies).
##                Effect keys (read by Synergies.setup() / its hooks):
##     reassemble   — Bone: once per wave, a lethal blow leaves it at this fraction of max HP (0..1).
##     armour_mult  — Constructs: its armour fraction x (1 + this).
##     status_guard — Constructs: harmful statuses it ignores per wave (count).
##     flesh_heal   — Flesh: each ally death heals it this fraction of max HP.
##     flesh_grow   — Flesh: each ally death adds this to its damage multiplier (stacks per wave).
##     rite_gain    — Spirit: Rite charge x (1 + this).
##     dmg          — Champions: damage x (1 + this).
##     kill_dmg     — Champions: each kill this wave adds this to its damage multiplier.
##     heal_mult    — Clergy: healing done x (1 + this).
##     front_ward   — Clergy: EVERY front-row ally (any class) starts warded for this fraction of its max HP.
##     stun_every   — Bound: every Nth damaging hit stuns (count, 0 = off).
##     stun_s       — Bound: that stun's seconds (stun halves on bosses).
##   desc       — one line for the tracker.
const KINSHIPS: Dictionary = {
	"bone": {
		"name": "Bone",
		"classes": ["warrior", "archer", "bone_hound", "bone_golem", "bonehorn", "ossuary_oak", "powder_wraith"],  # GDD §4.1
		"thresholds": [2, 4, 6],  # GDD §4.1
		"tiers": [{"reassemble": 0.3}, {"reassemble": 0.5}, {"reassemble": 0.7}],  # GDD §4.1
		"desc": "Reassemble once per wave",
	},
	"constructs": {
		"name": "Constructs",
		"classes": ["gargoyle", "ushabti_sentinel", "iron_revenant", "grave_drone", "ghost_saucer"],  # GDD §4.1
		"thresholds": [2, 4],  # GDD §4.1
		"tiers": [{"armour_mult": 0.2, "status_guard": 1}, {"armour_mult": 0.45, "status_guard": 1}],  # GDD §4.1
		"desc": "More armour; ignore the first status",
	},
	"flesh": {
		"name": "Flesh",
		"classes": ["abomination", "blood_spawn", "spawn_of_the_deep", "corpse_catapult"],  # GDD §4.1
		"thresholds": [2, 4],  # GDD §4.1
		"tiers": [{"flesh_heal": 0.05, "flesh_grow": 0.03}, {"flesh_heal": 0.12, "flesh_grow": 0.03}],  # GDD §4.1
		"desc": "Ally deaths heal and grow them",
	},
	"spirit": {
		"name": "Spirit",
		"classes": ["mage", "frost_wraith", "banshee", "bound_ophan"],  # GDD §4.1
		"thresholds": [2, 4],  # GDD §4.1
		"tiers": [{"rite_gain": 0.25}, {"rite_gain": 0.6}],  # GDD §4.1
		"desc": "Faster Rites",
	},
	"champions": {
		"name": "Champions",
		"classes": ["rogue", "myrmidon_shade", "draugr_thane", "fallen_hero"],  # GDD §4.1
		"thresholds": [2, 4],  # GDD §4.1
		"tiers": [{"dmg": 0.15, "kill_dmg": 0.03}, {"dmg": 0.35, "kill_dmg": 0.03}],  # GDD §4.1
		"desc": "More damage, more per kill",
	},
	"clergy": {
		"name": "Clergy",
		"classes": ["mender", "warder", "fallen_seraph"],  # GDD §4.1
		"thresholds": [2, 3],  # GDD §4.1
		"tiers": [{"heal_mult": 0.3}, {"heal_mult": 0.3, "front_ward": 0.15}],  # GDD §4.1
		"desc": "More healing; front row warded",
	},
	"bound": {
		"name": "Bound",
		"classes": ["bound_oni", "succubus", "archfiend"],  # GDD §4.1
		"thresholds": [2, 3],  # GDD §4.1
		"tiers": [{"stun_every": 4, "stun_s": 0.5}, {"stun_every": 4, "stun_s": 1.0}],  # GDD §4.1
		"desc": "Every 4th hit stuns",
	},
}

## Kinship ids in tracker order.
const KINSHIP_ORDER: Array[String] = ["bone", "constructs", "flesh", "spirit", "champions", "clergy", "bound"]  # GDD §4.1

## Bond id -> row:
##   name    — display name.
##   rule    — "all": every entry of `classes` on the board at BOND_STARS (an entry
##             is a class id or an Array of alternatives); "distinct": `count`
##             different classes at BOND_STARS; "any_of": `count` classes of `classes`
##             at BOND_STARS.
##   classes — see rule.
##   count   — see rule ("distinct" / "any_of").
##   hit     — optional per-hit mark bonuses: Array of {cls (attacker class), vs
##             (status on the target), mult}. One per hit, the highest, half on bosses.
##   aim     — optional targeting bonuses: Array of {cls, vs, bonus (score, 0..1)}.
##   rate    — optional: basic action interval x this for `rate_who` ("all", a class id, or
##             "classes" = the row's `classes`, the Rain of Ruin).
##   rate_who — see rate.
##   guard   — optional: damage taken x this for every undead unit.
##   regen   — optional: every unit heals this fraction of max HP per second.
##   dmg     — optional: damage x (1 + this) for the classes of `classes` (the Menagerie).
##   ward_mult — optional: [warder class, warded class, multiplier] on ward / barrier amounts.
##   start_barrier — optional: [class, fraction of max HP]: that class starts warded.
##   rite_gain — optional: Rite charge x (1 + this) for the classes of `classes` (the
##             Unhallowed Legion: "specials sooner").
##   mark    — optional: [attacker class, status, seconds]: its area hits apply the status.
##   status_mark — optional: [setter class, status it applies, mark status, extra seconds]:
##             whenever that class applies that status, the mark status follows for the
##             same seconds + the extra (Synergies.on_status(): "held" after a stun,
##             "bleeding" after a Rogue's bleed).
##   extend  — optional: [attacker class, status, seconds]: its hits stretch that status.
##   reset   — optional: [attacker class, status]: its first hit on a foe with the
##             status refills its Rite (once per wave).
##   aura_guard — optional: [class, radius tiles, multiplier]: allies within the radius
##             of that class take x multiplier damage.
##   desc    — one line for the tracker.
## Marks only these Bonds write (CombatData pure marks): "pinned", "held", "bleeding";
## no Bond active, no mark ever written (boards without them replay byte for byte).
## Flags read by Rites through Synergies.on(): "the_wild_hunt" (swoop -> prey),
## "baying_of_the_damned" (Dirge -> frenzy), "killing_field" (Bone Barrage aims at staggered).
const BONDS: Dictionary = {
	"shieldwall_of_the_damned": {
		"name": "Shieldwall of the Damned", "rule": "all", "classes": ["warder", "warrior"],  # GDD §4.2
		"ward_mult": ["warder", "warrior", 1.5], "start_barrier": ["warrior", 0.2],  # TUNING (not in GDD)
		"desc": "Warders raise bone barriers on Warriors",
	},
	"volley_of_the_fallen": {
		"name": "Volley of the Fallen", "rule": "all", "classes": ["mage", "archer"],  # GDD §4.2
		"mark": ["mage", "mark", 4.0],  # TUNING (not in GDD)
		"hit": [{"cls": "archer", "vs": "mark", "mult": 1.35}],  # TUNING (not in GDD)
		"desc": "Mage blasts mark; Archers punish marked foes",
	},
	"march_of_the_deathless": {
		"name": "March of the Deathless", "rule": "distinct", "classes": [], "count": 3,  # GDD §4.2
		"rate": 0.9, "rate_who": "all", "regen": 0.01,  # TUNING (not in GDD)
		"desc": "Faster attacks and slow regeneration",
	},
	"the_unholy_host": {
		"name": "The Unholy Host", "rule": "all", "classes": ["warrior", "archer", "mage", ["mender", "warder"]],  # GDD §4.2
		"rate": 0.87, "rate_who": "all", "guard": 0.9,  # TUNING (not in GDD)
		"desc": "All attack faster and take less damage",
	},
	"flesh_rampart": {
		"name": "Flesh Rampart", "rule": "all", "classes": ["abomination", "warrior"],  # GDD §4.2
		"hit": [{"cls": "warrior", "vs": "stagger", "mult": 1.35}],  # TUNING (not in GDD)
		"desc": "Warriors hit staggered foes harder",
	},
	"killing_field": {
		"name": "Killing Field", "rule": "all", "classes": ["abomination", "corpse_catapult"],  # GDD §4.2
		"hit": [{"cls": "corpse_catapult", "vs": "stagger", "mult": 1.4}],  # TUNING (not in GDD)
		"aim": [{"cls": "corpse_catapult", "vs": "stagger", "bonus": 0.8}],  # TUNING (not in GDD)
		"desc": "Catapults aim at staggered foes and hit them harder",
	},
	"death_from_above": {
		"name": "Death from Above", "rule": "all", "classes": ["gargoyle", "rogue"],  # GDD §4.2
		"hit": [{"cls": "rogue", "vs": "swooped", "mult": 1.4}],  # TUNING (not in GDD)
		"aim": [{"cls": "rogue", "vs": "swooped", "bonus": 0.6}],  # TUNING (not in GDD)
		"reset": ["rogue", "swooped"],  # GDD §4.2 "first hit resets the dash"
		"desc": "Rogues hit swooped foes harder; the first hit resets the dash",
	},
	"the_wild_hunt": {
		"name": "The Wild Hunt", "rule": "all", "classes": ["gargoyle", "bone_hound"],  # GDD §4.2
		"hit": [{"cls": "bone_hound", "vs": "swooped", "mult": 1.3}],  # TUNING (not in GDD)
		"desc": "A swooped foe becomes the pack's prey",
	},
	"cold_blood": {
		"name": "Cold Blood", "rule": "all", "classes": [["frost_wraith", "draugr_thane"], "rogue"],  # GDD §4.2; Winter's Edge (DECISIONS B3): the Thane is a second setter
		"hit": [{"cls": "rogue", "vs": "chill", "mult": 1.3}, {"cls": "rogue", "vs": "freeze", "mult": 1.5}],  # TUNING (not in GDD)
		"aim": [{"cls": "rogue", "vs": "chill", "bonus": 0.5}, {"cls": "rogue", "vs": "freeze", "bonus": 0.7}],  # TUNING (not in GDD)
		"desc": "Rogues target and punish chilled or frozen foes",
	},
	"shatterfall": {
		"name": "Shatterfall", "rule": "all", "classes": [["frost_wraith", "draugr_thane"], "corpse_catapult"],  # GDD §4.2; Winter's Edge (DECISIONS B3)
		"hit": [{"cls": "corpse_catapult", "vs": "freeze", "mult": 1.8}],  # TUNING (not in GDD) "much harder"
		"desc": "Boulders hit frozen foes much harder",
	},
	"requiem": {
		"name": "Requiem", "rule": "all", "classes": ["banshee", "mage"],  # GDD §4.2
		"hit": [{"cls": "mage", "vs": "weaken", "mult": 1.35}],  # TUNING (not in GDD)
		"extend": ["mage", "weaken", 0.5],  # TUNING (not in GDD) s added per blast hit
		"desc": "Blasts hit weakened foes harder and stretch the Dirge",
	},
	"baying_of_the_damned": {
		"name": "Baying of the Damned", "rule": "all", "classes": ["banshee", "bone_hound"],  # GDD §4.2
		"desc": "Each Dirge sends the hounds into a frenzy",
	},
	"the_charnel_menagerie": {
		"name": "The Charnel Menagerie", "rule": "any_of", "count": 4,  # GDD §4.2 "Any 4 of the 7 newer base classes"
		"classes": ["bone_hound", "rogue", "abomination", "gargoyle", "frost_wraith", "banshee", "corpse_catapult"],  # GDD §4.2
		"dmg": 0.2,  # TUNING (not in GDD)
		"desc": "The newer classes deal more damage",
	},
	"bone_bastion": {
		"name": "Bone Bastion", "rule": "all", "classes": ["bone_golem", ["warrior", "abomination"]],  # GDD §4.2
		"aura_guard": ["bone_golem", 1.5, 0.85],  # TUNING (not in GDD)
		"desc": "Units next to the Golem take less damage",
	},
	# --- The later-class Bonds (DECISIONS B1-B6; Necropathy "Synergies for the later classes").
	# Each mark bonus was measured as the finisher's damage lift with the Bond on vs
	# off (docs/BALANCE.md "Later-class Bonds"); target lift 5-15%.
	"pinned_down": {
		"name": "Pinned Down", "rule": "all", "classes": ["iron_revenant", "archer"],  # GDD §4.2 (B1)
		"mark": ["iron_revenant", "pinned", 6.0],  # TUNING (not in GDD) Necropathy pin 6 s; shells and salvos are area hits
		"hit": [{"cls": "archer", "vs": "pinned", "mult": 1.75}],  # TUNING (not in GDD) Necropathy +75%; measured archer lift +11.0%
		"desc": "Revenant shells pin; Archers punish pinned foes",
	},
	"anchor_and_stone": {
		"name": "Anchor and Stone", "rule": "all", "classes": ["spawn_of_the_deep", "corpse_catapult"],  # GDD §4.2 (B1)
		"status_mark": ["spawn_of_the_deep", "stun", "held", 3.0],  # TUNING (not in GDD) Necropathy held + 3 s linger
		"hit": [{"cls": "corpse_catapult", "vs": "held", "mult": 1.75}],  # TUNING (not in GDD) Necropathy +75%; measured catapult lift +7.6%
		"aim": [{"cls": "corpse_catapult", "vs": "held", "bonus": 0.8}],  # TUNING (not in GDD) as Killing Field
		"desc": "Boulders aim at foes the Spawn holds and hit them harder",
	},
	"broken_guard": {
		"name": "Broken Guard", "rule": "all", "classes": ["bound_oni", "warrior"],  # GDD §4.2 (B1)
		"status_mark": ["bound_oni", "stun", "held", 8.0],  # TUNING (not in GDD) Necropathy 3 s; 8 s: Kanabo comes once or twice a fight
		"hit": [{"cls": "warrior", "vs": "held", "mult": 2.5}],  # TUNING (not in GDD) Necropathy +75%; x1.75 lifted +1.5%, x2.5 + aim +7.5%
		"aim": [{"cls": "warrior", "vs": "held", "bonus": 0.8}],  # TUNING (not in GDD)  # TUNING (not in GDD) Necropathy +75%
		"desc": "Warriors hit foes the Oni stunned harder",
	},
	"searchlight": {
		"name": "Searchlight", "rule": "all", "classes": ["gargoyle", "ghost_saucer"],  # GDD §4.2 (B1)
		"hit": [{"cls": "ghost_saucer", "vs": "swooped", "mult": 2.0}],  # TUNING (not in GDD) Necropathy +75%; x1.75 lifted +4%, x2.0 +8.0%
		"aim": [{"cls": "ghost_saucer", "vs": "swooped", "bonus": 0.6}],  # TUNING (not in GDD) as Death from Above
		"desc": "Saucers seek swooped foes and beam them harder",
	},
	"carrion_swarm": {
		"name": "Carrion Swarm", "rule": "all", "classes": ["abomination", "grave_drone"],  # GDD §4.2 (B1)
		"hit": [{"cls": "grave_drone", "vs": "stagger", "mult": 2.5}],  # TUNING (not in GDD) Necropathy +75%; x1.75 lifted +2.5%, x2.5 +7.1%
		"aim": [{"cls": "grave_drone", "vs": "stagger", "bonus": 0.8}],  # TUNING (not in GDD)
		"desc": "Drones seek staggered foes and dart them harder",
	},
	"fallen_choir": {
		"name": "Fallen Choir", "rule": "all", "classes": ["banshee", "fallen_seraph"],  # GDD §4.2 (B1)
		"hit": [{"cls": "fallen_seraph", "vs": "weaken", "mult": 2.5}],  # TUNING (not in GDD) Necropathy +60%; x1.6 lifted +1.6%, x2.5 + aim +11.7%
		"aim": [{"cls": "fallen_seraph", "vs": "weaken", "bonus": 1.0}],  # TUNING (not in GDD)
		"desc": "Seraphs seek weakened foes and hit them harder",
	},
	"black_ice": {
		"name": "Black Ice", "rule": "all", "classes": ["frost_wraith", "powder_wraith"],  # GDD §4.2 (B1)
		"hit": [{"cls": "powder_wraith", "vs": "freeze", "mult": 1.75}, {"cls": "powder_wraith", "vs": "chill", "mult": 1.4}],  # TUNING (not in GDD) Necropathy +75% / +40%; measured +7.2%
		"desc": "Kegs burst harder on chilled and frozen foes",
	},
	"blood_in_the_water": {
		"name": "Blood in the Water", "rule": "all", "classes": ["rogue", "blood_spawn"],  # GDD §4.2 (B1)
		"status_mark": ["rogue", "bleed", "bleeding", 10.0],  # TUNING (not in GDD) Necropathy 3 s; 10 s: Dash Strike is the only Rogue bleed
		"hit": [{"cls": "blood_spawn", "vs": "bleeding", "mult": 3.0}],  # TUNING (not in GDD) Necropathy +75%; x1.75 lifted +2.8%, x3.0 + aim +7.2%
		"aim": [{"cls": "blood_spawn", "vs": "bleeding", "bonus": 0.9}],  # TUNING (not in GDD)
		"desc": "Rogue bleeds draw the Blood Spawn; they hit bleeding foes harder",
	},
	"aegis_of_tartarus": {
		"name": "Aegis of Tartarus", "rule": "all", "classes": ["warder", "myrmidon_shade"],  # GDD §4.2 (B1)
		"ward_mult": ["warder", "myrmidon_shade", 1.5], "start_barrier": ["myrmidon_shade", 0.25],  # TUNING (not in GDD) Shieldwall's shape; Necropathy 25% max HP; measured Myrmidon deaths -19%
		"desc": "Warders raise bone barriers on Myrmidons",
	},
	"the_unhallowed_legion": {
		"name": "The Unhallowed Legion", "rule": "any_of", "count": 4,  # GDD §4.2 (B5) "any 4 of the 12 front-line later classes"
		"classes": ["spawn_of_the_deep", "myrmidon_shade", "bound_oni", "archfiend", "blood_spawn", "fallen_hero",
			"powder_wraith", "draugr_thane", "ushabti_sentinel", "bound_ophan", "bonehorn", "ossuary_oak"],  # GDD §4.2 (B5)
		"dmg": 0.1, "rite_gain": 0.15,  # TUNING (not in GDD) Necropathy +10% damage, specials 15% sooner; measured +5.2%
		"desc": "The later front line deals more damage; Rites come sooner",
	},
	"the_rain_of_ruin": {
		"name": "The Rain of Ruin", "rule": "any_of", "count": 3,  # GDD §4.2 (B5) "any 3 of the 5 ranged later classes"
		"classes": ["fallen_seraph", "grave_drone", "iron_revenant", "succubus", "ghost_saucer"],  # GDD §4.2 (B5)
		"dmg": 0.06, "rate": 0.943, "rate_who": "classes",  # TUNING (not in GDD) Necropathy +10% / +10% lifted +21%; +6% / +6% (1 / 1.06) +10.8%
		"desc": "The later ranged classes hit harder and faster",
	},
}

## Bond ids in tracker order.
const BOND_ORDER: Array[String] = [
	"shieldwall_of_the_damned", "volley_of_the_fallen", "march_of_the_deathless", "the_unholy_host",
	"flesh_rampart", "killing_field", "death_from_above", "the_wild_hunt", "cold_blood", "shatterfall",
	"requiem", "baying_of_the_damned", "the_charnel_menagerie", "bone_bastion",
	"pinned_down", "anchor_and_stone", "broken_guard", "searchlight", "carrion_swarm", "fallen_choir",
	"black_ice", "blood_in_the_water", "aegis_of_tartarus", "the_unhallowed_legion", "the_rain_of_ruin",
]  # GDD §4.2 (+ DECISIONS B1)
