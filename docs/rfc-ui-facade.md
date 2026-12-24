# RFC: Typed ImGui Facade — Making Form/Consequence Mismatch Unrepresentable

Status: proposed, with phase 1 already landed (`93214bc`, `src/studio/facade.jank`). Companion to [design-language.md](design-language.md), which states the rules; this RFC specifies the mechanism that enforces them. The design language says a tab must never act. This document says how the code makes it impossible to build one that does.

## 1. Problem

Save, End Scene, and New Session were rendered as tabs. Not because anyone decided destructive actions belong in a tab bar, but because `TabItemButton` was the widget that sat in the bar without becoming selectable, and implementation convenience quietly became design. The violation then survived screenshot review, an observation-law suite, and a round of micro-labelling that polished the wrong affordance instead of questioning it. Prose rules did not prevent it, because nothing in the code asked the question. Every control was a raw ImGui call at the call site, so form was chosen by whoever wrote the pane, consequence lived in the command handler, and no layer ever compared the two.

This is the same failure shape as the accommodated acceptance suite: a check that cannot fail. The fix is the same move we made at the domain boundary with smart constructors and at the pool boundary with `ledger-apply`: a single typed surface through which every control must be constructed, where the type carries the consequence, so a mismatch is a construction error rather than a design-review catch. ImGui's immediacy is an asset here, not an obstacle — because controls are re-declared every frame from state, descriptors can be pure data built by projections, validated before any widget is touched, and rendered by exactly one layer.

## 2. Principle

Panes declare what a control *is*; components decide how it *looks*; the facade owns the vocabulary that connects them. A descriptor is plain data with a `:kind` from a closed taxonomy and, where applicable, a declared `:consequence`. Constructors are the only way to build descriptors, and each constructor admits only the fields its kind may carry. Renderers validate descriptors before touching ImGui and throw on mismatch — loud in development, never a puzzling control at the table. Raw `ui.*` widget calls exist only inside the rendering layer, and a grep gate in CI keeps it that way.

The taxonomy is deliberately small. Every interactive element in the studio is one of: navigation, action, toggle, selection, input, stepper, disclosure, or display. If a proposed control fits none of these, that is design feedback, not a reason to add a kind casually — the same discipline as the closed ledger reason vocabulary in the pending-test RFC.

## 3. Control taxonomy: form is a promise

| Kind | Form | Promise | May carry | Must never |
|---|---|---|---|---|
| `:mode` | tab | navigation; reversible, state-preserving, safe to explore | `:id`, `:label`, `:active?` | carry `:cmd` or `:consequence`; move pools, reset state, write files |
| `:action` | button | a verb happens once, at the labelled price | `:id`, `:label`, `:consequence`, `:cmd`, optional `:price`, `:disabled-reason` | be selectable/current; hide its cost |
| `:primary` | loud button | the one recommended next action on this surface | as `:action` | coexist with another primary on the same surface |
| `:toggle` | checkbox / toggle button | reversible boolean; flipping back undoes exactly, at no cost | `:id`, `:label`, `:on?`, `:cmd` | be priced, one-way, or destructive; re-emit when already in the target state |
| `:selection` | combo / bracket list | choose among named options; emits only on actual change | `:id`, `:label`, `:options`, `:selected`, `:cmd` | fire events or destroy state on select |
| `:input` | text field / slider | edit a value; commit is explicit or continuous-by-design | `:id`, `:label`, `:value`, `:cmd`, optional `:locked?` with reason | silently lock (slider that implies free adjustment but is lock-once must say so) |
| `:stepper` | − / + pair | adjust a bounded quantity by a stated increment | `:id`, `:label`, `:value`, `:min`, `:max`, `:cmd` | exceed bounds or wrap silently |
| `:disclosure` | show/hide button | reveals or hides detail; no domain state changes | `:id`, `:label`, `:open?` | carry a domain `:cmd` |
| `:display` | text, badge, progress | read-only truth | `:label`, `:tone` | be clickable |

Consequence classes for `:action` and `:primary` are closed: `:benign` (Save, Theme), `:state-changing` (End Scene, New Session, priced spends), `:destructive` (New Adventure, Remove active, End conflict, Reset delve). Destructive is not a styling hint; it routes through the confirm decorator (section 5) and renders quiet-but-distinct, because loudness is reserved for the recommendation and a destructive action is never the recommendation.

Two corollaries are load-bearing. First, current state is not an action: `:mode`, `:toggle`, and `:selection` descriptors carry their current value, render at least two visual distinctions for "you are here", and emit nothing when the already-current item is clicked. Second, disabled is a declared state with a reason, not an absence: an `:action` whose guard fails renders muted with its `:disabled-reason` ("Statement must be ruled 'Applies' first", "Roll locked: resolve the Drive contradiction first"), because hiding a relevant-but-blocked control raises the question it should answer. Hiding is for the irrelevant, per presumed-guilty; the price menu already works this way and the facade generalises it.

## 4. Constructors and validators

`src/studio/facade.jank` is the only constructor surface. Phase 1 landed `nav-tab`, `action`, `benign`, `state-changing`, `destructive`, `validate-nav!`, and `validate-actions!`. This RFC extends the same pattern to the full taxonomy:

```clojure
(facade/nav-tab :delve "Delve" active?)                 ; no cmd exists to pass
(facade/destructive :new-adventure "New Adventure" cmd) ; confirm-gated by construction
(facade/toggle :focus "Focus applies" on? cmd)          ; reversible boolean only
(facade/selection :skill "Skill" options selected cmd)  ; emits on change only
(facade/disclosure :roll-math "Roll math" open?)        ; no domain cmd
```

Each constructor validates its own invariants at build time: unknown consequence throws `:ui/unknown-consequence`; a toggle with a `:price` throws; a selection whose `:selected` is not among `:options` throws. Renderers re-validate at the boundary (`validate-nav!` before `tab-bar!` touches ImGui), because descriptors can also arrive from projections that built them as literals during migration, and the boundary is where unrepresentability must hold regardless of provenance. Validation failure is a programming error with the offending descriptor in the exception data — the UI analogue of the ledger invariant postcondition.

What this buys, concretely: there is no constructor that yields a tab with a command, so the original violation cannot be re-expressed. There is no way to render a destructive action without the confirm decorator, because `danger-btn!` is the only renderer that accepts `:destructive` and it wraps the decorator unconditionally. There is no priced checkbox, because `toggle` has no price field and the price-menu descriptor pattern already owns priced choices as buttons. Each rule in the design language maps to a missing constructor or a validator throw, not to reviewer vigilance.

## 5. Decorators: cross-cutting behaviour in one place

Confirmation is a decorator, not a per-call-site habit. The pure state machine (`facade/confirm-click`, `facade/confirm-armed?`, five-second window, arming a different action disarms) is unit-tested without ImGui; `components/danger-btn!` holds the armed atom and renders "Confirm: …" while armed. No destructive call site can forget the confirm step because there is no other way to render one.

The same decorator shape applies to the other cross-cutting concerns the audit surfaced. Disabled-with-reason is a decorator over `:action` rendering, driven by the same guard descriptors the command validator reads, so the UI can never enable what the command would reject — the price-menu pattern from the pending-test RFC, generalised. Teach copy is a decorator keyed by `:teach-key`, shown on first encounter and never again. Loudness is a decorator with a budget: a surface declares at most one `:primary`, and the renderer throws on a second, which would have caught Go Around competing with Go Deeper and Pin Scene Card competing with Run Conflict mechanically instead of by audit.

## 6. Grep gates: closing the escape hatch

A facade that can be bypassed is a suggestion. `scripts/check-ui-facade.sh` runs as the `design-gate` CI job, and the build job needs it, so a violation cannot reach a release. Phase 1 gates raw tab widgets (`TabItemButton`, `begin-tab-item`, `with-tab-item`, `with-tab-bar`) outside `src/studio/components.jank` and `src/ui/theme.jank`, and raw `ui.*` widget calls in `src/studio/panes.jank` beyond sanctioned text/layout primitives.

This RFC extends the gate in step with migration (section 7): each phase adds its widget family to the banned list outside the rendering layer — `ui.button`/`ui.button_colored` once actions are descriptor-rendered, `ui.checkbox`/`ui.toggle` once toggles are, `ui.combo_search`/`ui.selectable` for selections, `ui.slider_double`/`ui.input_text` for inputs. The allowlist shrinks monotonically; it never grows without an RFC amendment. The gate is a backstop, not the enforcement — constructors and validators are the enforcement — exactly as the grep gate for direct `:pools` mutation backs up `ledger-apply` rather than replacing it.

## 7. Migration

Phase 1 (landed, `93214bc`): header only. Tabs are `:mode` descriptors built by projections through `nav-tab`; utilities are action descriptors rendered by `utility-cluster!`; destructive actions route through the confirm decorator; observation law 5 checks the partition; the grep gate covers tab widgets and pane-level raw widgets.

Phase 2: priced and destructive actions everywhere. Every button that spends, resets, removes, or ends becomes an action descriptor with declared consequence and price in the label; the audit's watch items are resolved here — Sacrifice and Lasting Defeat get danger styling or a written reason they do not, Load Party gains a confirm when it would replace unsaved work. Gate adds raw button widgets outside components.

Phase 3: toggles, selections, inputs, steppers, disclosures. The extra-zone checkbox becomes a `:toggle` whose descriptor documents why checking is free, or a button if that ever changes; roster and approach bracket lists become `:selection`/`:toggle` with no re-emit on current; lock-once sliders declare `:locked?` with reason. Gate adds checkbox, combo, slider, and input widgets.

Phase 4: kit extraction. The facade's pure half — taxonomy, constructors, validators, confirm state machine — is app-agnostic and moves to cljn-cosmo as `kit.ui-facade`, the way `kit.scenarios` and `kit.diag` were extracted when a second consumer appeared. Rules-as-data and bom-propagator adopt it and inherit the gate; their headers get the same audit. The rendering half stays per-app, because palettes and component vocabularies differ; what the kit owns is meaning, not pixels. Kit version bump, one-line app upgrades, as usual.

Each phase is independently shippable and leaves the tree green; no phase requires a flag day. Descriptor construction moves into projections as each surface migrates, so panes converge on rendering slices and emitting commands, with no widget knowledge at all.

## 8. Observation laws

Law 5 (landed): tabs are modes, utilities are actions, the sets never intersect; every header tab projects `:kind :mode`, every utility `:kind :action` with a consequence class, no id in both. Checked over launchpad and active-campaign projections alongside laws 1–4.

Law 6 (phase 2): every projected action declares a consequence, every destructive action is confirm-gated in projection data, and no surface projects more than one `:primary`. Law 7 (phase 3): no toggle or selection descriptor carries a price or a destructive consequence, and clicking the current item of any `:mode`, `:toggle`, or `:selection` emits no command — checked by folding the emitted command stream, not by screenshot. These laws make form-versus-consequence a testable property of data. A future control must declare what it is, and the law fails if it declares wrong, which is the point: the design question is asked at projection time, in code review, not discovered by the user at the table.

## 9. Alternatives considered

A design-review checklist alone was rejected: it is the prose rule that already failed, with extra ceremony. Screenshot-diff review was rejected for the same reason the tabs survived it — it verifies layout and labels, not affordance honesty. A retained-mode widget tree with typed nodes was rejected as over-abstraction in immediate mode, the same judgement that killed the widget-spec AST: descriptors are data the projection already wants to produce, not a second UI program. Runtime reflection over ImGui calls was rejected because immediacy means the call *is* the declaration; intercepting it adds machinery to recover information the constructor already had. The facade is the smallest mechanism that makes the mismatch unrepresentable: closed taxonomy, smart constructors, boundary validators, decorators for cross-cutting behaviour, grep gate as backstop, observation laws as tests.

## 10. Open questions

Whether `:primary` should be a kind or a loudness field on `:action` — kind makes the one-per-surface law a count, field makes escalation buttons (Run Conflict's breathing pulse) easier to express as a variant. Whether confirm should ever be modal rather than arm-and-relabel for the most destructive actions (New Adventure over a long campaign), or whether uniform arm-and-relabel is worth more than per-action gravity. Whether the kit extraction should also own the grep gate script so all four apps run identical checks. None of these block phase 2.
