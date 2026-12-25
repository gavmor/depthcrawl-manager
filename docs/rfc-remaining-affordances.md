# RFC: Remaining Affordances — One Accommodation, No New Surface

Status: proposed. This RFC synthesizes the blockers left after the pending-test and pool-ledger promotion — keep/seize Threat price forms, talent effects, carrier/group/opposed linkage, complication lifecycle, and advancement history/catalog — into a single accommodation in terms of the existing design language. It is deliberately not five features. Each blocker is the same shape wearing different clothes: a priced, conditional, provenance-bearing choice made at a known moment in play, which the table currently negotiates aloud because the app has nowhere to put it. The pending test already solved that shape once. This RFC extends its three mechanisms — descriptors shared by projection and validator, the append-only ledger as sole pool writer, and tagged state with a locked transition table — to the remaining moments, inside the surfaces that already exist. No new tab, no new mode, no token-drag map, no per-talent or per-ruling buttons. If a proposed affordance cannot be expressed as a descriptor row on an existing surface, it is out of scope for this RFC.

## 1. Evidence and the shape of the remainder

After the 2026-12-24 promotion, 39 naive entries remain asserted red: 34 partially satisfied and 5 still red. In nearly every partial entry the pending-test and pool core of the moment is representable and the blocker is a named remainder. Recurrence across the eight packets ranks them: keep/seize price forms in Threat guessed in 5/8 packets, opposed/contested/help arithmetic in 5/8, asset carrier and zone traits in 3/8, complication bank/held/exposure in 3/8, advancement surface in 2/8, and talent effects riding the automatic-success cluster at 6/8. Three stated-price divergences are deliberately not translated away — pilot m6 Threat-for-difficulty pricing, Garblag M2 capped banking, and Determination +1 where the app offers +2 or an automatic-1 die — and this RFC preserves them as visible divergences rather than absorbing them silently.

The unilateral move is to notice that all five clusters are descriptor problems. A price form is a descriptor with a pool, a direction, and an amount. A talent effect is a descriptor gated on relevance to the actor and the test phase. A carrier is a placement tag on an asset the conflict pane already lists. A group or opposed test is a pending test with more than one participant row. A complication is a banked item with a lifecycle, priced at activation. An advancement spend is a priced descriptor over a catalog, recorded in a ledger like every other spend. None of these needs a new surface; each needs its moment on an existing surface to become data instead of narration.

## 2. Design-language constraints

Every affordance below obeys the rules in `docs/design-language.md` without exception, and the exceptions are where naive guesses get rejected. Tabs navigate and never act, so nothing here adds a tab; group tests, complications, and advancement history live in the roller, the ledger strip, and the existing advancement pane respectively. Buttons name verb and price in the label, including direction: "Keep Initiative (+2 Threat)" and "Seize Initiative (spend 2 Threat)" are different promises and must never collapse into "Keep (Threat)". One loud primary per surface: Roll stays the pending test's primary, Run Conflict stays the builder's, and no descriptor row is ever primary. Disabled means visibly unavailable with a reason, never hidden when relevant and never enabled-looking when blocked; hiding is only for the irrelevant, which is what descriptor relevance already does for talents the actor does not have. Toggles and checkboxes remain reversible booleans only, so requirement acknowledgement in advancement is a checkbox only because unchecking it before committing costs nothing, and the commit itself is a priced button. Destructive actions keep confirm gravity: expiring a banked complication the GM meant to keep, or discarding advancement history, are not one-click rows. Projections declare consequence through `kit.ui-facade` constructors, and the grep gate keeps raw widgets and raw descriptor literals out of panes. A control whose form cannot state its consequence honestly does not ship; that is the filter that rejected token-dragging, hypothetical preview, and per-ruling buttons, and it applies here unchanged.

## 3. The shared mechanism: phase-aware descriptors

The declared price menu and the surplus spend menu already prove the pattern: one descriptor table read by both `studio/projections.jank` and the command guard, so the UI can never enable what the command would reject. This RFC generalizes the descriptor shape in one direction only — an explicit phase — and reuses it everywhere else.

```edn
{:id :keep-initiative-threat
 :phase :conflict-initiative        ; where the row may appear
 :label "Keep Initiative (+2 Threat)"
 :teach-key :teach/keep-threat
 :teach-copy "Keep the Initiative by adding 2 Threat instead of spending Momentum."
 :relevant? <fn dataset party context>
 :price {:pool :threat :direction :gain :amount 2}
 :guard <fn dataset party context>  ; nil, or {:code :msg} disabled reason
 :to-cmd <fn context>}
```

Phases are a closed vocabulary: `:declared`, `:resolved`, `:conflict-initiative`, `:conflict-asset`, `:banked-item`, and `:advancement`. A descriptor declares exactly one phase, and each surface projects only its phase's descriptors, filtered by relevance to the current actor, test, conflict, or character. Price direction is explicit and closed — `:spend` or `:gain` — because the corpus's central ambiguity is precisely whether Threat is being spent or added, and the label is generated from pool, direction, and amount so the two can never drift apart. Guards return structured disabled reasons, never throw, matching the facade's boundary-check discipline. Commands recompute price from the descriptor and reject unlisted priced forms, exactly as priced difficulty contributions already do. Dataset-supplied descriptors remain data-only, interpreted by core over a closed effect vocabulary, with new guard logic staying in core; a dataset can price a narrative purchase, it cannot invent a mechanic.

This is the whole pivot, and it is small: `declared-price-menu` and `core-spend-menu` become two phase slices of one registry, and four new slices join them. Panes render descriptor rows through the existing components; no pane learns a new widget.

## 4. Keep/seize Threat price forms

Current state: `:conflict/keep-initiative` charges 2 Momentum for the PC side (0 after a subtly move) and adds 2 Threat for the enemy, ledgered as `:keep-initiative`, with the last-kept-side lock and extra-action or pass-to-ally modes. The missing forms are all price variants of the same transition: seize initiative for 2 Threat, keep for 2 Threat when Momentum is empty, keep cost raised by 2, and an extra move for 2 Threat. Four of the seven still-red entries before disposition were this cluster.

Accommodation: initiative payment becomes a descriptor choice on the existing conflict surface, not new commands per price. `:conflict/keep-initiative` and a new `:conflict/seize-initiative` accept a `:payment` naming a descriptor id from the `:conflict-initiative` phase; the handler looks the descriptor up, runs its guard, and routes the movement through `ledger-apply` with reason `:keep-initiative` or `:seize-initiative` — both already in the closed ledger vocabulary. The descriptor table carries the forms the corpus evidenced:

| Descriptor | Label | Price | Guard sketch |
|---|---|---|---|
| `:keep-momentum` | Keep Initiative (2 Momentum) | spend 2 Momentum, 0 after subtly | can-keep, not locked, Momentum sufficient |
| `:keep-threat` | Keep Initiative (+2 Threat) | gain 2 Threat | can-keep, not locked |
| `:seize-threat` | Seize Initiative (+2 Threat) | gain 2 Threat | opposing side holds initiative, not locked |
| `:seize-spend-threat` | Seize Initiative (spend 2 Threat) | spend 2 Threat | GM-side seize, Threat sufficient |
| `:extra-move-threat` | Extra Move (+2 Threat) | gain 2 Threat | conflict active, asset selected |

Direction is the point. Where a table said "pay 2 Threat" and meant adding to the GM pool, the label says `+2 Threat`; where the GM spends from the pool, the label says `spend 2 Threat`. The two forms coexist as separate descriptors rather than one ambiguous form, and a table whose house rule differs picks the row that matches its ruling — the divergence stays visible in the ledger label instead of being translated away. A raised keep cost is a difficulty-style contribution to the price, recorded in the ledger source as `{:kind :keep-initiative :cost-modifier +2 :label "…"}` with the reason named, so provenance sums. Failed subtle/bold consequences, which belong with this cluster, become a resolved-phase descriptor choice on the move's pending test — enemy moves one asset, no extra movement — reusing the existing pending enemy-shift state rather than adding a consequence engine.

UI: the conflict pane's existing initiative line gains descriptor rows under it, disabled with reasons when locked or unaffordable. No initiative bar, no new primary. Observation law: every initiative descriptor's label price equals its ledger movement, checked over projections.

## 5. Talent effects

Current state: automatic successes are a general priced test input, with Determination and Voice as descriptors; Voice is a seam because no `:voice` talent exists in `dune.edn` yet. Everything else talents do — Bolster and Advisor rerolls, Master at Arms quality raise at double Threat, Other Memory automatic successes, Mask of Power false asset, Binding Promise surplus spend, enablers that permit participation rather than modify the roll — has no representation, and talent content itself is placeholder (gaps 38/48/49).

Accommodation: talent effects are descriptors whose relevance is "the actor has this talent and the test is in this phase", over a closed effect vocabulary interpreted by core. The dataset declares, per talent, data-only effect entries; core owns what each effect kind means.

```edn
;; dataset talent entry (data only)
{:id :bolster :label "Bolster"
 :effects [{:kind :reroll :phase :resolved
            :price {:pool :momentum :direction :spend :amount 2}
            :skill-substitution :discipline}]}
```

Closed effect kinds, each already shaped like something the pending test does: `:automatic-successes` (the existing input, priced), `:reroll` (resolved phase; retains both rolls in the result and ledger, optional skill substitution declared in data), `:difficulty-contribution` (declared phase; a signed contribution with provenance, e.g. a bodkin that reduces rather than adds), `:quality-raise` (declared phase in conflict intent; raises an asset's quality for this test at a Threat price), `:enabler` (declared phase; satisfies feasibility, recorded as an enabler with the talent as source), and `:surplus-spend` (resolved phase; joins the spend menu only for actors with the talent, e.g. Binding Promise). A talent with no effect entries is content the app displays and the table adjudicates — honest placeholder, not fake machinery.

UI: talent rows appear inside the pending test's existing price and spend menus, relevant-filtered so an actor without the talent never sees the row. There are no talent buttons on the character sheet and no per-talent surfaces; the moment of use is the test, so the affordance lives in the test. Reroll is the one new transition: `:test/reroll` in the resolved state, priced through `apply-priced-op`, producing a new result while retaining the superseded roll in `:result :history`. Content — the real 54-talent catalog with faction-mandatory choice lists — is a dataset project this RFC enables but does not perform; the seam ships first so content has somewhere to land.

## 6. Carrier, group, and opposed linkage

These three share a root: the app models single actors, single tests, and assets in zones, while play links them — an asset carried by a character moves when they move, a group rolls together with per-character Difficulty, an opposed test has two pools and a margin.

Carrier: asset placement becomes a tagged union instead of a bare zone id — `[:zone zone-id]`, `[:carrier actor-id]`, `[:attached asset-id]`, or `[:scene]` — with the asset's effective zone derived from its carrier or attachment, never stored twice. Attach and detach are plain buttons on the existing conflict asset row, free in the same zone per the corpus, disabled with a reason otherwise; a carried defensive asset contributes to difficulty provenance with its carrier named in the label. Zone traits become named entries on the zone, created through the existing create-trait spend with a zone target, and surface as difficulty contributions when relevant rather than as a separate trait engine. Captives becoming assets for 2+2 Momentum is the create-asset spend with a carrier placement, priced by descriptor. Grid geometry stays presentation; carrier state is the mechanic.

Group and opposed: one pending test, more participant rows. The declared test gains an optional `:participants` vector, each entry carrying actor, skill, drive, focus, per-character Difficulty as its own provenance list, dice, and result; the lead participant is the existing test fields, so a solo test is the degenerate case and nothing about the current roller changes. An opposed test is a group test with one participant marked `:opponent?`, whose successes set the lead's Difficulty as a contribution — the same assembly conflict attacks already perform, now available outside conflict for sparring and social reads. Margin is recorded on the resolved test, and surplus banking follows the existing rule from the lead's margin, with per-participant outcomes retained for separation and failure consequences. Price-menu descriptors apply per selected participant, so buying a die for Pyrrha at Difficulty 3 while the group rolls at 2 is one row on her participant line, ledgered with her actor id. Commanded units are participants with a defeat track instead of a sheet, reusing the conflict track arithmetic rather than inventing Discipline-as-HP as a second system.

UI: participant rows stack inside the pending-test surface under the lead row, each with its own difficulty breakdown disclosure. No group-test card, no opposed-test mode. The single-pending-test invariant survives, which is what keeps this a pivot of rows rather than of architecture.

## 7. Complication lifecycle

Current state: complications are counted on the resolved test and narrated; there is no pending, banked, held, activated, or expired state, no Threat activation prompt, and the buy-off price menu (gap 63) is still open. The corpus is unambiguous that this costs tables real moments: a GM forgetting Threat must be spent to manifest a complication, a chat reminder supplying the rule, complications banked in one episode and redeemed sessions later.

Accommodation: a party-level `:banked-items` vector of tagged entries, generalizing the banked list the gaps doc has asked for since gap 11.

```edn
[:pending   {:id :item-7 :kind :complication :label "…" :actor-id …
             :source {:kind :pending-test :test-id …} :created-at {…}}]
[:held      {:id :item-7 … :held-for "later scene"}]
[:active    {:id :item-7 … :range-widening 2 :ledger-seq 41}]
[:resolved  {:id :item-7 … :resolution :bought-off|:expired|:manifested}]
```

Resolving a test with complications creates pending entries automatically — the app becomes the reminder the chat mod had to be. Activation, holding, buying off, and expiring are `:banked-item` phase descriptors on the ledger strip, priced in the label: "Manifest complication (spend 1 Threat)", "Buy off complication (2 Momentum)", "Hold for later", "Let lapse". The buy-off menu prices the corpus evidenced — 2 Threat to manifest, 2 Momentum or 1 Momentum + 1 Threat or 2 Threat to ignore — are descriptor rows, so a table's price form is a choice among labelled rows, not a house-rule fork. An active complication can widen the complication range, which is how lasting wounds (gap 57) enter: activation with `:range-widening` recorded on the entry and read by resolution for that actor. Exposure — a bluff complication resolving when its creator is defeated — is a `:resolves-when` tag on the entry checked at conflict continuation time, not a scripting system. Questions owed and earmarked Momentum are banked items of other kinds on the same list, because in play they were lost in the same place.

UI: pending items surface as a quiet strip under the resolved test and in the ledger drawer, with descriptor rows; nothing blocks the next declaration, because a complication the GM lets lapse must be as easy as one they manifest. Expiring an item is state-changing, not destructive, while it is still pending; discarding an active one takes confirm gravity.

## 8. Advancement history and catalog

Current state: advancement arithmetic is complete — earn triggers, spend and retrain costs, caps, sacrifice rules — but it has no history, no catalog surface, and no statement or ambition record. The naive form was a character-sheet surface with AP grant/spend, talent catalog with requirement acknowledgement, drive-rating rearrangement, statement history, and ambition outcome. AP movements are currently indistinguishable edits, which is the pool-ledger problem one level up.

Accommodation: an append-only `:advancement-ledger` per character, modelled exactly on the pool ledger — opening balance, closed reason vocabulary (`:earn-trigger`, `:spend-skill`, `:spend-focus`, `:spend-talent`, `:spend-asset`, `:retrain`, `:gm-adjustment`, `:drive-rearrangement`, `:statement-challenged`, `:ambition-outcome`), delta and applied, label, source, and the invariant that the sum of applied equals current AP. Earn and spend commands write through it as the sole AP writer, the same single-writer discipline `ledger-apply` imposed on pools. The catalog is `:advancement` phase descriptors projected from the dataset: each upgrade row shows cost in its label, requirement text, and a disabled reason when a prerequisite or cap blocks it; requirement acknowledgement, where a talent demands it, is a reversible checkbox gating the priced commit button, never the commit itself. Drive-rating rearrangement after a timeskip is a state-changing action with its own ledger reason, explicitly not an AP spend, because drives cannot be bought. Statement history and ambition outcomes are ledger entries with labels, so the character's story is auditable in the same strip that audits their points. Ambition-versus-experience confusion is answered by labelling: AP rows say "Advancement Points", ambition rows say "Ambition", and neither borrows the other's name.

UI: the existing advancement pane gains descriptor rows for the catalog and a history disclosure under it. Between-session tools stay out of live play, so none of this appears in Delve or Conflict. Sacrifice and other lossy retrain choices take danger styling, closing the audit's watch item.

## 9. Invariants, observation laws, and acceptance

Each slice lands with the checks that make it structural rather than conventional. Ledger invariants extend unchanged: initiative and complication movements reconcile against cached pools, advancement entries reconcile against AP, and invalid commands write zero ledger entries. New observation laws: every descriptor label's price equals the movement its command writes; no descriptor row renders enabled while its guard returns a reason; a carried asset's effective zone always equals its carrier's zone; a group test's participants each carry their own difficulty provenance and the lead's margin equals the recorded surplus basis; every complication rolled exists as a banked item until resolved or expired. The grep gate and facade checking apply to the new rows without modification, because they are descriptors rendered by existing components.

Acceptance follows the established loop. Landing a slice forces reclassification of the naive ledger entries it satisfies; promoted entries are rewritten in app vocabulary as provenance-tagged `ap/*` scenarios asserting table outcomes, and entries whose stated prices diverge from descriptor prices stay red with the divergence named. The three preserved divergences are test cases for honesty: if a slice makes one of them pass by translation rather than by a labelled price-form choice, the slice is wrong.

## 10. Phasing

Order follows recurrence and dependency, each phase independently shippable and releasable on green main. Phase 1, initiative price forms: descriptor registry generalization plus the `:conflict-initiative` slice, closing the largest still-red cluster with the smallest state change. Phase 2, complication lifecycle: banked items and the `:banked-item` slice, because pending complications are created by every resolved test and the prompt is the highest-frequency reminder. Phase 3, talent effect kinds: the closed vocabulary and `:test/reroll`, shipping the seam before catalog content. Phase 4, carrier placement and zone traits. Phase 5, group/opposed participants. Phase 6, advancement ledger and catalog. Talent content, house creation, and supporting-character pools remain separate projects that these seams enable; mixed-conflict switching stays deferred until a second table evidences it.

## 11. Non-goals and open questions

Non-goals: token-drag or grid state, hypothetical preview machinery, per-ruling or per-talent buttons, a scripting system for complication triggers, new tabs or modes, and literal adoption of naive command vocabulary. The accommodation is unilateral in the sense that one mechanism answers every cluster; it is not a claim that every guessed affordance was right.

Open questions for Gavin, in blocking order: whether seize-initiative's Threat form is gain, spend, or both rows as proposed; whether group surplus banks from lead margin only or pooled participant surplus; complication expiry default — lapse at scene end, session end, or never without GM action; whether advancement history is per-character ledger or one party ledger filtered by actor, matching the pool ledger's Determination streams; and whether talent catalog content should be transcribed into the dataset under the same local-only discipline as transcripts, or authored as structural placeholders with effect kinds attached.
