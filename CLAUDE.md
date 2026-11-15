# CLAUDE.md

Instructions for working on the vtuber roguelike in Godot. Read this first, then the design docs.

## Project

A roguelike where playable characters are vtubers. A run is 10 levels; between levels the player picks terrain cards from a grid; each level is a randomly generated multi-room map ending in a boss room. Players can "collab" with other characters, who give passive effects and add to the perk pool. Target run length is about 1 hour.

Engine: **Godot 4.6.1**, GDScript. Nothing is built yet unless the repo says otherwise.

## Design docs (read before building a feature)

All in `docs/`:
- `game_design.md`: run flow, card grid, collabs, perks, data model, MVP scope, open questions.
- `character_design.md`: weapon taxonomy, roster, kits, collab passives.
- `enemy_design.md`: enemy tiers and per-terrain rosters (Graveyard, City, Harbor drafted).
- `terrain_character_design.md`: older overview. Its character section is superseded by `character_design.md`; prefer the other docs when they disagree.

Tags used in the docs:
- **[Decided]**: treat as fact.
- **[Leaning]**: designer leans this way; build it that way but keep it easy to change.
- **[Proposed]**: a suggestion, not confirmed. Do not treat as fact.
- **[Open]**: undecided. Ask the designer before assuming.

## Conventions [Decided]

- Variables: `snake_case`
- Functions: `camelCase`
- Constants and globals: Pascal case or a snake+Pascal hybrid. The designer fills these in, so propose a name and ask, or leave a clear `TODO(naming)`.
- Anything not covered above (file names, folder layout, signal names): follow Godot defaults and keep it consistent. Mention what you chose.

## Working agreements

- Ask before assuming anything tagged [Open]. Do not silently invent design.
- Do not edit the design docs unless asked. If a decision comes up while coding, tell the designer so they can update the docs.
- Keep numbers (hp, damage, rates, weights, counts) in data, not hard-coded in scripts. The numbers are not decided and will be tuned.
- Keep authored data separate from runtime state. Use custom `Resource` classes for authored data (character, weapon, projectile, perk, enemy) and a separate runtime state object created per run.
- Work in small steps. After each change, run the project (or a headless check) when tools allow, and report what you verified.

## MVP scope [Decided]

5 characters and 5 terrains:
- Calliope Mori, Graveyard (melee Nuker)
- Shirogane Noel, City (melee Tank)
- Houshou Marine, Harbor (Mixed: melee plus mid range)
- Usada Pekora, Hills (mid range Lobber)
- Shiranui Flare, Forest (ranged DPS)

Characters are reused as bosses. Only Graveyard, City and Harbor have drafted enemy rosters; Hills and Forest enemies are not designed yet.

## Suggested build order [Proposed, confirm with the designer]

First slice: Calliope in a Graveyard room with a boss. The Graveyard has a full enemy roster, Calliope uses the simplest weapon base (generic melee), and the swarm tests performance early.

1. Weapon interface (press, hold, release, aim position) with the generic melee base.
2. Character, weapon and enemy `Resource` classes, plus runtime state.
3. Modifier system.
4. Enemy spawning with tier weights per level number.
5. Room generation and the boss room.
6. Level-up and perks.
7. Level select grid, then collabs.

Can wait: Hills, Forest and Void enemies, shops and items, map generation rules, meta-progression, save state, balance numbers.

## Design facts that affect code

- **Input:** an attack is a mouse click, manual unless stated (summons). Holding the button is a hold event; weapons with no hold event treat it as "keep attacking when ready". The cursor position is used for targeting (Pekora's bombs, Ina's tentacles).
- **Weapons** [Leaning]: separate objects that pass behavior to the character. Generic melee, mid-range lob and ranged bases; each character inherits and tunes one. Summons have no generic base. Subtypes (Brawler, Tank, Nuker and so on) are mostly tuning data.
- **Modifiers** [Leaning]: final stat = (base flat + flat bonuses) x (sum of all multiplicative bonuses). No special exception for level 3 perks.
- **Perks:** 3 options per level-up. With a collab active, at least 1 comes from the main character's pool if possible, then at least 1 already-levelled perk if possible. Levelled perks weigh higher. Maxed perks leave the pool and are replaced by low-weight generic perks, so there are always 3 options. Rerolls lower the weight of already-shown perks. Exact weights are deferred.
- **Collabs:** give passive effects, never the weapon. Per-hit and per-kill passives read from "default attacks" (however the weapon inflicts damage, including summons) for Flare's ignite; applying this to every passive is [Open].
- **Enemy tiers:** Early (levels 1-3), Mid (4-6), Late (7-10), and they blend, so spawning needs tier weights per level, not hard bands. Enemy factions follow the terrain's character pool.
- **Telegraphs:** a red blinking circle or hitbox marks big attacks. Fliers ignore obstacles. Rooms have no timers.
- **Placed entities** [Proposed]: saplings, knights, tentacles, gas and bubbles can share one component (hp, decay, targetable flag, cap).

## Open questions that may come up while coding

Ask the designer. Do not guess.
- Movement controls and any dodge or roll input.
- Whether summon hits and kills count for every per-hit or per-kill passive.
- Whether per-hit effects should be normalized by attack interval.
- Whether a collab is an on-screen unit or purely a passive effect.
- Marine's mixed weapon: which melee and mid-range subtypes.
- Room types, rooms per level, map generation, drop rates.
- Final stat list and which stats perks can modify.
