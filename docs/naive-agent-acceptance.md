# Naive-Agent Acceptance Procedure

The [strictness audit](strictness-audit.md) found the existing `ap/*` suite predominantly accommodated: scenarios were translated by authors who knew the app's affordances, so moments were reshaped to fit extant commands and green did not mean the app reproduces the session. This procedure inverts the authorship. A naive agent, blind to the app, writes aspirational scenarios from transcript moments; the scenarios are expected to go red; the red is classified; and mutations are planned with judgement, never by literally accommodating the naive failures.

## Roles and blindness contract

Three roles, kept separate:

1. **Packet author** (knows the app, must not leak it): extracts mechanical moments from a transcript with timestamps and stated values only — actor, skill/drive, target number, dice, difficulty, prices, pool totals, outcome. Unstated values are marked unstated. The packet contains no app vocabulary: no command names, state keys, pane names, or hints about what exists.
2. **Naive author** (blind): receives exactly two things — the `kit.scenarios` API and the packet. It is told to guess plausible GUI affordances a GM would click, select, drag, or type into, and to invent context keys, initial state shape, command vocabulary, and asserted state paths. It must not read files, browse, or use prior knowledge of the app. Its output is preserved verbatim; editing it to fit the app destroys the evidence.
3. **Classifier** (knows the app): runs the naive catalog red, classifies each failure, and proposes mutations. The classifier never edits the naive catalog. Semantic adaptation, if any, happens in a separate, labelled artefact.

Blindness is procedural, not aspirational: the naive author is a fresh agent whose entire input is the API text plus packet, spawned for that purpose, with tool use explicitly forbidden in its brief. The packet and brief are recorded in the pilot doc so a reader can verify nothing leaked.

## The kit.scenarios API given to the naive author

A scenario is a data record `{:name :context :init :cmds :expect}`, where `:context` keys into a contexts map the app supplies, `:init` is an initial state value or `(fn [env] state)`, `:cmds` are command maps folded in order, and `:expect` is `(fn [state] bool)`. Steps follow `(step env state cmd) -> [:valid new-state] | [:invalid {:code :some/kw}]`. A wrapped `{:cmd {...} :expect-invalid? true :expect-code :kw}` entry must reject and folding continues unchanged; any other `:invalid` stops the fold and `:expect` receives the `[:invalid ...]` result. `run-all` returns `[[name pass?] ...]`. That is all the naive author knows; inventing the rest is the point.

## Running red, in stages

Red is only informative if vocabulary mismatch is separated from missing affordance. Run three stages:

- **R0 raw.** Naive catalog against the app's real contexts, nothing adapted. Guessed contexts are unknown, so scenarios fail. R0 proves blindness, nothing more.
- **R1 context-adapted.** Map only the guessed context keys onto the nearest real step; keep `:init`, `:cmds`, and `:expect` verbatim. Guessed commands are unknown to the step, so scenarios still fail, now at the command boundary. R1 separates "wrong names" from "wrong world".
- **R2 semantic classification.** No code runs. The classifier reads each guessed affordance against the app as built and assigns a class (below). Only R2 produces gap evidence.

The naive catalog lives outside the acceptance catalog as an expected-red ledger (pilot: `src/depthcrawl/naive_pilot.jank`), with a test asserting all-red at R0+R1. When a judged mutation makes a naive scenario pass, that test fails on purpose: the scenario is then promoted into the real catalog in app vocabulary, or reclassified, and the ledger entry removed. Green in the ledger is a prompt, not a success state.

## Failure classification

Each guessed affordance (not each scenario — scenarios bundle several) gets one class:

- **A. Vocabulary only.** The mechanic exists with the same semantics under different names or state paths. Mutation: none, or a rename/alias if the naive name is better. A-class red is noise and must not generate work.
- **B. Shape mismatch.** The affordance exists but the sequence, state, or granularity differs: e.g. app resolves a whole test in one command where the naive author clicked through pending-test steps. Mutation: judged — sometimes a pending-test surface is genuinely better GM UX, sometimes the one-shot command is right and the naive sequence is ceremony. Record the judgement either way.
- **C. Missing mechanic or state.** No equivalent exists. This is a real gap, cross-referenced to the numbered gaps in [actual-play-gaps.md](actual-play-gaps.md) or numbered new. Mutation: build, defer, or reject with reason.
- **D. GM fiat / table improvisation.** The moment is a ruling, award, or house rule, not a mechanic. Mutation: at most a generic recording affordance (note, award-with-reason, banked item); never a bespoke button per ruling.
- **E. Packet ambiguity / naive overreach.** The packet under-specified the moment, or the naive author asserted unstated values, invented state the table never had, or modelled narration as mechanics. Mutation: fix the packet template, not the app. E-class findings improve the procedure.

## Mutation planning, with judgement

The naive failures are evidence about what a GM-shaped surface would look like, not a spec. For each C/B cluster the classifier proposes a mutation and states: what bookkeeping cost it removes (the legacy-bookkeeping-cost thesis), what it costs to build, what existing affordance it replaces or complicates, and whether the naive form or the extant form is better and why. Literally implementing guessed `:ui/*` commands, pending-test state, or token-dragging because a blind agent guessed them is accommodation in reverse and is forbidden by this procedure. Equally, dismissing a C-class gap because the extant workaround exists is the original sin the audit found; workarounds are recorded as B-class with the workaround named.

Promotion path: a mutation that lands gets a real `ap/*` scenario in app vocabulary asserting the table outcome, the naive ledger entry is removed, and the gaps doc entry is closed or updated. The naive catalog itself never merges into the acceptance catalog.

## Pilot: Inherit the Sand ep2

Packet: six moments (1:05:25 face-dance waived move and Momentum award; 1:13:48 Voice + Determination + Advisor reroll; 1:17:36 seize initiative for 2 Threat; 1:18:50 non-lethal attack, guard defence 2 successes; 1:43:42 Major-character extended defeat track, Battle 8; 1:49:24 subtle move 9+4 vs target 11, free keep, group action; 2:18:54 pool audit, Threat bump Difficulty 2→4, drive challenge, escalating Threat dice) — moment 2 split in two, seven scenarios. Naive output preserved verbatim in `src/depthcrawl/naive_pilot.jank`; guessed affordances were clickable tokens and a zone map with drag-to-zone, a character/test panel, difficulty stepper with Waive Roll / Resolve Test / Roll Defence, pool counters with Audit / Award / Buy Die / Give Threat / Spend Threat to Raise Difficulty, talent buttons, an initiative bar with Keep / Seize / Select Next Actor / Allow Group Action, typed dice entry, a non-lethal toggle, and an extended defeat-track display.

Result: **7/7 red at R0 and 7/7 red at R1**, asserted in `core_test`. Classification of the guessed affordances:

| Moment | Guessed affordance | Class | Judgement |
|---|---|---|---|
| m1 | Face-dance into form (identity state) | C | No form/disguise state exists. Real but narrow; a declared trait covers narration today. Defer unless disguise recurs as state, not flavour. |
| m1 | Drag token to zone | B | Zones and asset movement exist (`:conflict/move-asset`, `:conflict/shift-asset`); combatant tokens do not move as such. Token-drag is presentation; do not build state for it. |
| m1 | Waive Roll with reason | C/D | No no-roll ruling record (gap 7). Mutation candidate: ruling/note entry in the banked-items surface, not a Waive button on the roller. |
| m1 | Award Momentum with reason | B/D | `:pool/adjust` exists, reason does not (gap 29). Fold into pool ledger with reason field; not a standalone award button. |
| m1 | Ask keep-initiative, pending choice options | B | Keep/seize exists (`:conflict/keep-initiative`, pass-to-ally, extra-action +1 Difficulty); no pending-choice prompt state. Prompt is projection, not state; candidate for roller surface. |
| m2a | Buy extra die with Momentum | A | `:pool/buy-bonus-die` exists, escalating 1/2/3. Vocabulary only. |
| m2a | Voice: Threat for automatic successes | C | Talent effects unrepresentable (gaps 42/49). Highest-value C in the pilot: priced explicitly at the table, recurs across series. |
| m2a | Determination automatic critical (2 successes) | B | Determination automatic-1 exists; automatic-critical-as-2 is the same spend at different granularity. Judged: model automatic successes generally, Determination and Voice become sources. |
| m2a | Advisor reroll of one die | B/C | Determination reroll exists; talent-granted reroll without Determination does not. Same talent-effects mutation as Voice. |
| m2a | Pending test, typed dice, Resolve button | B | App resolves in one command with explicit dice. Pending-test surface is a real UX question (teach-as-you-go, gap 1), not settled by this pilot. |
| m2b | Seize initiative, pay 2 Threat, for named ally | B | Keep-initiative pass-to-ally exists for Momentum; paying Threat to seize for the PC side is the missing price form (cf. Kanly price divergence). Small, judged mutation candidate. |
| m3 | Roll Defence, Difficulty from defence | B | Contest Difficulty = defender successes +1 exists inside attack; no opposed-test surface outside conflict (gap 27). |
| m3 | Non-lethal toggle, outcome branches | C/D | No non-lethal intent or accidental-kill branch state. GM fiat branch; at most a declared-intent note. Do not build outcome-branch machinery. |
| m4 | Extended defeat track progress/required | A/B | Defeat tracks exist (progress toward Skill + defensive Quality); naive required = Battle 8 matches the canonical ruling. Struck flag is presentation. Vocabulary/shape only — the pilot's clearest validation of extant machinery. |
| m5 | Subtle move, free keep, pass to ally | A/B | Move subtly and free keep and pass-to-ally all exist. Vocabulary only, plus pending-choice prompt as in m1. |
| m5 | Allow group action, participant count | C | No group-action state (gaps 22/26). Recurs; mutation candidate with opposed/group tests. |
| m6 | Audit pools button | B | Pools exist; audit/ledger does not (gap 9/17, the headline friction). The naive author independently guessed the ledger surface. Strongest confirmation in the pilot. |
| m6 | Spend Threat to raise Difficulty | C | No threat-spend command; modifier + manual adjust workaround (gap 14). Small mutation, high recurrence. |
| m6 | Challenge drive statement, regain Determination | A/B | Drive contradiction challenge exists; naive form bundles it into pending test. Vocabulary/shape only. |
| m6 | Buy dice with escalating Threat | A | `:pool/buy-bonus-die` with Threat payment, 1 then 2. Vocabulary only. |
| m6 | Determination options menu | B | Spend effects exist; menu is projection. Fold into roller adjudication surface. |

Pilot verdict: the procedure works and discriminates. Of 21 guessed affordances, 4 are vocabulary-only (extant machinery validated blind), 8 shape mismatches (judgement calls, mostly pending-test/prompt surfaces), 6 missing mechanics (Voice/talent automatic successes, threat-spend, group action, form state, waived-roll record, non-lethal intent), 2 GM-fiat, 1 presentation. The naive author independently guessed the pool-audit surface and the pending-test roller — the two surfaces the gaps doc already ranks highest — without knowing either existed as a gap. That convergence is the evidence the procedure adds over accommodated translation.

Proposed mutations, in judged order: (1) automatic-successes as a general test input with priced sources (Voice Threat, Determination), closing gaps 42/49 shape; (2) threat-spend-to-raise-difficulty command with difficulty provenance (gap 14); (3) pool ledger with reason/audit (gaps 9/17), absorbing award-with-reason; (4) seize-initiative Threat price form; (5) group/opposed test surface (gaps 22/26/27). Explicitly not proposed: token-drag state, outcome-branch machinery, per-ruling buttons, literal `:ui/*` command vocabulary.

## Checklist for the next pilot

1. Packet author extracts moments with stated values, marks unstated, strips app vocabulary.
2. Spawn naive author fresh; brief = API + packet + blindness rules; forbid tools.
3. Preserve output verbatim in a ledger namespace; never edit to fit.
4. Run R0/R1; assert all-red in tests.
5. Classify affordances A–E; cross-reference numbered gaps.
6. Propose mutations with bookkeeping-cost rationale; record rejections with reasons.
7. On mutation landing: real `ap/*` scenario, ledger entry removed, gap closed.

## Scaled run: seven packets, 42 scenarios (2026-12-23)

Packets were extracted from the local transcripts (stated values only, unstated marked, no app vocabulary) for Inherit the Sand ep5, ep4, and the ep6 advancement segment; Shifting Sands E15 and E18; Kanly ep2; and Garblag Book 1 Session 4. Seven fresh naive authors, each given only the API text above plus one packet and forbidden tools, wrote 5–7 scenarios per packet: 42 total, preserved in `src/depthcrawl/naive_ledger.jank` (names/contexts/init/cmds verbatim; `:expect` condensed only where it echoed init values; ep5's bare expect expressions wrapped in `(fn [s] ...)` so they compile, disclosed in the namespace). All 42 are asserted red at R0 and R1 in `core_test`, alongside the pilot's 7.

First procedural finding, class E at scale: five of seven authors put a map or string in `:context` instead of a key, three wrote `:expect` as `true`, a vector assertion DSL, or a bare expression, and one wrote cmds as vectors. The API text alone does not pin the shape. Fix for the next run: include one skeleton scenario with invented names (`{:name "x" :context :somewhere :init {} :cmds [{:type :do-thing}] :expect (fn [s] true)}`) in the brief — shape without vocabulary. R1 adaptation for this run is mechanical and disclosed in the ledger namespace: non-fn expects become `(fn [_] false)`, non-map cmds become unparseable markers, guessed contexts map to conflict (ep6 to character).

### Classification by cluster, with recurrence

Counting clusters across the seven packets plus the ep2 pilot (8 packets, 49 scenarios), recurrence is the new evidence: a shape guessed independently at several tables is a surface, not an idiosyncrasy.

| Cluster | Packets guessing it | Class | Judgement |
|---|---|---|---|
| Pending-test sequence: declare/open test, buy dice, type dice, resolve, bank excess | 8/8 | B | Every author clicked through a pending test; the app resolves in one command. This is now the strongest shape-mismatch signal in the corpus. Judged mutation candidate: a pending-test roller surface (teach-as-you-go, difficulty provenance, price menu in one place), not literal `:gui/*` commands. |
| Pool history: ledger, log, flags, keep-history, audit | 6/8 | B/C | Authors independently invented `:ledger`, `:log`, `:flags`, `:keep-history` to assert pool arithmetic. Confirms pilot finding at scale: pool ledger with reason/audit (gaps 9/17) is the top bookkeeping surface. |
| Automatic successes from priced sources | 6/8 | C | Voice for 3 Threat (ep5), Determination auto-success (E18, Kanly, Garblag), Other Memory 3 auto-successes (ep6), Mask of Power false asset (Garblag). General test input with priced sources remains mutation 1; talent effects (Master at Arms quality raise at double Threat, Pranabindu/Advisor rerolls) ride the same surface. |
| Difficulty provenance and modifiers | 6/8 | B/C | Asset-in-zone + quality (ep5), bodkin reduces-not-adds (Garblag), crysknife lowers (E18), siech dweller lowers (ep4), fractured leg +1 (ep4), warning adds difficulty (E18), Threat raises (pilot). Difficulty needs a provenance list the GM can see and edit, not a bare number. |
| Keep/seize price forms in Threat | 5/8 | B/C | Seize for 2 Threat (ep5, twice, once declined), keep for 2 Threat when Momentum empty (E15), keep cost raised +2 (E18), extra move for 2 Threat (ep4). The Threat price form is missing; small mutation, high recurrence. Failed subtle/bold consequences (enemy moves one asset, no extra movement, E15) belong with it. |
| Asset carrier/attachment, zone traits, zone grid | 3/8 | C | Attach/detach free in same zone and zone traits (E15), 5×3 grid with cave and worm sign (ep4), captives become assets for 2+2 Momentum (E18). Cross-references gaps 59–64; grid geometry is presentation, carrier state is not. |
| Advancement surface | 2/8 | B/C | AP grant/spend with talent catalog and requirement acknowledgement, drive-rating rearrangement chips, statement history, ambition outcome (ep6); ambition = experience confusion (Garblag). App advancement exists; the naive form is a character-sheet surface with history, which the app lacks. Drive rearrangement after timeskip is unrepresentable. |
| Opposed/contested/help arithmetic | 5/8 | B/C | Opposed standstill 5v5 and commanded-unit Discipline-as-HP (E15), contested Voice resist (Kanly), defence successes set difficulty (E18), assist lowers difficulty (ep4). Opposed/group surface (gaps 22/26/27) recurs; commanded-unit defeat math is a new C. |
| Extended task / defeat totals | 3/8 | A/B | Major totals 8/7/7/8 (ep5) match the canonical defeat-track ruling blind, as in the pilot; architect team extended task (Kanly) is shape only. Extant machinery validated again. |
| Complication bank/held/exposure | 3/8 | C | Held complication for later (ep4), acute-hearing complication state (Garblag), bluff exposed on creator defeat (Garblag), complication avoided by converting a 20 (Kanly). Complications need state with lifecycle, not narration. |
| Declaration/proposal/hypothetical | 2/8 | D | Sandworm-hooks proposal passed without effect, hypothetical defeat preview (ep4), Determination declaration option (Kanly). At most a generic note/banked-item affordance; do not build preview machinery. |
| Mixed conflict type switching | 1/8 | C | Skirmish/espionage/intrigue with breakdown transition (Garblag). Real, single-table; defer until a second table guesses it. |
| API-shape deviation | 5/8 authors | E | See above; fix the brief with a skeleton scenario. |

### Mutation order after scaling

Recurrence reorders the pilot list only slightly, which is itself confirmation: (1) automatic successes as a general test input with priced sources, absorbing talent effects; (2) pending-test roller surface carrying pool ledger, price menu, and difficulty provenance — three clusters (8/8, 6/8, 6/8) that are one surface, not three features; (3) keep/seize Threat price forms plus failed-move consequences; (4) asset carrier state and zone traits; (5) advancement/statement-history surface; (6) opposed/group tests and commanded-unit defeat. Explicitly not proposed, again: literal guessed vocabulary, token-drag state, hypothetical-preview machinery, per-ruling buttons, mixed-conflict switching on one table's evidence.

At scaling time the ledger held 49 naive scenarios asserted red; the 2026-12-24 promotion below reduced it to 39 live entries. Each further mutation, when it lands, should force reclassification and promotion into real `ap/*` scenarios asserting the table outcomes.

## Promotion after pending-test / pool ledger (2026-12-24)

The pending-test, pool-ledger, automatic-success, and difficulty-provenance mutation landed and released, so all 49 naive entries were reclassified semantically (R2): **8 promote, 34 partially satisfied, 7 still red**. Literally, every naive scenario still failed R0/R1 because its guessed context and command vocabulary do not exist; promotion therefore means rewriting the table outcome in app vocabulary, not editing the naive output until it passes. The eight promoted entries were removed from the expected-red ledgers and rewritten as provenance-tagged `ap/*` scenarios: Inherit ep2 m4 (`ap/its-ep2-major-defeat-track-eight`), Shifting Sands E15 M3 (`ap/ss-e15-thopter-crits-free-keep-extra-zone`), Kanly ep2 M4/M6 (`ap/kanly-ep2-resists-voice-difficulty-three`, `ap/kanly-ep2-architect-extended-investigation`), Garblag b1-s4 M4/M5 (`ap/garblag-b1s4-bodkin-reduces-difficulty`, `ap/garblag-b1s4-ambition-momentum-burned`), and Shifting Sands E18 M2/M5 (`ap/ss-e18-thopter-third-die-seven-successes`, `ap/ss-e18-saba-subtle-help-free-keep`). Two further entries, Inherit ep4 M4 (sandworm-hooks proposal) and M6 (hypothetical defeat preview), were removed as rejected D-class fiat/preview machinery, with the rejection recorded here rather than silently dropped. The live ledger is therefore **39 entries** — six pilot and thirty-three scaled — all still asserted red at R0 and R1.

## Near-miss nudges (2026-12-24)

Five live entries were close enough that their representable core could be nudged toward reality by vocabulary-only translation, without misrepresenting the moment. Each became a provenance-tagged `ap/*-nudged` scenario asserting the stated dice, prices, pool directions, and outcome in app vocabulary, and gap-asserting the residual that remains unrepresented: Inherit ep4 M3 (Corrin's stealth bold move and worm shift; combatant carrier movement residual), pilot m5 (Faris's stairwell move and free keep to Aurelius; three-person group action residual, deliberately not faked with ally dice), Inherit ep4 M5 (Faris's Discipline test with Siech-dweller provenance; trait removal and held complication residual), Inherit ep6 M3 (Corrin's statements, drive-AP rejection, and Discipline advance; ambition outcome and AP/statement history residual), and Garblag b1-s4 M2 (seeded-information asset creation, with the capped-banking divergence preserved in the expectation: excess 2, banked 1, overflow 1 ledgered, final Momentum 4). The naive entries themselves stay in the expected-red ledgers unchanged — a nudge is a labelled partial translation beside the blind evidence, not a promotion, and the ledger count is unchanged at 39. Entries assessed and deliberately not nudged include the stated-price divergences (pilot m6 Threat-for-difficulty, Inherit ep5 M6 Voice direction, Garblag M6 Determination +1), seize-initiative price forms (no command; generic pool adjustment would manufacture the affordance), and declined-seize or demo moments where a passing scenario would prove nothing.

The 34 partial entries are the ledger's live evidence. In nearly every one, the pending-test and pool core of the moment is now representable and the blocker is a named non-goal: talent effects and content, keep/seize Threat price forms, carrier/placement/group/opposed linkage, complication lifecycle and named state, advancement history/catalog, or a stated-price divergence that must not be translated away (pilot m6 Threat-for-difficulty pricing, Garblag M2 capped banking, Determination +1 where the app offers +2 or an automatic-1 die). Of the seven still-red entries before disposition, four were the seize/price-form cluster, one was mixed-conflict switching on a single table's evidence, and two were the rejected D-class entries above. The next mutation order is unchanged in shape but narrower in scope: keep/seize Threat forms, talent-effect surface, then carrier/group/opposed linkage.

## Promotion after remaining-affordances RFC (2026-12-25)

The descriptor-registry mutation landed: initiative price forms, banked-item lifecycle, talent effects with reroll, carrier placement, group/opposed participants, and the advancement ledger/catalog. Ten live entries were promoted and removed from the expected-red ledger, rewritten as provenance-tagged `ap/naive-*` scenarios: Inherit ep6 M1–M5 (Other Memory grant/acknowledge/spend 9, two statement-history changes, ambition outcome with statements and Discipline raise, drive rearrangement), Garblag b1-s4 M3 (Prana-Bindu reroll retaining history) and M6 (Mask of Power exposure banked pinned), Shifting E18 M6 (captives created on a carrier placement), Inherit ep5 M7 (Master at Arms quality raise at double Threat when Momentum is empty), and Shifting E15 M5 (failed move, enemy-shift consequence choice). The live ledger is therefore **29 entries** — six pilot and twenty-three scaled — all still asserted red at R0 and R1. The remaining partials keep named residuals: one-asset-move limits and zone history (E15), mixed-conflict switching (Garblag M1, deferred), seeded-information and capped banking (Garblag M2, divergence preserved), advisor/Determination price forms (Kanly), grid/rules configuration (ep4 M2), seize price direction and declined seize (ep5 M2/M5), Voice resist direction (ep5 M6), and quality-raise pricing where the stated price differs. The three stated-price divergences — pilot m6 Threat-for-difficulty, Garblag M2 capped banking, Determination +1 where the app offers +2 or an automatic-1 die — remain red by design and were not translated away.

## Batch B beside the ledger (2026-12-25)

Inherit ep2/ep5/ep4/ep6-segment promotion added 21 provenance-tagged `ap/its-ep{2,5,4,6}-*` scenarios and gaps 65–72 without removing naive entries: the ledger stays at **29 live entries**, all asserted red. Batch B moments that overlap live entries (Voice price/direction/transfer/resist, duel asset Difficulty, enemy free keep, Quality-raise price, worm grid, seize price forms) are asserted in app vocabulary under divergence/gap names with the table's stated values preserved in comments and provenance tags; the blind entries remain the evidence that those forms are not yet representable as guessed.

## Batch C beside the ledger (2026-12-28)

Shifting Sands E15+E18, Kanly ep2, and Garblag b1-s4 promotion added 19 provenance-tagged scenarios and gaps 73–88 without removing naive entries: the ledger stays at **29 live entries**, all asserted red. Adjudication of the thirteen overlapping scaled entries: E15 M1/M2/M4 partial (one-asset limit, declined price forms, colossal search with unreconciled pool arithmetic), M6 still red (commanded-unit HP and a destroying second attack that does not happen in E15); E18 M1 partial (subtle third die), M3 partial (allied pool and cargo), M4 divergence (raised keep paid mixed, packet misreads the raise as a Threat gain); Kanly M1 teach/demo kept red as counters evidence, M2/M3/M5 partial (Determination convert-a-die, Driven regain, talent effect kinds); Garblag M1 overstates a conditional declaration as a breakdown event and stays red, M2 nudge already correct with capped-banking divergence preserved. Determination +1 at two tables (E18, Garblag) joins the stated-price divergences preserved red by design.
