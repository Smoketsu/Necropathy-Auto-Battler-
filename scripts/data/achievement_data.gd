## AchievementData: the achievements (GDD §9.4: boss kills, class kills, wave
## records, prestige counts). Each row is a threshold on one lifetime counter of
## the MetaState; Achievements (scripts/meta/achievements.gd) reads them. No
## reward beyond the earned flag (the GDD names none). Data only.
class_name AchievementData
extends RefCounted

## Achievement ids in list order.
const ORDER: Array[String] = [
	"first_reckoning", "reckoner", "ashen_habit", "first_lichdom", "twice_undying", "phylactery_hoard",
	"wave_25", "wave_60", "wave_100", "wave_150", "wave_200", "wave_300", "wave_450",
	"alaric_falls", "seraphine_falls", "vandermere_falls", "carmilla_falls", "paragon_falls", "amaterasu_falls",
	"odin_falls", "osiris_falls", "hades_falls", "morning_star_falls", "voice_falls",
	"vhalneth_falls", "deus_falls", "harvester_falls", "gravejaw_falls", "green_mother_falls", "bosses_10", "bosses_30", "bosses_45",
	"warrior_kills", "archer_kills", "mage_kills", "kills_100k",
	"first_mastery", "grand_master", "evolver", "claimant", "deep_claim", "trial_taker",
]  # TUNING (not in GDD)
## Achievement rows. Keys:
##   name  — shown name.
##   desc  — one line.
##   stat  — counter read by Achievements.value(): "runs" (runs ended), "lichdoms", "phylacteries_total",
##           "best_wave_ever", "bosses" (distinct bosses beaten), "boss:<EnemyData id>" (1 once beaten),
##           "kills:<class id>", "kills" (every class), "masteries" (levels summed), "mastery_max" (highest level),
##           "evolutions" (distinct known), "last_claim_best", "trials" (won).
##   n     — threshold (>= 1).
const ACHIEVEMENTS: Dictionary = {
	"first_reckoning": {"name": "Ashes to Ashes", "desc": "End a run", "stat": "runs", "n": 1},  # DECISIONS Z7: a run's end replaced the Reckoning
	"reckoner": {"name": "Reckoner", "desc": "End 10 runs", "stat": "runs", "n": 10},
	"ashen_habit": {"name": "Ashen Habit", "desc": "End 50 runs", "stat": "runs", "n": 50},
	"first_lichdom": {"name": "Undying", "desc": "Become a Lich once", "stat": "lichdoms", "n": 1},
	"twice_undying": {"name": "Twice Undying", "desc": "Become a Lich 3 times", "stat": "lichdoms", "n": 3},
	"phylactery_hoard": {"name": "Phylactery Hoard", "desc": "Earn 20 Phylacteries", "stat": "phylacteries_total", "n": 20},
	"wave_25": {"name": "Gravedigger", "desc": "Win wave 25", "stat": "best_wave_ever", "n": 25},
	"wave_60": {"name": "Tidebreaker", "desc": "Win wave 60", "stat": "best_wave_ever", "n": 60},
	"wave_100": {"name": "Hundred Graves", "desc": "Win wave 100", "stat": "best_wave_ever", "n": 100},
	"wave_150": {"name": "The Sun Goes Out", "desc": "Win wave 150", "stat": "best_wave_ever", "n": 150},
	"wave_200": {"name": "Beyond the Sun", "desc": "Win wave 200", "stat": "best_wave_ever", "n": 200},
	"wave_300": {"name": "Past the Host", "desc": "Win wave 300", "stat": "best_wave_ever", "n": 300},  # TUNING (not in GDD) DECISIONS L10
	"wave_450": {"name": "The Year Turns", "desc": "Win wave 450", "stat": "best_wave_ever", "n": 450},  # TUNING (not in GDD) DECISIONS L10: the campaign's end
	"alaric_falls": {"name": "Knight Fallen", "desc": "Beat Sir Alaric", "stat": "boss:alaric", "n": 1},
	"seraphine_falls": {"name": "Judgment Undone", "desc": "Beat Seraphine", "stat": "boss:seraphine", "n": 1},
	"vandermere_falls": {"name": "Dead Men's Oath", "desc": "Beat Captain Vandermere", "stat": "boss:vandermere", "n": 1},
	"carmilla_falls": {"name": "Red Dawn", "desc": "Beat Queen Carmilla", "stat": "boss:carmilla", "n": 1},
	"paragon_falls": {"name": "No More Heroes", "desc": "Beat Paragon", "stat": "boss:paragon", "n": 1},
	"amaterasu_falls": {"name": "Eclipse", "desc": "Beat Amaterasu", "stat": "boss:amaterasu", "n": 1},
	"odin_falls": {"name": "Twilight", "desc": "Beat Odin and Fenrir", "stat": "boss:odin", "n": 1},  # TUNING (not in GDD) DECISIONS X7
	"osiris_falls": {"name": "Weighed and Wanting", "desc": "Beat Osiris and Ammit", "stat": "boss:osiris", "n": 1},  # TUNING (not in GDD) DECISIONS X7
	"hades_falls": {"name": "Empty Throne", "desc": "Beat Hades", "stat": "boss:hades", "n": 1},  # TUNING (not in GDD) DECISIONS X7
	"morning_star_falls": {"name": "Fallen Twice", "desc": "Beat the Morning Star", "stat": "boss:morning_star", "n": 1},  # TUNING (not in GDD) DECISIONS X7
	"voice_falls": {"name": "The Last Word", "desc": "Beat the Voice", "stat": "boss:host_voice", "n": 1},  # TUNING (not in GDD) DECISIONS X7
	"vhalneth_falls": {"name": "The Dead God Serves", "desc": "Beat Vhal'Neth", "stat": "boss:vhalneth", "n": 1},  # TUNING (not in GDD) DECISIONS L10
	"deus_falls": {"name": "Breaker of Engines", "desc": "Beat Deus Ex Machina", "stat": "boss:deus_ex_machina", "n": 1},  # TUNING (not in GDD) DECISIONS L10
	"harvester_falls": {"name": "Nothing Harvested", "desc": "Beat the Harvester", "stat": "boss:concord_harvester", "n": 1},  # TUNING (not in GDD) DECISIONS L10
	"gravejaw_falls": {"name": "The Day the Sky Fell", "desc": "Beat Old Gravejaw", "stat": "boss:prim_gravejaw", "n": 1},  # TUNING (not in GDD) DECISIONS L10
	"green_mother_falls": {"name": "The First Spring", "desc": "Beat the Green Mother", "stat": "boss:wild_green_mother", "n": 1},  # TUNING (not in GDD) DECISIONS L10
	"bosses_30": {"name": "Thirty Crowns", "desc": "Beat 30 different bosses", "stat": "bosses", "n": 30},  # TUNING (not in GDD) DECISIONS X7
	"bosses_45": {"name": "Every Crown", "desc": "Beat all 45 bosses", "stat": "bosses", "n": 45},  # TUNING (not in GDD) DECISIONS L10: every act's three
	"bosses_10": {"name": "Bosscaller", "desc": "Beat 10 different bosses", "stat": "bosses", "n": 10},
	"warrior_kills": {"name": "Shieldwall", "desc": "Warriors kill 10,000 enemies", "stat": "kills:warrior", "n": 10000},
	"archer_kills": {"name": "Bone Rain", "desc": "Archers kill 10,000 enemies", "stat": "kills:archer", "n": 10000},
	"mage_kills": {"name": "Grave Lore", "desc": "Mages kill 10,000 enemies", "stat": "kills:mage", "n": 10000},
	"kills_100k": {"name": "Charnel House", "desc": "Your undead kill 100,000 enemies", "stat": "kills", "n": 100000},
	"first_mastery": {"name": "Apprentice", "desc": "Earn a mastery", "stat": "masteries", "n": 1},
	"grand_master": {"name": "Grand Master", "desc": "Raise a mastery to level 3", "stat": "mastery_max", "n": 3},
	"evolver": {"name": "Ascendant Bones", "desc": "Make 5 different evolutions", "stat": "evolutions", "n": 5},
	"claimant": {"name": "Last Claimant", "desc": "Win a wave past 450", "stat": "last_claim_best", "n": 1},
	"deep_claim": {"name": "Deep Claim", "desc": "Win 50 waves past 450", "stat": "last_claim_best", "n": 50},
	"trial_taker": {"name": "Oathsworn", "desc": "Win every Oath trial", "stat": "trials", "n": 5},
}  # TUNING (not in GDD) every row
