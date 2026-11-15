# Vtuber Roguelike: Enemy Design

Status: working draft, 2026-11-15. Graveyard, City and Harbor are drafted for all three tiers. Hills is started, Forest and Void are not designed. Numbers (hp, damage, counts) are intentionally not set yet.

Legend:
- **[Decided]**: stated by the designer, treat as fact.
- **[Leaning]**: designer leans this way, not locked.
- **[Proposed]**: suggested during discussion, not confirmed.
- **[Open]**: not yet decided. Ask before assuming.

---

## 1. General rules [Decided unless noted]

- **Tiers.** Early (levels 1-3), Mid (levels 4-6), Late (levels 7-10).
- **Blending.** Earlier-tier enemies can appear in later levels. Level 4 is mostly early tier with a few mid tier, slowly replaced so that by level 6 it is mostly mid tier with a bit of early tier. Lower-tier enemies that remain mean more of them. [Proposed] The same shift applies from mid to late.
- **Factions follow the pool.** Which enemies appear is based on which characters are in the terrain's pool; enemy factions are themed on them (for example the Graveyard's deadbeats, zomrades and shio-idren).
- **No room timers.** Time pressure comes from enemies, not a clock.
- **Telegraphs.** A red blinking circle or hitbox marks where a big attack is about to land. [Proposed] Line attacks use a stretched version (blinking rectangle).
- **Fliers ignore obstacles.**
- **Support enemies** (buffers, summoners, converters) are priority targets inside a crowd.

## 2. Graveyard: swarms

- **Pool:** Calliope, Ollie, Shion. **Factions:** deadbeats (skeletons), zomrades (zombies), shio-idren (catlike creatures; witches are associated with them).
- **Idea:** many enemies, mostly easy to kill. Late game checks whether the player can handle large swarms.

**Early tier**
- **Zombie:** slow, chases the player, melee, appears in big numbers.
- **Skeleton:** fragile, a bit fast, dies in 1 hit, ranged. It attacks with its own body, so launching an attack damages itself.
- **Witch:** maybe a bit rarer. Summons zombies and/or skeletons, and can also launch ranged attacks without the self-damage issue. Balanced by appearing in lower numbers.

**Mid tier**
- **Abomination:** a zombie made of many zombies. Slow, tanky, appears in small numbers. When first killed it splits into many smaller, faster body parts that act like zombies but faster.
- **Skeleton with lightsticks:** same skeleton mechanic with more ammo (lightsticks). It cheers surrounding enemies, giving them movement and/or damage buffs.
- **Witch with broom:** moves faster and over obstacles while moving. It must stop to cast attacks, which is the opening to attack it.

**Late tier**
- **Corpse pool:** a large stationary zombie that throws body parts at the player, which become enemy zombies. Can be destroyed.
- **Crypt:** a stationary building that spawns random kinds of skeletons, now also with melee variety. Can be destroyed.
- **Instructor:** a witch that does not attack directly, instead converting various enemies into an enhanced version of themselves.

**Late-game intent.** With instructors, the player must reach them quickly or the whole swarm gets powered up, and the corpse pool and crypt keep supplying enemies to convert. Without a way to deal with large swarms it is likely a game over.

## 3. City: durability

- **Pool:** Noel, Luna, Coco. **Factions:** knights and dragons (placeholder names; fan names not on hand).
- **Idea:** enemies start few, are armored and can take a hit. It punishes taking too long, so the player needs solid single-target damage.
- **Reinforcements.** Callers can bring the room back to its starting enemy count: if 1 enemy is left, reinforcements restore the number of enemies the room started with. This is the cap. [Decided]

**Early tier**
- **Knight:** standard, sword and shield.
- **Archer:** slow to line up a shot, but the shots are fast and hard to dodge.
- **Baby dragon:** mid range, flies, big AOE attack, low defense, high hp, slow moving.

**Mid tier**
- **Guard captain:** maybe a spear, mid range, a bit fast. Summons reinforcements when brought to low health, then switches to ranged fighting.
- **Trumpet blower:** mainly calls for help, summoning tier 1 (early tier) units.
- **Drake:** bigger AOE but more charge-up. Otherwise similar to the baby dragon with better stats.

**Late tier**
- **Champion:** champion aura makes nearby units take less damage and deal more. Occasionally calls for reinforcements.
- **Healer:** dedicated healer that prioritizes champions and other knights. Tries to run when the player is near.
- **Dragon:** big AOE that can sweep a large portion of the map. Telegraphed, but with a sharper margin than drakes. Flies around the map attacking.

## 4. Harbor: space and burst

- **Pool:** Marine, Aqua, Gura. **Factions:** pirates, shrimps, gray cats.
- **Idea:** limited play area with the sea on the edges, and enemies can come up unannounced. Difficulty is movement or burst damage. Enemies are somewhat tanky with big AOE and big damage, but telegraphed, giving the player time to burst them down or reposition. The danger is getting cornered.

**Early tier**
- **Pirate:** normal melee, chases the player, stops and deals a big sword swing. Swings in from the sides of the screen.
- **Shrimp fighter:** like the pirate but appears from the water with a splash on screen. The landing spot is telegraphed. Hits less hard but also attacks normally in melee.
- **Gray cat:** floats around. Once the player enters its range it coils up, then launches itself in a straight line. If it misses it goes out of bounds by itself; otherwise it coils up again after a delay and repeats.

**Mid tier**
- **Pirate with cannon:** shoots like a lob.
- **Shrimp fighter (jumper):** jumps again as an attack.
- **Cat with hairball:** a hairball shot that hits a line.

**Late tier**
- **Pirate captain:** targets a location to rain cannonballs on it, and also attacks with melee.
- **Shrimp fighter (advanced):** more AOE attacks and similar.
- **Cat with exploding hairball:** the hairball explodes into many directions. [Open, for consideration]
- In general, bigger AOE.

## 5. Hills: "don't let them catch you" (started)

- **Pool:** Pekora, Watame, Fauna. **Factions:** rabbits, sheep, saplings (maybe seeds).
- **Idea:** high damage but fragile. Could be a swarm or something else entirely. [Open]
- **Earlier notes** [Decided]: looks peaceful with harmless-looking animals, but the rabbits carry knives and other weapons. Small and fragile but move a lot, and jump at the player when it gets too close. Kamikaze rabbits explode on contact. The player is meant to use terrain to make space and prevent being jumped.
- **Tiers:** [Open]

## 6. Forest (not started)

- **Pool:** Flare, Mio, Risu.
- **Earlier notes** [Decided]: slow treants use long branches to attack, and continuously heal through photosynthesis, making them hard to approach or deal with. Birds move around to peck, and when hit retreat to roost, replenishing health if not taken care of.
- **Tiers:** [Open]

## 7. Void (not started)

- **Pool:** Ina plus 2 more characters planned; their mechanics are undecided. Enemies are undecided.
- Void can appear as early as level 4, so it only needs Mid and Late tier enemies. [Proposed]

## 8. Open items

1. Numbers: hp, damage, counts per room, tier weights per level.
2. Hills, Forest and Void enemy rosters.
3. City: call cooldowns and any per-room limit on reinforcement calls, to avoid rooms that cannot be cleared.
4. Graveyard: limits on instructor conversions and lightstick buffs, so large swarms do not snowball. [Proposed]
5. Introducing late enemies (instructor, champion) in small numbers first so players learn them. [Proposed]
6. Distinct telegraph visuals per attack shape on small maps (Harbor), and a limit on simultaneous telegraphs. [Proposed]
7. Whether pirate swing-ins from the sides of the screen have a small warning. [Open]
8. Whether the split parts of an abomination count as kills for kill-based passives. [Open]
