## SpriteData: on-screen sizes for the optional sprite art (docs/art/ART_BIBLE.md).
## A sprite key is "<category>/<id>", matching res://assets/sprites/<category>/<id>.png.
## When a PNG exists, SpriteBank draws it instead of the code-drawn glyph, scaled
## so its height (in world px) is the value below. Keys without a file keep
## their glyph, so art can be added one piece at a time. Data only, no logic.
## The main-menu diorama's art (assets/sprites/menu/) needs no entry here: it
## is drawn through EnvironmentArt.texture(), always as grid art at its texel
## size (MenuBackdropData, docs/art/ART_BIBLE.md "Menu diorama").
class_name SpriteData
extends RefCounted

## Root folder of the in-game sprite PNGs (prepared by tools/prepare_sprite.py).
const ROOT: String = "res://assets/sprites/"

## Grid art (the true pixel-art pass): screen px per art px at the 1280x720
## layout, an integer. Owner decision (GDD §15.0 "Art pass grid: 1 art px = 1
## screen px"): 1, so the necromancer is a 56 art px drawing shown at 56 px
## (at 2 the 28 px version lost its skull pauldrons and staff skull). Storage
## contract with tools/prepare_sprite.py: a grid-art PNG for key K is exactly
## HEIGHTS[K] / ART_SCALE texels tall (every HEIGHTS value is even) and
## SpriteBank draws it ART_SCALE times its texel size through the sharp-pixel
## shader (SHARP_SHADER). A PNG taller than HEIGHTS[K] is a legacy placeholder
## (stored at 3x) and is still scaled smoothly to HEIGHTS[K].
const ART_SCALE: int = 1  # TUNING (not in GDD) GDD §15.0 "Art pass grid": 1 art px = 1 screen px (was 2)

## Shader that draws grid art sharp at any screen scale (crisp pixels, edges
## blended over SHARP_EDGE_SOFTNESS screen px; see the shader header).
const SHARP_SHADER: String = "res://scripts/fx/sharp_pixel.gdshader"

## Width (screen px, 0-1) of the blend at each art-pixel edge in the sharp-pixel
## shader: 0 = nearest (uneven pixels at fractional scales such as a 1080p
## window), 1 = soft. Owner pick from 1080p renders: 0.5 ("C2").
const SHARP_EDGE_SOFTNESS: float = 0.5  # TUNING (not in GDD) owner choice, 1080p comparison

## On-screen height in world px per sprite key (Necropathy ART_BIBLE.md manifest
## sizes). Ossuary Tactics copies only the keys whose art it has copied; a later
## agent adds a row here when it copies a unit's PNGs (missing keys draw at
## DEFAULT_HEIGHT, missing files draw nothing).
## Every value is even, so grid art is HEIGHTS / ART_SCALE whole art px tall
## (with ART_SCALE 1, the art px height equals this value).
const HEIGHTS: Dictionary = {
	"summons/warrior": 44.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/archer": 44.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/mage": 46.0,  # TUNING (not in GDD) art pass: 44 before; the orb staff rises above the hood (body ~44)
	"summons/mender": 52.0,  # TUNING (not in GDD) art pass: 44 before; the halo floats above the hood (body ~44)
	"summons/warder": 48.0,  # TUNING (not in GDD) art pass: 44 before; the ward sigil is raised above the hood (body ~44)
	"enemies/recruit": 50.0,  # TUNING (not in GDD) art pass: 40 before; his spear rises above the helmet, so 50 gives a ~40 px body (fodder tier)
	"enemies/footman": 48.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"enemies/archer": 50.0,  # TUNING (not in GDD) art pass: 40 before; the longbow rises above the hood (body ~40)
	"enemies/chaplain": 42.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"enemies/purifier": 44.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"enemies/templar": 78.0,  # TUNING (not in GDD) art pass: 52 before; the upright lance rises well above the helm (body ~52)
	"summons/bone_hound": 32.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/rogue": 44.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/abomination": 88.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/gargoyle": 56.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/frost_wraith": 48.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/banshee": 48.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/corpse_catapult": 56.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"enemies/shieldbearer": 56.0,  # TUNING (not in GDD) Gravewatch art pass size
	"enemies/banner_bearer": 84.0,  # TUNING (not in GDD) Gravewatch art pass size (the banner rises far above the head)
	"enemies/halberdier": 60.0,  # TUNING (not in GDD) Gravewatch art pass size
	"enemies/battle_sister": 52.0,  # TUNING (not in GDD) Gravewatch art pass size
	"enemies/sanctified_sentinel": 72.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"enemies/radiant_inquisitor": 68.0,  # TUNING (not in GDD) Gravewatch art pass size
	"enemies/high_confessor": 64.0,  # TUNING (not in GDD) Gravewatch art pass size
	"enemies/sun_paladin": 70.0,  # TUNING (not in GDD) Gravewatch art pass size
	"enemies/inquisitor": 64.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"enemies/cathedral_guardian": 140.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"bosses/alaric_windup": 177.0,  # TUNING (not in GDD) boss attack pose (hammer raised overhead; BossPoseData)
	"bosses/alaric_charge": 117.0,  # TUNING (not in GDD) boss attack pose (shoulder charge)
	"bosses/alaric_strike": 108.0,  # TUNING (not in GDD) boss attack pose (hammer slammed down)
	"bosses/vael_windup": 133.0,  # TUNING (not in GDD) boss attack pose (flaming sword raised)
	"bosses/vael_guard": 104.0,  # TUNING (not in GDD) boss attack pose (Shieldwall crouch)
	"bosses/vael_strike": 118.0,  # TUNING (not in GDD) boss attack pose (cleave follow-through)
	"bosses/seraphine_cast": 156.0,  # TUNING (not in GDD) boss attack pose (relic staff raised)
	"bosses/alaric": 120.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"bosses/vael": 120.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"bosses/seraphine": 130.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	# --- Acts II-III (Gravewatch art pass sizes) and their unit unlocks ---
	"corsair/deckhand": 40.0,  # TUNING (not in GDD) a DECKHAND, male; walk strip
	"corsair/musketeer": 42.0,  # TUNING (not in GDD) a MUSKETEER, male; walk strip
	"corsair/powder_runner": 40.0,  # TUNING (not in GDD) a POWDER RUNNER, male; walk strip
	"corsair/swashbuckler": 44.0,  # TUNING (not in GDD) a SWASHBUCKLER, female; walk strip; bust rig + idle strip
	"corsair/grappler": 42.0,  # TUNING (not in GDD) a GRAPPLER, male; walk strip
	"corsair/gunnery_mate": 42.0,  # TUNING (not in GDD) a GUNNERY MATE, female; walk strip; bust rig + idle strip
	"corsair/boatswain": 42.0,  # TUNING (not in GDD) a BOATSWAIN, male; walk strip
	"corsair/voodoo_navigator": 44.0,  # TUNING (not in GDD) a VOODOO NAVIGATOR, female; walk strip; bust rig + idle strip
	"corsair/boarding_bruiser": 56.0,  # TUNING (not in GDD) a BOARDING BRUISER, male; walk strip
	"corsair/hull_crab": 44.0,  # TUNING (not in GDD) a GIANT HULL CRAB, creature (a hover still: 2 empty rows above and below the art for the bob; hover strip)
	"corsair/sea_serpent": 56.0,  # TUNING (not in GDD) a SEA SERPENT, creature (a hover still: 2 empty rows above and below the art for the bob; hover strip)
	"corsair/bosun_gorran": 64.0,  # TUNING (not in GDD) BOSUN GORRAN, male; walk strip
	"corsair/old_hollow_eye": 76.0,  # TUNING (not in GDD) OLD HOLLOW-EYE, creature (a hover still: 2 empty rows above and below the art for the bob; hover strip)
	"corsair/ghost_bosun": 48.0,  # TUNING (not in GDD) THE GHOST BOSUN, male; walk strip
	"corsair/crow": 88.0,  # TUNING (not in GDD) CAPTAIN EZEKIEL CROW, male; walk strip
	"corsair/crow_strike": 86.0,  # TUNING (not in GDD) boss attack pose (strike: swinging his cutlass in a wide slash across his body; BossPoseData 3): body as tall as the still; the pose sets the height
	"corsair/marrec": 92.0,  # TUNING (not in GDD) ADMIRAL ISABEAU MARREC, female; walk strip; bust rig + idle strip
	"corsair/marrec_strike": 94.0,  # TUNING (not in GDD) boss attack pose (strike: bringing his sabre down in a hard overhead chop; BossPoseData 3): body as tall as the still; the pose sets the height
	"corsair/vandermere": 100.0,  # TUNING (not in GDD) CAPTAIN CORNELIUS VANDERMERE, male (a hover still: 2 empty rows above and below the art for the bob; hover strip)
	"corsair/vandermere_strike": 87.0,  # TUNING (not in GDD) boss attack pose (strike: a ghostly arm and spectral cutlass lunging forward out of the helm in a stab; BossPoseData 3): body as tall as the still; the pose sets the height
	"court/blood_thrall": 30.0,  # TUNING (not in GDD) fodder: a hunched, bitten servant in torn peasant clothes, body ~30
	"court/vampire_bat": 22.0,  # TUNING (not in GDD) fodder flier: body ~20 + two empty rows on top for the hover bob, the wings spread wide
	"court/blood_knight": 54.0,  # TUNING (not in GDD) soldier tier: body ~50, the crest above, the halberd held upright
	"court/werewolf": 52.0,  # TUNING (not in GDD) heavy tier, human hunter form: body ~48, the crossbow held forward
	"court/werewolf_beast": 84.0,  # TUNING (not in GDD) heavy tier, the transformed beast (Demon Brute 84): hunched, the ears and claws
	"court/vampire_noble": 56.0,  # TUNING (not in GDD) elite tier, female (figure redesign at the approved level; 56 as the succubus): body ~52, the high collar above; she glides, the bust and hip box sway in the glide strip
	"court/ghoul": 38.0,  # TUNING (not in GDD) pack fodder: a gaunt grey corpse-eater, hunched and walking, big head carried forward (raised 30 -> 38 so its face reads)
	"court/old_greymane": 96.0,  # TUNING (not in GDD) miniboss tier: a huge grey-maned wolf-man (the werewolf beast 84), the scarred mane above
	"court/crimson_witch": 52.0,  # TUNING (not in GDD) support tier, female (figure redesign): body ~44, the pointed hat above; bust rig, idle strip
	"court/bloated_thrall": 60.0,  # TUNING (not in GDD) heavy tier: a vast pale belly on short legs
	"court/bog_mother": 110.0,  # TUNING (not in GDD) miniboss tier (the Gatekeeper 108), female: a vast drowned witch, the root crown above; she glides (wades)
	"court/chiropteran": 50.0,  # TUNING (not in GDD) elite tier, male bat-man: body ~44, the wings spread wide and the ears above (it glides)
	"court/chiropteran_king": 96.0,  # TUNING (not in GDD) miniboss tier (the Fallen Seraph General 92): a giant bat-man, the bone crown and the wings above
	"bosses/vargr": 120.0,  # TUNING (not in GDD) boss tier: the black wolf king, red cloak and iron crown (Moloch 124)
	"bosses/vargr_strike": 100.0,  # TUNING (not in GDD) boss attack pose (strike: mid-lunge; BossPoseData 3): body as tall as the still; the pose sets the height
	"bosses/isolde": 104.0,  # TUNING (not in GDD) boss tier, female (figure redesign): body ~86, the tall hat with its crescent above (Lilith 112); her sisters wear it tinted
	"bosses/isolde_strike": 94.0,  # TUNING (not in GDD) boss attack pose (strike: thrusting one hand forward and casting a hex; BossPoseData 3): body as tall as the still; the pose sets the height
	"bosses/carmilla": 64.0,  # TUNING (not in GDD) boss tier, female (the figure style at its limit, the Countess's 56 and up): body ~58, the crown above; she glides, the bust and hip box sway in the glide strip
	"bosses/carmilla_strike": 57.0,  # TUNING (not in GDD) boss attack pose (strike: one clawed hand raked forward in a vicious swipe; BossPoseData 3): body as tall as the still; the pose sets the height
	"bosses/elder": 120.0,  # TUNING (not in GDD) boss tier, bigger: the first vampire, hunched, the great bat wings above
	"bosses/elder_vampire": 120.0,  # TUNING (not in GDD) boss tier, the Elder's first form: a tall regal vampire lord in a long black coat, no wings (the bat-winged "bosses/elder" is his second form)
	"summons/powder_wraith": 44.0,  # TUNING (not in GDD) a POWDER WRAITH, undead skeleton; walk strip
	"summons/blood_spawn": 40.0,  # TUNING (not in GDD) a light summon (Rogue 38): a gaunt crouching brawler
	"summons/fallen_seraph": 52.0,  # TUNING (not in GDD) ART_BIBLE manifest size (body ~46, the halo above)
	"summons/bone_golem": 80.0,  # TUNING (not in GDD) lead brief 72-80; one huge skull for a torso on stumpy legs (84 wide, wave 2 art review), drawn up to x1.25 by Ossuary Hunger
	# Acts IV-V (the Last Line, the Shogunate): Gravewatch art pass sizes, copied with their art.
	"city/atlas": 54.0,  # TUNING (not in GDD) elite Super, male strongman: broad and tall (Blitz 44)
	"city/attack_helicopter": 44.0,  # TUNING (not in GDD) a flying vehicle facing right (40 art px and 2 empty rows above and below for the hover bob): about 84 long with the tail boom, the rotor disc on top; hover strip
	"city/aurora": 48.0,  # TUNING (not in GDD) elite Super, female (figure redesign): body ~44, the hair and cape above; she hovers (glide strip, bust and hip box sway)
	"city/big_sal": 52.0,  # TUNING (not in GDD) miniboss tier on foot, male: a huge enforcer in a pinstripe suit, the sledgehammer above his shoulder
	"city/blitz": 44.0,  # TUNING (not in GDD) the reference Super, male: a sprinting speedster with a winged helmet; dash strip
	"city/conscript": 32.0,  # TUNING (not in GDD) army fodder (the rifleman 40, the thug 30): the bayonet above
	"city/field_medic": 44.0,  # TUNING (not in GDD) support tier, female (figure redesign, clothed): the ponytail above; bust rig, `swish`, idle strip
	"city/gang_gunner": 30.0,  # TUNING (not in GDD) ranged gang fodder: two pistols held out sideways (about 38 wide with the muzzle flashes)
	"city/machine_gunner": 40.0,  # TUNING (not in GDD) heavy ranged soldier, male: kneeling behind a belt-fed gun (about 46 wide with the gun and bipod)
	"city/mammoth": 60.0,  # TUNING (not in GDD) miniboss tier: the super-heavy tank, two turrets, about 108 long (the tank 78); drive strip
	"city/nightjar": 48.0,  # TUNING (not in GDD) elite Super, male vigilante: the cowl and the spread cloak
	"city/rifleman": 40.0,  # TUNING (not in GDD) army ranged soldier: olive drab, helmet, a rifle at the shoulder
	"city/riot_cop": 44.0,  # TUNING (not in GDD) soldier tier: black riot armour behind a tall clear shield (the shield is an armour_front, drawn on the right)
	"city/squad_car": 32.0,  # TUNING (not in GDD) a police car, drawn from above-front facing right: 64 wide x 32 high (the brief\'s ~64 is its length); drive strip
	"city/street_thug": 30.0,  # TUNING (not in GDD) gang fodder: a hooded man with a raised bat, body ~30
	"city/swat_breacher": 44.0,  # TUNING (not in GDD) soldier tier: helmet, visor, vest, a shotgun across the body
	"city/tank": 52.0,  # TUNING (not in GDD) army vehicle, drawn from above-front facing right: about 78 wide x 52 high (the brief\'s ~80 is its length; the antenna and turret on top); drive strip
	"shogunate/ashigaru": 46.0,  # TUNING (not in GDD) fodder: body ~32 (hat to sandals), the long yari rising far above the hat
	"shogunate/general_left": 100.0,  # TUNING (not in GDD) miniboss tier: the huge black war horse and the antler crest
	"shogunate/hatamoto": 72.0,  # TUNING (not in GDD) elite tier: body ~46, the tall white sashimono banner rising far above the helmet
	"shogunate/kappa": 34.0,  # TUNING (not in GDD) fodder: a squat river imp, the water dish on top
	"shogunate/kiba_musha": 60.0,  # TUNING (not in GDD) a horse and rider, about 1.2 x as long as tall
	"shogunate/kirin": 96.0,  # TUNING (not in GDD) miniboss tier: a tall beast, the horn and mane on top
	"shogunate/kitsune": 52.0,  # TUNING (not in GDD) support tier: body ~44, her ears and tails above (the figure redesign)
	"shogunate/kunoichi": 52.0,  # TUNING (not in GDD) elite tier (elites are also drawn larger): body ~46, the hair knot and scarf above
	"shogunate/ninja": 40.0,  # TUNING (not in GDD) soldier tier, a crouching figure
	"shogunate/oni": 80.0,  # TUNING (not in GDD) night heavy tier (60-72 and up): a huge red ogre, the horns and the club
	"shogunate/onryo": 36.0,  # TUNING (not in GDD) night fodder: a floating ghost (34) + two empty rows on top for the hover bob (walk_cycle.py "hover")
	"shogunate/samurai": 56.0,  # TUNING (not in GDD) soldier tier: body ~50, the crescent crest above
	"shogunate/shuten_doji": 112.0,  # TUNING (not in GDD) miniboss tier (104+, Polyphemus 112): the Oni King, the barrel on his shoulder
	"shogunate/sohei": 56.0,  # TUNING (not in GDD) soldier tier: body ~46, the naginata's blade above
	"shogunate/teppo_gunner": 46.0,  # TUNING (not in GDD) ranged soldier: body ~44, the arquebus held level
	"bosses/don_marrow": 72.0,  # TUNING (not in GDD) boss tier, male: the Kingpin in a white suit, a gold cane and a gold minigun (body radius 18, drawn larger)
	"bosses/don_marrow_strike": 67.0,  # TUNING (not in GDD) boss attack pose (strike: firing his big rotary gun forward in a blazing burst with a muzzle flash; BossPoseData 3): body as tall as the still; the pose sets the height
	"bosses/harrow": 72.0,  # TUNING (not in GDD) boss tier, male: General Harrow in olive power armour, the hammer on his shoulder (drawn larger than his 30 px body)
	"bosses/harrow_strike": 90.0,  # TUNING (not in GDD) boss attack pose (strike: bringing his huge hammer down in a crushing overhead blow; BossPoseData 3): body as tall as the still; the pose sets the height
	"bosses/harrow_command": 60.0,  # TUNING (not in GDD) boss tier: his six-wheeled command car, the General in the roof hatch (phase 1)
	"bosses/paragon": 64.0,  # TUNING (not in GDD) boss tier, male: the strongest man alive, the cape behind
	"bosses/paragon_strike": 56.0,  # TUNING (not in GDD) boss attack pose (strike: throwing a powerful punch forward; BossPoseData 3): body as tall as the still; the pose sets the height
	"bosses/kage": 64.0,  # TUNING (not in GDD) boss tier for a slender figure (a ninja grandmaster, not a giant): body ~58, the hair and scarf above; her clones wear it
	"bosses/kage_strike": 55.0,  # TUNING (not in GDD) boss attack pose (strike: mid-slash lunging forward with a blade thrust out in a quick cut; BossPoseData 3): body as tall as the still; the pose sets the height
	"bosses/shogun": 116.0,  # TUNING (not in GDD) boss tier: the crescent crest and the raised war fan (Achilles 120)
	"bosses/shogun_duel": 100.0,  # TUNING (not in GDD) duel pose: low iai stance, the blade drawn level (BossPoseData 3)
	"bosses/amaterasu": 116.0,  # TUNING (not in GDD) boss tier: a goddess, her sun crown and mirror above
	"bosses/amaterasu_mirror": 112.0,  # TUNING (not in GDD) attack pose (BossPoseData 1): the mirror raised high
	"summons/fallen_hero": 46.0,  # TUNING (not in GDD) a raised Super (male): the tattered cape behind
	"summons/bound_oni": 60.0,  # TUNING (not in GDD) a heavy summon (Abomination ~56), the horns and kanabō above
	# Part I systems: evolved units (EvolutionData) and Commanders (CommanderData), copied from Necropathy.
	"summons/death_knight": 52.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/gravebow": 54.0,  # TUNING (not in GDD) Necropathy art pass size
	"summons/lich": 52.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/bone_colossus": 100.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/shadow_reaper": 48.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/cathedral_horror": 64.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/winter_revenant": 56.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/hellhound": 40.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/keening_lady": 56.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/ossuary_engine": 72.0,  # TUNING (not in GDD) ART_BIBLE manifest size
	"summons/bishop": 64.0,  # TUNING (not in GDD) Necropathy art pass size (the halo above the mitre)
	"player/necromancer": 56.0,  # TUNING (not in GDD) ART_BIBLE manifest size (the Gravecaller)
	"player/bone_oracle": 54.0,  # TUNING (not in GDD) Necropathy art pass size
	"player/fallen_confessor": 48.0,  # TUNING (not in GDD) Necropathy art pass size
	"player/carrion_lord": 52.0,  # TUNING (not in GDD) Necropathy art pass size
	"player/plague_scholar": 48.0,  # TUNING (not in GDD) Necropathy art pass size
	"player/barrow_warden": 59.0,  # TUNING (not in GDD) Necropathy art pass size
	"player/umbral_warden": 63.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/voidcaller": 53.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/doomsayer": 53.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/soulbinder": 61.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/wither_witch": 48.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/grave_herald": 62.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/marooned_quartermaster": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/corsair_queen": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/ghost_helmsman": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/moon_huntress": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/hedge_witch": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/dhampir": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/undertaker": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/fallen_sergeant": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/revenant_heroine": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/grave_kunoichi": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/ronin_revenant": 58.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/shrine_maiden": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/rune_seer": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/shield_maiden_hero": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/berserker_hero": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/the_embalmer": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/lion_priestess": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/pharaohs_shade": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/doomed_prophetess": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/oathbreaker": 58.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/ferrywoman": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/furnace_priest": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/succubus_queen": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/fallen_saint": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/fallen_herald": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/blind_saint": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/the_unveiled": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/brine_widow": 58.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/heretic_scribe": 60.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/tide_widow": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/lightning_abbess": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/marionette": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/rust_prophet": 58.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/broodbound": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/blooded": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/starborn": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/fern_huntress": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/herd_warden": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/skywatcher": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/horned_herald": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/changeling_princess": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	"player/gravegardener": 56.0,  # TUNING (not in GDD) Necropathy art pass size (Commander)
	# Acts VI-VII (the Hall of the Slain, the Necropolis Dynasty) and the Part I evolutions: heights copied from Gravewatch.
	"norse/barrow_wight": 56.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/berserker": 50.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/draugr": 42.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/draugr_female": 42.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/einherjar": 46.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/einherjar_champion": 60.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/fenrir": 80.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/fenrir_strike": 85.0,  # TUNING (not in GDD) boss attack pose (strike: lunging forward with jaws wide open to bite and one front paw raked forward; BossPoseData 3): body as tall as the still; the pose sets the height
	"norse/fire_giant": 80.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/frost_giant": 72.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/hrimgar": 88.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/hrimgar_strike": 79.0,  # TUNING (not in GDD) boss attack pose (strike: swinging his greatsword in a heavy diagonal chop; BossPoseData 3): body as tall as the still; the pose sets the height
	"norse/odin": 72.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/odin_strike": 56.0,  # TUNING (not in GDD) boss attack pose (strike: thrusting his spear Gungnir forward in a lunge; BossPoseData 3): body as tall as the still; the pose sets the height
	"norse/raider": 40.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/raven": 18.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/seer": 46.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/shield_maiden": 44.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/sigrun": 80.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/sigrun_strike": 57.0,  # TUNING (not in GDD) boss attack pose (strike: thrusting her spear forward in a lunge; BossPoseData 3): body as tall as the still; the pose sets the height
	"norse/skald": 44.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/valkyrie": 52.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"norse/wolf_of_the_wastes": 26.0,  # TUNING (not in GDD) Hall of the Slain art, on-screen height in px
	"dynasty/ammit": 44.0,  # TUNING (not in GDD) boss, a monster: crocodile jaws, lion front, hippo rump (about 76 wide)
	"dynasty/ammit_strike": 52.0,  # TUNING (not in GDD) boss attack pose (strike: lunging forward with jaws wide open in a snapping bite; BossPoseData 3): body as tall as the still; the pose sets the height
	"dynasty/anubis": 90.0,  # TUNING (not in GDD) boss, male god: jackal head, crook staff (about 56 wide)
	"dynasty/anubis_strike": 89.0,  # TUNING (not in GDD) boss attack pose (strike: swinging his weapon in a hard downward strike; BossPoseData 3): body as tall as the still; the pose sets the height
	"dynasty/bastet_hunter": 44.0,  # TUNING (not in GDD) Dynasty elite, female (figure redesign): black cat mask, twin daggers; bust rig, idle strip (about 28 wide)
	"dynasty/canopic_jar": 30.0,  # TUNING (not in GDD) Dynasty structure: a sandstone jar with a jackal-head lid (no walk strip) (about 18 wide)
	"dynasty/crocodile_warden": 50.0,  # TUNING (not in GDD) Dynasty heavy, male: crocodile head, rising from sand (about 36 wide)
	"dynasty/devourers_whelp": 36.0,  # TUNING (not in GDD) Hall of Two Truths miniboss, a creature: crocodile head, lion body, hippo rump (about 60 wide)
	"dynasty/embalmer": 44.0,  # TUNING (not in GDD) Dynasty support, female (figure redesign): white wrap, a jar; bust rig, idle strip (about 22 wide)
	"dynasty/heka_priest": 46.0,  # TUNING (not in GDD) Dynasty support, male: leopard-skin sash, a glowing gold glyph staff (about 36 wide)
	"dynasty/jackal_warrior": 48.0,  # TUNING (not in GDD) Dynasty elite, male: jackal head, spear (about 30 wide)
	"dynasty/khopesh_guard": 46.0,  # TUNING (not in GDD) Dynasty soldier, male: striped headcloth and a khopesh (about 28 wide)
	"dynasty/lion_warden": 80.0,  # TUNING (not in GDD) Necropolis / Temple miniboss, male: a stone lion-headed warrior with a slab shield (about 60 wide)
	"dynasty/mummy": 40.0,  # TUNING (not in GDD) Dynasty fodder, male: a wrapped shambler (about 30 wide)
	"dynasty/mummy_female": 40.0,  # TUNING (not in GDD) Dynasty fodder, female (figure redesign, wrappings cover chest and hips): a faster walker; bust rig, idle strip (about 24 wide)
	"dynasty/nile_archer": 44.0,  # TUNING (not in GDD) Dynasty ranged, female (figure redesign): linen dress, bow; bust rig, idle strip (about 32 wide)
	"dynasty/osiris": 96.0,  # TUNING (not in GDD) boss, male god seated on his throne (still only, no strip) (about 46 wide)
	"dynasty/osiris_strike": 84.0,  # TUNING (not in GDD) boss attack pose (strike: staying seated on his throne but leaning forward; BossPoseData 3): body as tall as the still; the pose sets the height
	"dynasty/sand_colossus": 84.0,  # TUNING (not in GDD) Dynasty miniboss kind: a huge sandstone statue king (about 44 wide)
	"dynasty/scarab_swarm": 38.0,  # TUNING (not in GDD) Dynasty fodder swarm, creatures: a lapis-blue scarab cluster (about 34 wide)
	"dynasty/sekhmet": 92.0,  # TUNING (not in GDD) boss, female goddess (figure redesign): lioness head and sun disc, red gown; bust rig, idle strip (about 52 wide)
	"dynasty/sekhmet_strike": 73.0,  # TUNING (not in GDD) boss attack pose (strike: slashing forward with a clawed hand or blade; BossPoseData 3): body as tall as the still; the pose sets the height
	"dynasty/ushabti_statue": 46.0,  # TUNING (not in GDD) Dynasty heavy, a stone servant statue (no sex) (about 20 wide)
	"summons/draugr_thane": 54.0,  # TUNING (not in GDD) Hall of the Slain art (the finale summon class; moved from norse/ by the Vigrid stage agent: summons draw from summons/), on-screen height in px
	"summons/barrow_king": 62.0,  # TUNING (not in GDD) Hall of the Slain art (its evolution; moved from norse/), on-screen height in px
	"summons/ushabti_sentinel": 46.0,  # TUNING (not in GDD) summon class, the necromancer's stone servant (no sex) (about 20 wide)
	"summons/eternal_guard": 58.0,  # TUNING (not in GDD) its evolution: a taller gold-trimmed stone guardian (about 32 wide)
	"summons/magazine_lord": 52.0,  # TUNING (not in GDD) a MAGAZINE LORD, undead skeleton; walk strip
	"summons/nosferatu": 52.0,  # TUNING (not in GDD) its evolution, taller
	"summons/ossuary_titan": 104.0,  # TUNING (not in GDD) its evolution, the tallest summon (Bone Colossus 100); the crowned huge-skull torso (108 wide)
	"summons/ruin_seraph": 60.0,  # TUNING (not in GDD) ART_BIBLE manifest size (body ~52, the thorn halo above)
	# Acts VIII-IX (the Olympian Republic, the Inferno) and their act units, copied from Gravewatch: grid art, height = the PNG's.
	"inferno/damned": 30.0,  # TUNING (not in GDD) Gravewatch art pass size
	"inferno/demon_brute": 84.0,  # TUNING (not in GDD) Gravewatch art pass size
	"inferno/fallen_angel": 60.0,  # TUNING (not in GDD) Gravewatch art pass size
	"inferno/gatekeeper": 108.0,  # TUNING (not in GDD) Gravewatch art pass size
	"inferno/hell_knight": 54.0,  # TUNING (not in GDD) Gravewatch art pass size
	"inferno/imp": 32.0,  # TUNING (not in GDD) Gravewatch art pass size
	"inferno/lava_hound": 30.0,  # TUNING (not in GDD) Gravewatch art pass size
	"inferno/lilim_witch": 56.0,  # TUNING (not in GDD) Gravewatch art pass size
	"inferno/pit_cultist": 46.0,  # TUNING (not in GDD) Gravewatch art pass size
	"inferno/seraph_general": 92.0,  # TUNING (not in GDD) Gravewatch art pass size
	"inferno/succubus": 56.0,  # TUNING (not in GDD) Gravewatch art pass size
	"inferno/twin_agrat": 62.0,  # TUNING (not in GDD) Gravewatch art pass size
	"inferno/twin_naamah": 62.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/amazon": 70.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/ares": 96.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/bronze_titan": 96.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/centaur_archer": 60.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/cerberus": 92.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/cyclops": 70.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/gorgon": 54.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/hero": 58.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/hoplite": 56.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/legionary": 56.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/moon_hound": 30.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/polyphemus": 112.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/shade_archer": 40.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/shade_of_dead": 36.0,  # TUNING (not in GDD) Gravewatch art pass size
	"pantheon/wolf_of_rome": 36.0,  # TUNING (not in GDD) Gravewatch art pass size
	"bosses/achilles": 120.0,  # TUNING (not in GDD) Gravewatch art pass size
	"bosses/achilles_strike": 80.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/achilles_rage": 120.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/zeus": 124.0,  # TUNING (not in GDD) Gravewatch art pass size
	"bosses/zeus_cast": 128.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/zeus_colossus": 176.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/hades": 116.0,  # TUNING (not in GDD) Gravewatch art pass size
	"bosses/hades_bident": 108.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/moloch": 124.0,  # TUNING (not in GDD) Gravewatch art pass size
	"bosses/moloch_strike": 123.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/lilith": 112.0,  # TUNING (not in GDD) Gravewatch art pass size
	"bosses/lilith_strike": 104.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/lilith_demon": 124.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/morning_star": 116.0,  # TUNING (not in GDD) Gravewatch art pass size
	"bosses/morning_star_strike": 96.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/morning_star_beast": 140.0,  # TUNING (not in GDD) boss attack / form art
	"summons/myrmidon_shade": 46.0,  # TUNING (not in GDD) a summon
	"summons/legion_of_tartarus": 54.0,  # TUNING (not in GDD) a summon
	"summons/bound_succubus": 52.0,  # TUNING (not in GDD) a summon
	"summons/lilim_matriarch": 62.0,  # TUNING (not in GDD) a summon
	"summons/archfiend": 62.0,  # TUNING (not in GDD) a summon
	"summons/prince_of_hell": 72.0,  # TUNING (not in GDD) a summon
	"summons/black_paragon": 54.0,  # TUNING (not in GDD) a summon
	"summons/oni_lord": 70.0,  # TUNING (not in GDD) a summon
	# Act X, the Celestial Host (assets/sprites/host/, copied from Gravewatch; heights as there).
	"host/lesser_light": 24.0,  # TUNING (not in GDD) Host fodder, an orb of light; 2 empty rows on top for the hover bob
	"host/virtue": 48.0,  # TUNING (not in GDD) Host soldier: silver spearman, mirror mask, four wings
	"host/power": 48.0,  # TUNING (not in GDD) Host soldier: silver armour, a blade of white flame (bust rig, idle strip)
	"host/choir_angel": 48.0,  # TUNING (not in GDD) Host support: pale-blue robes, singing (glide and idle strips)
	"host/herald": 48.0,  # TUNING (not in GDD) Host support: a long silver trumpet
	"host/dominion": 54.0,  # TUNING (not in GDD) Host elite: sceptre and a crown of light rings
	"host/judge": 56.0,  # TUNING (not in GDD) Judgment's elite: sword and scales held high
	"host/cherub": 58.0,  # TUNING (not in GDD) Host guardian: four faces, four wings full of eyes, a flaming sword
	"host/ophan": 52.0,  # TUNING (not in GDD) Host guardian: a burning wheel within a wheel (roll strip)
	"host/cherub_of_the_gate": 78.0,  # TUNING (not in GDD) Silver Stair miniboss: a larger Cherub
	"host/dominion_of_the_spheres": 70.0,  # TUNING (not in GDD) Wheel of Thrones miniboss: a larger Dominion among crystal rings
	"host/herald_of_the_seventh_trumpet": 70.0,  # TUNING (not in GDD) Empyrean miniboss: a larger Herald with a great trumpet
	"host/seraiel": 96.0,  # TUNING (not in GDD) Silver Stair boss: a towering four-winged archangel, a flaming white sword
	"host/seraiel_raised": 96.0,  # TUNING (not in GDD) attack pose (BossPoseData 1 / 3): the sword raised overhead
	"host/throne": 96.0,  # TUNING (not in GDD) Wheel of Thrones boss: a colossal wheel within a wheel (roll strip)
	"host/throne_open": 96.0,  # TUNING (not in GDD) attack pose (BossPoseData 1): the wheels parted, the Core open
	"host/throne_strike": 93.0,  # TUNING (not in GDD) strike pose (BossPoseData 3): wheels spun hard, thrusting forward
	"host/voice": 106.0,  # TUNING (not in GDD) Empyrean boss: six wings of light in a white rose (glide strip)
	"host/voice_unveiled": 104.0,  # TUNING (not in GDD) attack pose (BossPoseData 1): face wings lowered (Be Not Afraid)
	"host/voice_strike": 94.0,  # TUNING (not in GDD) strike pose (BossPoseData 3): wings flung forward in a blasting burst
	"summons/bound_ophan": 30.0,  # TUNING (not in GDD) Act X class: a wheel of bone with soul-teal eyes (roll strip)
	"summons/throne_of_bones": 44.0,  # TUNING (not in GDD) its evolution: a double wheel of bone in soul-teal fire (roll strip)
	# Acts XI-XII (the Ancient Eye, the Electronic Empire): Gravewatch art pass sizes (DECISIONS A11-3, A12-3).
	"eye/eye_initiate": 46.0,  # TUNING (not in GDD) Gravewatch: a hunched cultist
	"eye/eye_chanter": 64.0,  # TUNING (not in GDD) Gravewatch: squad leader with the eye staff
	"eye/deep_kin": 56.0,  # TUNING (not in GDD) Gravewatch: a bruiser of the deep
	"eye/tide_caller": 54.0,  # TUNING (not in GDD) Gravewatch: the conch staff above
	"eye/netcaster": 50.0,  # TUNING (not in GDD) Gravewatch soldier tier
	"eye/harbourmaster": 124.0,  # TUNING (not in GDD) Gravewatch miniboss tier
	"eye/scribe": 48.0,  # TUNING (not in GDD) Gravewatch soldier tier
	"eye/ink_wraith": 44.0,  # TUNING (not in GDD) Gravewatch floating flanker
	"eye/spore_pilgrim": 50.0,  # TUNING (not in GDD) Gravewatch soldier tier
	"eye/gibbering_mass": 60.0,  # TUNING (not in GDD) Gravewatch heavy tier
	"eye/gibbering_lesser": 44.0,  # TUNING (not in GDD) the first split
	"eye/gibbering_least": 32.0,  # TUNING (not in GDD) the last split
	"eye/librarian": 110.0,  # TUNING (not in GDD) Gravewatch miniboss tier
	"eye/eye_siren": 56.0,  # TUNING (not in GDD) Gravewatch elite caster
	"eye/eye_spawn": 66.0,  # TUNING (not in GDD) Gravewatch heavy tier
	"eye/eye_hierophant": 64.0,  # TUNING (not in GDD) Gravewatch elite leader
	"eye/grand_hierophant": 128.0,  # TUNING (not in GDD) Gravewatch miniboss tier
	"eye/vhalneth_arm": 124.0,  # TUNING (not in GDD) Gravewatch: an arm rearing out of the surf
	"bosses/merrow": 130.0,  # TUNING (not in GDD) Gravewatch: Abbot Merrow, robed
	"bosses/merrow_sermon": 150.0,  # TUNING (not in GDD) boss attack pose (arms raised)
	"bosses/merrow_changed": 136.0,  # TUNING (not in GDD) after the Change
	"bosses/merrow_changed_strike": 120.0,  # TUNING (not in GDD) boss attack pose (lunging lash)
	"bosses/archivist": 130.0,  # TUNING (not in GDD) Gravewatch boss tier
	"bosses/archivist_cast": 152.0,  # TUNING (not in GDD) boss attack pose (Recitation)
	"bosses/archivist_split": 134.0,  # TUNING (not in GDD) boss attack pose (Footnotes)
	"bosses/archivist_strike": 124.0,  # TUNING (not in GDD) boss attack pose (the tome slammed)
	"bosses/vhalneth": 150.0,  # TUNING (not in GDD) Gravewatch: her face, eyes open
	"bosses/vhalneth_strike": 142.0,  # TUNING (not in GDD) boss attack pose (the head lunging)
	"bosses/vhalneth_waking": 156.0,  # TUNING (not in GDD) her face risen, roaring
	"summons/spawn_of_the_deep": 60.0,  # TUNING (not in GDD) Gravewatch heavy summon
	"summons/leviathan": 76.0,  # TUNING (not in GDD) its evolution, bigger
	"summons/drowned_thrall_ally": 44.0,  # TUNING (not in GDD) a Drowned Thrall (the Claims' fallback look)
	"empire/scout_drone": 32.0,  # TUNING (not in GDD) Gravewatch: a small flying drone
	"empire/kill_drone": 32.0,  # TUNING (not in GDD) Gravewatch: the armoured drone
	"empire/line_trooper": 50.0,  # TUNING (not in GDD) Gravewatch soldier tier
	"empire/spotter": 56.0,  # TUNING (not in GDD) Gravewatch elite marksman
	"empire/aegis_bot": 48.0,  # TUNING (not in GDD) Gravewatch: a squat walker behind its shield
	"empire/mortar_walker": 48.0,  # TUNING (not in GDD) Gravewatch: a low four-legged walker
	"empire/arc_engineer": 50.0,  # TUNING (not in GDD) Gravewatch support tier
	"empire/juggernaut": 62.0,  # TUNING (not in GDD) Gravewatch heavy elite
	"empire/fabricator": 54.0,  # TUNING (not in GDD) Gravewatch: the build bay
	"empire/valkyrie_duelist": 52.0,  # TUNING (not in GDD) Gravewatch elite (figure redesign)
	"empire/sentry_turret": 44.0,  # TUNING (not in GDD) Gravewatch: a domed emplacement
	"empire/motherboard_turret": 32.0,  # TUNING (not in GDD) the Motherboard's tripod turret
	"empire/deus_shield_drone": 24.0,  # TUNING (not in GDD) a Siege Core shield drone
	"empire/trojan_horse": 104.0,  # TUNING (not in GDD) Gravewatch miniboss
	"empire/beta_build": 104.0,  # TUNING (not in GDD) Gravewatch miniboss
	"empire/valkyrie_prime": 104.0,  # TUNING (not in GDD) Gravewatch miniboss (Valkyrie 2.0)
	"bosses/kestrel": 124.0,  # TUNING (not in GDD) Gravewatch boss tier
	"bosses/kestrel_aim": 108.0,  # TUNING (not in GDD) boss attack pose (kneeling, rifle raised)
	"bosses/kestrel_blades": 124.0,  # TUNING (not in GDD) her last phase, arm blade raised
	"bosses/motherboard": 150.0,  # TUNING (not in GDD) Gravewatch boss tier
	"bosses/motherboard_windup": 150.0,  # TUNING (not in GDD) boss attack pose (crane arms raised)
	"bosses/motherboard_strike": 150.0,  # TUNING (not in GDD) boss attack pose (claws slammed down)
	"bosses/deus_ex_machina": 156.0,  # TUNING (not in GDD) Gravewatch: the Walker
	"bosses/deus_ex_machina_fire": 156.0,  # TUNING (not in GDD) boss attack pose (cannons blazing)
	"bosses/deus_ex_machina_siege": 140.0,  # TUNING (not in GDD) the Siege Core, knelt
	"bosses/deus_ex_machina_founder": 156.0,  # TUNING (not in GDD) the Founder, Varn's face in the light
	"summons/grave_drone": 28.0,  # TUNING (not in GDD) Gravewatch: a small flying skull drone
	"summons/wraith_drone": 32.0,  # TUNING (not in GDD) its evolution
	"summons/iron_revenant": 58.0,  # TUNING (not in GDD) Gravewatch heavy summon
	"summons/deus_revenant": 70.0,  # TUNING (not in GDD) its evolution
	# Acts XIII-XIV (the Concord of Stars, the Age of Titans) and their act units, copied from Gravewatch / Necropathy: grid art, height = the PNG's.
	"bosses/harvester": 96.0,  # TUNING (not in GDD) Gravewatch art pass size
	"bosses/harvester_strike": 79.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/harvester_true": 112.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/hive_mother": 96.0,  # TUNING (not in GDD) Gravewatch art pass size
	"bosses/hive_mother_cast": 96.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/hive_mother_flight": 100.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/hive_mother_strike": 96.0,  # TUNING (not in GDD) boss attack / form art
	"bosses/vrask_tal": 84.0,  # TUNING (not in GDD) Gravewatch art pass size
	"bosses/vrask_tal_strike": 73.0,  # TUNING (not in GDD) boss attack / form art
	"concord/acid_spitter": 32.0,  # TUNING (not in GDD) Gravewatch art pass size
	"concord/brood_matriarch": 64.0,  # TUNING (not in GDD) Gravewatch art pass size
	"concord/broodling": 22.0,  # TUNING (not in GDD) Gravewatch art pass size
	"concord/burrower": 34.0,  # TUNING (not in GDD) Gravewatch art pass size
	"concord/grey_drone": 28.0,  # TUNING (not in GDD) Gravewatch art pass size
	"concord/grey_overseer": 38.0,  # TUNING (not in GDD) Gravewatch art pass size
	"concord/lumen_sentinel": 46.0,  # TUNING (not in GDD) Gravewatch art pass size
	"concord/luminous_archon": 64.0,  # TUNING (not in GDD) Gravewatch art pass size
	"concord/prism": 44.0,  # TUNING (not in GDD) Gravewatch art pass size
	"concord/vault_beast": 30.0,  # TUNING (not in GDD) Gravewatch art pass size
	"concord/vrask_hunter": 46.0,  # TUNING (not in GDD) Gravewatch art pass size
	"concord/saucer": 36.0,  # TUNING (not in GDD) Act XIII Abduction: the saucer that hangs over a lifted unit (a view effect, not a unit)
	"concord/warbeast": 44.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/bog_croc": 30.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/clubtail": 44.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/duckbill": 56.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/frill_spitter": 32.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/gravejaw": 104.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/gravejaw_roar": 104.0,  # TUNING (not in GDD) boss attack / form art
	"primeval/horncharger": 48.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/ironbrow": 80.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/ironbrow_broken": 80.0,  # TUNING (not in GDD) boss attack / form art
	"primeval/ironbrow_strike": 75.0,  # TUNING (not in GDD) boss attack / form art
	"primeval/ironjaw": 60.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/longneck": 80.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/mother_clubtail": 60.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/primeval_nest": 32.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/razorclaw": 34.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/razorclaw_alpha": 38.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/scarmaw": 60.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/scarmaw_guard": 40.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/scarmaw_leap": 60.0,  # TUNING (not in GDD) boss attack / form art
	"primeval/scuttler": 12.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/skyraider": 36.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/stormwing": 44.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/thunderwing": 64.0,  # TUNING (not in GDD) Gravewatch art pass size
	"primeval/tyrant": 72.0,  # TUNING (not in GDD) Gravewatch art pass size
	"structures/reap_emitter": 46.0,  # TUNING (not in GDD) Gravewatch art pass size
	"summons/black_mothership": 40.0,  # TUNING (not in GDD) a summon
	"summons/bonehorn": 34.0,  # TUNING (not in GDD) a summon
	"summons/fossil_tyrant": 44.0,  # TUNING (not in GDD) a summon
	"summons/ghost_saucer": 34.0,  # TUNING (not in GDD) a summon
	# Act XV, the Turning Year (assets/sprites/wild/, copied from Gravewatch; heights as there).
	"wild/thornling": 20.0,  # TUNING (not in GDD) fodder: a twig creature (walk strip)
	"wild/hunt_hound": 28.0,  # TUNING (not in GDD) a spectral hound of the Wild Hunt (walk strip)
	"wild/fae_knight": 52.0,  # TUNING (not in GDD) leaf-plate armour and a thorn sword (walk strip)
	"wild/dryad": 52.0,  # TUNING (not in GDD) a tree spirit in a leaf gown (walk, idle strips)
	"wild/treant": 80.0,  # TUNING (not in GDD) a walking oak (walk strip)
	"wild/corpse_bloom": 48.0,  # TUNING (not in GDD) a huge pink flower on bones (no strip)
	"wild/winter_fae": 52.0,  # TUNING (not in GDD) frost-lace gown, frost wings (walk, idle strips)
	"wild/great_stag": 64.0,  # TUNING (not in GDD) a huge stag with moss antlers (walk strip)
	"wild/wild_rider": 64.0,  # TUNING (not in GDD) a spectral horseman of the Wild Hunt (walk strip)
	"wild/will_o_wisp": 30.0,  # TUNING (not in GDD) a drifting cold light; 2 empty rows on top for the glide (glide strip)
	"wild/spore_mother": 52.0,  # TUNING (not in GDD) a mushroom matron (walk, idle strips)
	"wild/masked_courtier": 52.0,  # TUNING (not in GDD) a gown of roses and a thorn rapier, the Queen's face (walk, idle strips)
	"wild/huntsman": 68.0,  # TUNING (not in GDD) Greenwood miniboss on a great antlered mount (walk strip)
	"wild/winter_prince": 56.0,  # TUNING (not in GDD) Fae Court miniboss: frost armour, a cloak of snow (walk strip)
	"wild/gardener_of_roots": 88.0,  # TUNING (not in GDD) World-Tree miniboss: a great treant with root-hands (walk strip)
	"wild/stag_king": 88.0,  # TUNING (not in GDD) Greenwood boss: stag-headed lord of the forest (walk strip)
	"wild/stag_king_horn": 88.0,  # TUNING (not in GDD) attack pose (BossPoseData 1): the horn raised
	"wild/stag_king_strike": 83.0,  # TUNING (not in GDD) strike pose (BossPoseData 3): antlers lowered, goring forward
	"wild/summer_queen": 80.0,  # TUNING (not in GDD) Fae Court boss: butterfly wings, a gown of roses (glide, idle strips)
	"wild/summer_queen_mask": 80.0,  # TUNING (not in GDD) attack pose (BossPoseData 1): behind her mask (the Masque)
	"wild/summer_queen_strike": 76.0,  # TUNING (not in GDD) strike pose (BossPoseData 3): an arm swept forward in petals
	"wild/green_mother": 144.0,  # TUNING (not in GDD) World-Tree boss, the campaign's last: a goddess grown from the tree (walk, idle strips)
	"wild/green_mother_cast": 144.0,  # TUNING (not in GDD) attack pose (BossPoseData 1 / 3): arms raised (the Turning, every blow)
	"wild/green_mother_burial": 144.0,  # TUNING (not in GDD) attack pose (BossPoseData 2): hands to the earth (the Burial)
	"summons/ossuary_oak": 56.0,  # TUNING (not in GDD) Act XV class: a slow tree of bone, thorn lashes, soul-teal knots (walk strip)
	"summons/world_root_warden": 64.0,  # TUNING (not in GDD) its evolution: a warden of the world's roots in bone (walk strip)
}

## Height (world px) used for a key missing from HEIGHTS.
const DEFAULT_HEIGHT: float = 44.0  # TUNING (not in GDD)

## Vertical offset of the sprite's centre, as a fraction of its height: the
## glyph origin is roughly the unit's body centre, so the sprite sits a little
## higher than its feet (negative = up).
const CENTER_OFFSET: float = -0.12  # TUNING (not in GDD)

## Multiplier applied to the sprite's colour during a hit flash (values above 1
## brighten it towards white; dark outlines stay dark).
const FLASH_MODULATE: Color = Color(2.6, 2.6, 2.6, 1.0)  # TUNING (not in GDD)

## Fraction of an icon box's size that a sprite fills when drawn as a HUD /
## card icon (SpriteBank.icon_cap).
const ICON_FILL: float = 0.9  # TUNING (not in GDD)

## Longest side (world px) of flat sprites drawn by SpriteBank.draw_flat():
## projectiles (art pointing right), orbs and the pickups (drawn centred,
## unrotated). Keys "projectiles/<id>" and "pickups/<id>", plus the flat
## markers, overlays and corpses of the placeholder art batch ("markers/",
## "overlays/", "decals/corpse*", "ui/rotate_phone"). Grid art is stored
## at exactly this longest side (or less) and drawn 1:1.
const FLAT_SIZES: Dictionary = {
	"ui/cell_hover": 48.0,  # TUNING (not in GDD) main screen cell overlays, at art size (tools/ot_ui_art.py)
	"ui/cell_select": 48.0,  # TUNING (not in GDD)
	"ui/cell_valid": 48.0,  # TUNING (not in GDD)
	"ui/cell_invalid": 48.0,  # TUNING (not in GDD)
	"marks/consecrated": 28.0,  # TUNING (not in GDD) marked ground (PlacementData.MARKS), at art size
	"marks/tomb": 56.0,  # TUNING (not in GDD)
	"marks/grave": 40.0,  # TUNING (not in GDD)
	"ui/pip_star": 7.0,  # TUNING (not in GDD) main screen star pip, at its art size
	"projectiles/arrow": 22.0,  # TUNING (not in GDD) art pass: 20 before; the grid art with its outline is 22 px long
	"projectiles/enemy_arrow": 20.0,  # TUNING (not in GDD)
	"projectiles/mage_orb": 22.0,  # TUNING (not in GDD) art pass: 20 before; the grid art with its outline is 22 px long
	"projectiles/priest_bolt": 14.0,  # TUNING (not in GDD)
	"projectiles/shadow_bolt": 22.0,  # TUNING (not in GDD)
	"projectiles/frost_bolt": 22.0,  # TUNING (not in GDD)
	"projectiles/radiant_bolt": 20.0,  # TUNING (not in GDD)
	"projectiles/corpse_boulder": 16.0,  # TUNING (not in GDD) catapult skull boulder
	"projectiles/seraph_feather": 14.0,  # TUNING (not in GDD) one black feather blade of the Fallen Seraph's feather ring (SeraphGlyphs.draw_ring())
	"projectiles/mortar_shell": 12.0,  # TUNING (not in GDD) the Mortar Walker's lobbed shell, 12 x 12 (mortar "art")
	"corsair/grapple_hook": 16.0,  # TUNING (not in GDD) a GRAPPLING HOOK, an object
	"corsair/cursed_coin": 12.0,  # TUNING (not in GDD) Marrec's cursed coin, 12 x 12 (Pillow, the act's brass ramp)
	"projectiles/iron_shell": 20.0,  # TUNING (not in GDD) Acts IV-V bullets, teppo balls and tank shells (Gravewatch art)
	"projectiles/archive_page": 12.0,  # TUNING (not in GDD) Gravewatch: a Recitation page (Act XI)
	"projectiles/harbour_anchor": 28.0,  # TUNING (not in GDD) Gravewatch: the Harbourmaster's anchor (Act XI)
	"projectiles/soul_round": 12.0,  # TUNING (not in GDD) Gravewatch: a soul-teal rifle round (Act XII troopers)
	"projectiles/scrap_bolt": 14.0,  # TUNING (not in GDD) Gravewatch: a scrap bolt (Act XII drones; the Grave Drone's dart)
	"projectiles/trojan_rocket": 24.0,  # TUNING (not in GDD) Gravewatch: the Trojan Horse's rocket (Act XII)
	"projectiles/empire_rail": 46.0,  # TUNING (not in GDD) Gravewatch: the Lock-On rail slug (Act XII)
	"projectiles/empire_missile": 26.0,  # TUNING (not in GDD) Gravewatch: a missile (Act XII; the Iron Revenant's salvo)
}
## Longest side (px) for a flat sprite key missing from FLAT_SIZES.
const DEFAULT_FLAT_SIZE: float = 20.0  # TUNING (not in GDD)
## Fraction of an icon box that icon art (assets/sprites/icons/) fills.
const ICON_ART_FILL: float = 0.92  # TUNING (not in GDD)

## Icon art (assets/sprites/icons/) no taller than this (px) is grid pixel art
## (the art pass's 32x32 badge icons, which carry their own badge and border):
## SpriteBank draws it filling the whole icon box through the sharp-pixel shader,
## and Glyphs.draw_icon() skips its code-drawn backdrop. Taller icon art is a
## legacy placeholder, drawn smooth at ICON_ART_FILL inside the code backdrop.
const ICON_GRID_MAX_PX: int = 64  # TUNING (not in GDD) art pass: icons are 32x32 art px

## Drop-shadow ellipse under a sprite: width as a fraction of the sprite height.
const SHADOW_WIDTH: float = 0.55  # TUNING (not in GDD)
## Drop-shadow ellipse height as a fraction of its width.
const SHADOW_SQUASH: float = 0.35  # TUNING (not in GDD)
## Drop-shadow opacity (0-1).
const SHADOW_ALPHA: float = 0.35  # TUNING (not in GDD)
## Size (texels) of the shared white disc texture (SpriteBank.disc()) that drop
## shadows and volley glows are drawn with: one textured rect each, which the 2D
## renderer batches, where a draw_circle is a 64-point polygon whose GPU buffers
## Godot rebuilds on every redraw (GDD §15.0 "Disc texture for shadows and glows").
const DISC_PX: int = 64  # TUNING (not in GDD) mobile
