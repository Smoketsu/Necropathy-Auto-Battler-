## PathData: the numbers and words of the choice before one fight a stage, the
## normal wave or Cursed Ground: a harder one that pays more (docs/ROADMAP.md
## phase 4; DECISIONS CG1-CG5). Data only: Paths (scripts/run/paths.gd) is the
## one reader of the rules, PathScreen of the words.
class_name PathData
extends RefCounted

## Wave of every stage that offers the choice. Range 1-9 (never the boss, 10).
const WAVE: int = 8  # TUNING (not in GDD)
## HP and damage multiplier of the foes under the "tough" curse. Range 1-3.
const TOUGH_MULT: float = 1.6  # TUNING (not in GDD)
## The same under the "rule" curse, on top of a second act's rule. Range 1-3.
const RULE_MULT: float = 1.45  # TUNING (not in GDD)
## Curses the offer picks from: "tough" (stronger foes) | "rule" (a second act's rule too).
const CURSES: Array[String] = ["tough", "rule"]  # TUNING (not in GDD)

## Reward id -> what a won cursed fight pays on top of the round. Keys:
##   name — how the card and the banner name it.
##   and exactly one of: boons (extra picks of 1 from 3), sigils (random sigils), bone (Bone).
const REWARDS: Dictionary = {
	"boon": {"name": "an extra boon", "boons": 1},  # TUNING (not in GDD)
	"sigils": {"name": "2 random sigils", "sigils": 2},  # TUNING (not in GDD)
	"bone": {"name": "25 Bone", "bone": 25},  # TUNING (not in GDD)
}

## Path id -> its card: name, icon (assets/sprites/icons/<icon>.png), accent (UiTheme button accent).
const PATHS: Dictionary = {
	"normal": {"name": "Quiet Graves", "icon": "relic_grave_lantern", "accent": ""},  # TUNING (not in GDD)
	"cursed": {"name": "Cursed Ground", "icon": "relic_black_banner", "accent": "crimson"},  # TUNING (not in GDD)
}
