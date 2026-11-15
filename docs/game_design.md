# Vtuber Roguelike: Design Document

Status: working draft, updated 2026-11-15 from design discussion. Engine: Godot 4.6.1.

Companion docs:
- `character_design.md`: weapon taxonomy, roster, kits, collab passives.
- `enemy_design.md`: enemy tiers and per-terrain rosters.
- `terrain_character_design.md`: earlier terrain/character overview. Its character section is superseded by `character_design.md`.

Legend used below:
- **[Decided]**: stated by the designer, treat as fact.
- **[Leaning]**: designer leans this way, not locked.
- **[Proposed]**: suggested during discussion, not confirmed. Do not treat as fact.
- **[Open]**: not yet decided. Ask before assuming.

---

## 1. Overview

A roguelike where playable characters are vtubers. A run is 10 levels. Between levels the player picks from a grid of terrain cards. Each level is a randomly generated multi-room map (Binding of Isaac style) ending in a boss room. Players can "collab" with other characters, who act as passive helpers and add to the perk pool. Target run length: about 1 hour.

## 2. Code conventions [Decided]

- Godot 4.6.1
- Variables: `snake_case`
- Functions: `camelCase`
- Constants and globals: Pascal case or snake+Pascal hybrid (the designer fills these in)

## 3. Run flow [Decided]

1. Choose a starting character from the unlocked roster.
2. Choose starting items (these can include collab tickets).
3. Level select screen: pick a terrain card from the row.
4. Play the level: clear rooms, find the boss room, beat the boss.
5. Return to the level select screen and pick the next card.
6. Repeat for 10 levels. The final level is from the chosen character's home terrain.
7. Win or lose, apply meta-progression (section 11).

## 4. Level select screen (the card grid) [Decided unless noted]

- Grid of 10 rows; the player picks one card per row, starting at row 1. 10 levels per run.
- Cards are randomized every run.
- The player can pick only from the cards adjacent to their last pick in the next row. Selecting a card shows which cards it makes available.
- Terrains can repeat across the grid.
- Final level always comes from the chosen character's home terrain.
- Cards display terrain/environment only. Enemy types and which characters can appear as collab or boss are NOT shown; the player learns them (and the codex records them, section 12).
- Some terrains can be restricted to later rows. Void can appear as early as level 4.

**Terrains and pools**
- 18 terrains are planned, each with 3 characters. Characters are matched to terrains by theme only. [Decided]
- Very similar terrains share a character pool (for example Treetops with Forest, a Plains 2 with Plains), so pool size is not a concern. [Decided]
- A pool may start with up to 6 characters and treat the shared terrain as a secondary option once new terrains arrive. [Leaning]
- Each terrain's pool supplies boss and collab candidates. The boss rule in section 7 needs at least 3 characters available.
- The link between a terrain and a character's kit is only a loose guideline now (see `character_design.md`).

**Enemy tiers** (details in `enemy_design.md`)
- Enemies have three tiers: Early (levels 1-3), Mid (levels 4-6), Late (levels 7-10). Enemies have difficulty ratings. [Decided]
- Tiers blend. Earlier-tier enemies can still appear in later levels. For example, level 4 is mostly early tier with a few mid tier, and by level 6 it is mostly mid tier with a bit of early tier. [Decided]
- [Proposed] The same gradual shift applies from mid to late tier.
- Which enemies appear is based on who is in the terrain's pool; enemy factions are themed on those characters.

## 5. Inside a level [Decided unless noted]

- Randomly generated map with many rooms (Binding of Isaac style).
- Goal: find the boss room and beat the boss, then return to the level select screen.
- Rooms give exp and coins, and rarely items.
- Rooms have no timers. Any "taking too long" pressure comes from enemies themselves (for example callers refilling a room in the City).
- Big area attacks are telegraphed with a red blinking circle or hitbox on the target area. Line attacks may need a stretched version of it. [Proposed for lines]
- Fliers ignore obstacles.
- Shops can appear in levels. They sell collab tickets. [Open: what else shops sell and prices]
- [Open] Room types, rooms per level, map generation rules, drop rates.
- [Proposed] About 6 to 8 rooms per level, so a level takes roughly 6 minutes (see section 13).

## 6. Controls and combat basics [Decided unless noted]

- An attack is a mouse click. Attacks are manual, unless stated otherwise (summons).
- Holding the attack button registers as a hold event. For weapons with no hold event it means "keep attacking when ready", so fast attackers do not need repeated clicking.
- The cursor position is used for targeting (for example Pekora's bombs and Ina's tentacles).
- [Open] Movement controls and any dodge or roll input.

## 7. Item slots [Decided]

- The player has 2 slots.
- Items, collab tickets, and active collabs all occupy slots.
- A collab is permanent for the run and permanently uses a slot. Spending a ticket converts that ticket's slot into the collab, so it costs no extra slot at that moment.
- With both slots taken by collabs, no items can be used, and no more items drop (they would be unusable).
- Players can drop or swap items and tickets freely until they commit to a collab.
- [Open] Does a collab offer still appear when the player has no free slot or ticket? What does a ticket cost in a shop?

## 8. Collab system [Decided unless noted]

**Offer.** At a level, 2 characters from that terrain's pool are shown. The player can choose none, 1, or both (limited by tickets held and a maximum of 2 collabs per run).

**Effect on the boss** (collab characters can never be that level's boss):

| Choice | Result |
|---|---|
| Choose none | Both shown characters become bosses (2 bosses). The extra boss grants coins and a partial level (half a level of exp, per the latest decision). |
| Choose 1 | The unchosen character becomes the boss. |
| Choose both | A different character from the pool becomes the boss. This requires a pool of at least 3. |

Note: the condition "if they haven't fought it yet" was mentioned but its exact meaning is [Open].

**What a collab gives.** A collab never gives the player their weapon. They give a passive effect matching their perks or vibe. [Decided]
- Base passive: free on recruit, always on, needs no button; the 4 collab perks upgrade or extend it. [Proposed]
- Passives for the MVP five are decided (see `character_design.md` section 4).
- Per-hit and per-kill passives read from "default attacks", meaning however the equipped weapon inflicts damage, so summons count for Flare's ignite. Whether the same rule applies to every passive (for example Calliope's kill boost) is [Open].
- [Open] Whether a collab also appears as an on-screen unit, or is purely a passive effect.

**Perk pool.** Collab perks join the player's pool (section 9), so more collabs means a more diluted pool.

**Tickets.** Obtained as a starting item, an item drop, or a shop purchase.

## 9. Perks and leveling [Decided unless noted]

**Structure**
- Each character has 8 perks as the main character, and 4 separate perks as a collab. The two pools are separate by design, to tempt players to try characters in both roles. Collab perks should be weapon-agnostic.
- Each perk has 3 levels. Each level adds something new (for example a stat multiplier); level 3 may add a unique effect.
- Perk specifics are deferred to implementation; only a general direction per character is recorded.

**Level-up offer** [Decided]
- Each level-up offers 3 perks, drawn from: the main character's pool plus each active collab's collab pool.
- Guarantee 1 (when at least one collab is active): the offer includes at least 1 perk from the main character's pool, if possible.
- Guarantee 2: beyond that, the offer includes at least 1 perk the player has already levelled, if possible.
- Weighting: already-levelled perks are more likely to appear than unseen ones.

**Maxed perks and generic perks** [Decided]
- A perk that reaches level 3 leaves the pool.
- Maxed perks are replaced in the pool by generic stat-up perks at a heavily lowered weight. They are very unlikely to appear while real perks remain, but become possible as soon as a perk is maxed.
- Generic perks guarantee that 3 options can always be shown on a level-up, even when the real pool is nearly or fully exhausted.
- [Proposed] Generic perks should only be offered when the weapon has the stat they change (for example no attack range perk for a summoner).

**Rerolls** [Decided]
- First reroll free; later rerolls cost coins, rising with consecutive rerolls; resets each level.
- Perks already displayed during the current level-up have a reduced weight on rerolls, but can still reappear.
- Exact weight values are deferred until implementation.

**Modifier stacking** [Open, leaning]
- Current leaning: final stat = (base flat + flat bonuses) x (sum of all multiplicative bonuses).
- Keep flat and multiplicative handling consistent across all perks for now. Level 3 unique effects are not given a special multiplicative step.

**Exp economy** [Decided]
- Each boss grants a guaranteed level-up.
- Clearing most of a map can grant at most 1 more level-up.
- About 18-20 levels reached by the final level.
- Second boss (2-boss option) gives only half a level. Maximum about 25 levels.

Note: 8 perks x 3 levels = 24 perk-levels, so a solo run nearly maxes the main pool at about 20 level-ups. With one collab the total is 36 and with two it is 48, so collab runs always face trade-offs.

## 10. Characters and data model

**What defines a character** [Decided]: stats, available perks, sprites, associated terrains, weapon type. Tags (affiliations) can link to terrain and later to combo gimmicks between groups.

**Weapon types** [Decided]: four categories with subtypes. Melee (Brawler, Tank, Nuker), Mid range (Lobber, Spread shot, Rapid fire), Ranged (DPS, Charge), Others (Summon, Mixed). Full table and per-character assignments in `character_design.md` section 2.

**Weapon architecture** [Leaning]: weapons are separate objects that pass behavior to the character. There are generic bases for melee, mid-range lob and ranged, and each character inherits and tunes one (for example Calliope's scythe inherits the generic melee weapon). Summons have no generic base and take more custom work.

**Designer's stat/parameter list** [Decided as a starting list]: name, tags, weapon type, base damage, attack rate, attack range (melee weapon size), min range (lobbed), max range (mid-range), projectile effects (objects with parameters, for example piercing or AOE), projectile damage, projectile speed, projectile size, sprite size, move speed, hp, ammo size (stacks of projectiles; attack rate acts as load rate), available perks, perks, items held, effects.

**Proposed structure** [Proposed, not confirmed]:

1. Definition (authored, constant): name, tags, weapon (reference), sprite, sprite_size, terrains, main_perks, collab_perks, collab_passive.
2. Base stats (numbers perks can modify): hp, move_speed, damage, attack_rate, range_min, range_max, ammo_size, and a reference to a projectile definition.
3. Runtime state (created per run): current_hp, level, exp, coins, perks_taken with levels, items_held, active_effects.

Suggested simplifications: one `damage` stat with a projectile multiplier (instead of base and projectile damage); `range_min` and `range_max` replacing three range fields (melee uses `range_max` as reach); projectile as its own definition; one modifier system where every perk, item, and collab pushes modifiers (flat then percent), with level 3 unique effects using event hooks such as on_hit and on_kill. In Godot, custom `Resource` classes (character, weapon, projectile, perk) for authored data, kept separate from runtime state.

Further suggestions [Proposed]:
- One input interface for all weapons (press, hold, release, aim position).
- Weapons expose the stats they actually have, so generic perks can filter by stat.
- One placed-entity component (hp, decay rate, targetable flag, cap) for saplings, knights, tentacles, gas and bubbles.
- Per-hit effects on fast attackers risk snowballing; consider normalizing by attack interval.

## 11. Bosses and enemies [Decided unless noted]

- Regular bosses are the character with extra perks plus boss-specific modifications. Mechanics stay similar to the playable version, so players see the potential of characters they did not pick.
- Final boss: an evil version of the character the player is using.
- MVP: reuse the same characters as bosses.
- If a terrain's character pool runs low (collabs and the player's own character removed): stopgap is to pull characters from other terrains. [Proposed] Prefer reusing a boss with extra perks, or a fixed secondary terrain per character, to keep the knowledge game consistent.
- [Proposed] Boss perk loadout curated per character, with perk count scaling by row. Boss AI uses simplified telegraphed attacks based on the character's signature moves.
- [Open] Whether the home-theme pool still matters for the final level now that its boss is fixed.
- Regular enemies: see `enemy_design.md`.

## 12. Meta-progression [Decided]

- Winning with a locked character unlocks the collab characters used in that run, plus some items.
- Winning with an already-unlocked character grants tokens. [Open] amount (more than a loss, since a loss gives 1-4).
- Losing grants 1-4 tokens depending on how far the run got.
- Tokens replace the earlier idea of exp-toward-collab-unlock.
- 5 tokens unlock any one character the player has seen as a collab or boss.
- If all seen characters are unlocked, tokens unlock a random character the player does not own.
- Unlocked characters can unlock items or random characters.

## 13. Codex [Decided]

Entries unlock when the player has seen an enemy or character. The codex shows which enemies and characters belong to each terrain, since cards show terrain only.

## 14. Run length and save [Decided unless noted]

- Target about 1 hour for a player who knows the game (not speedrunning). Roughly 6 minutes per level.
- Considering a save state so players can leave and resume. [Proposed] Suspend-save (deleted on load) saving at room transitions, storing the random seed and grid state.

## 15. MVP scope [Decided]

- 5 characters and 5 terrains: Calliope (Graveyard), Noel (City), Marine (Harbor), Pekora (Hills), Flare (Forest).
- Characters reused as bosses.
- Cover the weapon categories melee, mid range and ranged in the first 5 (Marine is Mixed: melee plus mid range).
- Eventual target: 18 terrains with 3 characters each (about 54), replacing the earlier estimate of about 30. Candidate characters beyond the MVP are in `character_design.md`.

## 16. Open questions (consolidated)

1. Shop contents, prices, and what coins buy besides rerolls.
2. What happens to a collab offer when there is no free slot or ticket?
3. Meaning of "if they haven't fought it yet" in the boss rule.
4. Modifier stacking order (leaning: (flat + flat) x sum of multipliers, no level 3 exception).
5. Win payout in tokens for already-unlocked characters.
6. Room types, rooms per level, map generation, drop rates.
7. Final stat list and which are modifiable by perks.
8. Boss perk loadouts (curated vs random) and scaling.
9. How many tickets a run typically provides.
10. Tag-based combos between collab groups (future).
11. Numbers: tier weights per level, enemy counts and difficulty ratings.
12. Save-state behavior.
13. Perk offer weights: deferred to implementation.
14. Does a collab appear as an on-screen unit, or is it purely a passive effect?
15. Do summon hits and kills count for every per-hit or per-kill passive (Flare's ignite already does)?
16. Per-hit effects on fast attackers: normalize by attack interval?
17. Movement controls and any dodge or roll input.
18. Enemy design for Hills, Forest and Void, plus Void's other two characters.
19. City reinforcement details: call cooldowns and any per-room limit.
20. Whether the home-theme pool still matters for the final level.

Resolved so far: perk offers (3 options, guarantees, maxed perks leave and are replaced by low-weight generics, reroll weights); weapon taxonomy; attack input (click, hold keeps attacking); collabs give passives, not weapons; pool size (similar terrains share pools); enemy tiers and blending; no room timers.

## 17. Glossary

- **Collab**: another character recruited for a run; gives a passive effect, adds perks to the pool, takes a slot permanently.
- **Collab ticket**: a consumable that allows a collab; occupies a slot until used.
- **Terrain / card**: an environment card on the level select grid.
- **Pool**: the set of characters tied to a terrain (boss and collab candidates; enemy factions are themed on them).
- **Tier**: enemy strength band (Early, Mid, Late) that blends across levels.
- **Telegraph**: the red blinking circle or hitbox shown before a big attack lands.
- **Perk**: an upgrade chosen on level-up; has 3 levels.
- **Generic perk**: a plain stat-up perk that enters the pool at low weight as real perks max out.
- **Token**: meta currency, spent outside runs to unlock characters.
- **Codex**: log of seen enemies and characters.
