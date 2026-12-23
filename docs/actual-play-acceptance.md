# Actual-Play Acceptance Suites — Apostates of Dune ep1+ep2+ep3+ep4+ep5

Each mechanical moment from `docs/actual-play-gaps.md` is translated
into a scenario in `src/depthcrawl/scenarios.jank` (single-sourced
catalog, run by tests and CLI checks via the generic
`kit.scenarios` runner from cljn-cosmo kit 0.3.14), named `ap/ep1-*` / `ap/ep2-*` / `ap/ep3-*` / `ap/ep4-*` / `ap/ep5-*`.
Dice are explicit; where the transcript does not state a die value,
dice are reconstructed to reproduce the narrated outcome
(successes / complications / pool movement), not claimed as the
table's literal rolls. Character ratings are plausible fixtures, not
the cast's actual sheets.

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

## Coverage expectation

As more episodes are transcribed, each adds `ap/epN-*` scenarios;
mechanics not yet exercised by play (delve generation, macro travel,
advancement, defeat-track conflict, resist/keep-initiative in anger)
remain covered only by rules-text scenarios until an episode reaches
them. Gaps above are acceptance failures recorded as assertions of
current behavior, so closing a gap flips a scenario deliberately.
