## UltimateData: the Soul meter and the four ultimates (GDD §8.1),
## simplified from Necropathy's ultimate_data.gd. The meter fills from the
## undead's kills during a wave (and empties when the wave ends); a full meter
## casts the descent's ultimate (MetaState.ultimate), either by the player
## (BattleSim.cast_ultimate()) or by the auto-cast policy. Effects run in
## Auras.cast(); numbers here. Data only, no logic.
class_name UltimateData
extends RefCounted

## Soul meter capacity (points).
const SOUL_MAX: float = 100.0  # TUNING (not in GDD)
## Points per enemy killed by the undead (x Dark Tithe): 4 kills fill it.
const SOUL_PER_KILL: float = 25.0  # TUNING (not in GDD) a wave fields 6-9 foes (GDD §7.1)
## Auto-cast: cast as soon as the meter is full and at least this many foes
## are alive, or a boss / miniboss is alive (0 = off). Headless, farm and the
## bot use it; the view may turn it off for manual casting.
const AUTO_FOES: int = 3  # TUNING (not in GDD)

## Ultimate id -> row. Keys:
##   name   — shown name.
##   icon   — icon art key (assets/sprites/icons/<icon>.png).
##   desc   — one-line effect text.
##   unlock — Unlocks.met() condition ({} = open from the start).
##   args   — its numbers (read by Auras.cast(); each scaled by the ultimate power, War Drum):
##            dread_rally: revive (HP fraction the fallen rise with, 0-1), heal (fraction of
##              max HP healed, 0-1), seconds (the "dread_rally" status: +40% damage and attack speed)
##            sovereigns_decree: seconds (the "decree" status: 50% less damage taken)
##            eclipse: freeze_s (non-boss foes frozen), slow_s (bosses and minibosses get
##              "eclipse_slow" instead: no freeze or stun on bosses), expose_s (the "exposed"
##              status: +30% damage taken, from the cast)
##            (status numbers live in CombatData.STATUSES; the power scales them through the status power)
##            grave_tide: seconds (window), life_s (a Risen's life), mult (a Risen's HP / damage x
##              its foe's), kind (UnitData class it rises as), max_alive (cap at once)
const ULTIMATES: Dictionary = {
	"dread_rally": {"name": "Dread Rally", "icon": "dread_rally", "unlock": {},
		"desc": "Revive the fallen, heal the army 30%, +40% damage and attack speed for 8 s",
		"args": {"revive": 0.3, "heal": 0.3, "seconds": 8.0}},  # GDD §8.1
	"sovereigns_decree": {"name": "Sovereign's Decree", "icon": "sovereigns_decree", "unlock": {"boss": "vael"},
		"desc": "For 8 s your units take 50% less damage",
		"args": {"seconds": 8.0}},  # Necropathy Decree (8 s, 50% less); unlock TUNING
	"eclipse": {"name": "Eclipse", "icon": "eclipse", "unlock": {"wave": 40},
		"desc": "Foes freeze for 4 s (bosses are slowed), then take +30% damage for 6 s",
		"args": {"freeze_s": 4.0, "slow_s": 4.0, "expose_s": 6.0}},  # Necropathy Eclipse; unlock TUNING
	"grave_tide": {"name": "Grave Tide", "icon": "grave_tide", "unlock": {"boss": "seraphine"},
		"desc": "For 10 s every foe that dies rises for you for 12 s",
		"args": {"seconds": 10.0, "life_s": 12.0, "mult": 0.5, "kind": "warrior", "max_alive": 8}},  # Necropathy Grave Tide; cap and unlock TUNING
}

## Ultimate ids in picker order (Dread Rally first: the one open from the start).
const ORDER: Array[String] = ["dread_rally", "sovereigns_decree", "eclipse", "grave_tide"]  # GDD §8.1
