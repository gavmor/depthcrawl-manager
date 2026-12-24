# How To: Turn an Actual-Play Podcast into an Acceptance Suite

How this project converts recorded sessions of a tabletop RPG into executable acceptance tests for the app that supports that game. Worked example throughout: Happy Jacks' *Apostates of Dune* (Dune: Adventures in the Imperium, Modiphius 2d20), episodes 0, 1–5, and 16, which produced 59 `ap/*` scenarios in `src/depthcrawl/scenarios.jank`, the mapping tables in [actual-play-acceptance.md](actual-play-acceptance.md), and gaps 1–46 in [actual-play-gaps.md](actual-play-gaps.md).

## Why

Rules text tells you what a system *can* do. Actual play tells you what tables *actually* do, where they stall, and — just as important — what they never attempt. Two biases to keep in view:

- **Performed tables amplify friction.** Podcast GMs teach on mic, so hesitation and rules negotiation are denser than at a home table. That makes the corpus a stress test for *where* friction lives, not a sample of *how often* it bites.
- **Complexity deletes activities.** A transcript shows stalls where the table engaged; it cannot show the depthcrawl never attempted because the bookkeeping was too much. Absence of a mechanic across many episodes is itself a finding: either the mechanic is vestigial, or its cost is suppressing it. Tooling that lowers the cost expands the repertoire, not just the speed.

## 1. Find candidate series

Search for actual-play series of the exact system (verify the system — similarly-named shows may run a different game; one candidate here turned out to be D&D, not 2d20). Prefer series with downloadable audio and a public feed or episode pages. Note cast, house/party, and any GM handover mid-series: two GM styles in one corpus is useful contrast.

## 2. Scan before you transcribe

Transcription is the expensive step; triage first.

- Episode descriptions may carry no signal (Apostates uses identical boilerplate for all 17 episodes). Session subtitles, YouTube titles, and chapter markers often carry the only per-episode evidence — recover them via oEmbed or search indexing.
- Rank episodes by likely coverage of mechanics you have *not yet* accounted for: session zero (creation), finale (conflict, advancement, epilogue accounting), chase/flight titles (extended tests), passage/travel titles (macro movement), ordeal titles (extended test + Determination).
- Treat title-based ranking as bets, not predictions. Tables that prefer politics resolve confrontations with single contested rolls; the finale may exercise no set-piece machinery at all (Apostates' did not).
- Scan across *all* series of the system before committing: the best house-warfare signal in our scan was a third series' vendetta arc, not either primary series.

Suggested order: episode 1 (baseline), then session zero, then finale, then title-ranked candidates for uncovered mechanics.

## 3. Download and transcribe locally

- Resolve audio from the show's public feed/episode page (for WordPress-hosted shows, the Blubrry/Castos MP3 linked from the post). Download the MP3; keep it local.
- Transcribe locally — no cloud speech-to-text. We use faster-whisper (Whisper small, CPU int8) in 15-minute chunks, which bounds memory and lets an interrupted run resume chunk by chunk instead of restarting. A smaller model is acceptable when workers are saturated, but proper nouns garble; cross-check mechanics and numbers in context either way.
- **Ethics:** transcripts and audio stay on your machine. Do not redistribute them, commit them, or quote beyond brief, attributed excerpts needed to evidence a finding. What you publish is your analysis — timestamps, paraphrase, and scenarios with reconstructed fixtures (below). A courtesy note to the show ("we turned your sessions into acceptance tests") is good netizenship before offering anything publicly.

## 4. Extract mechanical moments, with timestamps

Listen/read for every moment mechanics touch the table, and log episode time for each:

- rolls offered, declined ("no roll — that's what Mentats do"), and player-initiated;
- difficulty setting and negotiation, pool spends/gains, and every pool-accounting slip (forgotten Momentum, conflated pool names);
- rules taught, looked up, house-ruled, or self-corrected mid-scene — hesitation duration is data;
- banked/deferred things (complications, questions, earmarked Momentum) and when they are redeemed, including cross-session;
- creation gaps surfacing live (missing assets discovered mid-roll);
- mechanic-free stretches: their length and what filled them (scene notes, relationships, exposition) tells you what the app's primary surface must support while idle.

Write findings as numbered gaps, each with timestamped evidence, current app state verified against code, a proposed change, and a priority. Numbering is sequential across episodes; renumber on rebase if episodes land out of order.

Score the episode on the five **bookkeeping counters** while extracting — verbal audits, retro-reconstructions, price/menu recitations, rule lookups/teach pauses, owed items carried at episode end — one count per distinct timestamped instance, same price recited within one decision counting once. Record the row in the scoreboard in [actual-play-gaps.md](actual-play-gaps.md#bookkeeping-counters--standing-scoreboard). The counters test the legacy-bookkeeping-cost thesis: low counters in a machinery-heavy episode weaken it, high counters where the machinery is fully present strengthen it.

## 5. Translate moments into scenarios

Each mechanical moment becomes one scenario in a single-sourced catalog: a data map, not test code.

```clojure
{:name "ap/ep2-difficulty-zero-momentum-primer"
 :context :character
 :init (fn [_] (ap-party))
 :cmds [{:type :char/skill-test :skill :understand :drive :duty
         :difficulty 0 :dice [1 12]}]
 ;; narrated: 1 and 12 -> 3 successes -> 3 Momentum banked
 :expect (fn [p] (= 3 (get-in p [:pools :momentum])))}
```

Rules of translation:

- **Dice are explicit.** No RNG in the engine; the command carries the dice. Where the transcript states values, use them. Where it doesn't, reconstruct dice that reproduce the narrated outcome (successes, complications, pool movement) and label them reconstructed — never claim they are the table's literal rolls.
- **Ratings are fixtures.** Character skill/drive ratings are plausible values that make the narrated outcome reachable, not the cast's actual sheets. Say so in the mapping doc.
- **Commands are the app's real commands**, folded through the same pure `step` function the UI uses. A scenario is therefore simultaneously a unit test, a CLI check, and a runnable demo.
- **Name by provenance:** `ap/ep<N>-<moment>`, so any failure traces back to an episode and, via the mapping table, a timestamp.
- Keep a mapping table per episode: moment + time, scenario name, and representable / partial / gap.

The runner is generic and lives upstream in the kit (`kit.scenarios`, cljn-cosmo 0.3.14): contexts map names to step functions under the contract `(step env state cmd) -> [:valid s] | [:invalid {:code …}]`; wrapped `{:cmd … :expect-invalid? true :expect-code …}` entries must reject and continue folding on unchanged state. Apps supply only the catalog data and their context map.

## 6. Record gaps as assertions

When the app cannot represent a moment, do not skip it and do not fake it. Write the scenario asserting *current* behavior, with a `GAP:` comment naming what's missing:

```clojure
;; GAP: complication counted, but no banked-items list exists
:expect (fn [p] (and (= 1 (:complications (:last-skill-test p)))
                     (nil? (:banked-items p))))
```

Closing the gap then flips the scenario deliberately — the test failure is the signal to update the expectation and the gap doc together. Partial representations (modifier + manual pool adjust standing in for a missing threat-spend command) get the same treatment: represent what's representable, assert the seam.

## 7. Watch for the coverage ceiling

Keep mining until episodes stop exercising new mechanics. State the ceiling plainly when you hit it: across Apostates ep0, 1–5, and 16, conflict zones, initiative, defeat tracks, and advancement were never exercised — not even in the finale. That ceiling is a finding, not a failure:

- Mechanics below the ceiling are validated by play; above it, they are covered only by rules-text scenarios, and the doc should say which is which.
- Recurrence across episodes ranks the build queue. Our 46 gaps collapsed into six builds; pool accounting recurred in every play episode and outranked larger one-off gaps (house creation) that only bite at session zero.
- When one table ceilings out, move to the next series from the scan rather than transcribing more of the same table.

## 8. Naive-agent pass (blind authorship)

Steps 5–6 have a known failure mode, measured in the [strictness audit](strictness-audit.md): authors who know the app translate moments liberally to fit extant affordances, so green overclaims. The corrective is a blind pass, specified in [naive-agent acceptance](naive-agent-acceptance.md): a fresh agent given only the `kit.scenarios` API and a packet of transcript moments writes aspirational scenarios manipulating guessed GUI affordances; they run red as an expected-red ledger; failures are classified vocabulary-only / shape mismatch / missing mechanic / GM fiat / packet ambiguity; and mutations are planned with judgement, never by literally accommodating the naive failures. Pilot: Inherit the Sand ep2, seven scenarios, 7/7 red raw and context-adapted.

## Checklist

1. Verify system; list series; note GM handovers.
2. Scan subtitles/descriptions; rank by uncovered mechanics.
3. Download audio; transcribe locally in chunks; keep local.
4. Log mechanical moments with timestamps, including no-rolls and mechanic-free stretches.
5. Write numbered gaps: evidence, current state, proposal, priority. Score the five bookkeeping counters; add the episode's row to the gaps-doc scoreboard.
6. One scenario per moment; explicit dice, reconstructed dice labelled; fixtures, not cast sheets.
7. Gaps as assertions of current behavior; mapping table per episode.
8. Declare the coverage ceiling; rank builds by recurrence; switch series when a table ceilings out.
