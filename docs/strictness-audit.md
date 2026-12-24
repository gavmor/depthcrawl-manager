# Strictness Audit — Acceptance Scenarios vs Transcripts

Question audited: are the `ap/*` acceptance scenarios strict translations of the transcripts, or liberal translations accommodated to the app's extant affordances? Answer: **the latter, predominantly.** The suite is outcome-oriented, not transcript-literal. It usually preserves a headline (pass/fail, success count, a price, a pool total) while inventing or substituting the actor, skill/drive, ratings, dice, sequence, and sometimes the resulting state. That is disclosed in general terms, but not per scenario or per field, and several scenarios labelled "Yes" in [actual-play-acceptance.md](actual-play-acceptance.md) assert state that did not happen at the table.

## Method and classification

Sample: 52 scenarios across all four series — all 21 Shifting Sands Batch A scenarios (`ap/ss-e01/e02/e04/e05-*`), 17 Apostates scenarios (ep0, 1, 2, 3, 5, 16), and 14 Inherit the Sand ep0/ep9 + Kanly ep7 scenarios. Each was compared field by field (init fixture, commands, dice, ratings, prices, asserted end state) against the local transcript at the cited timestamp. Transcripts stay local and are not redistributed; timestamps below are episode times.

- **Literal** — every asserted value (actor, skill/drive, ratings/TN, dice, difficulty, price, sequence, end state) is stated in the transcript.
- **Reconstructed** — mechanic and narrated outcome are literal, but unstated inputs (dice, ratings, pool baseline) are invented to reproduce that outcome through the same mechanic.
- **Accommodated** — an app affordance is substituted in a way that changes the mechanic, price, state, outcome, or sequence. This includes manual `:pool/adjust` in place of a price command, opponent successes faked as Difficulty, pre-seeded assets, compressed/merged sequences, and gap-assertions that pass by asserting the app's divergent or absent behaviour.

The Accommodated class is deliberately strict: a scenario whose numbers are all literal but whose price is a manual pool adjust counts as Accommodated, because the thing under test is then the adjust command, not the table mechanic. Benign cases of that kind are flagged as such below; they are not the problem. The problem is the subset where asserted state contradicts the transcript.

## Counts

| Sample | Literal | Reconstructed | Accommodated |
|---|---|---|---|
| Shifting Sands Batch A (21) | 0 | 1 | 20 |
| Apostates (17) | 0 | 3 | 14 |
| Inherit the Sand + Kanly (14) | 2 | 2 | 10 |
| **Total (52)** | **2** | **6** | **44** |

The only two Literal scenarios are creation arithmetic (Inherit ep0 Commander and Envoy skill allocation), where the transcript states every number. No roll scenario in the sample is fully literal: even the closest, Apostates ep16 evacuation (actor, skill, drive, Difficulty 2, dice 1/1/6, 5 successes all stated, 1:48:26), invents the drive rating/TN and the Momentum baseline and end state.

## What is faithful, and what is not

Prices and difficulty numbers transcribe well. Worm leap 3 Momentum for 2 dice (Inherit ep9, 0:33:28), scene decay Momentum 2→1 against Threat 8 (Inherit ep9, 1:26:29), Kanly retain-initiative pool of 4, Shifting Sands notable supporting character at 3 Threat (E01, 0:31:54), keep-initiative corrected live from 1 to 2 Momentum (E05, 0:24:54), and stated dice such as 10+3 (SS E01, 0:36:18), 11+11 (SS E05, 0:02:42), 1+12 (Apostates ep2, 0:19:00) and 1/1/6 (ep16) are usually carried over exactly.

Fidelity breaks in four recurring places:

1. **Who rolled what.** Fixture characters (Cassandra/Helenus/Pyrrha for Apostates and Inherit, a generic hero in conflict fixtures) replace the cast, and skill/drive are swapped even when stated: ep1 teaching roll is Pyrrha Communicate+Duty TN10 with a reported 7 (0:35:10), coded as Cassandra TN14 dice [5 18]; Inherit worm leap is Discipline+Power TN15 dice 2/8/12/12 after a Prana-Bindu reroll, coded Move+Duty TN13 dice [2 3 8 11]; SS E02 contested defence is Battle+Power TN15 dice 3+1 (0:51:00), coded Discipline+Justice with invented dice [3 9 12]; SS E01 scene-end roll is the serving boy at TN10, coded as Disha at TN16. Ratings are disclosed as fixtures in general, but stated ratings/TNs being overridden is not disclosed anywhere.
2. **Pool accounting.** This is the weakest area, which is uncomfortable given pool bookkeeping is the corpus's headline friction. Buy-die Threat payments are omitted (SS E02 0:10:34 and E04, final Threat asserted one low), a Threat spend is coded with the wrong sign (SS E02 reinforcements, GM spends 2 Threat at 0:53:22, scenario adds 2), prices are folded silently into init pools (SS E04 bribe/re-entry), the largest pool swing in SS E05 (5 Momentum gained at 0:24:36, 7 spent across keep-initiative, dice and asset creation) is erased entirely, and surplus successes the table spent on information are asserted as banked Momentum (SS E01 asserts 3 where the table banked 1; Apostates ep1 difficulty-zero asserts 3 banked where pools were deferred). Inherit ep9 create-asset ends at Momentum 2 where the table had 0, and the expect clause is too weak to catch it.
3. **Outcome or state substitution.** Several scenarios assert the opposite of what happened: SS E02 complication buy-off was a miss (dice 20+12, 0:54:57) asserted as a pass with an invented die; SS E04 complication-ignore asserts the 2-Momentum option the table explicitly did not choose (table chose 1 Momentum + 1 Threat, ending 0/4 at 0:56:25; scenario asserts 1/2); SS E02 skirmish asserts extra-action with +1 Difficulty where the table passed initiative to the team (0:42:31); Kanly target-asset asserts the body-armour asset removed with no spends, where the table result was the Sardaukar exposed after spending 1 Momentum and Determination (0:57:31) — and the same grab is then re-modelled by the exposed scenario as defeat-track progress 3/6, so one table beat becomes two different app states, neither matching; Apostates ep2 duel reverses shield ownership (the NPC explicitly has no shield, 2:16:32; the fixture gives the enemy a defensive shield) and replaces a decisive pin with an active target at 3/6; ep2 succeed-at-cost converts a pre-roll Voice purchase (2 Threat for 2 automatic successes, 2:13:40) into a post-failure complication mechanic with the wrong skill and drive.
4. **Sequence compression and pre-seeding.** Parallel and group rolls become sequential single tests (ep1 difficulty-zero collapses three parallel rolls, a Determination spend, a focus crit and a complication into one roll); SS E05 infiltration conflates a normal move, a GM bold move, and a second bold move into one bold move with transplanted dice; SS E04 espionage asserts a subtle asset *move* where the table played an asset-*creation* test; assets that were created in play arrive pre-seeded in init (SS E04 bribe, E05 house secrets), so creation price, carrier, and provenance are never exercised.

## Gap-assertions: honest, but they are not acceptance

A large share of the Accommodated count is gap-assertions: scenarios that pass by asserting the app's absent or divergent behaviour (no supporting-character state, no scene traits, intrigue progress 3/7 with the target still active where the table defeated her at requirement 4, Voice and Determination automatic successes asserted as failures with invented failing dice such as [18 19] and [4 18 19 20]). These are mostly disclosed in comments and gap numbers, and as regression pins for known divergences they are valuable. But a green suite therefore does not mean "the app reproduces these sessions"; it means "the app reproduces these sessions where it can, and diverges exactly as pinned where it cannot." Calling the whole suite "acceptance" without that qualifier overclaims. Outcome-flip gap scenarios are the sharpest form: strict as gap evidence, misleading if read as acceptance of the moment.

Disclosure today is global, not per field: the acceptance doc intro and the scenarios header state that unstated dice are reconstructed and ratings are plausible fixtures. That does not cover stated dice/ratings/skills being replaced, wrong-sign pool moves, unchosen price options asserted as outcomes, or "Yes" labels on substituted state. In the sample, the worst disclosure failures are Kanly target-asset and Apostates ep2 duel and ep1 ally-assist, all labelled "Yes" (ally-assist replaces a Determination-priced 2+2 assist with an unpriced 1+1), and ep0 spy, labelled "Yes, via placeholder" while the placeholder archetype has the wrong secondary skill and the coded distribution differs from the table's.

## Verdict

Not strict enough, if "acceptance suite" is meant to imply transcript fidelity. The current standard is: preserve a narrated headline through whatever affordance exists, disclose reconstruction in general, pin divergences as assertions. That standard produced good gap evidence (gaps 1–64 are real) but weak acceptance evidence, because a scenario can pass while exercising a different actor, test, price, sequence, or end state than the episode — SS E04 espionage and E02 contested defence pass while testing a different action than was played.

## Recommended stricter standard

1. **Per-field provenance.** Tag each scenario (or each asserted field) literal / reconstructed / substituted in the catalog data itself, not in a global header, so coverage can be counted mechanically and a reader can see which dice are the table's.
2. **Stated values are binding.** Where the transcript states actor, skill/drive, TN, dice, price, or pool total, the scenario must use them or be classified substituted with the reason in the comment. Inventing dice is only for unstated values.
3. **Separate table outcome from app outcome.** Assert the table's end state as the expectation and mark known divergences as expected-failures (xfail) with a gap reference, instead of asserting the app's wrong state as the expectation. Green then means acceptance; xfail count is the divergence ledger.
4. **No "Yes" for substituted state.** The acceptance doc's Representable column should match the classification: Yes only for Literal/Reconstructed, Partial/Gap otherwise, with the substituted field named.
5. **Pool sequence, not pool snapshot.** Where the transcript audits pools aloud, assert the sequence of spends/gains and the audited total, including buy-die Threat; folded-into-init prices must be listed as unexercised.
6. **Expect clauses must be able to fail.** Several scenarios assert only pass/fail or a label while pool state silently diverges (Inherit create-asset); expectations should include every pool/state value the transcript states.

Retrofitting all 107 scenarios to this standard is a substantial pass; the cheapest first step is provenance tags plus re-labelling the "Yes" rows, which makes the current fidelity legible without rewriting scenarios. The xfail inversion is the step that makes the suite an acceptance suite in the strict sense.
