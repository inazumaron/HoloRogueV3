# Vtuber Roguelike: Character Design

Status: working draft, separate from game_design.md and terrain_character_design.md. Neither of those is modified by this file. Perk specifics are intentionally deferred to implementation; this file only records general direction.

Legend:
- **[Decided]**: stated by the designer, treat as fact.
- **[Leaning]**: designer leans this way, not locked.
- **[Proposed]**: suggested during discussion, not confirmed.
- **[Open]**: not yet decided. Ask before assuming.

Kits are drafts and may be remade after reading more of each character's lore and trivia.

---

## 1. Principles [Decided unless noted]

- **Kit shape.** A kit has a specialty (what it is good at) and some form of sustain (damage reduction, regen, shield, dodge, life steal). Exception: Ina has little sustain, offset by unattackable summons.
- **Terrain link is a general idea only.** Earlier the idea was that a character plays best in their own terrain. That is now only a loose guideline, because it made lore-accurate, individual kits harder to write.
- **Attacks are manual.** An attack is a mouse click, unless stated otherwise (summons).
- **Holding the attack button** registers as a hold event. For weapons with no hold event it means "keep attacking when ready", so fast attackers do not need repeated clicking.
- **Collabs give passives, not weapons.** A collab character never gives the player their weapon. They give a passive effect matching their perks or vibe.
- **Collab passive base** [Proposed]: free on recruit, always on, needs no button; the 4 collab perks upgrade or extend it.
- **Perk specifics** are deferred. Only a general direction is recorded per character.

## 2. Weapon taxonomy [Decided]

| Category | Subtype | Description | Characters |
|---|---|---|---|
| Melee | Brawler | Fast hitting, low damage | Gura |
| Melee | Tank | Slow, ok damage, relies on sustain or defense | Noel, Ollie, Watame |
| Melee | Nuker | High damage, slow hitting | Calliope |
| Mid range | Lobber | Ignores cover and obstacles, effect on impact, usually AOE | Pekora, Fauna |
| Mid range | Spread shot | Attacks over a wider but limited range | Coco |
| Mid range | Rapid fire | Accumulates, attacks in a limited range | Risu |
| Ranged | DPS | Single attacks, fast rate of fire | Flare, Aqua |
| Ranged | Charge | Hold for a powerful long-range attack, high cooldown | Shion |
| Others | Summon | Summons do the attacking | Mio, Luna, Ina |
| Others | Mixed | Contains multiple categories | Marine (melee plus mid range) |

Notes:
- Three Tanks is intentional; Noel, Ollie and Watame should play differently, and the subtype is only for categorizing.
- Lobber vs. Summon: Fauna's saplings die off on their own, so they act like a temporary DoT and count as Lobber. Summons are managed units that persist or are replaced.

**Weapon architecture** [Leaning]: weapons are separate objects that pass behavior to the character. There are generic bases for melee, mid-range lob and ranged, and each character inherits and tunes one (for example, Calliope's scythe inherits the generic melee weapon). Summons have no generic base and take more custom work.

Suggestions for implementation [Proposed]:
- One input interface for all weapons (press, hold, release, aim position), so charge, rapid fire and plain click are just different reactions.
- Subtypes (Brawler, Tank, Nuker) as tuning data on a shared base, with script overrides only where needed.
- Marine's mixed weapon as a composite of a melee and a mid-range child, fired together.
- Weapons expose the stats they actually have, so generic stat-up perks can check for a stat and drop out of the pool when the weapon lacks it.
- One placed-entity component (hp, decay rate, targetable flag, cap) to cover Fauna's saplings, Luna's knights, Ina's tentacles, gas and bubbles.
- Per-hit passives (ignite, kill boosts) risk snowballing on fast attackers; consider normalizing by attack interval.

## 3. Roster overview

| Character | Terrain | Weapon | Sustain | Tier |
|---|---|---|---|---|
| Calliope Mori | Graveyard | Melee, Nuker | Damage reduction | MVP |
| Shirogane Noel | City | Melee, Tank | Damage reduction, delayed regen | MVP |
| Houshou Marine | Harbor | Mixed (melee plus mid range) | Stamina-limited roll, close-call bonus | MVP |
| Usada Pekora | Hills | Mid range, Lobber | Lucky bunny (ignore damage, then cooldown) | MVP |
| Shiranui Flare | Forest | Ranged, DPS | Life steal as regen while enemies burn [Leaning] | MVP |
| Kureiji Ollie | Graveyard | Melee, Tank | Heals off damage taken after a while | Candidate |
| Murasaki Shion | Graveyard | Ranged, Charge | [Open] | Candidate |
| Himemori Luna | City | Summon | Tanky shield knights | Candidate |
| Kiryu Coco | City | Mid range, Spread shot | Dragon scale (defense perk) | Candidate |
| Minato Aqua | Harbor | Ranged, DPS | Temporary buffs or heals from cleaning up fallen enemies | Candidate |
| Gawr Gura | Harbor | Melee, Brawler | Rage meter heals part of her health | Candidate |
| Tsunomaki Watame | Hills | Melee, Tank | Shield from ramming, healing in night fever | Candidate |
| Ceres Fauna | Hills | Mid range, Lobber | [Open] | Candidate |
| Ookami Mio | Forest | Summon | [Open] | Candidate |
| Ayunda Risu | Forest | Mid range, Rapid fire | Agility (dodge roll, dash) | Candidate |
| Ninomae Ina'nis | Void | Summon | Little; offset by unattackable summons | Candidate |

## 4. MVP characters

### Calliope Mori (Graveyard)
- **Main kit** [Decided]: grim reaper, rapper, dad. Scythe with a large AOE melee hit, strong against swarms and many incoming attacks.
- **Perk direction:** death-related: power-up on kill, chance to instantly kill, chaining kills, a rap zone that weakens attacks entering it.
- **Collab passive** [Decided]: kills grant a short, stacking damage boost.

### Shirogane Noel (City)
- **Main kit** [Decided]: beef-loving knight with a mace. Short reach, heavy hits that break defenses so following hits deal more damage. Damage taken is reduced by her defense, and she heals damage after some time.
- **Perk direction:** durability and armor break, wearing enemies down slowly.
- **Collab passive** [Decided]: defense up only. Armor break moved to a collab perk, because breaking armor with fast-hitting weapons could snowball.

### Houshou Marine (Harbor)
- **Main kit** [Decided]: pirate with a flintlock and a cutlass, slashing and firing together. Accuracy is mid range, but hits deal a lot. Gets excited by close calls and performs better with more enemies around. Can roll to reposition, but tires quickly.
- **Weapon:** Mixed. Which subtypes make up her melee and mid-range parts is [Open].
- **Collab passive** [Decided]: bonus damage and attack speed per nearby enemy, up to a cap.

### Usada Pekora (Hills)
- **Main kit** [Decided]: prankster bunny who throws bombs at a target location. Bombs deal no damage until they land, pass through obstacles, and deal AOE damage. Moves fairly fast. A glass cannon.
- **Perk direction:** drop bombs while running away, throw more bombs, larger AOE.
- **Collab passive** [Decided]: lucky bunny. Ignores one hit, then goes on a long cooldown.

### Shiranui Flare (Forest)
- **Main kit** [Decided]: dark elf archer and pyromaniac. Bow lets her attack from any distance. Fire burns enemies, stops them from healing and spreads to others they touch.
- **Collab passive** [Decided]: attacks can ignite. This applies to default attacks based on how the equipped weapon inflicts damage, so summons deal fire damage.
- **Collab perks locked:** anti-heal and spreading flames.
- **Sustain** [Leaning]: life steal, flavored as regen while enemies are burning.

## 5. Candidate characters

### Kureiji Ollie (Graveyard)
Zombie, loud, extroverted, plays chess, a fan of many other vtubers. Sword for AOE damage. As a zombie she heals off damage taken after a while. As a fan she gets a bigger bonus than usual when in collab. Other perks to consider.

### Murasaki Shion (Graveyard)
Witch with mid-range projectile spells, weak against swarms. Click and hold charges the attack into a beam with AOE damage; holding may also cycle spells for different effects.

### Himemori Luna (City)
No active attack: passively summons up to 3 orbiting knights of three types (spear, shield, archer). Her click switches a knight to another type. Dead knights are replaced after a while. Perks improve knights, add variety, or raise the count.

### Kiryu Coco (City)
Yakuza dragon. Fire breath in a cone that burns everything caught inside. Perks: dragon scale (defense), Asacoco gas (AOE that her breath can ignite), Asacoco plug (single-target projectile that explodes when burned).

### Minato Aqua (Harbor)
Gamer maid with a gun, ranged DPS with a fast rate of fire. Thrives solo and boosts with each missing collab, possibly boosting items so it is not a demerit. Cleaning up fallen enemies gives temporary buffs or healing.

### Gawr Gura (Harbor)
Trident that pierces in a line. A rage meter filled by attacking heals part of her health and grants temporary stat boosts. Traps enemies in bubbles; she can pop them by attacking or slip past safely and pop them later.

### Tsunomaki Watame (Hills)
Rams targets with her horns and gains shield as she does. In night fever mode her attack becomes a beam that converts damage into healing.

### Ceres Fauna (Hills)
Mother nature with the world tree. Throws saplings that grow into stationary turrets attacking nearby enemies. An encouragement aura boosts saplings planted near her. Saplings wilt after a while.
- No cap on saplings; the count is naturally limited by her firing speed.
- Enemies can attack saplings, and their stats scale off Fauna's attack.
- [Leaning] Saplings lose a percentage of hp over time so duration is fixed, and their hp can scale off Fauna's hp.

### Ookami Mio (Forest)
Tarot card reader who attacks through her avatar Hatotaurus. Perks draw tarot cards that decide its attack pattern, type, buffs and effects. Designer notes this is ambitious.

### Ayunda Risu (Forest)
Throws nuts at medium range and can accumulate them for rapid fire. Very fast and agile, with dodge roll and dash. Upgrades give nuts random effects that stack on enemies.

### Ninomae Ina'nis (Void)
A book that summons tentacles from the ground.
- Tentacles appear at the cursor on click, cannot be attacked by enemies, and attack anything in range.
- Up to about 4 at a time. Summoning another at the maximum unsummons the oldest, so positions rotate.
- Perks: dark aura that slows enemies near her; tentacles prioritize enemies inside it and are boosted inside it.
- Little sustain, offset by unattackable summons. Positioning is key.

## 6. Terrain assignments and pools

- 18 terrains are planned, each with 3 characters. Characters are matched to terrains by theme only; mechanics for most are undecided. [Decided]
- The MVP uses 5 terrains: Graveyard, City, Harbor, Hills, Forest. Void has Ina plus 2 more characters planned, with no mechanics yet. [Decided]
- Very similar terrains share a character pool (for example Treetops with Forest, a Plains 2 with Plains). [Decided]
- A pool may start with 6 characters and treat the shared terrain as a secondary option once new terrains arrive. [Leaning]
- Void can appear as early as level 4. [Decided]

## 7. Open items

1. **Summon hits and kills.** Flare's ignite counts summons (default attacks). Whether Calliope's kill boost counts kills by summons is [Open]; applying one rule everywhere is cleaner.
2. **Per-hit effects on fast attackers.** Normalizing by attack interval is only [Proposed].
3. **Collab passives** for the 11 candidates, plus Void's 2 other characters and Void enemies.
4. **Marine's mixed subtypes** (which melee and mid-range subtypes).
5. **Sustain gaps:** Shion, Fauna and Mio have none stated.
6. **Collab base passive rules** (free on recruit, always on, 4 perks extend it) are [Proposed].
7. **Mio's tarot scope.** A small deck drawn once per room is a [Proposed] safer first version.
8. **Main doc targets are stale.** game_design.md still says about 30 characters and 5-6 per terrain; with 18 terrains of 3 characters each and shared pools, those numbers need a rewrite when the docs are updated.
