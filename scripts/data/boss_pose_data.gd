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
	"corsair/crow": {3: "strike"},  # TUNING (not in GDD) strike pose, Captain Crow: swinging his cutlass in a wide slash across his body (Gravewatch boss-poses)
	"corsair/marrec": {3: "strike"},  # TUNING (not in GDD) strike pose, Admiral Marrec: bringing his sabre down in a hard overhead chop (Gravewatch boss-poses)
	"corsair/vandermere": {3: "strike"},  # TUNING (not in GDD) strike pose, Captain Vandermere: a ghostly arm and spectral cutlass lunging forward out of the helm in a stab (Gravewatch boss-poses)
	"bosses/vargr": {3: "strike"},  # TUNING (not in GDD) strike pose, Vargr: mid-lunge (Gravewatch boss-poses)
	"bosses/isolde": {3: "strike"},  # TUNING (not in GDD) strike pose, Isolde Vane: thrusting one hand forward and casting a hex (Gravewatch boss-poses)
	"bosses/carmilla": {3: "strike"},  # TUNING (not in GDD) strike pose, Queen Carmilla: one clawed hand raked forward in a vicious swipe (Gravewatch boss-poses)
	"bosses/don_marrow": {3: "strike"},  # TUNING (not in GDD) Gravewatch: firing his rotary gun in a burst (also his sweep wind-up)
	"bosses/harrow": {2: "command", 3: "strike"},  # TUNING (not in GDD) Gravewatch: his command car (calls, the carpet line) / the hammer brought down
	"bosses/paragon": {3: "strike"},  # TUNING (not in GDD) Gravewatch: a punch thrown forward
	"bosses/kage": {3: "strike"},  # TUNING (not in GDD) Gravewatch: mid-slash lunge (also her shadow strike)
	"bosses/shogun": {3: "duel"},  # TUNING (not in GDD) Gravewatch: the low iai stance, blade drawn (every cut)
	"bosses/amaterasu": {1: "mirror", 3: "mirror"},  # TUNING (not in GDD) Gravewatch: the mirror raised (her beams and blows; DECISIONS Z9 there)
	"norse/hrimgar": {3: "strike"},  # TUNING (not in GDD) Gravewatch: swinging his greatsword in a heavy diagonal chop
	"norse/sigrun": {3: "strike"},  # TUNING (not in GDD) Gravewatch: thrusting her spear forward in a lunge
	"norse/odin": {3: "strike"},  # TUNING (not in GDD) Gravewatch: thrusting Gungnir forward in a lunge
	"norse/fenrir": {3: "strike"},  # TUNING (not in GDD) Gravewatch: lunging with jaws wide open, one paw raked forward
	"dynasty/anubis": {3: "strike"},  # TUNING (not in GDD) Gravewatch: swinging his weapon in a hard downward strike
	"dynasty/sekhmet": {3: "strike"},  # TUNING (not in GDD) Gravewatch: slashing forward with a clawed hand
	"dynasty/osiris": {3: "strike"},  # TUNING (not in GDD) Gravewatch: seated on his throne, leaning forward
	"dynasty/ammit": {3: "strike"},  # TUNING (not in GDD) Gravewatch: lunging with jaws wide open in a snapping bite
	"bosses/achilles": {1: "strike", 3: "strike"},  # TUNING (not in GDD) Gravewatch: the low spear lunge (his blows and the lunge's wind-up; the rage is its own still, bosses/achilles_rage)
	"bosses/zeus": {1: "cast", 3: "cast"},  # TUNING (not in GDD) Gravewatch: the thunderbolt raised (storms, the bolt, his blows; the true form is its own still, bosses/zeus_colossus)
	"bosses/hades": {1: "bident", 3: "bident"},  # TUNING (not in GDD) Gravewatch: the bident swept forward (fissures, calls, blows)
	"bosses/moloch": {3: "strike"},  # TUNING (not in GDD) Gravewatch: a massive fist slammed down
	"bosses/lilith": {3: "strike"},  # TUNING (not in GDD) Gravewatch: one clawed hand lashed forward (her demon form is its own still, bosses/lilith_demon)
	"bosses/morning_star": {3: "strike"},  # TUNING (not in GDD) Gravewatch: the burning blade swept forward (the Beast is its own still, bosses/morning_star_beast)
	"host/seraiel": {1: "raised", 3: "raised"},  # TUNING (not in GDD) Gravewatch: the sword raised overhead (the Sword, the Gate and every blow)
	"host/throne": {1: "open", 3: "strike"},  # TUNING (not in GDD) Gravewatch: the wheels parted, the Core open / the wheels thrust forward
	"host/voice": {1: "unveiled", 3: "strike"},  # TUNING (not in GDD) Gravewatch: the face wings lowered (Be Not Afraid) / wings flung forward
	"bosses/merrow": {1: "sermon", 3: "sermon"},  # TUNING (not in GDD) Gravewatch: preaching, arms raised (also every blow, DECISIONS Z9 there)
	"bosses/merrow_changed": {3: "strike"},  # TUNING (not in GDD) Gravewatch: the limbs lashing forward
	"bosses/archivist": {1: "cast", 2: "split", 3: "strike"},  # TUNING (not in GDD) Gravewatch: Recitation / Footnotes / the tome slammed down
	"bosses/vhalneth": {3: "strike"},  # TUNING (not in GDD) Gravewatch: her head lunging, the tentacle hair lashing
	"bosses/kestrel": {1: "aim", 3: "aim"},  # TUNING (not in GDD) Gravewatch: kneeling, rifle raised (also every blow; her blades are their own still)
	"bosses/motherboard": {1: "windup", 3: "strike"},  # TUNING (not in GDD) Gravewatch: crane arms raised / claws slammed down
	"bosses/deus_ex_machina": {1: "fire", 3: "fire"},  # TUNING (not in GDD) Gravewatch: the Walker firing (also every blow)
	"bosses/hive_mother": {1: "cast", 3: "strike"},  # TUNING (not in GDD) Necropathy: claws raised over the egg sac / thrust down (her Flight form is its own still, bosses/hive_mother_flight)
	"bosses/vrask_tal": {3: "strike"},  # TUNING (not in GDD) Gravewatch: the wrist blades lunging forward
	"bosses/harvester": {3: "strike"},  # TUNING (not in GDD) Gravewatch: the reaping arm swung (its true form is its own still, bosses/harvester_true)
	"primeval/scarmaw": {1: "leap", 3: "leap"},  # TUNING (not in GDD) Necropathy: crouched to spring / in the air (her leaps and her rakes)
	"primeval/ironbrow": {3: "strike"},  # TUNING (not in GDD) Gravewatch: the horns driven forward (the Break is its own still, primeval/ironbrow_broken)
	"primeval/gravejaw": {1: "roar", 3: "roar"},  # TUNING (not in GDD) Necropathy: jaws wide, head up (the Roar, the Bite and his blows)
	"wild/stag_king": {1: "horn", 3: "strike"},  # TUNING (not in GDD) Gravewatch: the horn raised (the Hunt) / antlers lowered in a goring thrust
	"wild/summer_queen": {1: "mask", 3: "strike"},  # TUNING (not in GDD) Gravewatch: behind her mask (the Masque) / one arm swept forward in petals
	"wild/green_mother": {1: "cast", 2: "burial", 3: "cast"},  # TUNING (not in GDD) Gravewatch: arms raised (the Turning, every blow) / hands to the earth (the Burial)
}
