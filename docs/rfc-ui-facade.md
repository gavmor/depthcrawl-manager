# RFC: Typed ImGui Facade — Making Form/Consequence Mismatch Unrepresentable

Status: adopted; phase 4 landed kit 0.3.22 — facade extracted upstream to `kit.ui-facade` in cljn-cosmo, gate script kit-owned, depthcrawl/rules/bom adopt. Uploaded Dear ImGui corrections folded in: conditional End brackets, label##id binding, NoPushId tabs, AlwaysClamp sliders, disabled/hover/deactivated/popup bridge primitives, text drafts in shell state, modal at one ID-stack level. Companion to [design-language.md](design-language.md), which states the rules; this RFC specifies the mechanism that enforces them. The design language says a tab must never act. This document says how the code makes it impossible to build one that does.

## 1. Problem

Save, End Scene, and New Session were rendered as tabs. Not because anyone decided destructive actions belong in a tab bar, but because `TabItemButton` was the widget that sat in the bar without becoming selectable, and implementation convenience quietly became design. The violation then survived screenshot review, an observation-law suite, and a round of micro-labelling that polished the wrong affordance instead of questioning it. Prose rules did not prevent it, because nothing in the code asked the question. Every control was a raw ImGui call at the call site, so form was chosen by whoever wrote the pane, consequence lived in the command handler, and no layer ever compared the two.

This is the same failure shape as the accommodated acceptance suite: a check that cannot fail. The fix is the same move we made at the domain boundary with smart constructors and at the pool boundary with `ledger-apply`: a single typed surface through which every control must be constructed, where the type carries the consequence, so a mismatch is a construction error rather than a design-review catch. ImGui's immediacy is an asset here, not an obstacle — because controls are re-declared every frame from state, descriptors can be pure data built by projections, validated before any widget is touched, and rendered by exactly one layer.

## 2. Principle

Panes declare what a control *is*; components decide how it *looks*; the facade owns the vocabulary that connects them. A descriptor is plain data with a `:kind` from a closed taxonomy and, where applicable, a declared `:consequence`. Constructors are the only way to build descriptors, each with fixed arity admitting only the fields its kind may carry — no opts-map escape hatch; variants are named constructors (`destructive-modal`, `state-changing-micro`, `disabled-action`). `defrecord`/`defprotocol` do not resolve in pinned jank (CI-verified 2026-12-21), so descriptors are tagged maps from smart constructors, and the grep gate bans raw `{:kind …}` literals outside the facade. Checking happens only at the external boundary: renderers and observation laws call `check-descriptor`/`check-surface`, which return nil or structured errors and never throw — a bad descriptor degrades to a warning badge, never a crashed frame or a puzzling live control. Constructors do not check; internal construction is trusted, boundary provenance is not. Raw `ui.*` widget calls exist only inside the rendering layer, and a grep gate in CI keeps it that way.

The taxonomy is deliberately small. Every interactive element in the studio is one of: navigation, action, toggle, selection, text-input, bounded-numeric, disclosure, or display. If a proposed control fits none of these, that is design feedback, not a reason to add a kind casually — the same discipline as the closed ledger reason vocabulary in the pending-test RFC.

## 3. Control taxonomy: form is a promise

| Kind | Form | Promise | May carry | Must never |
|---|---|---|---|---|
| `:mode` | tab | navigation; reversible, state-preserving, safe to explore | `:id`, `:label`, `:active?` | carry `:cmd` or `:consequence`; move pools, reset state, write files |
| `:action` | button | a verb happens once, at the labelled price | `:id`, `:label`, `:consequence`, `:cmd`, optional `:price`, `:disabled-reason` | be selectable/current; hide its cost |
| `:toggle` | checkbox / toggle button | reversible boolean; flipping back undoes exactly, at no cost | `:id`, `:label`, `:on?`, `:cmd` | be priced, one-way, or destructive; re-emit when already in the target state |
| `:selection` | combo / bracket list | choose among named options; emits only on actual change | `:id`, `:label`, `:options`, `:selected`, `:cmd` | fire events or destroy state on select |
| `:text-input` | text field | edit text; commit/blur explicit, invalid intermediate strings possible | `:id`, `:label`, `:value`, `:cmd`, optional `:locked?` with reason | silently lock |
| `:bounded-numeric` | slider / − + stepper | adjust a bounded quantity | `:id`, `:label`, `:value`, `:min`, `:max`, `:cmd`, optional `:step`, `:continuous?`, `:locked?` with reason | exceed bounds, wrap silently, silently lock |
| `:disclosure` | show/hide button | reveals or hides detail; no domain state changes | `:id`, `:label`, `:open?`, `:ui-key` naming the shell state slot | carry a domain `:cmd`; force panes into ad-hoc atoms |
| `:display` | text, badge, progress | read-only truth | `:label`, `:tone` | be clickable |

Prominence is a field on `:action` (`:prominence :primary | :standard | :quiet`), not a kind, keeping taxonomy orthogonal; a surface carries its primary in a structural slot (`facade/surface` — one `:primary`, plus `:controls`), so two primaries are unrepresentable by construction rather than counted after the fact. Destructive actions may never be `:primary`. Consequence classes for `:action` are closed: `:benign` (Save, Theme), `:state-changing` (End Scene, New Session, priced spends), `:destructive` (New Adventure, Remove active, End conflict, Reset delve). Destructive is not a styling hint; it routes through the confirm decorator (section 5) and renders quiet-but-distinct, because loudness is reserved for the recommendation and a destructive action is never the recommendation.

Two corollaries are load-bearing. First, current state is not an action: `:mode`, `:toggle`, and `:selection` descriptors carry their current value, render at least two visual distinctions for "you are here", and emit nothing when the already-current item is clicked. Second, disabled is a declared state with a reason, not an absence: an `:action` whose guard fails renders muted with its `:disabled-reason` ("Statement must be ruled 'Applies' first", "Roll locked: resolve the Drive contradiction first"), because hiding a relevant-but-blocked control raises the question it should answer. Hiding is for the irrelevant, per presumed-guilty; the price menu already works this way and the facade generalises it.

## 4. Constructors and validators

`kit.ui-facade (cljn-cosmo lib/kit/ui_facade.jank, kit 0.3.22)` is the only constructor surface. One data-directed `control-specs` table declares every kind's contract — `:required`, `:optional`, `:forbidden` key sets plus `[error pred]` invariants — and a single `check-descriptor` validator returns nil when valid or a structured error map (`:ui/missing-keys`, `:ui/forbidden-keys`, `:ui/unknown-keys`, invariant codes). Adding a kind is adding one table entry, not a validator function. `check-surface` accepts the structural surface map (primary slot plus controls) and, for legacy bare vectors, counts primaries.

```clojure
(facade/nav-tab :delve "Delve" active?)              ; no cmd exists to pass
(facade/destructive :remove "Remove" cmd)            ; arm-relabel confirm
(facade/destructive-modal :new-adventure "New Adventure" cmd)
(facade/primary :go-deeper "Go deeper" :state-changing cmd)
(facade/surface primary-desc [control-desc ...])     ; one primary slot
(facade/disclosure :roll-math "Roll math" open? :ui/roll-math-open?)
(facade/check-descriptor desc)                       ; nil or error map
```

Fixed arity is the smart-constructor discipline: no variadic opts maps at call sites, so a field a kind must not carry has no parameter to arrive through. Constructors never throw and never check — an unknown consequence is data `check-descriptor` reports at the boundary. Renderers check before touching ImGui and degrade invalid descriptors to a warning badge while drawing the valid remainder; observation-law tests fail hard on any non-nil check. That split keeps validation referentially transparent and the frame crash-free, while the boundary — where descriptors could arrive as forged literals during migration — is exactly where unrepresentability must hold regardless of provenance. The grep gate closes the literal escape hatch the dynamic language leaves open.

What this buys, concretely: there is no constructor that yields a tab with a command, so the original violation cannot be re-expressed. There is no way to render a destructive action without confirm, because `danger-btn!` is the only destructive renderer. There is no priced checkbox, because `toggle` has no price field. Each design-language rule maps to a missing constructor, a spec-table entry, or a structural slot — not reviewer vigilance.

## 5. Decorators: cross-cutting behaviour in one place

Confirmation is a decorator, not a per-call-site habit. The pure state machine (`facade/confirm-click`, `facade/confirm-armed?`, five-second window in explicit `now-ms`, arming a different action disarms) is unit-tested without ImGui; confirm state `{:id :expires-at-ms}` lives in shell `app-state` (`:confirm-armed`), threaded through projections, and `components/danger-btn!` is a stateless renderer emitting `:ui/set`. Gravity varies by blast radius: `:arm-relabel` mid-tier, `:modal` campaign-wiping (explicit Confirm/Cancel pair; kit 0.3.22 bridge now exposes root-level popup primitives for a true modal renderer). No destructive call site can forget confirm because there is no other way to render one.

The same decorator shape applies to the other cross-cutting concerns the audit surfaced. Disabled-with-reason is a decorator over `:action` rendering, driven by the same guard descriptors the command validator reads, so the UI can never enable what the command would reject — the price-menu pattern from the pending-test RFC, generalised. Teach copy is a decorator keyed by `:teach-key`, shown on first encounter and never again. Loudness is structural: the surface primary slot admits one primary, and `check-surface` rejects a primary hiding in `:controls`, which would have caught Go Around competing with Go Deeper and Pin Scene Card competing with Run Conflict mechanically instead of by audit.

## 6. Grep gates: closing the escape hatch

A facade that can be bypassed is a suggestion. `kit-owned scripts/check-ui-facade.sh in cljn-cosmo (allowlist .ui-facade-allow, panes .ui-facade-panes)` runs as the `design-gate` CI job, and the build job needs it, so a violation cannot reach a release. Phase 1 gates raw tab widgets (`TabItemButton`, `begin-tab-item`, `with-tab-item`, `with-tab-bar`) outside `src/studio/components.jank` and `src/ui/theme.jank`, raw `ui.*` widget calls in `src/studio/panes.jank` beyond sanctioned text/layout primitives, and raw descriptor literals (`{:kind :mode …}`, `{:kind :action …}`, …) anywhere in app src.

This RFC extends the gate in step with migration (section 7): each phase adds its widget family to the banned list outside the rendering layer — `ui.button`/`ui.button_colored` once actions are descriptor-rendered, `ui.checkbox`/`ui.toggle` once toggles are, `ui.combo_search`/`ui.selectable` for selections, `ui.slider_double`/`ui.input_text` for inputs. The allowlist shrinks monotonically; it never grows without an RFC amendment. The gate is a backstop, not the enforcement — constructors and validators are the enforcement — exactly as the grep gate for direct `:pools` mutation backs up `ledger-apply` rather than replacing it.

## 7. Migration

Phase 1 (landed, `93214bc`): header only. Tabs are `:mode` descriptors built by projections through `nav-tab`; utilities are action descriptors rendered by `utility-cluster!`; destructive actions route through the confirm decorator; observation law 5 checks the partition; the grep gate covers tab widgets and pane-level raw widgets.

Phase 2: priced and destructive actions everywhere. Every button that spends, resets, removes, or ends becomes an action descriptor with declared consequence and price in the label; the audit's watch items are resolved here — Sacrifice and Lasting Defeat get danger styling or a written reason they do not, Load Party gains a confirm when it would replace unsaved work. Gate adds raw button widgets outside components.

Phase 3: toggles, selections, text inputs, bounded numerics, disclosures. The extra-zone checkbox becomes a `:toggle` whose descriptor documents why checking is free, or a button if that ever changes; roster and approach bracket lists become `:selection`/`:toggle` with no re-emit on current; lock-once sliders declare `:locked?` with reason. Gate adds checkbox, combo, slider, and input widgets.

Phase 4: kit extraction. The facade's pure half — taxonomy, constructors, validators, confirm state machine — is app-agnostic and moves to cljn-cosmo as `kit.ui-facade`, the way `kit.scenarios` and `kit.diag` were extracted when a second consumer appeared. Rules-as-data and bom-propagator adopt it and inherit the gate; their headers get the same audit. The rendering half stays per-app, because palettes and component vocabularies differ; what the kit owns is meaning, not pixels. Kit version bump, one-line app upgrades, as usual.

Each phase is independently shippable and leaves the tree green; no phase requires a flag day. Descriptor construction moves into projections as each surface migrates, so panes converge on rendering slices and emitting commands, with no widget knowledge at all.

## 8. Observation laws

Law 5 (landed): tabs are modes, utilities are actions, the sets never intersect; every header tab projects `:kind :mode`, every utility `:kind :action` with a consequence class, no id in both. Checked over launchpad and active-campaign projections alongside laws 1–4.

Law 6 (phase 2): every projected action declares a consequence, every destructive action is confirm-gated in projection data, and every surface projects through the structural primary slot with `check-surface` empty. Law 7 (phase 3): no toggle or selection descriptor carries a price or a destructive consequence, and clicking the current item of any `:mode`, `:toggle`, or `:selection` emits no command — checked by folding the emitted command stream, not by screenshot. These laws make form-versus-consequence a testable property of data. A future control must declare what it is, and the law fails if it declares wrong, which is the point: the design question is asked at projection time, in code review, not discovered by the user at the table.

## 9. Alternatives considered

A design-review checklist alone was rejected: it is the prose rule that already failed, with extra ceremony. Screenshot-diff review was rejected for the same reason the tabs survived it — it verifies layout and labels, not affordance honesty. A retained-mode widget tree with typed nodes was rejected as over-abstraction in immediate mode, the same judgement that killed the widget-spec AST: descriptors are data the projection already wants to produce, not a second UI program. Runtime reflection over ImGui calls was rejected because immediacy means the call *is* the declaration; intercepting it adds machinery to recover information the constructor already had. The facade is the smallest mechanism that makes the mismatch unrepresentable: closed taxonomy, smart constructors, boundary validators, decorators for cross-cutting behaviour, grep gate as backstop, observation laws as tests.

## 10. Resolved questions

Prominence is a field on `:action`, not a kind, with the structural primary slot making the one-per-surface law shape rather than count. Confirm gravity varies: arm-and-relabel by default, modal for campaign-wiping blast radius. The kit extraction owns the banned-widget/descriptor manifest and checker script, parameterized only by each app's allowed renderer namespace, so all four apps enforce the identical monotonic allowlist.

## 11. Second Edition audit disposition (2026-12-24)

The uploaded Second Edition (`typed_facade_rfc.md`) proposes `defprotocol` + `reify` opaque controls. That mechanism is unavailable here: pinned ClojureNative resolves neither `defprotocol` nor `defrecord` (CI-verified 2026-12-21, ADR-007), and the 2026-12-24 pin-bump trial showed upstream HEAD (8 commits ahead) still lacks them (upstream issue #638). The adopted equivalent is fixed-arity smart constructors over tagged maps, raw-literal grep ban, boundary `check-descriptor`/`check-surface` returning values rather than throwing, and structural surface slots. Where the Second Edition and its critique identified real gaps in that equivalent, they are adopted:

- **Primary-in-actions loophole:** `check-surface` rejects any `:action` in `:controls` whose prominence is not `:standard`/`:quiet`, and rejects duplicate control `:id`s on a surface (Law 6). The structural slot plus this check make two primaries unrepresentable in valid projection data.
- **Simulate-select confirmation:** `facade/simulate-select` is the pure observation-law surface. A destructive action simulates to `{:confirm-required mode :cmd cmd}`, never a bare command; disabled actions, current toggles/selections, modes, and disclosures simulate to nil; bounded numerics clamp before simulating (Law 7).
- **ImGui ID stack:** descriptor renderers (`tab-bar!`, `utility-cluster!`) push the descriptor `:id` via `theme/with-id` (try/finally `PushID`/`PopID`), so identically labelled controls cannot collide or steal clicks. Repeated-row panes already scope with `with-id`; remaining raw factories migrate in phases 2–3.
- **Slider clamp / text commit:** the kit bridge `slider_double` does not pass `ImGuiSliderFlags_AlwaysClamp`, so Ctrl+Click typing can exceed bounds; `components/slider-fn` now clamps to `[lo hi]` before emitting, and `control-specs` requires `min < max` and positive `:step`. The bridge `input_text` returns the buffer every keystroke with no Enter/deactivated signal, so blur/Enter commit cannot be honoured in-app yet; that is a kit bridge gap (needs `EnterReturnsTrue`/`IsItemDeactivatedAfterEdit` exposure), recorded here rather than simulated. Likewise `BeginDisabled`/`AllowWhenDisabled` hover tooltips are not in the bridge; disabled actions render muted with their reason inline, which answers the question without hover.
- **Confirm scope:** armed state is keyed `[surface-id action-id]`, and the shell clears `:confirm-armed` on any view/navigation change, so arming on one pane cannot confirm a same-labelled action on another.
- **Decorator stack hygiene:** all push/pop scopes go through `ui.theme` try/finally macros (`with-tokens`, `with-child`, `with-inset`, `with-id`, `with-channels`, `with-tab-bar`, `with-tab-item`); components add no raw Push/Pop. A `with-disabled` guard joins when the bridge gains `BeginDisabled`.
- **Test tier beyond laws:** Laws 5–7 verify projected data; they cannot verify `components.jank` itself (duplicate widget IDs in a live frame, rects clipped outside panes, disabled rendering). The follow-on tier is a headless ImGui test-engine smoke (`IMGUI_ENABLE_TEST_ENGINE` item hooks) asserting zero duplicate IDs and every projected control's rect inside its pane. That requires kit bridge work and is phase 4 scope, not claimed as landed.
