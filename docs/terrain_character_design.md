# Vtuber Roguelike: Terrain and Character Design

Status: working draft, updated 2026-11-15. This replaces the earlier version of this file. Full character kits, the weapon taxonomy and collab passives live in `character_design.md`; full enemy rosters live in `enemy_design.md`. This file ties terrains, pools and characters together.

Legend:
- **[Decided]**: stated by the designer, treat as fact.
- **[Leaning]**: designer leans this way, not locked.
- **[Proposed]**: suggested during discussion, not confirmed.
- **[Open]**: not yet decided. Ask before assuming.

---

## 1. Principles [Decided unless noted]

- Each terrain has one kind of pressure that defines how its levels feel.
- Each character's kit has a specialty and some form of sustain. Earlier the idea was that a character's kit is built around their own terrain, so players could guess a kit from the terrain. That is now only a **general idea**: it made lore-accurate, individual kits harder to write.
- The terrain still gives a soft hint. If a player struggles with a terrain, collabbing with a character from that terrain's pool is a reasonable answer, but it is not guaranteed by design.
- Cards show terrain only. Enemies, bosses and collab candidates are learned through play and the codex.
- A terrain's pool supplies boss and collab candidates, and enemy factions are themed on the characters in it.

## 2. Terrains and pools

- 18 terrains are planned, each with 3 characters. Characters are matched to terrains by theme only; mechanics for most are undecided. [Decided]
- Very similar terrains share a character pool (for example Treetops with Forest, a Plains 2 with Plains). [Decided]
- A pool may start with up to 6 characters and treat the shared terrain as a secondary option once new terrains arrive. [Leaning]
- The MVP uses 5 terrains: Graveyard, City, Harbor, Hills, Forest. [Decided]
- Void is a sixth terrain with Ina plus 2 more characters planned, with no mechanics yet. It can appear as early as level 4. [Decided]
- Terrains can be restricted to later rows on the card grid (Void from level 4). [Decided]

| Terrain | Pressure | Pool | MVP character | Enemy factions | Enemy status |
|---|---|---|---|---|---|
| Graveyard | Swarms | Calliope, Ollie, Shion | Calliope | Deadbeats (skeletons), zomrades (zombies), shio-idren (cat-like; witches) | All 3 tiers drafted |
| City | Durability and callers | Noel, Luna, Coco | Noel | Knights, dragons (placeholder names) | All 3 tiers drafted |
| Harbor | Space and burst | Marine, Aqua, Gura | Marine | Pirates, shrimps, gray cats | All 3 tiers drafted |
| Hills | Being caught | Pekora, Watame, Fauna | Pekora | Rabbits, sheep, saplings | Started |
| Forest | Healing and evasion | Flare, Mio, Risu | Flare | Treants, birds | Early notes only |
| Void | Not decided | Ina + 2 TBD | none | Not decided | Not started |

## 3. Terrain entries

### Graveyard: swarms [Decided]
- Many enemies, mostly easy to kill. Zombies go down in 3 hits and slowly make their way to you; skeletons die in 1 hit but hurl bones at you.
- Late game checks swarm handling: instructors can power up the whole swarm, and corpse pools and crypts keep supplying enemies.
- **Pool:** Calliope (scythe, large AOE melee, Nuker), Ollie (sword AOE, Tank), Shion (mid-range spells with a charged beam, weak against swarms).
- Enemy details: `enemy_design.md` section 2.

### City: durability and callers [Decided]
- Militia, knights and archers, each armored and a threat on its own. Enemies start few and can take a hit; callers (guard captains, trumpet blowers, champions) restore the room to its starting enemy count, so slow play is punished.
- Needs solid single-target damage. Dragons fly and ignore obstacles.
- **Pool:** Noel (mace, heavy hits that break defenses, Tank), Luna (summons orbiting knights), Coco (fire breath cone).
- Enemy details: `enemy_design.md` section 3.

### Harbor / Boats: space and burst [Decided]
- A limited play area with the sea on the edges. Enemies can appear unannounced (pirates swing in from the sides of the screen, shrimp splash in from the water).
- Enemies are somewhat tanky with big AOE and big damage, but telegraphed. The player either bursts them down or repositions, and the danger is getting cornered.
- **Pool:** Marine (flintlock plus cutlass, Mixed), Aqua (gun, ranged DPS), Gura (trident, melee Brawler).
- Enemy details: `enemy_design.md` section 4.

### Hills: being caught [Decided: theme; Open: roster]
- Idea: "don't let them catch you". Looks peaceful, but the rabbits have knives and other weapons. Small and fragile, they move a lot and jump at the player when it gets too close, and kamikaze rabbits explode on contact. Terrain features help the player make space.
- Enemies are rabbits, sheep and saplings (maybe seeds), with high damage but fragile. Whether this is a swarm is [Open].
- **Pool:** Pekora (lobbed bombs, glass cannon), Watame (rams with horns, Tank), Fauna (throws saplings that grow into turrets, Lobber).
- Enemy details: `enemy_design.md` section 5.

### Forest: healing and evasion [Decided: early notes; Open: tiers]
- Slow treants attack with long branches and heal through photosynthesis, so they are hard to approach or deal with. Birds peck, and when hit retreat to roost to replenish health unless dealt with.
- **Pool:** Flare (bow, burn stops healing), Mio (summons through Hatotaurus with tarot perks), Risu (rapid-fire nuts, fast and agile).
- Enemy details: `enemy_design.md` section 6.

### Void: not decided
- Intimidating look, suggests late game, but allowed from level 4 so its characters can be collabed. [Decided]
- **Pool:** Ina (book that summons tentacles from the ground) plus 2 characters planned, no mechanics yet. Planned for after the MVP is finished.
- Enemies undecided. Because it only appears from level 4, it needs only Mid and Late tier enemies. [Proposed]

## 4. Kit summary by terrain

Full kits are in `character_design.md`. This table only shows how kits relate to their terrain's pressure, as a soft guide. Entries in the last column are observations, not rules. [Proposed]

| Terrain | Character | Weapon | Relation to the terrain's pressure |
|---|---|---|---|
| Graveyard | Calliope | Melee, Nuker | Large AOE for swarms |
| Graveyard | Ollie | Melee, Tank | Sword AOE, heals off damage taken |
| Graveyard | Shion | Ranged, Charge | Charged AOE beam, but weak against swarms |
| City | Noel | Melee, Tank | Armor break and durability against armored enemies |
| City | Luna | Summon | Orbiting knights, including tanky shield knights |
| City | Coco | Mid range, Spread shot | Cone fire breath that burns everything caught |
| Harbor | Marine | Mixed | Close-range damage that scales with enemies nearby, with a roll to reposition |
| Harbor | Aqua | Ranged, DPS | Fast single-target fire |
| Harbor | Gura | Melee, Brawler | Pierces in a line, bubbles trap enemies |
| Hills | Pekora | Mid range, Lobber | Bombs ignore cover, lucky bunny, moves fast |
| Hills | Watame | Melee, Tank | Rams for shield, night fever beam heals |
| Hills | Fauna | Mid range, Lobber | Sapling turrets near an encouragement aura |
| Forest | Flare | Ranged, DPS | Burn stops healing, hits from any distance |
| Forest | Mio | Summon | Hatotaurus attacks with tarot effects |
| Forest | Risu | Mid range, Rapid fire | Fast and agile, nuts with random effects |

## 5. Bosses [Decided unless noted]

- A regular boss is the character with extra perks and boss-specific modifications, keeping the mechanics similar to the playable version (see `game_design.md` section 11).
- The final boss is an evil version of the character the player is using.
- [Proposed] Each boss fight should lean on the character's specialty, so the player sees it from the other side. For the MVP: a Calliope boss floods the arena, a Noel boss is a slow armored wall, a Marine boss pins the player against the edge, a Pekora boss fills the floor with delayed bombs, and a Flare boss keeps distance.

## 6. Open items

1. Hills, Forest and Void enemy rosters, including tiers.
2. Void's two other characters, and the mechanics for most non-MVP characters.
3. How strongly a terrain should hint at a character's kit now that the link is only a general idea, and what replaces it as the "collab here" signal. [Open]
4. Whether the home-theme pool still matters for the final level now that its boss is fixed. [Open]
5. Pool structure when shared terrains arrive: which characters stay in the main pool and which move to the secondary option. [Leaning: start with 6]
6. Terrain-specific map rules (Harbor's bounded play area, Hills' terrain features, Forest's layout) once map generation is designed. [Open]
