# Mechanics Inventory — Full Actual-Play Corpus

Inventory of mechanics **used** across the transcribed corpus, against app coverage. Companion to `actual-play-gaps.md` (gaps 1–88, deep-mined episodes) and `actual-play-acceptance.md` (179 `ap/*` scenarios after pending-test, naive-ledger promotion, near-miss nudges, remaining affordances, Inherit Batch B, house creation, trait-state, and Batch C).

## Corpus and evidence grades

67 episodes, four series, all transcribed locally (transcripts not redistributed; this doc records counts and timestamps only):

| Series | Episodes | Deep-mined (scenarios/gaps) | Cheap triage (keyword grep) |
|---|---|---|---|
| Apostates of Dune (Happy Jacks) | 17 (ep0–16) | ep0, 1–5, 16 | ep6–15 |
| Inherit the Sand (Glass Cannon) | 11 (ep0–10) | ep0, 2, 4, 5, 6 (advancement segment), 9 | ep1, 3, 7, 8, 10 |
| Shifting Sands (Role To Cast) | 23 (E00–E18, post, live I–III) | E00–E05 (notes only) | E06–E18, post, live |
| Garblag (Books 1–2, Kanly) | 16 | Kanly ep7 | other 15 |

**Frequency** below is keyword mentions / episodes with ≥1 hit in the triage indexes, plus deep-mined evidence. Keyword counts are a floor, not a use count: "voice"/"house"/"zone" fire on fiction, edited audio (Shifting Sands) suppresses table talk, and a mechanic taught once and used silently thereafter undercounts. Read frequency as *relative density*, and episode-presence as the stronger signal.

Coverage grades: **Representable** (app state + command + scenario or test), **Partial / gap** (core exists, named piece missing — gap #), **Absent** (no state or command).

## Headline shape

1. **Pools are the game.** Momentum appears in every triaged episode of every series (Apostates 6–15: 231 mentions/10 eps; Inherit 1–8,10: 459/9; Shifting: 647/23; Garblag: 304/16). Threat nearly as universal. Determination is table-dependent: central at Garblag (78/15 eps) and Apostates (48/9 in ep6–15), near-absent at Shifting Sands (15 mentions, 6/23 eps, mostly E18) — "determination that we never use" (ss-post 0:11:22).
2. **Conflict is real but concentrated.** Zones/initiative are dense in Inherit (zone 62, keep-initiative 58, move subtly/boldly 61 across 9 eps; eps 2/4/5/10 carry it), Shifting E02–E05 and E15–E18 (zone 97/13 eps, initiative 57/8), and Kanly. Apostates barely touches it (zone 9 mentions/3 eps in ep6–15, defeat 0 in all 17).
3. **Advancement is the rarest exercised system.** Keyword hits: Inherit ep5–6 only (10 AP granted ep6), Shifting E08/E12 (1 AP each) + E00 XP-trigger teach, Garblag b2-s0 mention. Inherit ep6 spends 10 AP per character after a timeskip, mostly reported rather than decided on mic (Corrin decided on mic); spend forms pinned, earning triggers still unexercised.
4. **Creation is house-first everywhere it is recorded** (Apostates ep0, Inherit ep0, Garblag b2-s0, Shifting E00–E01) — and house creation landed 2026-12-25 (RFC house-creation; gaps 37/47 closed).

## Inventory

### Core test

| Mechanic | Where / frequency | App coverage |
|---|---|---|
| 2d20 skill+drive vs TN, Difficulty 0–5 | All series, every play episode; Difficulty mentions: Inherit 204, Shifting 350, Apostates 66 (ep6–15), Garblag 47 | Representable, including difficulty provenance contributions (gaps 14/30 closed) |
| Difficulty 0 graded / information rolls | Apostates ep1–5, 15; Inherit ep5; Shifting E01–E02 | Representable; UI frames as trivial pass (gap 4/23/35) |
| Focus crit (≤ Skill) | All series; focus mentions Inherit 137, Shifting 125, Garblag 105, Apostates 82 (ep6–15) | Representable in core; threshold not displayed (gaps 3/13/19) |
| Natural 20 complication | All series; complication mentions Inherit 94, Shifting 85, Garblag 41, Apostates 36 | Partial: counted, no bank/activation prompt (gaps 5/11/24/33) |
| Complication buy-off / manifestation priced in Threat | Shifting E02/E10/E15 (2 Threat), E04 (2 Momentum); Apostates ep4–5; Garblag b1-s1 teach | Partial/gap: no buy-off command; price/form diverges by table (gaps 24/33) |
| Succeed at cost | Apostates ep2; Inherit ep1 teach | Partial: app charges +1 complication, table offered 2 Threat |
| Ally assist (1 die, own TN) | Apostates ep1; Inherit assist 27 mentions; Garblag 20; Shifting 12 | Representable |
| Group test, per-character Difficulty | Apostates ep4, finale | Gap 26/43 (no group command; margin accounting manual) |
| Parallel rolls, different skills | Apostates ep3 | Gap 22 |
| Opposed/contested test outside conflict | Apostates ep4–5; Inherit ep8; Garblag contested 2 eps, opposed 6; Kanly ep2 | Gap 27/32 (only inside conflict) |
| No-roll ruling | Apostates ep1–2 and throughout; mechanic-free majority all series | Absent: no ruling record / scene-note surface (gap 7/16) |

### Pools

| Mechanic | Where / frequency | App coverage |
|---|---|---|
| Momentum earn (surplus), bank, cap 6, scene-end decay | Every episode; decay explicit Shifting E01–E02, Inherit ep9 | Representable: ledger sole writer, scene decay and New Adventure lifecycle (gaps 9/17/28 closed) |
| Buy bonus dice, escalating 1/2/3, Momentum or Threat | All series, price recited constantly | Representable with price-menu descriptors and ledger entries (gap 53 largely closed) |
| Threat earn/spend: raise Difficulty, NPC dice, reinforcements | All series; Shifting E02 reinforcements 2 Threat | Representable for Threat raise/NPC dice via priced pending-test entries; reinforcements remain manual |
| NPC surplus Momentum → Threat conversion | Shifting E02–E03 | Absent |
| Create trait / create asset (2 Momentum) | Inherit create-trait 23, create-asset 29; Shifting E00–E02, E08; Apostates ep3 surplus→trait | Partial: surplus create-trait/asset priced and ledgered; trait effect state gap 20/55 |
| Obtain information (1 Momentum/question) | Apostates ep2; Inherit 2 mentions; Shifting via Passive Scrutiny free | Partial: obtain-information spend/refund ledgered; banked question absent (gap 11) |
| Narrative purchases (Momentum/Threat buys fiction) | Apostates finale; Inherit ep9 (4 Threat) | Partial: dataset narrative-purchase descriptors ledgered (gap 44 largely closed) |
| Roleplay Momentum awards; Determination bennie awards | Apostates ep4–5 | Partial: award-with-reason ledgered (gap 29 largely closed; bennie policy gap 31) |
| Pool audits / retro-reconstruction | Every series; counters in gaps doc scoreboard | Representable: audit projection over ledger entries (gaps 9/17/28 closed) |

### Determination, drives, statements

| Mechanic | Where / frequency | App coverage |
|---|---|---|
| Drive statement align/contradict adjudication | All series; statement mentions Inherit 87, Garblag 68, Shifting 48 | Representable: pending-test statement ruling and contradicted gate (gaps 2/18 closed) |
| Determination: set die to 1 / reroll / auto successes | Garblag determination 78/15 eps (kanly-ep2 ×22); Apostates ep1,16; Inherit ep9 (+2 auto); Shifting E18 | Representable including Determination +2; New Adventure refresh ruled (gaps 54/58 closed) |
| Determination refresh / award lifecycle | Kanly ep7 refresh-all; Apostates ep5 bennie | Partial: New Adventure reset and award ledger; mid-adventure refresh/bennie policy open (gap 31) |
| Ambition (long-term drive, advancement link) | Garblag ambition 28/7 eps, creation sessions; Apostates/Inherit ep0 | Partial: field exists, no advancement linkage surfaced (gap 51 family) |

### Assets, traits, talents

| Mechanic | Where / frequency | App coverage |
|---|---|---|
| Assets as enablers (must-have to attempt), Quality | All series; asset mentions Shifting 265, Inherit 168, Garblag 125, Apostates 55 | Partial: quality/defensive representable; enabler prompt, provenance, conspicuousness gaps 21/34/51 |
| Asset creation in play / granted / declined | Inherit create-asset 29; Apostates ep5; Shifting E04 asset 38 mentions | Partial (above) |
| Trait stack: house/archetype/faction/reputation/scene/zone traits | Shifting trait 172/21 eps, zone traits E02/E05/E08; Inherit trait 110 | Partial: declaration trait only; stack application gap 50/55 |
| Talents as effects: Voice (Threat→auto successes) | Inherit voice 85 mentions (eps 2/4/5), Shifting E09/E12/live2 buy-off, Apostates ep16 Other Memory | Partial: Voice/Determination/generic automatic-success entries representable; talent content/effects gap 49 |
| Talents: Passive Scrutiny, Subtle Step, Calculated Prediction, Putting Theory Into Practice, Mask of Power, Mind Palace, Master at Arms, Hidden Motives, To Fight Someone, Always Watching, Bolster reroll, Hyperawareness | Shifting (Scrutiny/Subtle Step near-every episode), Inherit (Mind Palace 10, Mask 8, Master at Arms 6), Apostates (Bolster ep4) | Absent as effects; placeholder content (gaps 25/38/48/49) |
| Supporting characters: minor free / notable priced (3, +1 reputation trait), shared pool | Shifting E00–E01, E04, E06; notable 19 mentions | Absent |
| House as shared character / architect-scale play | Shifting E01, E12 resources; Garblag house 794 mentions | Absent (gap 37/47) |

### Conflict

| Mechanic | Where / frequency | App coverage |
|---|---|---|
| Zones, move asset, characters as own assets | Inherit zone 62 (eps 2/4/5/7/10); Shifting zone 97/13 eps (E04/E05/E15 dense); Kanly ep6–7; Apostates ep6 only | Representable (zones/assets); characters-as-assets partial |
| Move subtly (free keep) / boldly | Inherit 61 mentions; Shifting E02/E05/E15 | Representable (subtly); boldly form partial |
| Keep/steal initiative | Inherit 58, Shifting initiative 57/8 eps, Kanly ep7 repeated; price forms: app 2, Kanly 1, Shifting free-after-subtle / +1 Difficulty second action / pass | Representable; price is config divergence (gap 56) |
| Attack vs contested defence, defensive assets (+1 Difficulty each) | Kanly ep7; Shifting E02–E03; Inherit ep2/5; Apostates ep2 duel | Representable |
| Defeat tracks (Minor 1 hit; Notable/Major/PC Skill+Quality), tiers | Shifting E01 (4 successes), E03; Inherit defeat 9; Garblag defeat 4/3 eps; Apostates 0 | Representable |
| Resist defeat (once/scene, priced) | Kanly ep2/ep7; Inherit ep3/ep5; Garblag b1-s1 teach | Representable |
| Lasting defeat / wounds, complication range widening | Kanly ep7 gut wound 18–20; Inherit wound 8; Shifting E03/E17 | Partial: lasting trait yes, wound range no (gap 57) |
| Target asset (grab/neutralize, shield) | Kanly ep7; Shifting E02–E03; Apostates ep2 | Representable |
| Intrigue/espionage/duel conflict types, abstract zones | Shifting E01 intrigue, E05 abstract zone; Garblag b1-s4 mixed skirmish/espionage; Inherit ep3 duel zones | Partial: conflict is type-agnostic in core, no type/abstract-zone surface |
| Extended test/task (goal, rounds, opponent cancels) | Apostates ep2 chase, ep6/8/10/12/15 mentions; Inherit extended 6; Shifting E10; Kanly ep2 | Partial: progress/requirement yes; rounds/cancellation/scoring toggle gap 10 |

### Creation and advancement

| Mechanic | Where / frequency | App coverage |
|---|---|---|
| House creation: type, domains, traits, enemy houses, homeworld | Apostates ep0, Inherit ep0, Garblag b2-s0, Shifting E00–E01 | Implemented 2026-12-25; Nascent/Great counts and attitude bands placeholder/inferred |
| Archetype/faction, skills 28, focuses, drives permutation + statements 6–8 | All creation episodes | Representable structure; content placeholder (gaps 38/48) |
| Mandatory talent choice lists, parameterized talents (Bold per skill) | Inherit ep0 Fremen pick-one; Apostates ep0 54 talents | Partial/absent (gap 48) |
| Creation in Play, async hand-off, owed items | Apostates ep0–1; Inherit ep0; Garblag b2-s0 | Representable in-play; hand-off/owed absent (gaps 40/52) |
| Relationships, loyalties, house roles | Apostates ep0; Inherit ep0 | Implemented 2026-12-25, loyalties with history |
| Advancement points: triggers (4 Threat at once, ambition), grants (10 AP), spends | Inherit ep5–6; Shifting E00 teach, E08/E12 +1; Garblag b2-s0/b1-s4 confusion | Representable spend, pinned by ep6 segment scenarios; triggers absent |

### Present in app, absent from corpus

Depthcrawl loop (Entrance/deeper/around, Getting Lost, Seeking, generated tables, swimlane map), Encounter Builder + Run Conflict hand-off, macro pointcrawl/transit lounge/return delves/Ever-Shifting, Abstract Imperium pivots, procedural character generation, dataset authoring. No episode in any series generated a delve or travelled a pointcrawl. Per the legacy-bookkeeping-cost thesis, absence here is ambiguous evidence: these may be activities deleted by bookkeeping cost rather than unwanted ones.

## Reading the inventory

- **Build pressure, by frequency × absence:** pool ledger/banked items and roller adjudication (statement toggle, crit display, difficulty provenance) tax every roll in every series; trait/talent effects and supporting characters are Shifting/Inherit staples with no app state; house creation was universal at session zero and absent until 2026-12-25.
- **Validated as built:** core test, bonus dice, assist, conflict zones/initiative/defeat/resist/target-asset — exercised in anger at three tables (Inherit, Shifting, Kanly), with price divergences (Keep Initiative, complication buy-off) as the open config question.
- **Unvalidated:** AP earning triggers, and everything in the app-only list above.
