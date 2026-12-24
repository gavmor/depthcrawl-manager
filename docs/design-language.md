# Design Language: Form Matches Consequence

A control's visual form is a promise about what happens when it is used. A tab promises navigation: reversible, state-preserving, safe to explore. A checkbox promises a reversible boolean. A loud primary button promises "this is the one next action." When form and consequence disagree — a destructive action wearing a tab's clothes, two primaries competing, a priced spend rendered as a toggle — the user must stop and ask a question the interface should have answered. That stop is the defect. This document is the rule set that prevents it, the audit that applied it to every control in the studio, and the observation law that keeps it true.

## The rules

**Tabs navigate; they never act.** The tab bar contains modes only (Setup & Party, Delve, Conflict). Selecting a tab changes what is shown and nothing else: no pool moves, no state resets, no file writes. Anything that acts — Save, End Scene, New Session, New Adventure, Theme — is a button in the utility cluster, visually and semantically distinct from the tab bar. This rule exists because it was violated: header utilities were rendered with `TabItemButton` because that widget sat in the bar without becoming selectable, and implementation convenience quietly became design. End Scene and New Session are state-changing; New Adventure is destructive. None of them may wear a tab's clothes.

**Buttons act; their label is the verb and the price.** A button label names the action and, where there is one, its cost or consequence in the same breath: "End Scene (-1 Momentum, min 0)", "Buy bonus die (Momentum)", "Getting Lost (-1 Progress)". The clicked label and the resulting heading or state change must match verbatim enough that the user never wonders whether the thing they pressed is the thing that happened. A button whose label is a noun ("Reset") is renamed to name its scope ("Reset delve").

**Destructive actions are distinct, quiet, and never disguised.** Irreversible or lossy actions — Remove active character, End conflict, Reset delve, Entrance (reset), New Adventure — render through `danger-btn!`: threat-colored, ordinary size, verb-first label naming the loss. Distinct so the eye catches them before the click; quiet because loudness is reserved for the recommended next action, and a destructive action is never the recommendation. Where progress would be lost, a confirm step guards it (Entrance with Progress > 0 asks first). A destructive action is never a tab, checkbox, toggle, slider, or combo selection, because all of those forms promise reversibility.

**One loud primary per surface.** Loudness is a promise: the oversized amber primary (or the breathing escalation button for Run Conflict) is the single recommended next action on its surface. Two primaries side by side make neither a recommendation. Go deeper is the delve primary; Go around is a plain button. Run Conflict is the builder's escalation; Pin Scene Card is a plain button. If everything shouts, nothing is heard.

**Current state is not an action.** A selected mode, domain, approach, or roster entry shows at least two visual distinctions (fill plus marker, overline plus weight) so "you are here" survives a glance, and clicking the already-current item emits nothing. `toggle-btn!` renders its active state without emitting; a selection that re-fires its command teaches the user that state displays are buttons and invites accidental re-triggers.

**Toggles and checkboxes are reversible booleans only.** Focus applies, ally focus, GM edit mode, statement alignment: flipping them back undoes them exactly, at no cost. Anything priced, one-way, or state-destroying does not get a checkbox. The known borderline case is "Move +1 extra zone (2 Momentum)": it is a pre-move flag, unchecked for free before the move is committed, so the checkbox form is honest — but its price stays in the label, and if it ever charges on check rather than on move, it must become a button.

**Combos and sliders edit values; they do not fire events.** A combo selects among named options (faction, archetype, skill, drive, dataset, world); a slider sets a rating. Both emit only on actual change. A combo whose selection immediately destroys or resets state would violate this rule and must be split into selection plus an explicit action button. Dataset and world selection are watched under this rule: they re-scope the session, so their labels and placement in Setup (not live play) carry the warning.

**Disabled means visibly unavailable with a reason.** An unavailable action renders as muted text with its unavailable suffix or disabled reason ("Statement must be ruled 'Applies' first", "Roll locked: resolve the Drive contradiction first"), never as a normal-looking button that silently does nothing, and never hidden when its absence would raise a question. Hiding is for the irrelevant (presumed guilty); disabling with a reason is for the relevant-but-blocked.

**Presumed guilty until proven innocent.** Every badge, border, label, number, and control earns its pixels at that moment or goes. Between-session tools stay out of live play; the launchpad shows no live-play affordances (observation law 3); price menus show only sources relevant to the current actor and test, with inapplicable items omitted rather than greyed into clutter. Borders signal buttons, inputs, and current state only — cards and panes use surface shifts and spacing, because a border around everything is a border around nothing.

**Projections declare consequence; panes render it.** Header tabs carry `:kind :mode`; utilities carry `:kind :action` and a `:consequence` of `:benign`, `:state-changing`, or `:destructive`. The pane does not decide what a control is; it renders what the projection declared. This makes form-versus-consequence a testable property of data rather than a matter of screenshot review.

## Typed facade and decorator

Rules in prose decay; the facade makes them types. `kit.ui-facade (cljn-cosmo lib/kit/ui_facade.jank, kit 0.3.22)` is the only constructor surface for navigation and header actions: `facade/nav-tab` builds a mode descriptor with no command and no consequence, and fixed-arity `facade/benign`, `facade/state-changing`, `facade/destructive`, and `facade/destructive-modal` build action descriptors with declared consequence and confirm gravity. Prominence is a field, with a structural primary slot per surface; text-input splits from bounded-numeric; disclosure carries a `:ui-key`. Tagged constructors stand in for records, which pinned jank lacks. Projections build tabs through `nav-tab`; panes build header utilities through the action constructors. There is no constructor that yields a tab with a command, so the original violation is unrepresentable rather than merely discouraged.

Checking happens only at the external boundary. Renderers call `facade/check-surface` (one data-directed `control-specs` table, one `check-descriptor`) before touching ImGui; it returns structured errors, never throws, and invalid descriptors degrade to a warning badge while valid ones draw. Observation-law tests fail hard on non-nil checks. Constructors never check and never throw.

Destructive confirmation is a decorator, not a per-call-site habit. `components/danger-btn!` wraps every destructive action — Remove active, End conflict, Entrance (reset), Reset delve, New Adventure — in the same two-step confirm: the first click arms and the label becomes "Confirm: …", a second click within five seconds emits the command, and expiry or arming a different action disarms. The state machine is pure (`facade/confirm-click`, `facade/confirm-armed?`, explicit `now-ms`) and unit-tested; confirm state lives in shell `app-state`, and `danger-btn!` is a stateless renderer. New Adventure takes modal gravity; the rest arm-and-relabel. No destructive call site can forget the confirm step, because there is no other way to render one.

The grep gate closes the escape hatch. `kit-owned scripts/check-ui-facade.sh in cljn-cosmo (allowlist .ui-facade-allow, panes .ui-facade-panes)` fails if any raw tab widget (`TabItemButton`, `begin-tab-item`, `with-tab-item`, `with-tab-bar`) appears outside `src/studio/components.jank` and `src/ui/theme.jank`, or if panes call raw `ui.*` widgets beyond the sanctioned text/layout primitives. It runs as the `design-gate` CI job, and the build job needs it, so a raw tab widget in a pane cannot reach a release. Panes render descriptors; components own widgets; the facade owns meaning.

## Observation law 5

Tabs are modes, utilities are actions, and the two sets never intersect. Every header tab projects `:kind :mode`; every header utility projects `:kind :action` with a declared consequence class; no id appears in both. The law is checked over launchpad and active-campaign projections in `observation-law-checks` alongside laws 1–4. A future control added to the header must declare what it is, and the law fails if it declares wrong — which is the point: the design question is asked at projection time, in code review, not discovered by the user at the table.

## Audit: every control, form versus consequence

The audit walked every interactive control in `src/studio/panes.jank` and `src/studio/components.jank`. Verdicts: **ok** (form matches consequence), **fixed** (violation corrected in this pass), **watch** (honest today, named so a future change re-asks the question).

| Surface | Controls | Form | Consequence | Verdict |
|---|---|---|---|---|
| Header | Setup & Party / Delve / Conflict | tabs | navigation only | ok (was violated by utilities-as-tabs; fixed in `ddae3e2`) |
| Header | Save, Theme | plain buttons | benign | ok |
| Header | End Scene, New Session | plain buttons, priced/micro-labelled | state-changing | ok |
| Header | New Adventure | danger button | destructive (Threat/Determination reset) | fixed |
| Roster | character entries | bracket buttons | selection | watch: current entry re-emits select; harmless, candidate for toggle-btn treatment |
| Roster | New planned / Randomize / New in play | plain buttons | creates character | ok |
| Roster | Remove active | danger button | destructive | fixed |
| Roster | Save party / Load party | plain buttons | file write / state replace | watch: Load replaces party state; label and Setup placement carry it, confirm if it ever loads over unsaved work |
| Creation | faction/archetype/focus/talent combos | combos | value selection | ok |
| Creation | skill sliders | sliders | rating edit, lock-once in play | watch: slider implies free adjustment; GM edit mode gate and lock cues carry the restriction |
| Creation | Remove focus/talent/asset, Add focus/talent/asset | plain buttons | draft edit, reversible pre-finalize | ok |
| Creation | Fill blank skill, Set/Swap/Recover drive | plain buttons | lock-once choices | watch: labels name the lock ("locks once set" cue) |
| Advancement | Raise/Buy/Add (AP priced), Sacrifice | plain buttons, priced labels | spends AP; sacrifice loses a trait | watch: Sacrifice is lossy and priced in the retrain flow; candidate for danger styling |
| Advancement | New session (re-arm Impress) | plain button | state-changing | ok; duplicates header utility, same verb |
| Determination | Spend buttons, contradiction choices | plain buttons, priced | spends Determination | ok |
| Pools | Momentum/Threat ±1, Buy bonus die | plain buttons, priced | pool movement via ledger | ok |
| Pending test | Declare / Roll / Cancel (refund) | plain buttons; Roll locked with reason while contradicted | negotiation, resolution, refund | ok |
| Pending test | price-menu and surplus-spend items | descriptor buttons, disabled with reason | priced spends | ok |
| Roller | skill/drive/ally combos, Difficulty/Comp ± | combos and steppers | test setup | ok; difficulty stepper caps at 5 for ordinary tests, Contest totals unclamped in provenance |
| Roller | Focus applies, Ally focus | toggles | reversible booleans | ok |
| Roller | modifier/enabler/impossible checkboxes | checkboxes | reversible test setup | ok |
| Roller | Roll skill test, Succeed at a Cost, Reroll | plain buttons | resolution and priced recovery | ok |
| Extended test | Advance +1/+3, Requirement ±, Start | plain buttons | progress and setup | ok |
| Conflict | Attack, Attack +1 pt, Target asset, Keep Initiative, Enemy acted, shifts, moves | plain buttons, priced where applicable | conflict actions | ok |
| Conflict | Resist Defeat | emphasised button | priced rescue, time-critical | ok: loudness matches urgency |
| Conflict | Lasting Defeat | plain button | permanent trait, 2 Momentum | watch: permanent consequence, candidate for danger styling |
| Conflict | Subtly/Boldly approach | bracket buttons | selection | watch: candidate for toggle-btn (current emits nothing) |
| Conflict | Move +1 extra zone (2 Momentum) | checkbox | pre-move flag, charged on move | watch: honest only while checking is free |
| Conflict | End conflict | danger button | destructive | fixed |
| Abstract | domain lens | toggle buttons | selection; current emits nothing | fixed (toggle-btn no longer re-emits) |
| Setup | dataset/world/seeking combos, Rescan | combos and button | re-scopes session | watch: see combo rule above |
| Setup | entrance selection, House banner cycle | bracket/plain buttons | selection and cosmetic cycle | ok |
| Transit | route buttons, Mark discovered, Bypass | plain buttons | travel actions | ok |
| Transit | Ever-shifting per world | checkbox | opt-in policy, reversible, off by default | ok |
| Transit | Enter delve | primary | the one next action | ok |
| Delve rail | progress +1/-1, Stay, Getting Lost | plain buttons, priced label | delve actions | ok |
| Delve rail | Go deeper | primary | recommended advance | ok |
| Delve rail | Go around | plain button | alternative advance | fixed (was a second primary) |
| Delve rail | Entrance (reset), Reset delve | danger buttons, confirm when Progress > 0 | destructive | fixed |
| Map | node buttons, Expand/Collapse Map | buttons with current/unconnected cues | navigation and disclosure | ok |
| Builder | Pin Scene Card | plain button | saves scene | fixed (was primary competing with Run Conflict) |
| Builder/pinned | Run Conflict | escalation button | the loud next action | ok |
| Pinned | Unpin, Details/Hide details | plain buttons | reversible, disclosure | ok |
| Cards | Roll math show/hide | plain button | disclosure | ok |
| Utilities bar | pool ±, skill/drive combos, Diff ±, Roll 2d20 | buttons, combos, emphasised roll | live-play quick actions | ok |

## How this escaped, and what prevents recurrence

The tabs violation escaped because no check asked the question. Observation laws covered cross-pane agreement, silence on completion, launchpad dead ends, and distinguishability — all about state truth, none about control semantics. Screenshot review verified layout and labels, not affordance honesty. And when micro-labels were added to distinguish New Session from New Adventure, the work polished the labelling of a wrong affordance instead of questioning the affordance.

Three structural preventions now exist. First, this document: the rules are written where a future control's author will meet them. Second, projections declare `:kind` and `:consequence`, so the design decision is data, visible in review. Third, observation law 5 fails the test suite if a tab is not a mode or a utility is not a declared action. The remaining watch items are named above so that when their consequences change — Load party over unsaved work, extra-zone charging on check, Sacrifice and Lasting Defeat styling — the question is re-asked deliberately rather than rediscovered at the table.
