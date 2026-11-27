## BossPoseData: which attack-pose sprite each stage boss shows in each attack
## pose (copied from Gravewatch, trimmed to Act I; GDD §7.2 "Every boss blow
## shows its strike pose"). Pose numbers: 0 walking, 1 winding up or casting,
## 2 the special stance, 3 the strike just landed. SpriteBank.draw_pose() draws
## "<still key>_<suffix>.png" for a pose listed here when that file exists, its
## feet on the still's feet, and the still otherwise. Ossuary Tactics has no
## bosses yet (M2 adds them and copies their pose art); the rows are kept so
## the boss agent only has to copy the PNGs. Purely visual. Data only.
class_name BossPoseData
extends RefCounted

## Still sprite key -> {pose number -> file suffix}. A pose missing here (or
## whose PNG is missing) shows the still.
const POSES: Dictionary = {
	"bosses/alaric": {1: "windup", 2: "charge", 3: "strike"},  # TUNING (not in GDD) hammer raised / shoulder charge / hammer slammed down
	"bosses/vael": {1: "windup", 2: "guard", 3: "strike"},  # TUNING (not in GDD) flaming sword raised / Shieldwall / cleave follow-through
	"bosses/seraphine": {1: "cast", 3: "cast"},  # TUNING (not in GDD) relic staff raised in a cast
}
