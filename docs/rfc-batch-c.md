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

### 2.1 Determination Policy & Convert-a-Die (Gaps 82, 83)
Extend `:pool-policy` (introduced for `:difficulty-raise-pricing` in gap 65) with a closed `:determination-form` sum type dispatched via a flat `determination-strategies` map:

```edn
:pool-policy
{:determination-form :plus-two-aligned      ;; default (aligned statement required; +2 abstraction)
 ;; or :plus-one-unaligned                  ;; table divergence (E18/Garblag): +1 auto success, unaligned
 ;; or :convert-die-auto-one                ;; table divergence (Kanly): post-roll/preload convert die to 1, clearing 20 comp
 :difficulty-raise-pricing :flat-one}
```

- **RAW vs. Divergence honesty:** Official RAW Determination pre-selects one pool d20 *before* rolling as an automatic `1` (2 successes with focus). Both `:plus-one-unaligned` and post-roll `:convert-die-auto-one` (converting a rolled `20` and wiping its complication) carry `:table-divergence? true` in strategy metadata and ledger/history provenance.
- **`:convert-die-auto-one` (Gap 83):** Total boundary check requires `0 <= die-idx < (count dice)` when converting a rolled die (or preloads a `1` when declared pre-roll). Replaces the chosen die's effective face with `1`, recomputes successes, and **removes** any complication that die would have banked (recorded in `:result :history` with `:kind :determination-convert :table-divergence? true`).
- **Non-PC defence refusal (Gap 73/82, RAW):** Determination spend guards reject non-PC / allied-faction actors (`:determination/non-pc-actor`) rather than silently debiting a PC's pool.

### 2.2 Driven Regain & Talent Effect Kinds (Gap 83)
- **Driven regain:** New `:resolved`-phase descriptor `:driven-regain` relevant when the actor has `:driven` and spent Determination on the current test. Executes `1d20 <= Discipline` (accepting explicit `:die` for deterministic scenarios); on success writes `:determination-gain` (`+1`, capped at 3) through `ledger-apply` with `{:kind :talent :id :driven}`.
- **Closed talent `:effects` additions in `datasets/dune.edn` + `character/test.jank`:**
  - `:momentum-on-success` (e.g., **Crysknife Master**): grants labelled bonus Momentum on a passed test, ledgered with talent provenance.
  - `:free-question` (e.g., **Passive Scrutiny**): resolved-phase 0-cost obtain-information descriptor with optional `:uses-per-conflict 1` budget (shared with Gap 76).
  - `:free-bonus-die` + `:enabler` (**Subtle Step**): grants **1 free bonus d20** on stealthy Move tests and subtle asset moves (RAW source of the subtle 3rd die).
  - `:enabler` (**The Slow Blade**, **Prana-Bindu**): declared-phase feasibility enabler (Prana-Bindu retains both its free `:enabler` effect and its priced `:reroll` effect; Slow Blade functional summary notes ignoring one same-zone enemy asset when buying dice on melee duel/skirmish attacks).
  - *Content discipline unchanged:* concise functional summaries only; zero verbatim rulebook prose.

### 2.3 One Asset Move Per Turn & Free Same-Zone Attach/Detach (Gap 78)
- Track `:asset-moves-this-turn` (integer, default `0`, reset on turn handoff / `end-turn` / `side-turn` / `keep-initiative` / `seize-initiative` / `next-round`) and `:asset-move-limit` (default `1`) in conflict state.
- Moving a second asset in the same turn without an explicit paid override (`:extra-move-momentum` / `:extra-move-threat` / `:override-move-limit?`) returns `[:invalid {:code :conflict/asset-move-limit}]`.
- Same-zone `:conflict/attach-asset` / `:conflict/detach-asset` (`:conflict/place-asset`) remain free actions that **do not** increment `:asset-moves-this-turn`.

### 2.4 Subtle Step 3rd Die & Atomic Mixed-Payment Raised Keep Initiative (Gap 80)
- **Subtle third die (RAW-corrected):** Base `:subtly` move reduces Keep Initiative to `0` on success; it does **not** grant a free 3rd die unconditionally. The labelled free 3rd d20 (`{:kind :talent :talent-id :subtle-step :approach :subtly :bonus-dice 1}`) is granted when the acting character holds **`:subtle-step`** (or explicitly opts into `:subtle-bonus-die-divergence? true`, labelled `:table-divergence? true`).
- **Atomic mixed-payment Keep Initiative (`:keep-mixed`, explicit table divergence):** Extend `:conflict/keep-initiative` and `:conflict-initiative` descriptors to accept composite `:payment-parts` when `:cost-modifier` raises the cost above a single pool, marked `:table-divergence? true` in descriptor & ledger provenance:

```edn
;; Example: enemy raised keep (+2 -> total 2), paid 1 spare success + 1 Threat
{:type :conflict/keep-initiative
 :side :enemy
 :payment :keep-mixed
 :payment-parts [{:source :bonus-successes :amount 1}
                 {:pool :threat :direction :spend :amount 1}]}
```

- **Atomic two-track validation:** Both legs (`bonus-successes` availability AND pool sufficiency AND `(sum amounts) == effective-keep-cost`) are validated upfront before writing either state change; then `result-bind` commits pool movement through `ledger-apply` and records both legs in provenance so a failed pool check can never partially consume bonus successes.

**Scenarios flipped in Cluster A (8):**
`ap/ss-e15-one-asset-attach-zone-traits-gap`, `ap/ss-e18-saba-subtle-retreat-third-die-gap`, `ap/ss-e18-raised-keep-mixed-payment-divergence`, `ap/ss-e18-determination-plus-one-divergence`, `ap/kanly-ep2-determination-converts-twenty-driven-gap`, `ap/kanly-ep2-crysknife-master-momentum-on-success-gap`, `ap/kanly-ep2-pranabindu-enabler-determination-seventeen-gap`, `ap/garblag-b1s4-determination-plus-one-divergence`.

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

- **Single-writer pool invariant:** Every faction pool spend, mixed-payment pool leg, Driven regain, Crysknife Master bonus, post-roll Threat die, and consequence escalation routes through `pools/ledger-apply`. Invalid commands write zero ledger entries.
- **Sum-type totality & smart boundary guards:** No half-populated states (`0 <= die-idx < (count dice)` for `:convert-die-auto-one`, `:basis` in `#{:fiat :owed-aid :random}` for `:env/redirect`, `(pos? amount)` for `:test/volunteer-escalation`, atomic dual-leg validation on `:keep-mixed`).
- **UI facade & Kit `0.4.12` gate:** Every new surface row uses `kit.ui-facade` constructors inside `studio.projections` / `studio.panes`, passes `lein cosmo check-ui-facade` (including `.ui-facade-views`), and is validated by `depthcrawl.studio-views-test` (`kit.ui-tree/collect-descriptors`).
- **Naive ledger honesty:** Closing a gap deliberately flips the matching `ap/*-gap` / `ap/*-divergence` scenario in `scenarios.jank` and updates `docs/actual-play-gaps.md` and `docs/actual-play-acceptance.md`. Naive expected-red entries whose transcripts were misread or overstated remain red by design.

---

## 6. Phasing

Each cluster lands as an independently shippable, CI-green commit:
1. **Cluster A (`gaps 78, 80, 82, 83`):** Determination policy & convert-a-die, Driven/talents (Subtle Step free 3rd die, Crysknife Master, Passive Scrutiny, Slow Blade, Prana-Bindu enabler), 1-move-per-turn + free attach/detach, atomic mixed-payment raised keep. **Pause for review after Cluster A.**
2. **Cluster B (`gaps 73, 74, 75, 79, 81`):** Multi-faction participants/`:pool-target` + commander positioning, `:visibility :hidden|:revealed` + search/harvest, asset speed (Fast & Immobile)/`:normally`/derived 8-way grid, commanded-unit `2 + Quality`/standstill, `[:attached carrier-asset-id]` cargo & shift immunity.
3. **Cluster C (`gaps 76, 77, 84, 85, 86, 87, 88`):** Trait die-grant/duration, environmental round-end rows, off-conflict contests/handoff, mixed-conflict breakdown, post-roll Threat die, distributed-success allocation, consequence-severity escalation.

---

## 7. Locked Product Rulings (2026-12-28)

1. **Determination policy (Gap 82):** `:determination-form` (`:plus-two-aligned` default | `:plus-one-unaligned` divergence | `:convert-die-auto-one` divergence) lives on campaign `:pool-policy`, dispatched via flat `determination-strategies` map; non-PC actors rejected RAW.
2. **Multi-faction pools (Gaps 73, 81):** Conflict-scoped `:factions` with unified tagged `:pool-target` (`[:party :momentum] | [:party :threat] | [:faction faction-id] | :none`), routed through `pools/ledger-apply`, plus RAW commander positioning (same-zone −1 Difficulty, remote command 1 Momentum extra move).
3. **Commanded-unit math (Gap 79):** Explicit `:unit-kind :commanded-unit` alongside `:standard`, dispatched via flat `defeat-calculators` map (`2 + Quality` progress per successful attack, exact tie = `:standstill`).
4. **Post-resolution Threat die (Gap 86):** Always-available `:resolved` descriptor `"GM Discretion: Extra Die (+1 Threat)"` on failed rolls (`:provenance :gm-discretion`, `:table-divergence? true`), re-evaluating via pure fold over updated `:dice` with complications preserved untouched.
5. **Delivery cadence:** **Pause after Cluster A** for review against acceptance criteria before starting Cluster B & Cluster C.
6. **Structural & RAW locks:** Subtle 3rd die gated on **`:subtle-step`** talent (never unconditional on base `:subtly` move); `:keep-mixed` marked explicit table divergence with atomic dual-leg validation; canonical cargo placement `[:attached carrier-asset-id]`; hidden state `:visibility :hidden | :revealed`; Immobile `:speed 0` assets supported in Cluster B.

