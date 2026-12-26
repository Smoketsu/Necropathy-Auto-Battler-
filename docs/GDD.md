# Necropathy: Ossuary Tactics — Auto Battler GDD

Nov 27, 2026 · @Nate DeMarino

> **Revised by owner decision (Dec 2026, DECISIONS Z1-Z13).** The idle loop
> (Farm mode, Push, offline Bone, Skip animations, automation, class levels
> bought with Bone, the Reckoning as a voluntary reset) is replaced by a normal
> auto battler run: lives, one fight per round, the run moves on after a loss,
> and ends when the lives run out; the incremental part is the meta between
> runs. Sections 1, 2, 3.3, 5.4, 6, 7.4, 9, 10 and 13 are rewritten; the
> original text is in git history (before commit "Core loop rework").

## 1. Overview

**Ossuary Tactics** is an auto battler with incremental meta
progression. You draft Necropathy's undead onto a grid, watch them fight
the 15 acts' enemy factions on their own, round after round, until your
lives run out. How far the run got pays Soul Ash, which the Ossuary
turns into permanent power, so the next run goes further. Every art asset comes from the Tower-Defence-Necropathy repo and
the main game's repo (Smoketsu/Vampire-Survivors-Clone-Lol), and so does
most of the combat code.

**Pitch:** *Necropathy's horde, without the necromancer running around.
You place the army. It fights. Every round you buy, merge and rearrange;
every loss costs a life. When the last life goes, the run's depth becomes
Soul Ash, and the next run starts stronger.*

| Attribute                  | Value                                                                                                                         |
|----------------------------|-------------------------------------------------------------------------------------------------------------------------------|
| Genre                      | Auto battler with incremental meta progression (single-player, PvE)                                                           |
| Engine                     | Godot 4.3, GDScript, GL Compatibility (same as Necropathy)                                                                    |
| Platforms                  | PC (Steam), Web, mobile browser in portrait *and* landscape                                                                   |
| Session shape              | One run of about 15–30 minutes at 1×; the meta carries over between runs                                                     |
| Inspirations               | Teamfight Tactics / Super Auto Pets (drafting), roguelite meta progression (Hades, Vampire Survivors), Necropathy itself      |
| Relationship to Necropathy | Spin-off in the same universe; shares sprites, audio, enemy data and the horde AI. No save link at launch (open question §13) |

### Design pillars

1.  **The army is still the weapon.** The units, roles, synergies and
    evolutions are Necropathy's own; a Necropathy player should
    recognise every piece on the board.

2.  **Placement matters more than clicks.** Front row, back row, who
    stands next to whom: that's the skill. There's no reflex play.

3.  **Every run counts.** Every run ends with something to show for it:
    Soul Ash to spend, often a new wave record, an unlock or a boss beaten.

4.  **Respect the player's time.** A run is one succinct thing of about
    15–30 minutes, and a deeper start keeps it so as the meta grows.
    Nothing needs daily logins; there's no energy or stamina.

5.  **Reuse first.** A feature that needs brand-new art has to justify
    itself (§11).

## 2. Core loop

Two nested loops: **rounds** (one fight each, 15–45 s plus planning) inside a
**run** (until the lives run out, about 15–30 min at 1×), and the **meta**
between runs (Soul Ash, the Ossuary, unlocks; Lichdom much later). No fight
is ever replayed.

### 2.1 The round

1.  **Plan.** The shop is fresh every round, for free (Lock keeps it).
    Buy, sell, reroll, raise the Necromancer Level, equip sigils, and place
    up to *Army Cap* units on your 7 × 4 grid (front row is row 1); the
    rest wait on a 9-slot bench. The next formation is previewed, with
    what its bodies are weak to (§5.1); any foe shows its card.

2.  **Fight.** Press Fight to commit the round. Both sides fight
    automatically until one is wiped out or the 45 s Dawn timer expires
    (a timeout is a loss). The board is locked meanwhile; the shop and
    bench stay open.

3.  **Result.** The round pays its **Bone** (§6), won or lost, and the run
    moves on to the next wave either way. A loss costs a **life** (two for
    a stage boss); beating an act's final boss gives one back (never above
    the run's starting lives). Fallen undead come back next round at full
    HP.

4.  *March On* (off by default) starts the next round by itself after a 2 s
    pause; a normal round waits for Fight.

### 2.2 The run

- Waves are grouped into **stages** of 10 waves. Wave 10 of each stage
  is that stage's **boss** from Necropathy (Sir Alaric, Marshal Vael,
  Seraphine, and so on through the Green Mother). A boss that beats you
  is not fought again in that run: the run moves on.

- Three stages make an **act**, in Necropathy's act order: 15 acts, 45
  stages, 450 waves. Past wave 450 the run simply goes on with two-act
  mixes (the Last Claim, §7.4).

- A run starts with **4 lives** (Grave Wards adds more). At 0 the run is
  over: the results card shows the wave reached, rounds, bosses beaten
  and the **Soul Ash** paid (§9.1). Abandoning a run from the pause menu
  (confirmed) ends it the same way.

- **Start act.** A run may start at Act I or at any act whose previous
  act's final boss has ever been beaten. A deeper start arrives with a
  kit (Necromancer Level 7, 70 Bone to draft with, 4 free rerolls), so a
  run stays about 15–30 minutes however strong the meta gets. Soul Ash
  pays by the wave reached, so starting deeper is faster, never worse.

- **Boons.** After every 5th wave, won or lost, pick 1 of 3 boons that
  last for the run (unit, fight, economy or one-off effects; none comes
  twice). A start past Act I arrives with 4 picks.

- **Cursed Ground.** Before wave 8 of every stage, choose the next fight:
  the normal wave, or the same wave with +60% enemy HP and damage, or +45%
  and a second act's rule. Winning it pays an extra boon, 2 sigils or 25
  Bone; losing it costs the usual life and pays nothing extra.

### 2.3 Between runs

1.  Read the results card; spend Soul Ash in the Ossuary (every run should
    end with something to buy).

2.  Pick the next run's start act, difficulty, Oath tier, Commander,
    ultimate and relics.

3.  Descend.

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

Unlocks are permanent (they survive every run's end and Lichdom). Shop
prices are flat by tier (1 to 5 Bone) through every act.

### 3.2 Roles

| Role       | Units (examples)                                                                    | Board position | Job                                            |
|------------|-------------------------------------------------------------------------------------|----------------|------------------------------------------------|
| Frontline  | Warrior, Abomination, Bone Golem, Oni, Draugr Thane, Ushabti, Myrmidon, Ossuary Oak | Row 1          | Absorb hits, body-block ("undead don't dodge") |
| Skirmisher | Rogue, Bone Hound, Blood Spawn, Gargoyle, Fallen Hero, Bonehorn, Ophan              | Row 1–2        | Dive or flank the enemy back line              |
| Ranged     | Archer, Grave Drone, Iron Revenant, Ghost Saucer                                    | Row 3–4        | Sustained single-target damage                 |
| Caster     | Mage, Frost Wraith, Banshee, Fallen Seraph                                          | Row 3–4        | Area damage and status (chill, Dirge)          |
| Support    | Mender, Warder, Succubus                                                            | Row 3–4        | Heal, ward, charm                              |
| Siege      | Corpse Catapult, Powder Wraith                                                      | Row 4 / any    | Burst on packed foes and enemy structures      |

Each role also has its own rules (`RoleData`): frontline units draw
attention and charge their Rite by being hit; skirmishers are overlooked,
heal on hit, and leap to the enemy back line when placed behind row 1;
ranged units attack faster the longer they stay on one target; casters and
support charge their Rite over time.

### 3.3 How a unit grows

There are no class levels (revised by owner decision, DECISIONS Z5): a
unit's power in a run comes from its stars, sigils, evolution and
synergies, and across runs from the Ossuary, masteries, Commanders, relics
and Phylacteries.

1.  **Stars (merging).** Three copies of a unit merge into one ★★; three
    ★★ merge into a ★★★. ★★ is ×1.8 HP and damage, ★★★ is ×3.2 and
    unlocks its evolution. Stars last one run.

2.  **Evolution.** A ★★★ unit plus its **paired passive** (a sigil item,
    §8) evolves into its Necropathy evolution: Warrior → Death Knight,
    Mage → Lich, Archer → Gravebow, Abomination → Bone Colossus, and so
    on for all 29. Mender ★★★ + Warder ★★★ + Dark Benediction merge into
    the Profane Bishop, as in the main game. An evolved unit takes 2
    board slots' worth of Army Cap.

3.  **The meta.** Necrotic Marrow and Sharpened Bones (compounding HP and
    damage), Bone Mail, masteries (lifetime kills of the class), the
    Commander's aura, relics and Phylacteries all multiply every unit,
    through one composition point.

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

### 3.5 Where a unit stands (DECISIONS PM1-PM7)

Three cells are marked each stage, the same on both grids: Consecrated
Ground (+30% damage, -25% HP), the High Tomb (+1.5 range, +15% damage for
shooters and casters) and the Open Grave (rises once at 35% HP). They serve
whoever starts the fight there. The 12 base classes also read the four cells
beside them: some want their own kind, some want to be alone, priests help
their neighbours, the Abomination and the Frost Wraith hinder theirs.

## 4. Synergies

There are two layers. **Kinships** are new, broad traits that count
units of a kind (the classic auto battler trait bar). **Bonds** are
Necropathy's 14 existing synergies, kept as specific two-class combos.

### 4.1 Kinships (new)

Each unit has one home kinship; the classes won from Acts II-XV are Turncoats
too. Duplicates of a class count once, an evolved unit counts its class twice.

**Revised Dec 2026 (DECISIONS KV1-KV7):** the top threshold of every kinship no
longer gives a larger bonus. It asks for one of two **vows**, each a gain with a
cost, instead of the tier below (the last column below gives the lower tiers).

| Kinship | At the top, one of |
|---|---|
| Bone (6) | *Never Rest*: stand up twice at 40% HP, -15% damage / *Bone Fury*: +70% damage, never stand up |
| Constructs (4) | *Bulwark*: 30% less damage taken, ignore 2 statuses, attack 15% slower / *Overdrive*: attack 18% faster, no armour, ignore no status |
| Flesh (4) | *Funeral Feast*: ally deaths heal 12% and add 8% damage, -15% HP / *Gorged*: +55% HP, deaths feed nothing |
| Spirit (4) | *Open Veil*: Rites charge 80% faster, +20% damage taken / *Half Seen*: 35% less damage taken, Rites no faster |
| Champions (4) | *The Long Hunt*: +25% damage a kill, none before / *Death Duel*: +55% damage, +25% damage taken |
| Clergy (3) | *Sanctuary*: the front row starts warded for 30% HP, no extra healing / *Martyrs*: +150% healing, Clergy -15% HP |
| Bound (3) | *Shackles*: every 2nd hit stuns 1 s, +10% damage taken / *Unbound*: +20% damage, no stuns |
| Turncoats (4) | *No Mercy*: the first hit on each foe +150%, +15% damage taken / *Sold Secrets*: that hit makes the foe take 30% more from then on, no extra damage |

| Kinship    | Units                                                                         | Thresholds | Effect                                                                                                 |
|------------|-------------------------------------------------------------------------------|------------|--------------------------------------------------------------------------------------------------------|
| Bone       | Warrior, Archer, Bone Hound, Bone Golem, Bonehorn, Ossuary Oak, Powder Wraith | 2 / 4 / 6  | Bone units reassemble once per wave at 30% / 50% HP                                                    |
| Constructs | Gargoyle, Ushabti Sentinel, Iron Revenant, Grave Drone, Ghost Saucer          | 2 / 4      | +20% armour; ignore the first status effect each wave                                           |
| Flesh      | Abomination, Blood Spawn, Spawn of the Deep, Corpse Catapult                  | 2 / 4      | Each ally death heals Flesh units 5% max HP and grows them +3% size and damage (stacks per wave) |
| Spirit     | Mage, Frost Wraith, Banshee, Bound Ophan                                      | 2 / 4      | +25% Rite charge (§5.3)                                                                         |
| Champions  | Grave Rogue, Myrmidon Shade, Draugr Thane, Fallen Hero                        | 2 / 4      | +15% damage, +3% per kill this wave                                                             |
| Clergy     | Grave Mender, Crypt Warder, Fallen Seraph                                     | 2 / 3      | +30% healing                               |
| Bound      | Bound Oni, Succubus, Archfiend                                                | 2 / 3      | Every 4th hit stuns for 0.5 s (half on bosses)                                                 |
| Turncoats  | Every class won from Acts II-XV (16), beside its home kinship                 | 2 / 4      | Their first hit on each foe deals +50% (half on bosses)                                                |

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

- **Wind-ups.** A basic action winds up for 30% of its interval before it
  lands; killing, stunning or lifting the attacker cancels it.

- **Counters.** Blade blows beat Light bodies; Shot beats Swift and is
  resisted by Heavy; Soul beats Heavy and is resisted by Swift (×1.3 /
  ×0.75, both armies). Heavy = frontline and siege, Swift = skirmishers,
  Light = everyone else.

- **The Last Hour.** From 25 s both sides deal +10% more damage each
  second and healing is halved, so few fights reach the Dawn.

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

Each unit has a **Rite meter** that fills by doing its role's job:
attacking (+5 to +10), taking damage (most for the frontline) and, for
casters and support, over time (+2 a second). At 100 it casts its Necropathy
summon ability (from summon_abilities.gd): Abomination stomp, Gargoyle
dive, Banshee Dirge, Frost Wraith Deep Freeze, and so on. Evolved units
have their evolved ability.

### 5.4 Speed

- Watch speed: 1×, 2×, 4× (8× after a Soul Ash upgrade).

- Every fight is watched (or fast-forwarded); there is no headless farm
  and no offline progress (revised by owner decision, DECISIONS Z2).

## 6. Economy

One run currency, **Bone**, pays for everything inside a run: a standard
auto battler economy of small whole numbers (revised by owner decision,
DECISIONS Z3). The wall that ends a run is the enemy curve outgrowing the
board; the meta (§9) moves the wall back run after run.

### 6.1 Growth curves (all TUNING)

Enemy HP and damage at wave *w*, with an early ramp that starts at ×0.5
and reaches ×1 at wave 50 (a run's board starts small; DECISIONS Z4):

E(w) = E_0 \cdot 1.07^{w-1} \cdot \mathrm{ramp}(w)

A unit's in-run power is bounded (stars, Army Cap, evolutions, sigils,
synergies), so how deep a run gets is set by the meta multipliers.

### 6.2 Bone sources

| Source             | Amount                                                                   |
|--------------------|--------------------------------------------------------------------------|
| Every round        | 5 Bone, +1 every 10 rounds played in the run (at most +3)                |
| A won round        | +1 (+3 for a stage boss)                                                 |
| Interest           | +1 per 10 Bone held when the fight ends, at most +5                      |
| A win streak       | +1 from 3 wins in a row, +2 from 6                                       |
| A loss streak      | +2 from 2 losses in a row, +4 from 3                                     |
| Grave Tithe        | +1 per level every round (Ossuary)                                       |
| Selling a unit     | Everything it cost                                                       |
| A run's start      | 3 Bone from Act I; the start-act kit's 70 Bone from a later act          |

### 6.3 The shop

- 5 offers per roll, fresh every round. A free reroll comes after every
  boss first beaten in the run.

- Reroll: 2 Bone. Lock: keep the current offers through the next round.

- Unit prices are flat by tier: 1 / 2 / 3 / 4 / 5 Bone.

- Offer odds depend on **Necromancer Level** (1–10), which is bought
  with Bone. Each level also adds +1 Army Cap (3 at level 1, 12 at level
  10).

| Necromancer Level | Tier 1 | Tier 2 | Tier 3 | Tier 4 | Tier 5 | Level-up cost (flat) |
|-------------------|--------|--------|--------|--------|--------|----------------------|
| 1–2               | 75%    | 25%    | 0%     | 0%     | 0%     | 2 / 4                |
| 3–4               | 50%    | 35%    | 15%    | 0%     | 0%     | 6 / 8                |
| 5–6               | 30%    | 35%    | 25%    | 10%    | 0%     | 12 / 16              |
| 7–8               | 15%    | 25%    | 35%    | 20%    | 5%     | 20 / 26              |
| 9–10              | 10%    | 15%    | 30%    | 30%    | 15%    | 32 / top             |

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

Past wave 450 a run simply goes on (it is no longer a mode to enter;
DECISIONS Z8): each wave mixes two acts' rules (as the Green Mother's Last
Claim does) and E(w) keeps growing. The best wave past 450 is the
long-term record and pays a bonus Soul Ash multiplier.

## 8. Commanders, sigils and relics

### 8.1 Commanders (the 54 necromancers)

You pick one of Necropathy's 54 playable characters as **Commander** for
each run. The Commander stands behind your back row and never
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

**Ultimates.** Necropathy's 4 ultimates are chosen before the run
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

- **Forging:** two sigils on one unit become one forged sigil in one slot:
  both stats, plus a keyword from each (Bleed, Chill, Barrier or Haste).
  It is permanent, and either half still triggers its evolution (DECISIONS
  SF1-SF6).

- **Sources:** each boss's first clear (a fixed sigil), each miniboss's
  first clear (random), and the shop (1 sigil offer per roll at 3× a tier
  5 price).

- Sigils last for the run and are lost at its end unless pinned by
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
| Deathlord's Seal  | Start each run with a free ★ of every tier 1 unit, −15% unit HP |
| Grave Lantern     | Boss first clears drop 1 extra sigil, fewer shop sigil offers       |
| Lich's Phylactery | Once per wave, your first unit to fall revives at 40%, −20% HP      |
| Black Banner      | Soul meter starts each wave half full                               |

## 9. Meta progression and modes

Between runs: **Soul Ash** (paid at the end of every run) buys the
Ossuary; unlocks, masteries, Commanders and relics accumulate; much later
a rare **Lichdom** resets the Ossuary for Phylacteries, a permanent
multiplier. There is no automation (revised by owner decision, DECISIONS
Z2, Z8).

### 9.1 What carries over

| Kept?         | The end of a run                                                   | Lichdom (prestige)                                       |
|---------------|--------------------------------------------------------------------|----------------------------------------------------------|
| When          | Lives out, or abandoned                                            | Between runs, once wave 100 was won in the cycle         |
| Pays          | Soul Ash                                                           | Phylacteries                                             |
| Resets        | The run (wave, Bone, board, stars, Necromancer Level, sigils)      | Soul Ash, Ossuary levels, the Oath tier, the pinned sigil |
| Keeps         | Everything else (Ossuary, unlocks, start acts, relics, masteries)  | Unlocks, start acts, relics, masteries, achievements     |

Soul Ash at the end of a run, where *W* is the highest wave won in it and
*M* stacks difficulty, Oath, Ash Harvest and the Last Claim record:

SA = \left\lfloor 2 \cdot (W/10)^{2.2} \cdot M \right\rfloor

The exponent above 2 rewards going further. The right rail shows what
ending now would pay.

### 9.2 The Ossuary (Soul Ash upgrades)

| Tree        | Upgrades                                                                                                                                    |
|-------------|---------------------------------------------------------------------------------------------------------------------------------------------|
| Necromancy  | Necrotic Marrow and Sharpened Bones (+12% unit HP / damage per level, compounding, 50 levels), Legion of Bone (+1 Army Cap), Commander's Presence |
| Shadowcraft | Quickened Rites (+Rite charge), Dark Tithe (+Soul meter), faster watch speed (8×)                                                           |
| Survival    | Bone Mail (+armour), Grave Wards (+1 life every run), Last Rites (first unit to fall each round survives at 1 HP)                            |
| Fortune     | Ash Harvest (+Soul Ash), Grave Tithe (+1 Bone every round)                                                                                  |
| Dominion    | Chosen Vanguard (start with a ★★ tier 1 unit), Reliquary (pin 1 sigil into the next run), Relic Altar (+relic slots)                        |
| Oath        | Profane Oath tiers 1–5: tougher waves for more Soul Ash                                                                                     |

Head Start, Fate's Thread and the offline cap are gone; their Soul Ash is
refunded to old saves (DECISIONS Z9, Z11).

### 9.3 Lichdom (Phylacteries)

Each Phylactery earned gives +25% unit HP and damage, multiplicative with
everything else, for good. A Lichdom pays
P = ⌊6 · (W/100)^1.5⌋ Phylacteries (W = the cycle's best wave) and is
taken between runs, in the Ossuary.

### 9.4 Other systems carried over

- **Masteries:** one per class, 3 levels, earned by the class's lifetime
  kills (250 / 1500 / 6000; DECISIONS Z10). Each level adds +8% HP and
  damage to that class for good.

- **Difficulty:** Initiate, Necromancer, Lich, Deathlord, chosen per run;
  harder settings multiply Soul Ash (×0.8 to ×2.0, as in Necropathy).

- **Achievements and titles:** boss kills, class kills, wave records, runs
  ended, Lichdoms.

### 9.5 Modes

- **Run:** the main mode (§2), past wave 450 included (§7.4).

- **Oath trials:** fixed-seed challenges built from Necropathy's run
  modifiers with fixed boards. They pay relics and cosmetics, not power
  (the Trials menu).

## 10. UI and controls

One main screen does almost everything: the board, with the shop and
bench docked below it. Menus reuse Necropathy's existing UI kit
(assets/ui/: crimson, gold, soul and violet buttons and bars).

### 10.1 Main screen (landscape)

| Area       | Contents                                                                                                           |
|------------|--------------------------------------------------------------------------------------------------------------------|
| Top bar    | Wave and stage (e.g. *Act III · Castle Sanguis · Wave 7/10*), lives, Bone and the next round's income, Fight, watch speed, March On |
| Left rail  | Kinship and Bond tracker (counts and thresholds, greyed when inactive)                                             |
| Centre     | Your 7 × 4 grid facing the enemy grid; the next formation is previewed during the pause                            |
| Right rail | Next boss preview, the Soul Ash the run's end pays now, the record, Ossuary; Commander portrait, Soul meter, ultimate |
| Bottom     | 9-slot bench, then the 5-slot shop, reroll, lock, Necromancer Level button, the army / sigil panel                 |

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

- The army panel shows each owned class's best copy: stars, HP and
  damage, and the copies owned toward the next star.

- Big numbers use short suffixes (1.2K, 3.4M, 5.6B, then 1.2e12) with a
  setting for full scientific notation.

- The results card at a run's end always shows: the wave reached, rounds,
  bosses beaten, Soul Ash paid, and a new record when there is one.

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
| Prestige screen art (results card, Lichdom)              | 2     | Medium; can reuse epilogue art from assets/sprites/epilogue/ |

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
| meta/prestige.gd, meta/ossuary.gd       | New (Ossuary data reused)                                  | The end of a run (Soul Ash), start acts, upgrades    |
| meta/lichdom.gd                         | New                                                        | Lichdom and Phylacteries                             |
| save/save_game.gd                       | New, patterned on save_backup.gd                           | JSON save with versioned migration and a backup slot |

### 12.2 Conventions (from Necropathy's CLAUDE.md)

- **Every script starts with a header comment, and every member
  variable, constant and exported field is documented** with what it is,
  its units and its range.

- All tunable numbers live in scripts/data/\*.gd with no logic, each
  tagged \# GDD §N or \# TUNING (not in GDD).

- Pooled units and effects with generation counters; deterministic per
  seed.

- A headless --autotest that plays N runs with a bot (shop, merge,
  placement, the Ossuary between runs, start acts, Lichdoms) and prints a
  summary: per run the start wave, wave reached, rounds, minutes at 1×,
  Soul Ash and purchases, and the progression curve over runs. This is the
  main balance tool.

### 12.3 Example data file

```gdscript
## EconomyData: every tunable number of a run's Bone economy and the enemy
## growth curve. Logic lives in run/economy.gd; this file holds data only.
class_name EconomyData

## Per-wave growth of enemy HP and damage (E(w) = E0 * ENEMY_GROWTH^(w-1)).
## Unitless multiplier. Range 1.02-1.12.
const ENEMY_GROWTH: float = 1.07  # TUNING (not in GDD)

## Base Bone paid after every fight (won or lost). Units: Bone. Range 1-20.
const ROUND_BONE: int = 5  # TUNING (not in GDD)

## Interest: +1 Bone per this many Bone held when the fight ends. Units: Bone. Range 1-100.
const INTEREST_PER: int = 10  # TUNING (not in GDD)
```

## 13. Scope, milestones and open questions

Ship a vertical slice of Act I first, prove that the run loop is fun,
then add acts in batches. Because the art exists, content
cost is mostly data entry and boss-kit trimming.

### 13.1 Milestones

1.  **Combat prototype.** Port the horde AI into battle_sim.gd; 5 base
    units vs. Crimson Covenant formations on the grid; deterministic
    replays. *Exit: the same board and seed give the same result 100
    times in a row, headless.*

2.  **Act I slice.** Shop, bench, merge, Bone, waves 1–30,
    Sir Alaric, Marshal Vael and Seraphine bosses, 12 base units,
    kinships and the 14 Bonds (25 since DECISIONS B1). *Exit: playtesters choose to push past
    wave 20 without being asked.*

3.  **Incremental layer.** Lives, the end of a run, Soul Ash, the
    Ossuary, the multi-run bot. *Exit: the bot's runs end at a clear wall
    that moves back run after run* (revised, DECISIONS Z12).

4.  **Part I (Acts I–V).** 150 waves, 15 bosses, Commanders, sigils,
    evolutions, relics. *Exit: a first-time player reaches the first
    Lichdom in 2–5 days of normal play.*

5.  **Parts II and III.** Remaining 300 waves, all unit unlocks,
    Lichdom, Last Claim. *Exit: wave 450 is reachable by the meta.*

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

- [x] Is a 12 h offline cap right for a mobile audience? *Moot (owner, Dec
  2026; DECISIONS Z2): offline progress is gone.*

- [ ] Is the grid placement-only (continuous movement after the start)
  right, or should movement snap to cells like TFT? Placement-only
  reuses far more code.
