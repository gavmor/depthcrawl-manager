# RFC: Batch C Accommodations — Multi-Faction Warfare, Determination Forms, and Conflict/Roll Economy (Gaps 73–88)

Status: **Accepted — Product Rulings Locked (2026-12-28)** — implementing sequentially A → B → C.

## 1. Context & Design Thesis

Commits `7612790` and `d18995b` promoted 19 actual-play scenarios from Shifting Sands E15+E18, Kanly ep2, and Garblag b1-s4, recording **16 gaps (gaps 73–88)** in `docs/actual-play-gaps.md` and leaving 29 naive-agent entries asserted red beside the suite.

Following `docs/rfc-remaining-affordances.md` and `docs/design-language.md`, this RFC accommodates all 16 gaps **without adding a new tab, a new mode, a scripting engine, or per-talent UI buttons**:

1. **Phase-aware descriptors (`depthcrawl.descriptors`)** remain the single source of truth shared between `studio.projections` and command guards.
2. **Append-only ledgers (`depthcrawl.character.pools`)** remain the sole pool writer; mixed payments and faction pools record every leg with explicit direction (`:spend` vs `:gain`) and provenance.
3. **Closed sum types & data-directed dispatch tables** replace boolean/ambiguous encodings and `case`/`cond` trees (`determination-strategies`, `defeat-calculators`, `talent-effect-handlers`, `env-handlers`, `:pool-target`, `:visibility :hidden | :revealed`, canonical `[:attached carrier-asset-id]` cargo).
4. **Kit `0.4.12` Stratified UI compliance (`.ui-facade-views`):** all projection/view additions in `studio.projections`, `studio.panes`, and `studio.labels` stay 100% pure (zero `ui.*`, zero `for`/`case`/`doseq`, zero `:cmd` closures) and are verified headlessly by `depthcrawl.studio-views-test` via `kit.ui-tree/fold-tree`.
5. **Honest divergences preserved by default:** default `:pool-policy` preserves existing core behavior (`+2` aligned Determination, 1-zone default speed, two-sided conflict); table-specific policies and GM-discretion actions are explicit, labelled opt-ins.

---

## 2. Cluster A (High Priority): Determination Forms, Talents & Move/Keep Economy (Gaps 78, 80, 82, 83)

### 2.1 Determination Policy, Pre-Commit `:rolled` Phase & Convert-a-Die (Gaps 82, 83)
Extend `:pool-policy` (introduced for `:difficulty-raise-pricing` in gap 65) with a closed `:determination-form` sum type dispatched via a flat `determination-strategies` map holding `{:requires-statement? :table-divergence? :guard-cap-fn :validate-cmd-fn :apply-fn}`:

```edn
:pool-policy
{:determination-form :plus-two-aligned      ;; default (aligned statement required; +2 abstraction)
 ;; or :plus-one                            ;; table divergence (E18/Garblag): +1 auto success (aligned statement required)
 ;; or :convert-die-auto-one                ;; table divergence (Kanly): pre-roll or :rolled convert un-rerolled die to 1, clearing 20 comp (aligned statement required)
 :difficulty-raise-pricing :flat-one}
```

- **Unified pure `evaluate-test` & `:rolled` phase:** Split resolution into `:test/roll` (`:declared` → `:rolled`, computing provisional results via shared pure `evaluate-test` without banking pools or firing conflict continuations) and `:test/commit` (`:rolled` → `:resolved`, banking/holding surplus via `:fresh-momentum`, banking complications, and firing conflict continuations). `:test/resolve` composes `roll + commit` when no post-roll adjustment is needed. Both `:test/convert-die` and `:test/reroll` run in `:rolled` via `evaluate-test`, so converted/rerolled dice automatically reach conflict moves, attacks, defeat tracks, and surplus Momentum.
- **No placeholder successes:** Pre-roll `:convert-die-auto-one` stores its reservation in dedicated `:pending-conversion` (never inside `:automatic-successes`), so `:test/reroll` never receives phantom free successes. Applied conversion lives once on `(:conversions t)` / `(:conversion t)` (no duplicate keys on `:result`). Post-roll `:test/convert-die` may **not** convert a die that has already been re-rolled (`:test/die-already-rerolled`).
- **Two Determination rulings (2026-12-30):**
  1. **Multiple Determination spends on one test are allowed** (no one-spend-per-test cap); **Driven** rolls once per Determination point spent on the test (including prepaid `:automatic-1` spends).
  2. **Every Determination spend requires an aligned Drive statement** (`[:statement :ruling] = :applies`), across all policies (`:plus-two-aligned`, `:plus-one`, `:convert-die-auto-one`) and Determination `:reroll`.
- **RAW vs. Divergence honesty:** Official RAW Determination pre-selects one pool d20 *before* rolling as an automatic `1` (2 successes with focus). Both `:plus-one` and post-roll `:convert-die-auto-one` (converting a rolled `20` and wiping its complication) carry `:table-divergence? true` in strategy metadata and ledger/history provenance. *(Transcript note: verify Kanly ep2 0:21:54–0:24:02 on whether Caelan declared pre-roll or converted a rolled 20 post-roll; both paths work through `:pending-conversion` and `:rolled` `:test/convert-die`.)*
- **Non-PC defence refusal (Gap 73/82, RAW):** Determination spend guards reject non-PC / allied-faction actors (`:determination/non-pc-actor`) rather than silently debiting a PC's pool.

### 2.2 Driven Regain & Talent Effect Kinds (Gap 83)
- **Driven regain:** `:resolved`-phase descriptor `:driven-regain` relevant when the actor has `:driven` and has remaining Driven rolls for Determination points spent on the current test (one roll per Determination point spent, including prepaid `:automatic-1`, pre-roll auto-successes, conversions, and Determination rerolls). Executes `1d20 <= Discipline` (accepting explicit `:die` for deterministic scenarios); on success writes `:determination-gain` (`+1`, capped at 3) through `ledger-apply` with `{:kind :talent :id :driven}`, recording results in `:driven-regains` (and latest in `:driven-regain`).
- **Closed talent `:effects` in `datasets/dune.edn` + flat `talent-effect-handlers` dispatch in `character/test.jank`:**
  - `:scene-free-question` (**Passive Scrutiny**): `:scene`-phase descriptor (`:scene/free-question`, 1/scene, resets on `:pool/end-scene`) granting one free question on entering a scene (gap 76 separately tracks the 1/conflict automatic-success budget).
  - `:free-bonus-die` + `:enabler` (**Subtle Step**): explicit `:test/apply-talent` makes the **first purchased extra d20 free** on sneaking (`:move`) or `:subtly` moves, consuming slot `0` of `[1 2 3]` so the next extra die costs `2` (then `3`) and total extra dice stay capped at `3` (5d20 max, shared with house-trait dice).
  - `:ignore-enemy-asset` (**The Slow Blade**): Momentum-only (`:requires-momentum-die? true`, no Threat) melee duel/skirmish attack effect ignoring one enemy defensive asset.
  - `:enabler` + `:reroll` (**Prana-Bindu**): retains both its free `:enabler` effect and a **free single-die `:reroll`** (`:single-die? true`, `:die-idx` required in `:rolled`).
  - `:momentum-on-success` (engine effect with optional `:weapon-label` guard): retained in `schema.jank` and `talent-effect-handlers` for table-layered datasets; **Crysknife Master** itself is kept out of rulebook `datasets/dune.edn` pending layered datasets (`#3`).
  - *Content discipline unchanged:* concise functional summaries only; zero verbatim rulebook prose; zero unsourced talents in `datasets/dune.edn`.

### 2.3 One Asset Move Per Turn & Free Same-Zone Attach/Detach (Gap 78)
- Track `:asset-moves-this-turn` (integer, default `0`, reset on turn handoff / `end-turn` / `side-turn` / `keep-initiative` / `seize-initiative` / `next-round`) and `:asset-move-limit` (default `1`) in conflict state.
- Moving a second asset in the same turn without an explicit paid `:extra-move-payment` (`:momentum` for PC or `:threat`; **2 Momentum**, or **1 Momentum** under `:remote-command? true`, surfaced via `:extra-move-momentum` in `conflict/initiative-descriptors` and refunded if the declared move is cancelled) returns `[:invalid {:code :conflict/asset-move-limit}]` (or `:conflict/enemy-cannot-spend-momentum` if an enemy attempts `:momentum`).
- Same-zone `:conflict/attach-asset` / `:conflict/detach-asset` (`:conflict/place-asset`) remain free actions that **do not** increment `:asset-moves-this-turn`.

### 2.4 Subtle Step Pricing & Side-Scoped `:fresh-momentum` / Unified Multi-Price `:keep-mixed` (Gap 80)
- **Subtle third die (RAW-corrected):** Base `:subtly` move reduces Keep Initiative to `0` on success; it does **not** grant a free 3rd die unconditionally, and `declare-move` never silently injects dice. Characters with **`:subtle-step`** apply the talent explicitly in `:declared` (`:free-bonus-die` counted inside `total-extra-dice`, consuming slot `0` of `[1 2 3]`).
- **Real side-scoped `:fresh-momentum` balance (`pools/record-test-surplus`, `spend-with-fresh`, `close-fresh-momentum`):**
  - Replaces phantom `:bonus-successes`: for `:pc`, surplus banks up to 6 immediately and holds overflow above 6 in `:fresh-momentum` until the outcome window closes (`:test/clear`, turn/round/scene/conflict end, `:pool/new-adventure`, next declare); for `:enemy`, all surplus is held in `:fresh-momentum` (never touching PC Momentum) and unspent remainder banks into Threat on window close.
  - Every outcome spend (surplus menu, Keep Initiative, extra zone, attack bonus, resist defeat, lasting defeat) routes through `spend-with-fresh`, drawing matching-side `:fresh-momentum` first and the side's own pool second. **Locked table ruling (2026-12-29):** a PC's fresh Momentum above the 6 cap may pay for Keep Initiative before the window closes; unspent remainder then banks up to 6 and the rest expires (`:surplus-overflow`, `:applied 0`).
- **Unified multi-price `apply-prices` pipeline (`:keep-mixed`, explicit table divergence):** `conflict.jank` uses one `apply-prices` path over `descriptors/prices-of` for initiative and extra-move payments, validating all legs upfront (strict per-side direction rules: `:pc` may spend `:momentum`/`:fresh-momentum` or gain `:threat`; `:enemy` may spend `:threat`/`:fresh-momentum` only) before mutating `:fresh-momentum` or `ledger-apply`. `conflict/initiative-rows` auto-derives `:keep-mixed` when a raised keep cost spans matching-side `:fresh-momentum` and the side's pool:

```edn
;; Example: enemy raised keep (+2 -> total 2), paid 1 enemy :fresh-momentum + 1 Threat
{:type :conflict/keep-initiative
 :side :enemy
 :payment :keep-mixed
 :payment-parts [{:pool :fresh-momentum :direction :spend :amount 1}
                 {:pool :threat :direction :spend :amount 1}]}
```

**Scenarios flipped in Cluster A (7):**
`ap/ss-e15-one-asset-attach-zone-traits-gap`, `ap/ss-e18-saba-subtle-retreat-third-die-gap`, `ap/ss-e18-raised-keep-mixed-payment-divergence`, `ap/ss-e18-determination-plus-one-divergence`, `ap/kanly-ep2-determination-converts-twenty-driven-gap`, `ap/kanly-ep2-pranabindu-enabler-determination-seventeen-gap`, `ap/garblag-b1s4-determination-plus-one-divergence`. *(`ap/kanly-ep2-crysknife-master-momentum-on-success-gap` stays a data-layer gap pending `#3` layered datasets.)*

---

## 3. Cluster B (High / Med-High Priority): Multi-Faction Warfare, Hidden/Search, Speed/Grid, Commanded Units & Cargo (Gaps 73, 74, 75, 79, 81)

### 3.1 Multi-Faction Conflict Participants, Unified `:pool-target` & Commander Positioning (Gaps 73, 81)
Add an optional `:factions` map to conflict state using a single tagged `:pool-target` sum type (`[:party :momentum] | [:party :threat] | [:faction faction-id] | :none`); omitting `:factions` keeps the current 2-sided (`:pc`/`:enemy`) conflict as the exact degenerate special case:

```edn
:factions
{:house-ikshana {:id :house-ikshana :label "House Ikshana" :side :pc          :controller :pc :pool-target [:party :momentum]}
 :allied-house  {:id :allied-house  :label "Allied House"  :side :ally        :controller :gm :pool-target [:faction :allied-house] :pool {:momentum 1}}
 :harkonnen     {:id :harkonnen     :label "Harkonnen"     :side :enemy       :controller :gm :pool-target [:party :threat]}
 :sandworm      {:id :sandworm      :label "Shai-Hulud"    :side :environment :controller :gm :pool-target :none}}
```

- **Ownership & turns:** Assets and combatants carry optional `:faction-id`; a faction may move only assets it owns/controls (`:conflict/not-owned-by-faction`). Allied-faction turns advance the faction turn slot without consuming PC turn locks or PC Momentum.
- **Per-faction ledgering:** `pools/ledger-apply` dispatches on `:pool-target` so every allied Momentum spend reconciles cleanly under the single-writer invariant.
- **Warfare commander positioning (RAW enrichment):**
  - **Same zone as unit:** reduces Difficulty to move or use that asset by `1` (minimum `1`).
  - **Remote command (`:remote-command? true`, not in same zone):** reduces extra-zone / second-asset-move Momentum cost from `2` to `1`.

### 3.2 Canonical Vehicle Cargo (`[:attached asset-id]`), Shift Immunity & Interference (Gap 81)
- **Canonical vehicle cargo tag:** Asset-on-asset cargo uses **`[:attached carrier-asset-id]`** exclusively (preserving `[:carrier actor-id]` strictly for combatant carriers). When a carrier asset is destroyed/defeated, a total `reduce` drops every asset whose placement is `[:attached dead-asset-id]` to `[:zone drop-zone]` with an audit note.
- **Carrier-faction shift immunity:** `shift-asset-one-zone` rejects shifting an asset placed via `[:attached carrier-asset-id]` or `[:carrier actor-id]` whose carrier belongs to an opposing/other faction (`:conflict/shift-immune-carried`).
- **Interference complication source:** Interference dice rolled against an action create `:pending` entries in `:banked-items` with `:source {:kind :interference :asset-id ...}` (visible to GM to manifest or leave unmanifested).

### 3.3 Hidden Assets (`:visibility`), Searched Zones & Resource Income (Gap 74)
- Assets carry a closed `:visibility` sum type (`:revealed` default | `:hidden`). Derived read projection `(visible-assets conflict viewer-side)` filters by `:visibility`, `:searched-zones`, and `:controller`.
- Conflict gains `:searched-zones #{...}` and a `:conflict/search-zone` descriptor priced `2` in zones carrying a `:colossal` trait and `1` elsewhere (derived from zone trait data), marking the zone searched and setting `:visibility :revealed` on hidden assets in that zone.
- Passive resource harvesting models loads as `:banked-items` of `:kind :resource-load` incremented via an explicit `:conflict/harvest-tick` round-end descriptor (zero action cost, hazard note attached).

### 3.4 Asset Speed (Fast & Immobile), `:normally` Approach & Derived 8-Way Grid Adjacency (Gap 75)
- Assets carry optional `:speed` (non-negative integer, default `1`; Fast ornithopters/carryalls `2`; **Immobile** fortifications `0`, which can be used in-zone but reject movement with `:conflict/asset-immobile`). `declare-move` allows path length `<= speed` at base cost; `:extra-zone?` permits `speed + 1` at the extra-zone Momentum/Threat price (or `1` Momentum under remote command).
- Expand closed move approach set from `#{:subtly :boldly}` to `#{:subtly :boldly :normally}`: `:normally` grants no subtle bonus die, no free Keep Initiative, and on failure grants **no** pending enemy shift.
- Optional `:grid-pos [x y]` on conflict zones: `zone-graph` uses explicit `:edges` when present, otherwise derives 8-way Chebyshev adjacency (`(= 1 (max (abs (- x1 x2)) (abs (- y1 y2))))`) purely on read.

### 3.5 Commanded-Unit Defeat Math & Standstill (Gap 79, RAW-corrected)
- Combatants carry `:unit-kind` (`:standard` default | `:commanded-unit`), dispatched through a flat `defeat-calculators` map returning a closed outcome (`:active | :defeated | :standstill`).
- For `:commanded-unit`, `defeat-requirement` uses `:commander-skill` (e.g. Discipline 5), each successful attack scores **`2 + asset Quality`** progress points (preserving asset Quality per RAW warfare extended-task math), and an exact opposed tie (`lead-successes == opp-successes`) records `:outcome :standstill` with `0` defeat progress and unit remaining `:active`.

**Scenarios flipped in Cluster B (5):**
`ap/ss-e15-scout-colossal-search-complication-worn`, `ap/ss-e15-commanded-unit-standstill-divergence`, `ap/ss-e18-carryall-determination-refused-gap`, `ap/ss-e18-failed-subtle-enemy-shifts-bomber`, plus new warfare grid/speed/`:normally` coverage.

---

## 4. Cluster C (Medium / Med-High Priority): Conflict & Roll Extensions (Gaps 76, 77, 84, 85, 86, 87, 88)

| Gap | Accommodation (Minimal Data + Descriptor) | Flips / Covers |
|---|---|---|
| **76** | Trait `:effect` tagged union (`[:difficulty delta]` \| `[:bonus-die n]`) + optional `:remaining-turns` countdown on round advance; `:talent-uses` per-conflict counter map; team-action complication removal descriptor (`:complication/remove-team-action`) | Trait/asset die economy, Passive Scrutiny 1/conflict, overclocked complication |
| **77** | `:environment` combatant/faction gains round-end `:conflict-environment` descriptors (`:env/move`, `:env/target`, `:env/redirect` dispatched via flat map, requiring `:basis` in `#{:fiat :owed-aid :random}` — never silent) | E18 sandworm round-end move & thumper redirect |
| **84** | Optional off-conflict `:contest-track` on plain tests (`:attack-intent` without starting a full zone conflict); `:asset/transfer` command recording `{:from :to :provenance}`; `:test/volunteer-escalation` descriptor requiring `(pos? amount)` Threat reduction | `ap/kanly-ep2-disarm-diff-four-complication-bite-poisoned`, `ap/kanly-ep2-mind-palace-diff-zero-sappho-extra-die` |
| **85** | Conflict `:secondary-domains #{...}` + `:conflict/breakdown {:to-domain ...}` transition preserving all zones, assets, placements, traits, and defeat tracks | `ap/garblag-b1s4-mixed-conflict-espionage-first-gap` |
| **86** | Resolved-phase `:test/buy-postroll-die` descriptor (`"GM Discretion: Extra Die (+1 Threat)"`, `:provenance :gm-discretion`, `:table-divergence? true`, visible on failed rolls), re-evaluating `:successes`/`:passed?` via pure fold over updated `:dice` so existing complications/banked items remain **untouched** by construction | `ap/garblag-b1s4-pranabindu-hearing-postroll-threat-die` |
| **87** | Resolved-phase `:test/allocate-surplus` descriptor folding over `:success-allocations [{:to actor-or-clock :amount n :label ...}]` to compute 1-for-1 Momentum reduction and emit per-recipient ledger events | `ap/garblag-b1s4-dayla-distributed-successes-gap` |
| **88** | `:consequence/escalate` descriptor rows (Threat spend + `:severity` label + optional linked pinned wound trait) and optional `:rationale` string on narrative purchases | `ap/garblag-b1s4-two-threat-leg-mangled` |

---

## 5. Invariants, Observation Laws & Naive-Ledger Discipline

- **Single-writer pool invariant:** Every faction pool spend, mixed-payment pool leg, Driven regain, `:momentum-on-success` bonus, post-roll Threat die, and consequence escalation routes through `pools/ledger-apply` (with side-scoped `:fresh-momentum` drawn first before ledger debit). Invalid commands write zero ledger entries.
- **Sum-type totality & smart boundary guards:** No half-populated states (`0 <= die-idx < (count dice)` for `:convert-die-auto-one`, `:basis` in `#{:fiat :owed-aid :random}` for `:env/redirect`, `(pos? amount)` for `:test/volunteer-escalation`, upfront multi-price validation on `:keep-mixed`).
- **UI facade & Kit `0.4.12` gate:** Every new surface row uses `kit.ui-facade` constructors inside `studio.projections` / `studio.panes`, passes `lein cosmo check-ui-facade` (including `.ui-facade-views`), and is validated by `depthcrawl.studio-views-test` (`kit.ui-tree/collect-descriptors`).
- **Naive ledger honesty:** Closing a gap deliberately flips the matching `ap/*-gap` / `ap/*-divergence` scenario in `scenarios.jank` and updates `docs/actual-play-gaps.md` and `docs/actual-play-acceptance.md`. Naive expected-red entries whose transcripts were misread or overstated remain red by design.

---

## 6. Phasing

Each cluster lands as an independently shippable, CI-green commit:
1. **Cluster A (`gaps 78, 80, 82, 83`):** Pre-commit `:rolled` phase + shared `evaluate-test`, Determination policy & convert-a-die, Driven/talents (Subtle Step slot-0 free extra die, Passive Scrutiny scene-entry free question, Slow Blade Momentum-only ignore enemy asset, Prana-Bindu enabler + reroll; Crysknife Master data deferred to `#3`), 1-move-per-turn + priced extra move + free attach/detach, real side-scoped `:fresh-momentum` & unified `apply-prices` `:keep-mixed`. **Pause for review after Cluster A.**
2. **Cluster B (`gaps 73, 74, 75, 79, 81`):** Multi-faction participants/`:pool-target` + commander positioning, `:visibility :hidden|:revealed` + search/harvest, asset speed (Fast & Immobile)/`:normally`/derived 8-way grid, commanded-unit `2 + Quality`/standstill, `[:attached carrier-asset-id]` cargo & shift immunity.
3. **Cluster C (`gaps 76, 77, 84, 85, 86, 87, 88`):** Trait die-grant/duration, environmental round-end rows, off-conflict contests/handoff, mixed-conflict breakdown, post-roll Threat die, distributed-success allocation, consequence-severity escalation.

---

## 7. Locked Product Rulings (2026-12-28 – 2026-12-30)

1. **Determination policy (Gap 82):** `:determination-form` (`:plus-two-aligned` default | `:plus-one` divergence | `:convert-die-auto-one` divergence) lives on campaign `:pool-policy`, dispatched via flat `determination-strategies` map; non-PC actors rejected RAW.
2. **Multi-faction pools (Gaps 73, 81):** Conflict-scoped `:factions` with unified tagged `:pool-target` (`[:party :momentum] | [:party :threat] | [:faction faction-id] | :none`), routed through `pools/ledger-apply`, plus RAW commander positioning (same-zone −1 Difficulty, remote command 1 Momentum extra move).
3. **Commanded-unit math (Gap 79):** Explicit `:unit-kind :commanded-unit` alongside `:standard`, dispatched via flat `defeat-calculators` map (`2 + Quality` progress per successful attack, exact tie = `:standstill`).
4. **Post-resolution Threat die (Gap 86):** Always-available `:resolved` descriptor `"GM Discretion: Extra Die (+1 Threat)"` on failed rolls (`:provenance :gm-discretion`, `:table-divergence? true`), re-evaluating via pure fold over updated `:dice` with complications preserved untouched.
5. **Delivery cadence:** **Pause after Cluster A** for review against acceptance criteria before starting Cluster B & Cluster C.
6. **Structural & RAW locks:** Subtle 3rd die gated on explicit **`:subtle-step`** talent consuming slot `0` of `[1 2 3]` (never silently injected on base `:subtly` move); `:keep-mixed` marked explicit table divergence over real side-scoped `:fresh-momentum` + `apply-prices`; canonical cargo placement `[:attached carrier-asset-id]`; hidden state `:visibility :hidden | :revealed`; Immobile `:speed 0` assets supported in Cluster B; unsourced/table talents (e.g. Crysknife Master) kept out of rulebook `datasets/dune.edn` pending layered datasets (`#3`).
7. **Locked table ruling (2026-12-29):** A PC's fresh Momentum above the 6 cap may pay for Keep Initiative (and all other outcome spends) before the window closes; unspent remainder then banks up to 6 and the rest expires (`:surplus-overflow`, `:applied 0`). *(Note: `draw-character!` in `studio/panes.jank` remains intentionally unmounted until #5 step 5.)*
8. **Locked Determination & pool rulings (2026-12-30):**
   - **Multiple Determination spends on a test are allowed** (no one-spend-per-test cap); **Driven** rolls once per Determination point spent on the test (including paid consumed `:automatic-1` credits; refused contradictions clear spend records and grant zero Driven rolls).
   - **Every Determination spend requires an aligned Drive statement** (`[:statement :ruling] = :applies`) across all policies (`:plus-two-aligned`, `:plus-one`, `:convert-die-auto-one`), Determination `:reroll`, and consumption of paid `:auto-one-credits` (`{:id :owner-id :drive}`; caller `:auto-ones` inputs are rejected).
   - **Table variant ruling:** `:convert-die-auto-one` may **not** convert a die that has already been re-rolled (`:test/die-already-rerolled`).
   - **Provisional pool-access ruling:** Separate allegiance (`:side` `:pc|:ally|:enemy`) from typed spending access (`:pool-access` `[:pool/party :momentum] | [:pool/party :threat] | [:pool/none]`); un-sided `:npc?` characters default to `:enemy`; unagreed allied NPC surplus is lost and spends are rejected with `:pool/no-pool-access`.

