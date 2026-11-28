# Necropathy: Ossuary Tactics — Auto Battler GDD

Nov 27, 2026 · @Nate DeMarino

## 1. Overview

**Ossuary Tactics** is an incremental auto battler. You draft
Necropathy's undead onto a grid, watch them fight the 15 acts' enemy
factions on their own, and push a wave counter that never stops
climbing. Between pushes the Ossuary keeps raising bone while you're
away. Every art asset comes from the Tower-Defence-Necropathy repo and
the main game's repo (Smoketsu/Vampire-Survivors-Clone-Lol), and so does
most of the combat code.

**Pitch:** *Necropathy's horde, without the necromancer running around.
You place the army. It fights. The bone piles up. Then you burn it all
for Soul Ash and do it again, stronger.*

| Attribute                  | Value                                                                                                                         |
|----------------------------|-------------------------------------------------------------------------------------------------------------------------------|
| Genre                      | Incremental / idle auto battler (single-player, PvE)                                                                          |
| Engine                     | Godot 4.3, GDScript, GL Compatibility (same as Necropathy)                                                                    |
| Platforms                  | PC (Steam), Web, mobile browser in portrait *and* landscape                                                                   |
| Session shape              | 2–10 min active check-ins; runs keep going offline (up to 12 h)                                                               |
| Inspirations               | Teamfight Tactics / Super Auto Pets (drafting), Idle Champions / Melvor (idle), Necropathy itself                             |
| Relationship to Necropathy | Spin-off in the same universe; shares sprites, audio, enemy data and the horde AI. No save link at launch (open question §13) |

### Design pillars

1.  **The army is still the weapon.** The units, roles, synergies and
    evolutions are Necropathy's own; a Necropathy player should
    recognise every piece on the board.

2.  **Placement matters more than clicks.** Front row, back row, who
    stands next to whom: that's the skill. There's no reflex play.

3.  **Numbers always go up.** Every session ends with something bigger
    than it started: a new wave record, a star-up, a level, Soul Ash.

4.  **Respect the player's time.** Idle and offline progress are
    first-class. Nothing needs daily logins, and there's no energy or
    stamina.

5.  **Reuse first.** A feature that needs brand-new art has to justify
    itself (§11).

## 2. Core loop

The game runs on three nested loops: **waves** (seconds), **descents**
(a run, 30–90 min of mixed active and idle time) and **Reckonings**
(prestige, hours to days). Each outer loop resets the inner ones and
makes them faster.

### 2.1 The wave (15–45 s)

1.  **Prepare.** The board is a 7 × 4 grid on your side (front row is
    row 1). Up to *Army Cap* units may be placed; the rest wait on a
    9-slot bench.

2.  **Fight.** An enemy formation spawns on its own 7 × 4 grid. Both
    sides fight automatically until one is wiped out or the 45 s Dawn
    timer expires (a timeout is a loss).

3.  **Reap.** A win pays **Bone** (the run currency) and advances the
    wave counter by 1. Fallen undead come back next wave at full HP;
    nothing is permanently lost.

4.  **Auto-continue.** With *March On* toggled (default on), the next
    wave starts after a 2 s pause. You can pause at any time to
    rearrange; the shop is open during the pause.

### 2.2 The descent (one run)

- Waves are grouped into **stages** of 10 waves. Wave 10 of each stage
  is that stage's **boss** from Necropathy (Sir Alaric, Marshal Vael,
  Seraphine, and so on through the Green Mother).

- Three stages make an **act**, in Necropathy's act order
  (StageRegistry.ACT_ORDER): 15 acts, 45 stages, 450 waves to clear the
  campaign once.

- **Losing doesn't end the run.** A loss drops you back 1 wave and turns
  on **Farm mode**: the army replays the highest wave it can beat,
  earning Bone at that rate, until you upgrade enough to push again.
  This is the idle state.

- The run ends only when you choose to **Reckon** (§9) or clear wave
  450.

### 2.3 What you do in a check-in

1.  Collect offline Bone (shown on a results card: waves farmed, Bone
    earned, time away).

2.  Spend it: shop rolls, unit levels, Ossuary-in-run upgrades.

3.  Rearrange the board for the next act's enemy faction (the next boss
    is always previewed).

4.  Push until stuck. Leave it farming.

5.  When pushes slow to a crawl, Reckon.

## 3. Units

All 30 offerable summon classes from Necropathy become units, sorted
into five shop tiers; the Profane Bishop and the 29 other evolutions are
reached only by evolving. Each unit keeps its Necropathy role and attack
style, so the existing AI behaviour carries over.

### 3.1 Roster by tier

| Tier | Shop cost (Bone, Act I) | Units                                                                                                     | Unlock                                                                                      |
|------|-------------------------|-----------------------------------------------------------------------------------------------------------|---------------------------------------------------------------------------------------------|
| 1    | 3                       | Skeleton Warrior, Skeletal Archer, Bone Hound, Powder Wraith                                              | Warrior and Archer open; Hound at wave 15; Powder Wraith by beating Vandermere (Act II)     |
| 2    | 5                       | Undead Mage, Grave Mender, Crypt Warder, Grave Rogue, Blood Spawn                                         | Mage, Mender, Warder open; Rogue at wave 20; Blood Spawn by beating Carmilla (Act III)      |
| 3    | 8                       | Corpse Abomination, Crypt Gargoyle, Frost Wraith, Banshee, Corpse Catapult, Grave Drone, Myrmidon Shade   | Base-game five across Act I stages; Drone (Motherboard), Myrmidon (Hades)                   |
| 4    | 12                      | Bone Golem, Bound Oni, Draugr Thane, Ushabti Sentinel, Succubus, Fallen Hero, Bonehorn, Spawn of the Deep | Each by the same boss as in Necropathy; Bone Golem by Warriors killing 10,000 foes in total |
| 5    | 18                      | Fallen Seraph, Archfiend, Iron Revenant, Ghost Saucer, Bound Ophan, Ossuary Oak                           | Each by the same boss as in Necropathy                                                      |

Unlocks are permanent (they survive Reckoning). Shop prices scale ×1.35
per act so that Bone income and costs grow together.

### 3.2 Roles

| Role       | Units (examples)                                                                    | Board position | Job                                            |
|------------|-------------------------------------------------------------------------------------|----------------|------------------------------------------------|
| Frontline  | Warrior, Abomination, Bone Golem, Oni, Draugr Thane, Ushabti, Myrmidon, Ossuary Oak | Row 1          | Absorb hits, body-block ("undead don't dodge") |
| Skirmisher | Rogue, Bone Hound, Blood Spawn, Gargoyle, Fallen Hero, Bonehorn, Ophan              | Row 1–2        | Dive or flank the enemy back line              |
| Ranged     | Archer, Grave Drone, Iron Revenant, Ghost Saucer                                    | Row 3–4        | Sustained single-target damage                 |
| Caster     | Mage, Frost Wraith, Banshee, Fallen Seraph                                          | Row 3–4        | Area damage and status (chill, Dirge)          |
| Support    | Mender, Warder, Succubus                                                            | Row 3–4        | Heal, ward, charm                              |
| Siege      | Corpse Catapult, Powder Wraith                                                      | Row 4 / any    | Burst on packed foes and enemy structures      |

### 3.3 Three ways a unit grows

1.  **Stars (merging).** Three copies of a unit merge into one ★★; three
    ★★ merge into a ★★★. ★★ is ×1.8 HP and damage, ★★★ is ×3.2 and
    unlocks its evolution. Stars reset on Reckoning.

2.  **Levels (the incremental layer).** Every class has a level bought
    with Bone, shared by every copy on the board: ×1.08 HP and damage
    per level (compounding), cost = tier cost × 1.15^level (§6.1).
    Levels reset on Reckoning, but Soul Ash upgrades (§9) raise the
    starting level.

3.  **Evolution.** A ★★★ unit plus its **paired passive** (a sigil item,
    §8) evolves into its Necropathy evolution: Warrior → Death Knight,
    Mage → Lich, Archer → Gravebow, Abomination → Bone Colossus, and so
    on for all 29. Mender ★★★ + Warder ★★★ + Dark Benediction merge into
    the Profane Bishop, as in the main game. An evolved unit takes 2
    board slots' worth of Army Cap.

### 3.4 Starting stats

Stats start from Necropathy's prototype table (GDD §4.2) and are retuned
for 1-on-1 grid fights:

| Stat                | Warrior | Archer | Mage      | Mender      |
|---------------------|---------|--------|-----------|-------------|
| HP                  | 60      | 30     | 35        | 40          |
| Damage per hit      | 10      | 8      | 14 (area) | 3 (heals 8) |
| Attack interval (s) | 1.2     | 1.6    | 2.5       | 2.0         |
| Range (tiles)       | 1       | 4      | 3         | 3           |

Range converts at Necropathy's 32 px per tile, rounded. Higher tiers
start at roughly ×1.6 the stat budget of the tier below.

## 4. Synergies

There are two layers. **Kinships** are new, broad traits that count
units of a kind (the classic auto battler trait bar). **Bonds** are
Necropathy's 14 existing synergies, kept as specific two-class combos.

### 4.1 Kinships (new)

Each unit has exactly one kinship. Duplicates of a class count once.

| Kinship    | Units                                                                         | Thresholds | Effect                                                                                                 |
|------------|-------------------------------------------------------------------------------|------------|--------------------------------------------------------------------------------------------------------|
| Bone       | Warrior, Archer, Bone Hound, Bone Golem, Bonehorn, Ossuary Oak, Powder Wraith | 2 / 4 / 6  | Bone units reassemble once per wave at 30% / 50% / 70% HP                                              |
| Constructs | Gargoyle, Ushabti Sentinel, Iron Revenant, Grave Drone, Ghost Saucer          | 2 / 4      | +20% / +45% armour; ignore the first status effect each wave                                           |
| Flesh      | Abomination, Blood Spawn, Spawn of the Deep, Corpse Catapult                  | 2 / 4      | Each ally death heals Flesh units 5% / 12% max HP and grows them +3% size and damage (stacks per wave) |
| Spirit     | Mage, Frost Wraith, Banshee, Bound Ophan                                      | 2 / 4      | +25% / +60% Rite charge (§5.3)                                                                         |
| Champions  | Grave Rogue, Myrmidon Shade, Draugr Thane, Fallen Hero                        | 2 / 4      | +15% / +35% damage, +3% per kill this wave                                                             |
| Clergy     | Grave Mender, Crypt Warder, Fallen Seraph                                     | 2 / 3      | +30% healing; at 3, the front row starts each wave warded for 15% max HP                               |
| Bound      | Bound Oni, Succubus, Archfiend                                                | 2 / 3      | Every 4th hit stuns for 0.5 s / 1.0 s (half on bosses)                                                 |

### 4.2 Bonds (from Necropathy)

A Bond switches on when both named classes are on the board at ★★ or
higher. This mirrors the main game, where synergies switch on at Lv 2 of
each required class. Effects keep their Necropathy behaviour, retuned
for grid fights.

| Bond                     | Classes                              | Effect                                                     |
|--------------------------|--------------------------------------|------------------------------------------------------------|
| Shieldwall of the Damned | Warder + Warrior                     | Warders raise bone barriers on Warriors                    |
| Volley of the Fallen     | Mage + Archer                        | Mage blasts mark; Archers deal bonus damage to marked foes |
| March of the Deathless   | Any 3 different classes              | +Attack speed and slow regeneration                        |
| The Unholy Host          | Warrior, Archer, Mage, Mender/Warder | All units attack faster and take less damage               |
| Flesh Rampart            | Abomination + Warrior                | Stomps stagger; Warriors hit staggered foes harder         |
| Killing Field            | Abomination + Catapult               | Catapults aim at staggered foes and hit them harder        |
| Death from Above         | Gargoyle + Rogue                     | Rogues hit swooped foes harder; first hit resets the dash  |
| The Wild Hunt            | Gargoyle + Bone Hound                | A swooped foe becomes the pack's prey                      |
| Cold Blood               | Frost Wraith + Rogue                 | Rogues target and punish chilled or frozen foes            |
| Shatterfall              | Frost Wraith + Catapult              | Boulders hit frozen foes much harder                       |
| Requiem                  | Banshee + Mage                       | Blasts hit weakened foes harder and stretch the Dirge      |
| Baying of the Damned     | Banshee + Bone Hound                 | Each Dirge sends the hounds into a frenzy                  |
| The Charnel Menagerie    | Any 4 of the 7 newer base classes    | Those classes deal more damage                             |
| Bone Bastion             | Bone Golem + Warrior or Abomination  | Units next to the Golem take less damage                   |
| Pinned Down              | Iron Revenant + Archer               | Revenant shells pin; Archers hit pinned foes harder        |
| Anchor and Stone         | Spawn of the Deep + Catapult         | Boulders aim at foes the Spawn holds and hit them harder   |
| Broken Guard             | Bound Oni + Warrior                  | Warriors hit foes the Oni stunned harder                   |
| Searchlight              | Gargoyle + Ghost Saucer              | Saucers seek swooped foes and beam them harder             |
| Carrion Swarm            | Abomination + Grave Drone            | Drones seek staggered foes and dart them harder            |
| Fallen Choir             | Banshee + Fallen Seraph              | Seraphs seek weakened foes and hit them harder             |
| Black Ice                | Frost Wraith + Powder Wraith         | Kegs burst harder on chilled and frozen foes               |
| Blood in the Water       | Rogue + Blood Spawn                  | Rogue bleeds draw the Blood Spawn, who hit them harder     |
| Aegis of Tartarus        | Warder + Myrmidon Shade              | Warders raise bone barriers on Myrmidons                   |
| The Unhallowed Legion    | Any 4 of the 12 front-line later classes | More damage; Rites come sooner                         |
| The Rain of Ruin         | Any 3 of the 5 ranged later classes  | More damage and attack speed                               |

One mark bonus per hit (the highest), half against bosses: the same
stacking rule as Necropathy (GDD §6.3). The act-unlocked units joined the
Bonds with Necropathy's "Synergies for the later classes" (the last eleven
rows; DECISIONS B1-B6). **Winter's Edge**: the Draugr Thane is a second
setter of Cold Blood and Shatterfall (Frost Wraith or Draugr Thane + the
finisher).

## 5. Combat simulation

Units start on grid cells, then fight in continuous space using
Necropathy's horde AI. The grid is for placement only. This keeps the
existing steering, targeting and class behaviours (scripts/horde/)
almost unchanged and gives fights the main game's look.

### 5.1 Rules

- **Fixed step, deterministic.** The fight runs at a fixed 20 ticks/s,
  seeded per wave (seed = run_seed ^ wave). Same board + same wave =
  same result. This follows Necropathy's determinism rule: no wall-clock
  time, instance IDs or unseeded RNG in gameplay logic.

- **Both sides advance.** Enemies always advance (a Necropathy pillar).
  Undead hold their row role: frontline engages, ranged and casters keep
  their preferred range.

- **Undead don't dodge.** Frontline units body-block, so enemy melee
  must go through row 1 unless it has a dive or charge.

- **Targeting** reuses GDD §4.9 scoring: class preferences (Archers
  prefer enemy casters, Rogues prefer the back line), target commitment
  and overkill reservation.

- **Damage, healing and kills** all go through one resolver, ported from
  combat_resolver.gd, so armour, barriers, crits and status work the
  same as in the main game.

- **No permanent death.** Units fallen in a wave return at full HP for
  the next.

### 5.2 Enemy rules carried over

Each act's enemies keep one signature shared rule, simplified for the
arena:

| Act  | Faction            | Rule kept                                                        |
|------|--------------------|------------------------------------------------------------------|
| I    | Crimson Covenant   | Chaplains heal; Purifiers deal bonus damage to undead            |
| II   | Black Tide         | Boarding: half the enemy wave arrives on your flank after 5 s    |
| III  | Sanguine Court     | Bloodfeast: enemies heal on hit                                  |
| V    | Shogunate          | The Draw: the first enemy hit each wave is a heavy iai cut       |
| VII  | Necropolis Dynasty | Rebirth: fallen enemies return once unless killed by area damage |
| XI   | Ancient Eye        | Claims: your fallen units rise as hostile Drowned Thralls        |
| XIII | Concord of Stars   | Abduction: saucers lift your back-row units out for 6 s          |

The other eight acts get one rule each from their Necropathy act rules
during content production (§13).

### 5.3 Rites (unit abilities)

Each unit has a **Rite meter** that fills on attacking (+10) and on
taking damage (+1 per 1% max HP lost). At 100 it casts its Necropathy
summon ability (from summon_abilities.gd): Abomination stomp, Gargoyle
dive, Banshee Dirge, Frost Wraith Deep Freeze, and so on. Evolved units
have their evolved ability.

### 5.4 Speed and idle simulation

- Watch speed: 1×, 2×, 4× (8× after a Soul Ash upgrade).

- **Farm mode runs headless.** When the game is minimised, or the player
  picks *Skip animations*, waves resolve without rendering at about 200×
  real time.

- **Offline progress is estimated, not simulated.** On return, the game
  takes the average of the last 10 farm-wave results (time per wave,
  Bone per wave, win rate) and multiplies by time away, capped at 12 h
  (raised by Soul Ash). This keeps load times instant on phones.

## 6. Economy

One run currency, **Bone**, pays for everything inside a descent. Enemy
strength grows faster than Bone income on purpose, so every run hits a
wall that only Reckoning breaks. That wall is the incremental heartbeat.

### 6.1 Growth curves (starting values, all TUNING)

Enemy HP and damage at wave *w*:

E(w) = E_0 \cdot 1.07^{\\w-1}

Bone per win:

B(w) = 4 \cdot 1.08^{\\w-1} \cdot M\_{\text{bone}}

Cost of a class's next level (each level is ×1.08 HP and damage,
compounding):

C(\ell) = C\_{\text{tier}} \cdot 1.15^{\\\ell}

With these curves, levels alone grow the army about 4% per wave against
the enemy's 7%. Stars, Army Cap, evolutions and Soul Ash multipliers
(M_bone and the §9 upgrades) must close the gap, and a first run stalls
around wave 60–80 (late Act II to Act III).

### 6.2 Bone sources

| Source                              | Amount                                                              |
|-------------------------------------|---------------------------------------------------------------------|
| Wave win                            | B(w)                                                                |
| Stage boss, first clear in this run | 10 × B(w)                                                           |
| Farm mode                           | B(farm wave) per win, at the measured win rate                      |
| Offline                             | Farm rate × time away, capped at 12 h                               |
| Selling a unit                      | 70% of what it cost, levels not refunded (they belong to the class) |

### 6.3 The shop

- 5 offers per roll. A free roll comes after every boss.

- Reroll: 2 Bone × 1.35^(act − 1). Lock: keep the current offers through
  the next wave.

- Offer odds depend on **Necromancer Level** (1–10), which is bought
  with Bone. Each level also adds +1 Army Cap (3 at level 1, 12 at level
  10).

| Necromancer Level | Tier 1 | Tier 2 | Tier 3 | Tier 4 | Tier 5 | Level-up cost (× act scale) |
|-------------------|--------|--------|--------|--------|--------|-----------------------------|
| 1–2               | 75%    | 25%    | 0%     | 0%     | 0%     | 6 / 10                      |
| 3–4               | 50%    | 35%    | 15%    | 0%     | 0%     | 16 / 24                     |
| 5–6               | 30%    | 35%    | 25%    | 10%    | 0%     | 36 / 52                     |
| 7–8               | 15%    | 25%    | 35%    | 20%    | 5%     | 74 / 100                    |
| 9–10              | 10%    | 15%    | 30%    | 30%    | 15%    | 140 / 200                   |

Unlocked units only. Each class has a shared pool of 18 copies (tier 1)
down to 9 (tier 5), so owning many copies makes more of them rarer, as
in TFT.

## 7. Opponents and campaign

The campaign is Necropathy's 15 acts in their final order, cut into 450
waves. Every enemy formation is built from that act's existing roster,
so the 192 regular enemies, 45 minibosses and 45 bosses all reappear
with no new art.

### 7.1 Stage structure (10 waves)

| Wave | Content                                                                    |
|------|----------------------------------------------------------------------------|
| 1–4  | Regular formations from the stage's enemy table, 4–9 units                 |
| 5    | **Miniboss** (the stage's flagged miniboss) plus escorts                   |
| 6–9  | Larger formations, 7–14 units, with the act's rule (§5.2) at full strength |
| 10   | **Stage boss** (from Necropathy's 45) plus an honour guard                 |

Formations come from hand-authored templates (*vanguard*, *phalanx*,
*pincer*, *artillery*, *swarm*) filled with the act's units by role, so
a template written once works for all 15 factions.

### 7.2 Bosses

- Each boss keeps **2–3 of its Necropathy attacks**, shown with the same
  telegraphs: Sir Alaric's Hammerfall and Divine Charge, Seraphine's
  Divine Judgment, Odin and Fenrir's swallowed summons, and so on.

- Phases trigger at HP thresholds (usually 66% and 33%), as in the main
  game.

  - Every boss blow shows its strike pose (Necropathy's poses plus the
    28 from Tower-Defence-Necropathy), wired through that repo's
    BossPoseData pose 3.

- First clear of a boss, in any run, gives its unlock (§3.1) and a
  **sigil** (§8). Boss kills in later runs pay Bone and a chance at a
  duplicate sigil.

### 7.3 The acts at a glance

| Part                      | Acts  | Enemy factions                                                                    | Unlocks earned                                                                     |
|---------------------------|-------|-----------------------------------------------------------------------------------|------------------------------------------------------------------------------------|
| I: The living             | I–V   | Crimson Covenant, Black Tide, Sanguine Court, The Last Line, Shogunate            | Powder Wraith, Blood Spawn, Fallen Hero, Bound Oni, Fallen Seraph                  |
| II: Gods, hell and heaven | VI–X  | Hall of the Slain, Necropolis Dynasty, Olympian Republic, Inferno, Celestial Host | Draugr Thane, Ushabti Sentinel, Myrmidon Shade, Succubus, Archfiend, Bound Ophan   |
| III: Beyond and before    | XI–XV | Ancient Eye, Electronic Empire, Concord of Stars, Age of Titans, Turning Year     | Spawn of the Deep, Grave Drone, Iron Revenant, Ghost Saucer, Bonehorn, Ossuary Oak |

### 7.4 Endgame: The Last Claim

After wave 450, **Last Claim mode** opens: an endless wave count where
each wave mixes two acts' rules (as the Green Mother's Last Claim does)
and E(w) keeps growing. Its best wave is the long-term leaderboard
number and pays a bonus Soul Ash multiplier.

## 8. Commanders, sigils and relics

### 8.1 Commanders (the 54 necromancers)

You pick one of Necropathy's 54 playable characters as **Commander** for
each descent. The Commander stands behind your back row and never
fights. They bring a passive aura based on their Necropathy perk and an
ultimate cast when the Soul meter fills (it fills from your units'
kills).

| Commander            | Aura (from their perk)                                    | Unlock         |
|----------------------|-----------------------------------------------------------|----------------|
| The Gravecaller      | Balanced: +10% Bone per win                               | Start          |
| The Bone Oracle      | Ossuary Ward: Bone kinship reassembles one extra time     | Reach wave 30  |
| The Fallen Confessor | Stolen Grace: Clergy heals also ward                      | Beat Seraphine |
| The Carrion Lord     | Grave Harvest: each enemy death adds +1% damage this wave | Reach wave 60  |
| The Plague Scholar   | Contagion: status effects spread to one nearby foe        | Soul Ash shop  |
| The Barrow Warden    | Stonebone: front row +20% HP                              | Beat Hrimgar   |

The other 48 follow the same pattern: one aura from their perk, unlocked
by a boss, a wave milestone or Soul Ash. Their skins and Hyper skins
come with them as cosmetics.

**Ultimates.** Necropathy's 4 ultimates are chosen before the descent
(Dread Rally at the start; Sovereign's Decree, Eclipse and Grave Tide
unlock by achievement). Dread Rally revives fallen units, heals the army
30% and grants +40% damage and attack speed for 8 s.

### 8.2 Sigils (items)

Sigils are Necropathy's horde passives turned into equippable items.
Each unit holds 1 sigil (★★★ units hold 2).

- **Evolution sigils** (29): the paired passives, e.g. Dark Command,
  Unholy Precision, Forbidden Knowledge, Bone Plating, Mournsong,
  Siegecraft. On any unit they give a stat bonus. On the matching ★★★
  class they trigger its evolution (§3.3).

- **Global sigils** (6): Grave Dominion (+1 Army Cap while equipped),
  Necrotic Vigor (+HP), Dark Command (+attack speed), Soul Recycling
  (+Rite charge), Unholy Resilience (+armour vs area), Bound Souls
  (+move speed).

- **Sources:** each boss's first clear (a fixed sigil), minibosses
  (random, 25%), and the shop from Act IV onward (1 sigil offer per roll
  at 3× a tier 5 price).

- Sigils last for the descent and are lost on Reckoning unless pinned by
  the *Reliquary* Soul Ash upgrade.

### 8.3 Relics (permanent)

Necropathy's 15 relics return as permanent, Soul Ash-bought pre-run
picks (1 slot, up to 3 with upgrades). Each has a trade-off, as in the
main game. Examples:

| Relic             | Effect here                                                         |
|-------------------|---------------------------------------------------------------------|
| Bone Abacus       | A free reroll every 5 waves                                         |
| Hollow Crown      | +1 Army Cap, −10% unit HP                                           |
| War Drum          | +12% unit damage, −10% Commander ultimate power                     |
| Bone Flute        | Rite meters fill 15% faster, −10% unit HP                           |
| Deathlord's Seal  | Start each descent with a free ★ of every tier 1 unit, −15% unit HP |
| Grave Lantern     | Boss first clears drop 1 extra sigil, fewer shop sigil offers       |
| Lich's Phylactery | Once per wave, your first unit to fall revives at 40%, −20% HP      |
| Black Banner      | Soul meter starts each wave half full                               |

## 9. Meta progression and modes

Two prestige layers sit above the descent: **Reckoning** (frequent, pays
Soul Ash) and **Lichdom** (rare, pays Phylacteries). Automation upgrades
turn the game from active to idle as the player earns them.

### 9.1 What each reset keeps

| Kept?         | Reckoning (prestige 1)                                                                    | Lichdom (prestige 2)                                 |
|---------------|-------------------------------------------------------------------------------------------|------------------------------------------------------|
| Unlocked when | Wave 25                                                                                   | First clear of Act V (wave 150)                      |
| Pays          | Soul Ash                                                                                  | Phylacteries                                         |
| Resets        | Wave, Bone, board, stars, class levels, Necromancer Level, sigils                         | All of those, plus Soul Ash and Ossuary levels       |
| Keeps         | Unit and Commander unlocks, relics, Ossuary levels, masteries, sigils pinned by Reliquary | Unlocks, relics, masteries, automation, achievements |
| Typical gap   | 30 min – 3 h                                                                              | 2–5 days                                             |

Soul Ash for a Reckoning, where *W* is the best wave this descent and
*M* stacks difficulty, Oath and Fortune bonuses:

SA = \left\lfloor 0.5 \cdot (W/10)^{2.2} \cdot M \right\rfloor

The exponent above 2 rewards pushing further rather than resetting
early. The Reckon button shows the Soul Ash you'd get now and how much
the next stage would add.

### 9.2 The Ossuary (Soul Ash upgrades)

Necropathy's Ossuary trees, repurposed for the auto battler:

| Tree        | Upgrades (examples)                                                                                                                         |
|-------------|---------------------------------------------------------------------------------------------------------------------------------------------|
| Necromancy  | Necrotic Marrow (+unit HP), Sharpened Bones (+unit damage), Legion of Bone (+1 Army Cap), Commander's Presence (+damage per distinct class) |
| Shadowcraft | Quickened Rites (+Rite charge), Dark Tithe (+Soul meter), faster watch speed (8×)                                                           |
| Survival    | Bone Mail (+armour), Last Rites (first unit to fall each wave survives at 1 HP)                                                             |
| Fortune     | Ash Harvest (+Soul Ash), Grave Tithe (+Bone), Fate's Thread (+free rerolls), offline cap +2 h per level                                     |
| Dominion    | Head Start (start at wave 10 / 25 / 50), Chosen Vanguard (start with a ★★ tier 1 unit), Reliquary (pin 1 sigil through Reckoning)           |
| Oath        | Profane Oath tiers 1–5: tougher waves for more Soul Ash                                                                                     |

### 9.3 Lichdom (Phylacteries)

Each Phylactery gives +25% to all unit stats and Bone, multiplicative
with everything else. Phylacteries also buy **automation**:

1.  Auto-merge (merges copies into stars as soon as possible)

2.  Auto-level (spends Bone on the cheapest class level, with a reserve
    setting)

3.  Auto-shop (buys copies of units already on the board)

4.  Auto-Reckon (resets when Soul Ash per hour peaks, or at a chosen
    wave)

5.  Formation memory (saves up to 3 boards and restores them after a
    reset)

### 9.4 Other systems carried over

- **Masteries:** one per class, 3 levels, earned when that class reaches
  level 25 / 50 / 100 in a single descent. Each adds a permanent small
  bonus.

- **Difficulty:** Initiate, Necromancer, Lich, Deathlord, chosen per
  descent; harder settings multiply Soul Ash (×0.8 to ×2.0, as in
  Necropathy).

- **Achievements and titles:** reused where they fit (boss kills, class
  kills), with new ones for wave records and prestige counts.

### 9.5 Modes

- **Descent:** the main mode (§2).

- **Last Claim:** the endless endgame (§7.4).

- **Oath trials:** fixed-seed challenges built from Necropathy's 8 run
  modifiers (Vengeful Dead, Hardened Faith, Purge the Unholy, ...) with
  fixed boards. They pay relics and cosmetics, not power.

## 10. UI and controls

One main screen does almost everything: the board, with the shop and
bench docked below it. Menus reuse Necropathy's existing UI kit
(assets/ui/: crimson, gold, soul and violet buttons and bars).

### 10.1 Main screen (landscape)

| Area       | Contents                                                                                                           |
|------------|--------------------------------------------------------------------------------------------------------------------|
| Top bar    | Wave and stage (e.g. *Act III · Castle Sanguis · Wave 7/10*), Bone, Soul Ash preview, watch speed, March On toggle |
| Left rail  | Kinship and Bond tracker (counts and thresholds, greyed when inactive)                                             |
| Centre     | Your 7 × 4 grid facing the enemy grid; the next formation is previewed during the pause                            |
| Right rail | Commander portrait, Soul meter, ultimate button; next boss preview                                                 |
| Bottom     | 9-slot bench, then the 5-slot shop, reroll, lock, Necromancer Level button, class-level panel                      |

In **portrait** (phones) the enemy grid sits above yours, the rails
collapse into tabs, and the shop opens as a drawer.

### 10.2 Controls

| Action         | Mouse / touch                | Keyboard       | Controller |
|----------------|------------------------------|----------------|------------|
| Move a unit    | Drag, or tap then tap a cell | Arrows + Enter | D-pad + A  |
| Buy from shop  | Click / tap an offer         | 1–5            | Focus + A  |
| Reroll / lock  | Buttons                      | R / L          | X / Y      |
| Sell           | Drag to the shop             | S on selected  | Hold B     |
| Pause / resume | Button                       | Space          | Start      |
| Speed          | Button                       | Tab            | RB         |

### 10.3 Readability rules

- Stars show as 1–3 pips under a unit; evolved units use their evolved
  sprite and a gold rim.

- Every number in the class-level panel shows the actual change (e.g.
  *HP 412 → 445*), as Necropathy's level-up panel does.

- Big numbers use short suffixes (1.2K, 3.4M, 5.6B, then 1.2e12) with a
  setting for full scientific notation.

- The offline results card always shows: time away, waves farmed, Bone
  earned, and the cap if it was hit.

## 11. Asset reuse

About 95% of the game's art and all of its audio already exists in the
Necropathy repo. The few gaps are small UI pieces. Counts below are
files in assets/ on main as of today.

### 11.1 Reuse map

| Need                              | Source in Necropathy                                                                     | Notes                                                                                                                                                                                                                                                                                                                                                       |
|-----------------------------------|------------------------------------------------------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| Unit sprites (30 + 30 evolved)    | assets/sprites/summons/ (135 PNGs)                                                       | Each class has a still frame (28 × 44 px for the Warrior) and an 8-frame walk strip. No attack frames exist in either repo. Attacks are drawn in code by Tower-Defence-Necropathy's attack layer: melee lunges, a slash crescent, a small knockback, and the Abomination's heave-and-stomp (its DECISIONS.md, V3). Ranged units use projectiles and effects |
| Enemy sprites                     | assets/sprites/enemies/ plus the 14 faction folders (norse, dynasty, inferno, host, ...) | Same still + walk format                                                                                                                                                                                                                                                                                                                                    |
| Bosses                            | assets/sprites/bosses/ (218 files)                                                       | Many have attack poses (e.g. alaric_charge, alaric_strike, achilles_rage), and Tower-Defence-Necropathy adds strike poses for 28 more bosses (\*\_strike.png, its DECISIONS.md, Z10), so every boss has attack art                                                                                                                                          |
| Commanders                        | assets/sprites/player/ (832 files)                                                       | 54 characters, default and Hyper skins                                                                                                                                                                                                                                                                                                                      |
| Shop cards, sigils, relics        | assets/sprites/icons/ (826 files)                                                        | Already includes summon and passive icons (e.g. abomination.png, abyssal_detonation.png)                                                                                                                                                                                                                                                                    |
| Projectiles, area effects, status | projectiles/, aoe/, effects/, fx/, volleys/, telegraphs/                                 | Arrows, dark orbs, boulders, Dirge rings, frost                                                                                                                                                                                                                                                                                                             |
| Arena backgrounds                 | tiles/ (390), decals/, obstacles/                                                        | One arena per act, built from that act's tileset                                                                                                                                                                                                                                                                                                            |
| UI chrome                         | assets/ui/ (122 files)                                                                   | Buttons, bars, panels in four colourways                                                                                                                                                                                                                                                                                                                    |
| Music                             | assets/audio/music/                                                                      | One track per stage area plus the menu theme *Grave Lullaby*                                                                                                                                                                                                                                                                                                |
| Sound effects                     | assets/audio/sfx/ (Kenney CC0 based)                                                     | Hits, deaths, casts, UI                                                                                                                                                                                                                                                                                                                                     |

### 11.2 Art gaps (new work)

| Asset                                                 | Count | Estimate                                                     |
|-------------------------------------------------------|-------|--------------------------------------------------------------|
| Grid cell overlay (valid, invalid, hover, enemy side) | 4     | Small                                                        |
| Star pips (1–3) and evolved rim                       | 4     | Small                                                        |
| Kinship icons                                         | 7     | Small; could crop from existing summon icons                 |
| Bench and shop slot frames                            | 2     | Small; nine-slice from assets/ui/                            |
| Prestige screen art (Reckoning, Lichdom)              | 2     | Medium; can reuse epilogue art from assets/sprites/epilogue/ |

All new art should follow the existing pixel-art pipeline (art_source/ →
assets/) so it matches.

## 12. Technical architecture

Same stack and conventions as Necropathy: Godot 4.3, statically typed
GDScript, no addons, data-driven numbers. The combat core is ported from
the main repo; the shop, board, economy and prestige are new.

### 12.1 Modules

| Module                                  | Origin                                                     | Role                                                 |
|-----------------------------------------|------------------------------------------------------------|------------------------------------------------------|
| combat/battle_sim.gd                    | New, wraps ported code                                     | Runs one wave at 20 ticks/s; headless or rendered    |
| combat/unit_ai.gd                       | Port of scripts/horde/summoned_unit.gd + horde_director.gd | Steering, targeting (GDD §4.9), class behaviours     |
| combat/rites.gd                         | Port of scripts/horde/summon_abilities.gd                  | Unit abilities on the Rite meter                     |
| combat/combat_resolver.gd               | Port of scripts/core/combat_resolver.gd                    | Single path for damage, healing, status, kills       |
| combat/spatial_hash.gd                  | Copy of scripts/core/spatial_hash.gd                       | Neighbour queries; no physics engine                 |
| enemies/formation_builder.gd            | New                                                        | Fills formation templates from an act's enemy table  |
| enemies/boss_kit.gd                     | Port, trimmed, from the 45 boss scripts                    | 2–3 attacks per boss                                 |
| run/shop.gd, run/board.gd, run/merge.gd | New                                                        | Offers, pools, placement, star-ups, evolution        |
| run/economy.gd                          | New                                                        | Bone income, costs, growth curves                    |
| meta/prestige.gd, meta/ossuary.gd       | New (Ossuary data reused)                                  | Reckoning, Lichdom, upgrades, automation             |
| meta/offline.gd                         | New                                                        | Farm-rate estimate and the offline results card      |
| save/save_game.gd                       | New, patterned on save_backup.gd                           | JSON save with versioned migration and a backup slot |

### 12.2 Conventions (from Necropathy's CLAUDE.md)

- **Every script starts with a header comment, and every member
  variable, constant and exported field is documented** with what it is,
  its units and its range.

- All tunable numbers live in scripts/data/\*.gd with no logic, each
  tagged \# GDD §N or \# TUNING (not in GDD).

- Pooled units and effects with generation counters; deterministic per
  seed.

- A headless --autotest that plays N descents with a bot (auto-merge,
  auto-level, auto-Reckon) and prints a summary: waves reached per hour,
  Soul Ash per hour, walls hit. This is the main balance tool for the
  growth curves.

### 12.3 Example data file

\## EconomyData: every tunable number for Bone income, costs and
growth.  
\## Logic lives in run/economy.gd; this file holds data only.  
class_name EconomyData  
  
\## Bone paid for winning wave 1, before any multiplier. Units: Bone.
Range 1-20.  
const BONE_BASE: float = 4.0 \# TUNING (not in GDD)  
  
\## Per-wave growth of Bone income (B(w) = BONE_BASE \*
BONE_GROWTH^(w-1)).  
\## Unitless multiplier. Range 1.01-1.15; must stay below ENEMY_GROWTH
for runs to wall.  
const BONE_GROWTH: float = 1.08 \# TUNING (not in GDD)  
  
\## Per-wave growth of enemy HP and damage (E(w) = E0 \*
ENEMY_GROWTH^(w-1)).  
\## Unitless multiplier. Range 1.03-1.12.  
const ENEMY_GROWTH: float = 1.07 \# TUNING (not in GDD)  
  
\## Cost growth for each class level (C(l) = tier cost \*
LEVEL_COST_GROWTH^l).  
\## Unitless multiplier. Range 1.05-1.30.  
const LEVEL_COST_GROWTH: float = 1.15 \# TUNING (not in GDD)  
  
\## Stat multiplier gained per class level, compounding. Unitless. Range
1.02-1.15.  
const LEVEL_STAT_GAIN: float = 1.08 \# TUNING (not in GDD)  
  
\## Shop price multiplier applied once per act after Act I. Unitless.
Range 1.0-2.0.  
const ACT_PRICE_SCALE: float = 1.35 \# TUNING (not in GDD)  
  
\## Longest stretch of offline time that pays out, before Fortune
upgrades. Units: seconds. Range 3600-86400.  
const OFFLINE_CAP_S: int = 43200 \# TUNING (not in GDD)

## 13. Scope, milestones and open questions

Ship a vertical slice of Act I first, prove that the wall-and-Reckon
loop is fun, then add acts in batches. Because the art exists, content
cost is mostly data entry and boss-kit trimming.

### 13.1 Milestones

1.  **Combat prototype.** Port the horde AI into battle_sim.gd; 5 base
    units vs. Crimson Covenant formations on the grid; deterministic
    replays. *Exit: the same board and seed give the same result 100
    times in a row, headless.*

2.  **Act I slice.** Shop, bench, merge, Bone, class levels, waves 1–30,
    Sir Alaric, Marshal Vael and Seraphine bosses, 12 base units,
    kinships and the 14 Bonds (25 since DECISIONS B1). *Exit: playtesters choose to push past
    wave 20 without being asked.*

3.  **Incremental layer.** Farm mode, offline progress, Reckoning, Soul
    Ash, the Ossuary, autotest bot. *Exit: the bot's waves-per-hour
    curve shows a clear wall and a faster second descent.*

4.  **Part I (Acts I–V).** 150 waves, 15 bosses, Commanders, sigils,
    evolutions, relics. *Exit: a first-time player reaches the first
    Lichdom in 2–5 days of normal play.*

5.  **Parts II and III.** Remaining 300 waves, all unit unlocks,
    Lichdom, automation, Last Claim. *Exit: wave 450 is clearable with
    automation inside the target pace.*

6.  **Launch polish.** Portrait mobile layout, Steam build,
    achievements, save migration tests.

### 13.2 Out of scope for launch

- PvP or asynchronous ghost battles (Necropathy's co-op relay could
  support it later).

- New units beyond Necropathy's 30 + 30 evolved.

- Monetisation of any kind.

### 13.3 Open questions

- [ ] Should Ossuary Tactics read the Necropathy save to grant unlocks
  (e.g. units already unlocked there start unlocked here)?

- [ ] Final name: *Ossuary Tactics* is a placeholder. Alternatives:
  *Necropathy: Grave Tactics*, *Necropathy Idle*.

- [ ] Grid size: 7 × 4 (TFT-like) or 5 × 3 (simpler on phones)?

- [x] Do the act-unlocked units each need a Bond (15 new Bonds), or are
  kinships enough? *Resolved (owner, Nov 2026; DECISIONS B1): yes, as in
  Necropathy: nine pairs, Winter's Edge and two capstones (§4.2).*

- [ ] Which signature rule do Acts IV, VI, VIII, IX, X, XII, XIV and XV
  keep (§5.2)?

- [ ] Is a 12 h offline cap right for a mobile audience, or should the
  base be 8 h?

- [ ] Is the grid placement-only (continuous movement after the start)
  right, or should movement snap to cells like TFT? Placement-only
  reuses far more code.
