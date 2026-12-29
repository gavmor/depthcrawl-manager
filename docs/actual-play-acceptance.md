# Actual-Play Acceptance Suites — Apostates, Inherit the Sand, Kanly, Shifting Sands Batch A, Inherit Batch B

Each mechanical moment from `docs/actual-play-gaps.md` is translated into a scenario in `src/depthcrawl/scenarios.jank` (single-sourced catalog, run by tests and CLI checks via the generic `kit.scenarios` runner from cljn-cosmo kit 0.3.14), named `ap/epN-*` (Apostates), `ap/its-epN-*` (Inherit the Sand), `ap/kanly-epN-*` (Garblag), `ap/ss-eNN-*` (Shifting Sands). Suite: 157 `ap/*` scenarios (107 episode scenarios through Batch A, six pending/lifecycle mechanism scenarios, eight naive-ledger promotions, five naive near-miss nudges, ten remaining-affordances naive promotions, and 21 Inherit Batch B scenarios). Dice are explicit; where the transcript does not state a die value, dice are reconstructed to reproduce the narrated outcome (successes / complications / pool movement), not claimed as the table's literal rolls. Character ratings are plausible fixtures, not the cast's actual sheets.

## Episode 1 (DUNE01)

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Teaching roll, Communicate+Duty Diff 1 (0:31:30) | `ap/ep1-teaching-roll-communicate-duty` | Yes |
| Sparring contest, focus crit confusion (0:41–0:43) | `ap/ep1-sparring-focus-crit-threshold` | Partial: crit ≤ Skill asserted; no opposed-contest command outside conflict |
| Creation in Play, blank slots (0:33:27) | `ap/ep1-creation-in-play-blank-slots` | Yes |
| Statement applies → Determination auto-1 (1:49–1:50) | `ap/ep1-statement-determination-auto-one` | Partial: `:aligned?` asserted by caller; no statement toggle in state |
| Difficulty 0 graded revelation (1:52:24) | `ap/ep1-difficulty-zero-graded` | Yes; app banks surplus Momentum the table deferred |
| Complication banked on success (1:56:00) | `ap/ep1-complication-on-success-banked-gap` | **Gap**: counted, no banked-items list |
| Ally assistance (2:16:00) | `ap/ep1-ally-assist-adds-success` | Yes |
| Zero successes + natural 20, banked (2:20:03) | `ap/ep1-zero-successes-natural-20` | Partial: outcome yes, banking no (above) |
| No-roll rulings (0:13:55, 2:11:07) | — | **Gap**: no no-roll ruling record / scene-note surface |
| Momentum/Threat deferred all episode (1:26:42) | — | Divergence: app banks surplus automatically |

## Episode 2 (DUNE02)

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Diff 0 primer, 1+12 → 3 Momentum (0:19:00) | `ap/ep2-difficulty-zero-momentum-primer` | Yes |
| Threat raises Difficulty 2→3 (0:26:30) | `ap/ep2-threat-raises-difficulty` | Partial: modifier + manual pool adjust; no threat-spend command |
| Momentum extra die, 19/19+success fails Diff 2 (0:38:32) | `ap/ep2-momentum-extra-die-still-fails` | Yes; partial information on failure is GM fiat, unrepresented |
| Obtain Information, banked 2nd question (0:50:16) | `ap/ep2-obtain-information-banked-question-gap` | **Gap**: manual pool adjust only; no banked question |
| Extended test chase to 7 (1:46:51–2:14:22) | `ap/ep2-extended-test-chase-to-seven` | Partial: progress/requirement yes; **gap**: rounds, opponent cancellation (negative points invalid), scoring-rule toggle, turn order |
| Banked ep1 complication redeemed (1:50:18) | — | **Gap**: no banked-items list to redeem from |
| Succeed-at-cost offer, 2 Threat (2:13:40) | `ap/ep2-succeed-at-cost` | Partial: app charges +1 complication, not Threat |
| Duel, shield defensive asset (2:16–2:20) | `ap/ep2-duel-shield-defensive-asset` | Yes as conflict attack; table used no defeat track/initiative |
| Assets missing on sheets (0:37:28) | `ap/ep2-assets-missing-creation-cue` | Yes: creation checklist surfaces missing assets |
| Determination taught/looked up (0:27:38) | covered by ep1 determination scenario | Count is state; teach copy is UI gap |
| Forgotten +2 Momentum (2:18:18) | — | **Gap**: no pool ledger / auto-proposed gains |
| Difficulty negotiated / talent lowers to 0 (2:02) | modifier path in threat scenario | Partial: no difficulty provenance ledger |


## Episode 3 (DUNE03)

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Parallel Discipline/Understand, asset extra die, crit corrected, 4 successes → questions (0:31–0:34) | `ap/ep3-parallel-discipline-understand-questions` | Partial: sequential tests; **gap**: no parallel command, question bank, asset prompt |
| Communicate+Power Charm focus, missed both (0:40:11) | `ap/ep3-communicate-charm-miss` | Yes; kind-of success is GM fiat |
| Discipline espionage, Threat misnamed Momentum, assist offered (0:44–0:45) | `ap/ep3-discipline-threat-misnamed-momentum` | Partial: modifier + manual adjust; no threat-spend command |
| Momentum retro-audit 3+1+1=5, session expiry asked (0:49:28) | `ap/ep3-momentum-retro-audit-to-five` | Partial: pool total yes; **gap**: no ledger/lifecycle |
| Battle+Justice statement, 2 Threat to Diff 3, Determination reroll (1:09–1:11) | `ap/ep3-battle-justice-statement-reroll` | Partial: auto-1 + reroll yes; **gap**: no statement toggle/cost label, refill rule |
| Hyperawareness enables secret language, 5→4 crit correction (1:20–1:21) | `ap/ep3-hyperawareness-secret-language-crit` | Partial: outcome yes; **gap**: talent-as-enabler state |
| Diff 0 research surplus → granted trait (1:28–1:30) | `ap/ep3-difficulty-zero-research-surplus-trait-gap` | **Gap**: surplus banks Momentum (capped) only; trait declaration costs Determination |
| Parallel children scene, Discipline vs Communicate, double 18 (2:06:11) | `ap/ep3-parallel-children-discipline-communicate` | Partial: sequential; **gap**: no parallel/group command |
| Mechanic-free stretches (most of episode) | — | Gap 7/16/23 stands |

## Episode 4 (DUNE04)

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Explosion read, assist focus crit, Threat 8 start (0:13–0:15) | `ap/ep4-explosion-assist-focus` | Yes; Threat spend/focus reduction as modifiers |
| Plan roll, statement priced in Momentum by mistake (0:21–0:26) | `ap/ep4-plan-statement-momentum-confusion` | Partial: outcome yes; no statement toggle/cost label |
| Group Move, per-character Difficulty, Pyrrha lost (0:38–0:43) | `ap/ep4-group-move-per-character-difficulty` | Partial: sequential tests; **gap**: no group-test command |
| Discipline+Composure, one success (0:47:20) | `ap/ep4-discipline-composure-one-success` | Yes |
| Momentum awarded for roleplay (0:19:52, 1:18:39) | `ap/ep4-momentum-roleplay-award` | Partial: manual adjust; no award reason |
| Bolster talent reroll, 2 Momentum (1:30–1:33) | `ap/ep4-bolster-talent-reroll` | Partial: manual spend + fresh test; **gap**: no talent/reroll command, failed roll overwritten |
| Communicate contact, pool audit aloud (1:35–1:37) | `ap/ep4-communicate-contact-momentum-back` | Yes; ledger gap noted |
| Contested Understand, NPC 3 vs PC 2 (1:49:03) | `ap/ep4-contested-understand-npc-wins` | Partial: NPC successes faked as Difficulty; **gap**: no opposed test |
| Self-roll natural 20, last Threat buys complication (1:53) | `ap/ep4-self-roll-complication-threat-activation` | Partial: complication counted; **gap**: no Threat activation/bank |
| Mechanic-free stretches (0:52–1:30, 1:55–end) | — | Gap 7/16 stands |

## Episode 5 (DUNE05)

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Understand+Duty read, 1 success (0:17:57) | `ap/ep5-understand-duty-read-bodyguard` | Yes; difficulty unstated at table |
| Contested read, Threat extra die, assist, 2 vs 1 earns 2 Momentum (0:22:21) | `ap/ep5-contested-read-threat-assist` | Partial: margin faked as Diff 0; **gap**: no opposed command |
| Hidden stiletto asset granted (0:35:49) | `ap/ep5-asset-granted-hidden-stiletto` | Partial: add yes; no provenance |
| Natural 1 + 20, complication manifests (0:45:43) | `ap/ep5-natural-one-twenty-complication` | Partial: counted; **gap**: no activation/bank |
| Determination awarded as bennie (0:54:45) | `ap/ep5-determination-bennie-award-gap` | **Gap**: no award command/reason |
| Diff 2, statement auto-1, 4 successes, +2 Momentum (1:02:33) | `ap/ep5-statement-auto-one-difficulty-two` | Yes; intel payoff unformalized |
| Group sneak vs observation, complication bought after reminder (1:21:52) | `ap/ep5-group-sneak-complication-threat-buy` | Partial: sequential; **gap**: no group/opposed, no prompt |
| Understand+Truth lecture, 1 success (1:55:06) | — | Determination spend unconfirmed in transcript |
| Two Diff 2 Understand pitch rolls, foci ruled out (2:12:53) | `ap/ep5-pitch-two-understand-difficulty-two` | Yes |
| Damper asset declined as conspicuous (2:16:28) | — | **Gap**: no conspicuousness state |
| Mechanic-free stretches (1:24–1:55, 2:17–end) | — | Gap 7/36 stands |

## Episode 0 (DUNE00 Character Creation)

Session zero, 2h52m: house creation, then characters, then relationship cards and loyalties. No skill tests at all; the only dice are random generation tables. Fourth player absent; talents/assets/ambition deferred off-camera; nobody finalizes on mic.

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| House Major, 1 primary + 2 secondary domains, traits Industrial/Hospitable (0:15–0:52) | `ap/ep0-house-major-domains-traits` | **Yes**: Major, 1+2 domains, Industrial/Hospitable; other domains/name reconstructed |
| Enemy houses, d20 roll 6 = Rival (1:18–1:33) | `ap/ep0-enemy-house-rival-roll` | **Yes**: roll 6 = Rival recorded, major rival + minor enemy; bands inferred |
| Warrior archetype, four focuses (1:48–1:53) | `ap/ep0-warrior-archetype-focuses` | Partial: placeholder archetype, free focus labels |
| Spy archetype, +5 points to skill total 28 (1:53–2:00) | `ap/ep0-spy-skill-points-to-28` | Yes, via placeholder archetype |
| Drive statements for ratings 6–8 (2:00–2:15) | `ap/ep0-drive-statements-top-three` | Yes |
| Faction mandatory talent counts in three (2:08–2:13) | `ap/ep0-faction-mandatory-talent` | Partial: placeholder factions/talents |
| Bold parameterized per skill, duplicate rejected (2:08–2:13) | `ap/ep0-bold-talent-parameterized` | Yes |
| Relationship cards + secret top-three loyalties (2:20–2:42) | `ap/ep0-relationship-cards-loyalties` | **Yes**: interparty + NPC cards, secret top-three loyalties; text reconstructed |
| Talents/assets/ambition deferred off-camera (2:13–end) | `ap/ep0-creation-deferred-off-camera` | Partial: checklist shows missing slots |

## Episode 16 (DUNE16 Finale)

2h22m. Eight roll events, all Communicate/Understand social rolls; no conflict, zones, initiative, defeat tracks, extended tests, or advancement in the finale either. Last ~35 minutes are epilogue with no mechanics.

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Understand+Truth read, 2 successes (0:18:58) | `ap/ep16-understand-truth-two-successes` | Yes; difficulty unstated |
| Communicate+Charm, Threat Diff 3, exactly 3 (0:28:15) | `ap/ep16-communicate-charm-threat-three` | Partial: modifier + manual adjust |
| Other Memory 3 automatic successes, Determination reroll (0:31:46) | `ap/ep16-other-memory-auto-successes-gap` | Partial: generic automatic-success entry exists; Other Memory talent content/effect absent |
| Password, Secret languages, complication bought (0:53:20) | `ap/ep16-password-secret-languages-complication` | Partial: counted; no activation/bank |
| Opposed Communicate+Power, Determination auto-1, +3 Momentum (1:01:40) | `ap/ep16-opposed-communicate-power-determination` | Partial: margin faked as Diff 1 |
| Group assist, 7 vs 4 (1:17:15) | `ap/ep16-group-assist-seven-vs-four` | Partial: no opposed/group command |
| Threat creates problem, Momentum buys video (1:41–1:44) | `ap/ep16-threat-problem-momentum-video-gap` | **Gap**: narrative purchases unrecorded |
| Parallel code rolls, complication bought (1:45:50) | `ap/ep16-parallel-code-rolls-complication` | Partial: sequential; no activation |
| Evacuation graded Diff 2, dice 1/1/6, 5 successes (1:48:26) | `ap/ep16-evacuation-graded-five` | Yes |


## Inherit the Sand Episode 0 (Begin the Houdin)

Glass Cannon session zero, 2h07m: House Minor created first, then four characters (Commander/Bene Gesserit, Warrior/ Fremen, Spy/Tleilaxu face dancer, Envoy/Mentat). No rolls; mechanics taught prospectively. Scenarios `ap/its-ep0-*`; gaps 47–52.

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| House Minor, set design + secrets, Meticulous/Elusive, Houdin banner; homeworld deferred (0:16–0:43) | `ap/its-ep0-house-minor-set-design-secrets` | **Yes**: Minor Houdin, set design + secrets, deferred fields owed |
| Commander skills to 28, Inspiration + Tactics focuses (1:02–1:22) | `ap/its-ep0-commander-skills-focuses` | Partial: numbers/focus labels yes; no Commander archetype |
| Envoy Understand 8 overtakes primary Communicate 6, ruled legal (1:10–1:16) | `ap/its-ep0-envoy-understand-overtakes-primary` | Yes |
| Face Dance (GM-granted NPC talent), Hidden Motives, Always Watching (0:52–1:43) | `ap/its-ep0-spy-face-dancer-gm-talent` | Catalog rows + GM-grant provenance (gap 72 closed) |
| Warrior To Fight Someone… + Fremen Master at Arms from choice list (1:33–1:38) | `ap/its-ep0-warrior-fremen-mandatory-choice-gap` | Partial: first talent exists as label; choice-list talent absent |
| Voice: +Threat for automatic Communicate successes (1:43) | `ap/its-ep0-voice-automatic-successes-gap` | Partial: Voice priced entry exists; talent absent from dataset (gap 49) |
| Always Watching −2 Difficulty to 0, successes build Momentum (1:40–1:42) | `ap/its-ep0-always-watching-difficulty-zero` | Partial: two generic −1 modifiers |
| Three assets incl. hostage (intangible) + coded dots (1:45–1:57) | `ap/its-ep0-assets-hostage-and-coded-dots` | Partial: label + tangible only (gap 51) |
| Trait stack archetype + faction + reputation (1:57–2:03) | `ap/its-ep0-trait-stack-placeholder-labels` | Partial: shape yes, labels placeholder (gap 50) |
| Power 8/Justice 7/Truth 6, conflicting statements (1:30–1:35) | `ap/its-ep0-drive-statements-conflicting-loyalties` | Yes; loyalty conflict unrecorded |
| Ambition deferred, GM secretary, emailed details (2:03–end) | `ap/its-ep0-ambition-deferred-secretary-handoff` | Partial: ambition field yes; no drive link/hand-off (gap 52) |

## Inherit the Sand Episode 9 (Escape from Dune)

Conflict candidate 1: 1h49m escape from Atreides forces. **No conflict machinery exercised** — no zones, initiative, defeat tracks, resist, Keep Initiative. Set-piece ran on skill tests, trait/asset creation, pool spends. Gaps 53–55.

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Maker hooks asset granted party-wide (0:22:53) | `ap/its-ep9-maker-hooks-asset-grant` | Partial: active only |
| Worm leap Diff 2, 3 Momentum = 2 dice, 4 successes (0:33:28) | `ap/its-ep9-worm-leap-three-momentum-two-dice` | Yes |
| 2 Threat given instead of Momentum for dice (0:38:35) | `ap/its-ep9-threat-for-extra-dice` | Partial: manual adjust (gap 53) |
| GM spends 4 Threat, sky fills with ornithopters (0:46:19) | `ap/its-ep9-threat-four-narrative-purchase-gap` | **Gap**: unrecorded |
| Determination +2 automatic successes, Diff 3 (0:49:41) | `ap/its-ep9-determination-two-auto-successes-gap` | Yes via pending-test Determination entry (gap 54 closed) |
| Create asset Diff 2, weapons online (1:08:53) | `ap/its-ep9-create-asset-weapons-online` | Partial: roll/asset unlinked |
| Complication = opposite trait Rough Takeoff (1:13:41) | `ap/its-ep9-complication-opposite-trait-gap` | **Gap**: no trait state (gap 55) |
| New scene Momentum decay 2→1, Threat 8 (1:26:29) | `ap/its-ep9-scene-momentum-decay-gap` | Partial: manual (gap 53) |
| Talent −2 Difficulty, success + complication (1:35:51) | `ap/its-ep9-talent-minus-two-complication` | Partial: generic modifiers |


## Garblag Kanly Episode 7 Finale — CONFLICT EXERCISED

Conflict candidate 2, 2h26m: **first conflict machinery in anger in the corpus.** Skirmish vs Sardaukar, zones, retain/keep/steal initiative, target-asset armor grab, exposed, 6 successes to kill, lasting wound, Determination refresh. Gaps 56–58. Mining stops here; Shifting Sands E16 not needed.

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Retain initiative for 1 Momentum, repeatedly (0:56:38+) | `ap/kanly-ep7-skirmish-keep-initiative` | Partial: app charges 2 (gap 56) |
| Grab neutralizes body-armor asset (0:57:31) | `ap/kanly-ep7-target-asset-armor` | Yes; ignore-asset talent absent |
| Exposed, half attribute, 6 to kill (0:59:23, 1:08:02) | `ap/kanly-ep7-exposed-notable-attack` | Partial: track 3/6, no exposed |
| Statement align/challenge, Determination auto-crit Diff 3 (0:37:17) | `ap/kanly-ep7-determination-statement-auto-crit` | Yes |
| Gut wound, complication range 18–20 (1:20:47) | `ap/kanly-ep7-lasting-wound-complication-range-gap` | **Gap** (gap 57) |
| Determination refresh for everybody (1:13:14) | `ap/kanly-ep7-determination-refresh-gap` | Partial: New Adventure reset exists; mid-adventure refresh is not the ruled lifecycle (gap 58) |
| Diff 3 banks 2 Momentum (1:52:33) | `ap/kanly-ep7-graded-diff-three-banks-two` | Yes |


## Shifting Sands E01 (House Ikshana)

Edited actual play, 1:08:24 feed. Supporting characters taught and used, one intrigue conflict attack, scene-end Momentum decay. Gaps 59–61.

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Passive Scrutiny → trait "Negotiation", no dice/spend (0:11:38–0:14:32) | `ap/ss-e01-scene-trait-negotiation-talent-chain` | Declared scene trait, talent-chain provenance (gap 60 closed; talent content gap 49) |
| Minor supporting serving boy, quality 4, skill 6 + Gossip (0:26:21) | `ap/ss-e01-minor-supporting-serving-boy-gap` | **Gap**: no supporting pool (gap 59) |
| Notable Kathan, 3 Threat, deferred talent (0:30:08–0:34:06) | `ap/ss-e01-notable-supporting-kathan-three-threat-gap` | **Gap**: manual pool adjust only (gap 59) |
| Communicate Diff 0, 10+3 = 3 successes spent on information (0:35:27) | `ap/ss-e01-communicate-diff-zero-information-spend` | Partial: app banks all 3 Momentum; information spend unrecorded |
| Mask of Power intrigue, 5 successes vs defeat 4 (0:55:00–0:58:48) | `ap/ss-e01-mask-of-power-intrigue-defeat` | Partial: app progress 3/7, target active (gap 61) |
| Spend last Momentum before scene-end decay, 19+2 (1:01:27) | `ap/ss-e01-scene-end-momentum-decay-spend` | Partial: no decay lifecycle (gap 17/53) |

## Shifting Sands E02 (On A Knife's Edge)

1:01:16 feed. Extraction, then 3-zone skirmish ambush unresolved at episode end. Gaps 60/62/63.

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Passive Scrutiny trait chain, guard complex (0:05:49) | `ap/ss-e02-passive-scrutiny-trait-chain-guard-complex` | **Gap**: no trait creation (gap 60) |
| Understand+Duty, Threat Diff 1→2, 5 successes, +3 Momentum (0:09:11) | `ap/ss-e02-understand-duty-threat-raises-diff-five-successes` | Partial: modifier + manual adjust |
| Calculated Prediction Diff 4, two 19s, 3 successes fails (0:23:12) | `ap/ss-e02-calculated-prediction-diff-four-fails` | Partial: talent effect absent (gap 49) |
| 3 zones, Dim trait, subtle move, extra zone, keep free (0:35:50–0:42:46) | `ap/ss-e02-skirmish-three-zones-subtle-step-keep-initiative` | Yes for movement/initiative; zone trait manual modifier (gap 60) |
| Contested defence sets Difficulty 4; 2 Threat reinforcements (0:48:27) | `ap/ss-e02-contested-defence-sets-difficulty-four` | Partial: defence faked as Difficulty; reinforcements manual (gap 62) |
| NPC Momentum converts to Threat (0:52:22) | `ap/ss-e02-npc-momentum-converts-to-threat-gap` | **Gap**: no NPC pool/conversion (gap 62) |
| Complication bought off, 2 Threat (0:55:21) | `ap/ss-e02-complication-buyoff-two-threat` | Partial: manual adjust; complication still counted (gap 63) |

## Shifting Sands E04 (There Is Work To Be Done)

1:00:17 feed. Council scene, then abstract-zone espionage conflict for a blackmail asset. Gaps 59/63/64.

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Sapho asset, Spy trait, Threat audit corrected, 4 successes (0:15:12) | `ap/ss-e04-sapho-asset-understand-threat-audit` | Partial: modifier labels only; no ledger/consumable state |
| Abstract zones, corrupt-guard asset created in rival zone, assist, +3 Momentum (0:29:08–0:42:29) | `ap/ss-e04-espionage-abstract-zones-corrupt-guard-asset` | Partial: move yes; creation unlinked, no carrier (gap 64) |
| Notable re-entry 2 Threat; bribe created 2 Momentum, attaches to carrier (0:30:53, 0:43:10) | `ap/ss-e04-bribe-asset-two-momentum-attach-carrier-gap` | Partial: prices folded into init pools; carrier/supporting absent (gaps 59/64) |
| Complication ignore menu 2M / 1M+1T / 2T (0:55:41) | `ap/ss-e04-complication-ignore-price-menu` | Partial: manual adjust (gap 63) |

## Shifting Sands E05 (What Secrets Are Held)

54:49 feed. Infiltration conflict, abstract zones, house-secrets zone converted to asset. Gap 64.

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Two-ally assist 11+11+2 = 4, bold move shifts opponent asset (0:00:35–0:06:52) | `ap/ss-e05-infiltration-assist-bold-move-assets` | Yes for assist/bold shift; party-separation assist loss unmodeled |
| Abstract zone "house secrets" → asset, Diff 2→0 by traits (0:20:46–0:27:08) | `ap/ss-e05-abstract-zone-house-secrets-asset-gap` | Partial: asset pre-seeded; discovery/conversion/carrier absent (gap 64) |
| Keep Initiative 2 Momentum, corrected from 1 (0:24:59) | `ap/ss-e05-keep-initiative-two-momentum` | Yes; price matches app, Kanly gap 56 contextual |
| Patrol complication, assets destroyed/picked up (0:15:25–0:20:24) | `ap/ss-e05-patrol-complication-assets-destroyed` | Partial: target-asset removal yes; complication movement unrecorded |


## Inherit the Sand Batch B (ep2, ep5, ep4, ep6 segment)

Promoted 2026-12-25 per `promotion-shortlist.md` Batch B, after the remaining-affordances release `main-531b20f`. Twenty-one new `ap/its-ep{2,5,4,6}-*` scenarios, each provenance-tagged per field (stated dice/prices/pools/outcomes binding, reconstructed values labelled). Divergences are named in the scenario name and asserted as current app behaviour; they are not accommodated, and the corresponding naive-ledger entries stay red. Earlier Batch B moments already in the suite: ep2 Major defeat track and Faris stairwell nudge, ep4 Corrin worm-shift and Faris Discipline nudges, ep5 Master at Arms naive promotion, ep6 Corrin advancement nudge plus five naive promotions. Gaps 65–72.

### Episode 2 (first full conflict, taught from scratch)

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Mind Palace recall, Discipline+Truth Diff 2, dice 6+6 (0:25:20) | `ap/its-ep2-mind-palace-discipline-truth` | Recall enabler at stated Difficulty 2 (gap 72 closed) |
| Face-dance move waived, +1 Momentum award, keep +2 Threat declined, hallway Bright/Quiet (1:05:25) | `ap/its-ep2-waived-move-award-keep-declined-gap` | Form state yes; waive record still absent (gap 71 partial) |
| Voice priced 1–3 Threat, Determination crit, Advisor reroll 20→17, Diff 4 fail (1:13:30) | `ap/its-ep2-voice-determination-advisor` | Yes; pool-policy delta+1 raise price, dice replacement, ally Advisor reroll (gap 65 closed) |
| Seize +2 Threat, non-lethal attack, defence 2, dice 7+3, +2 Momentum (1:17:29) | `ap/its-ep2-seize-two-threat-nonlethal-attack` | Partial: seize/attack yes; no non-lethal intent (gap 71) |
| Mask of Power, Discipline+Truth Diff 3, dice 4+10+13 (1:45:08) | `ap/its-ep2-mask-of-power-discipline-truth` | Yes; exposure banked pinned |
| Hidden Motives trait "I am harmless", opponent roll waived (2:01:00) | `ap/its-ep2-hidden-motives-harmless-trait` | Talent-created trait, waived trigger (gap 72 closed) |
| Getaway audit, 3 Threat bumps Diff 2→4, drive challenge, dice 1+8+9+16 (2:18:54) | `ap/its-ep2-getaway-threat-bump-drive-challenge` | Yes; 3 Threat for +2 under delta+1 pricing (gap 65 closed) |

### Episode 5 (duel zones, Difficulty/quality dense)

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Move Difficulty = 2 + assets in zone + Quality (bodkin 3, crysknife 4) (0:46:48) | `ap/its-ep5-asset-in-zone-move-difficulty` | Yes; destination asset 1 + Quality in provenance (gap 66 closed) |
| Dresden seizes for 2 Threat, subtle move dice 3+17, free keep (0:47:37) | `ap/its-ep5-dresden-seizes-subtle-body-keep` | Yes; enemy free keep after subtle, shield +1 body move (gap 66 closed) |
| Corrin keep 2 + Quality raise 2, subtle dice 8+6, Momentum 6→2→4 (0:55:11) | `ap/its-ep5-corrin-keep-quality-subtle` | Yes; Quality raise 2 Momentum, scene-long (gap 66 closed) |
| Extended totals 8/7/7/8, drive-sourced for three Majors (1:12:06) | `ap/its-ep5-extended-totals-major-characters` | Partial: totals yes, requirement source unrecorded (gap 67) |
| To Fight Someone: +2 bonus Momentum, spend-now trait (1:12:51) | `ap/its-ep5-to-fight-someone-trait-spend` | Partial: surplus trait route; no conflict-win trigger (gap 67) |
| Enemy seize for 2 Threat declined (1:30:43) | — | Declined price form; no scenario, counted in counters |
| Resist Voice: 3 Threat sets Diff 3, 2 successes + natural 20, compelled (1:47:22) | `ap/its-ep5-alenia-voice-resist` | Yes; NPC Voice spends Threat, compelled action banked (gap 65 closed) |

### Episode 4 (sandworm escape as zone conflict)

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Session pools Threat 6 / Momentum 0, scene decay, GM gifts 2 Momentum (0:11:20) | `ap/its-ep4-session-pools-decay-gift` | Partial: decay/award ledgered; gift is policy, not lifecycle (gap 68) |
| Voice automatic successes transferred to ally, assist dice 8+9, Diff 4 (0:20:43) | `ap/its-ep4-voice-transfer-assist` | Yes; Voice transfer source/beneficiary, pooled assist (gap 65 closed) |
| GM spends 2 Threat, trait "leaking fuel" (0:26:25) | `ap/its-ep4-leaking-fuel-trait-threat-spend` | GM Threat-spend trait, applied +1 (gap 68 trait half closed) |
| Always Watching −2, landing Diff 0, dice 16+20, fractured leg (0:29:28) | `ap/its-ep4-always-watching-landing-fractured-leg` | Named fractured-leg trait +1 beside banked complication (gap 68 trait half closed) |
| Worm sign for 2 Threat, 5×3 grid, leg +1, worm one action/round (0:34:23) | `ap/its-ep4-worm-sign-zone-conflict-setup` | Worm-sign GM-spend zone trait, leg applied as provenance; environmental opponent/grid absent (gap 68 partial) |
| Bold move shifts worm one zone (1:05:30) | covered by `ap/its-ep4-corrin-stealth-bold-worm-shift-nudged` | Yes for shift; carrier residual |
| Sandworm hooks declared, no price/roll (1:34:27); siech dweller asset 2 Momentum, −1 Difficulty next round (1:36:24) | `ap/its-ep4-siech-dweller-asset-two-momentum` | Person asset + linked −1 next-round benefit trait; supporting pool absent (gap 69 partial) |
| Face-dance healing improvisation (1:38:51) | covered by `ap/its-ep4-faris-discipline-siech-dweller-nudged` | Partial: trait removal residual |
| "Defeat one, two, or three of them" (2:11:02) | — | Fiction threat in dialogue, not a mechanics moment; shortlist corrected |

### Episode 6 advancement segment only (0:13:17–0:32:01)

Purchases were mostly made off-camera and reported after a ten-year timeskip; Corrin's skill choice is decided on mic. The segment still pins AP spend forms, prices, and leftover balances (gap 70).

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| Other Memory talent 9 of 10 AP, agony requirement (0:13:17) | covered by `ap/naive-inherit-ep6-m1-other-memory` | Yes |
| Corrin Discipline 6→7 for 10 AP, drives cannot be bought (0:18:55) | covered by `ap/its-ep6-corrin-advancement-nudged` + naive m3 | Yes |
| Aurelius Advisor (Understand) augmenting Advisor (Communicate), 9 AP (0:30:33) | `ap/its-ep6-aurelius-advisor-understand-advancement` | Yes; param variant coexists, 1 AP left |
| Faris Discipline skill for 10 AP, Body Control focus (0:31:21) | `ap/its-ep6-faris-discipline-advancement` | Yes; starting rating reconstructed |



## Batch C (Shifting Sands E15+E18, Kanly ep2, Garblag b1-s4)

Promoted 2026-12-28 per `promotion-shortlist.md` Batch C. Nineteen new provenance-tagged scenarios; stated dice, prices, pool totals, and outcomes binding, reconstructed values labelled, divergences asserted as current app behaviour under divergence/gap names. Naive entries for these episodes were adjudicated beside the ledger and none removed: every overlapping entry is partial, a stated-price divergence, or a teach/demo moment, so the live ledger stays 29 entries asserted red. Gaps 73-88. Two provenance warts corrected in passing: Kanly architect second die and Garblag Prana-Bindu reroll dice are reconstructed, not stated.

| Moment (episode time) | Scenario | Representable? |
|---|---|---|
| E15 one asset move, free attach, zone traits (2:43-6:38) | `ap/ss-e15-one-asset-attach-zone-traits-gap` | Yes (Cluster A): 2nd move blocked (`:conflict/asset-move-limit`) unless paid via `:extra-move-payment` (2M / 1M remote / Threat); same-zone attach/detach free (gap 78 closed) |
| E15 keep ladder free/2 Momentum/+2 Threat declined (5:38, 32:51) | `ap/ss-e15-keep-price-ladder-declined` | Yes; Threat audited 4 unspent |
| E15 scout Difficulty 1, 4 successes, colossal search 2+1 (13:44-19:53) | `ap/ss-e15-scout-colossal-search-complication-worn` | Partial: search as obtain-information; hidden/searched state absent (gap 74), pool arithmetic unreconciled |
| E15 commanded unit 5 v 5 standstill (43:56-48:41) | `ap/ss-e15-commanded-unit-standstill-divergence` | Divergence: plain failure, no HP/tie state (gap 79) |
| E18 Saba subtle retreat 3 dice, free keep (4:27-5:19) | `ap/ss-e18-saba-subtle-retreat-third-die-gap` | Yes (Cluster A): explicit `:subtle-step` makes first purchased extra d20 free (consumes slot 0 of `[1 2 3]`, max 3 extra; gap 80/83 closed) |
| E18 carryall, Determination refused, allied Momentum (7:20-9:30) | `ap/ss-e18-carryall-determination-refused-gap` | Partial: non-PC Determination refusal landed (gap 82); faction pools/cargo/interference pending Cluster B (gaps 73/81) |
| E18 failed subtle, enemy shifts bomber (22:23-23:47) | `ap/ss-e18-failed-subtle-enemy-shifts-bomber` | Shift yes; carried-by-faction immunity absent (gap 81) |
| E18 raised keep +2 paid spare success + Threat (19:28-22:23) | `ap/ss-e18-raised-keep-mixed-payment-divergence` | Yes (Cluster A, table divergence `:keep-mixed`): enemy `:fresh-momentum` 1 + Threat 1 reconciled 1→0 atomically via `apply-prices` while PC Momentum stays 0 (gap 80 closed) |
| E18 Determination +1, crysknife -1, total 6 (25:39-27:22) | `ap/ss-e18-determination-plus-one-divergence` | Yes (Cluster A, table policy `:plus-one-unaligned`): stated total 6 (gap 82 closed) |
| Kanly ep2 Determination converts 20, Driven regain (0:19:35-0:26:07) | `ap/kanly-ep2-determination-converts-twenty-driven-gap` | Yes (Cluster A, table policy `:convert-die-auto-one`): `:rolled` convert-die clears 20 complication before commit, Driven regains 1, Passive Scrutiny scene-entry free question (gap 83 closed) |
| Kanly ep2 Crysknife Master Momentum on success (0:27:37-0:32:50) | `ap/kanly-ep2-crysknife-master-momentum-on-success-gap` | Data-layer gap pending `#3`: engine `:momentum-on-success` (with `:weapon-label` guard) landed, `:crysknife-master` kept out of rulebook `datasets/dune.edn` until layered datasets land |
| Kanly ep2 disarm Difficulty 4, bite, Poisoned (0:43:23-0:55:35) | `ap/kanly-ep2-disarm-diff-four-complication-bite-poisoned` | Partial: plain test + trait; no contest/defeat state (gap 84) |
| Kanly ep2 Prana-Bindu enabler, Determination on 17 (1:05:37-1:08:32) | `ap/kanly-ep2-pranabindu-enabler-determination-seventeen-gap` | Yes (Cluster A): `:pranabindu` carries `:enabler` alongside `:reroll` (with single-die `:die-idx` support in `:rolled`; gap 83 closed) |
| Kanly ep2 Mind Palace Difficulty 0, Sappho die (1:21:57-1:29:27) | `ap/kanly-ep2-mind-palace-diff-zero-sappho-extra-die` | Partial: recall yes; surplus conversion/handoff absent (gap 84) |
| Garblag b1-s4 mixed conflict espionage first (0:13:02) | `ap/garblag-b1s4-mixed-conflict-espionage-first-gap` | Gap: single type, no breakdown (gap 85); naive M1 overstates, stays red |
| Garblag b1-s4 post-roll Threat die, complication retained (0:59:53-1:03:16) | `ap/garblag-b1s4-pranabindu-hearing-postroll-threat-die` | Gap: post-roll purchase invalid (gap 86) |
| Garblag b1-s4 distributed successes 1+3 (1:25:19-1:26:44) | `ap/garblag-b1s4-dayla-distributed-successes-gap` | Gap: surplus banks, no allocation (gap 87) |
| Garblag b1-s4 Determination +1 to four (2:32:44-2:33:59) | `ap/garblag-b1s4-determination-plus-one-divergence` | Yes (Cluster A, table policy `:plus-one-unaligned`): stated total 4 (gap 82 closed) |
| Garblag b1-s4 2 Threat leg mangled (2:43:57-3:00:41) | `ap/garblag-b1s4-two-threat-leg-mangled` | Partial: debit + wound trait; severity price absent (gap 88) |

## Coverage expectation

As more episodes are promoted per `promotion-shortlist.md`, each adds scenarios in its series namespace; mechanics not yet exercised by play (delve generation, macro travel, advancement spends) remain covered only by rules-text scenarios until an episode reaches them. Conflict, zones, defeat tracks, resist, and Keep Initiative are now exercised in anger at three tables (Kanly, Shifting Sands, Inherit the Sand ep2/ep4/ep5), and advancement spends are pinned from the Inherit ep6 segment (reported purchases, one on-mic decision). Gaps above are acceptance failures recorded as assertions of current behavior, so closing a gap flips a scenario deliberately.

## Naive-ledger promotions (2026-12-24)

Eight blind naive entries whose core affordance landed with the pending test and pool ledger were rewritten in app vocabulary with per-field `:provenance` tags and removed from the expected-red ledgers; two D-class entries were removed as rejected fiat/preview machinery. The live naive ledger is 39 entries (34 partial, five still red after disposition), documented in `naive-agent-acceptance.md`.

| Naive entry | Promoted scenario | Representable? |
|---|---|---|
| Inherit ep2 m4, Major defeat track Battle 8 | `ap/its-ep2-major-defeat-track-eight` | Yes: progress 2 toward requirement 8, target active |
| Shifting Sands E15 M3, thopter crits/free keep/extra zone | `ap/ss-e15-thopter-crits-free-keep-extra-zone` | Yes: ally successes, banking, free keep once, extra-zone charge ledgered |
| Kanly ep2 M4, resists Voice | `ap/kanly-ep2-resists-voice-difficulty-three` | Yes: Voice difficulty contribution in provenance, bought die, 3 successes |
| Kanly ep2 M6, architect extended investigation | `ap/kanly-ep2-architect-extended-investigation` | Yes: recorded face, extended progress 1 |
| Garblag b1-s4 M4, bodkin correction | `ap/garblag-b1s4-bodkin-reduces-difficulty` | Yes: −1 asset contribution, no extra die |
| Garblag b1-s4 M5, ambition/Momentum burned | `ap/garblag-b1s4-ambition-momentum-burned` | Yes: ambition field, priced bonus die, Determination untouched |
| Shifting Sands E18 M2, thopter third die | `ap/ss-e18-thopter-third-die-seven-successes` | Yes: bought die, ally, 7 successes, extra-zone charge ledgered |
| Shifting Sands E18 M5, subtle help/free keep | `ap/ss-e18-saba-subtle-help-free-keep` | Yes: 4 successes, Momentum 3→5, free keep |
