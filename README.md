# Depthcrawl Manager

Desktop tool for TTRPG GMs, built on the
[cljn-cosmo](https://github.com/gavmor/cljn-cosmo) kit. The engine
is setting-agnostic; a setting is a pluggable pure-data dataset.
First dataset: Dune (Arrakis, Ix, Kaitain, Salusa Secundus,
plus Abstract Imperium). The four planetary worlds' tables are
fully populated (768 entries); Abstract Imperium table text and
archetype/faction entries are still **placeholders**.

![Depthcrawl studio](docs/depthcrawl-gm.png)

**[User guide](docs/user-guide.md)** — install, depthcrawl loop,
macro pointcrawl, Abstract Pivot, characters, conflict,
advancement, CLI, dataset authoring, troubleshooting.
**[GM usability test](docs/gm-usability-test.md)** — lean
20-minute silent script, Setup → Delve → Pin → Run Conflict.
**[Podcast → acceptance suite](docs/podcast-to-acceptance-suite.md)**
— how actual-play episodes become `ap/*` scenarios and numbered
gaps ([acceptance](docs/actual-play-acceptance.md),
[gaps](docs/actual-play-gaps.md),
[mechanics inventory](docs/mechanics-inventory.md),
[promotion shortlist](docs/promotion-shortlist.md),
[strictness audit](docs/strictness-audit.md),
[naive-agent acceptance](docs/naive-agent-acceptance.md),
[blog draft](docs/naive-agent-blog-draft.md),
[pending-test RFC](docs/rfc-pending-test.md),
[design language](docs/design-language.md),
[UI facade RFC](docs/rfc-ui-facade.md),
[remaining-affordances RFC](docs/rfc-remaining-affordances.md),
[house-creation RFC](docs/rfc-house-creation.md)).

## Architecture

```
src/depthcrawl/schema.jank        dataset contract + validation
src/depthcrawl/core.jank          top router + campaign save/load (ADR-010)
src/depthcrawl/macro.jank         quarantined macro-travel / return delves
                                  (ADR-010; public: step, project-transit-lounge)
src/depthcrawl/engine.jank        pure (step dataset state event)
src/depthcrawl/kernel.jank    accumulating validation + LCG d20
                                  + result-bind + GraphNode protocol
                                  registry (ADR-005/007)
src/depthcrawl/character.jank     facade/router over character/{rules,creation,
                                  advancement,resolution,pools,drives}
                                  (ADR-001/002/003/006/008)
src/depthcrawl/conflict.jank      ConflictZones, movement, attack sequence (ADR-004/005/007/009, 3.3)
src/depthcrawl/gen.jank           State[RNG,A] generator combinators
src/depthcrawl/loader.jank       EDN dataset loader (read-eval off)
src/depthcrawl/scenarios.jank     single-source scenario catalog (tests + CLI checks)
datasets/dune.edn                 pure data; planetary tables populated,
                                  Abstract Imperium tables placeholder
src/cli/core.jank                 headless validate / simulate / party / checks
src/studio/core.jank              ImGui shell: atom, dice, command dispatch
src/studio/panes.jank             pane sub-slices, direct ui.* via helpers
src/studio/projections.jank       pure CQRS view-models; semantic flags
                                  only (:current?/:locked?/:dimmed?/:tone),
                                  no colors or coordinates (ADR-011)
src/ui/theme.jank                 closed semantic-token vocabulary,
                                  Parchment/Ibad Night resolve-palette,
                                  with-tokens/with-child/with-id macros
src/ui/draw.jank                  ImDrawList primitives (dashed routes,
                                  outer-only filigree, accent rule, seal)
src/studio/components.jank        thin helpers + closure control factories
src/studio/labels.jank            static UI copy lookup maps
```

Macro-travel and return delves are quarantined in
`depthcrawl.macro` (ADR-010): it depends only on `kernel`, its
public API is exactly `step` + `project-transit-lounge`, and
engine/conflict/character never require it. The
`depthcrawl.core` top router sends `:macro/*` and
`:delve/enter-world` there; the Transit Lounge projects only
inside the Setup & Party hub (never the live Delve/Conflict
chrome). Setup is two states: a pre-campaign launchpad (New
Campaign / Load Saved Campaign, live tabs hidden) and the
between-session hub (return CTA, lifecycle saves, roster,
Transit Lounge).

Dependencies point downward and acyclically (ADR-005):
`kernel` (bottom) <- `character` (PC context) and `conflict`
(scene context, calls character's public resolution API only) <-
`engine` (crawl context, may seed a conflict from a location) <-
studio/CLI shells. The engine knows the dataset contract, never a
setting name. The GUI reads title, labels, and worlds from the
active dataset.

## Use

```
./depthcrawl-cli.com validate datasets/dune.edn
./depthcrawl-cli.com simulate 42 5 arrakis   # seed, turns, world
./depthcrawl-gm.com
```

## Expedition loop (Epic 1) + Encounter Builder & Macro (Epic 2)

Actions: Entrance (depth 0), Go deeper (+1), Go around (same),
Stay (no generation, no progress), Go back to a visited node,
Getting Lost (progress-1, depth shift quot(dec disp,5),
unconnected node). Generating actions roll location/detail/event
2d20 each, resolved clamp(raw + depth x depth-mult, min, max):
locations/details/encounters depth-mult 2 keys 2..52, events
flat keys 2..40. Encounter check 1d20 triggers at <=6 on
generating actions, <=3 on Stay/Go back; encounter card only
when triggered. Entries `{:title :read-aloud :notes}` shown as
cards with roll math, read-aloud pane, muted GM notes.

Seeking: presets are dataset data (Standard (5-6), target 5);
Progress X/Y with +1 Discovery / -1 and a reached badge.

Iteration 1 locked: depth cap 6, Entrance resets depth+progress
(pending-confirm guard when progress > 0), Two Factions Engage
(two entries per world: Arrakis events 11/21, others 10/21)
auto-rolls two encounters inline.
`depthcrawl-cli.com` with no args runs the scenario checks.

## Gap 3: Macro-Travel & Return Delves (ADR-010, Stories F/G)

From the Setup & Party hub, the Guild Heighliner Transit
Lounge lists destinations with standard, discovered Hidden,
and Simple Side Routes (undiscovered hidden routes never
appear as destinations; the GM unlocks them explicitly).
Transit rolls 1d20 per route dot: any 1-4 holds arrival
behind a layover complication card (read-aloud + GM notes)
until **Complete Arrival**; 5-20 arrives cleanly. The Simple
Side Route bypass (1-6 encounter check, intervals on failure)
remains available in the lounge. **Enter <world> delve**
restores that world's stored delve (`:delves-by-world`:
nodes, edges, progress, current node) intact.

Ever-Shifting Ways is **opt-in per world and off by
default**: with it off, return maps are always preserved
intact. Only when a world is explicitly enabled (Setup hub
toggle, dataset `:macro :ever-shifting-worlds`, or saved
state) does returning roll 1d20 per non-anchored node --
1-3 retained, 4-20 wiped/dimmed (not deleted, not clickable),
rock-anchored landmarks untouched, current node falling back
to the deepest intact anchored node.

Campaign save/load (`campaign.edn`, Setup hub or launchpad)
persists the full state: macro slice, delves-by-world,
roster, and pools. Older saves default cleanly -- a bare
`party.edn` roster or a pre-macro session loads with macro
defaults and ever-shifting off.

## Epic 6: Abstract Imperium & Domain-Pivot

`abstract-imperium` is a world entry in `datasets/dune.edn`
alongside the planets (`:mode :abstract`; Abstract
Nodes/Details/Encounters 2..52 depth-mult 2, Events 2..40 flat;
entries `{:title :read-aloud :notes :domain-tag}`, placeholder
text). Pick it in the studio world switcher.
Domains Social/Political/Economic/Cultural/Scientific/
Psychological act as a lens framing each generated node without
shifting table rows. Targeted Pivot needs an active lead, keeps
Depth, no skill check. Blind Pivot rolls 1d20 for the domain
(bands Social 1-3, Political 4-7, Economic 8-11,
Cultural 12-15, Scientific 16-17, Psychological 18-20) and a Difficulty 2
Understand/Communicate/Move check: success keeps Depth, failure
Depth+1 (cap 6); same-domain rolls flag rival-faction/reroll.
Progress is lead-gated: pivot arrival grants none, uncovering a
lead grants +1 (New Lead button). Same-domain Blind
Pivots may reroll once or accept a rival sub-network
(node tagged `:subnetwork?`). Go Around remains mapped-route bypass, no pivot.

## Character creation (ADR-001)

Same binary, three chronological phases: **Setup & Party → Delve → Conflict**, with Momentum/Threat + 2d20 roller persistent across Delve/Conflict. Stratified
pure core: `kernel.jank` (accumulating field-keyed errors,
LCG `draw-d20`) under `character.jank` (lifecycle
`:draft -> :play-ready`, `:draft -> :in-play -> :complete`,
smart constructors returning `[:valid ch]` / `[:invalid errors]` /
`[:blocked errors]`).

Planned Creation: optional single faction template (derived bonus
trait, mandatory talent), archetype baselines (primary 6 /
secondary 5 / others 4), skills total 28 capped 8, 4 focuses,
3 non-duplicate parameterized talents, drives a permutation of
8 7 6 5 4 (swap to re-rank; statements on 6-8), 3 assets with at
least 1 tangible, reputation + ambition; Determination 1,
Advancement 0. Creation in Play: primary 7 / secondary 6, other
skills blank (nil), 2 focuses, 1+ talents, one drive at 8 with
statement, 1 asset (may be intangible); filled slots lock unless
GM edit mode, blank skill fills must keep total 28 reachable,
Advancement locked until auto-promotion to `:complete`.

Party roster with EDN save/load (`party.edn`, `read-string` with
`*read-eval*` false; CLI `party [file]` validates a roster);
full campaign save/load is `campaign.edn` (see Gap 3).
Skill roller: 2d20 vs skill+drive, difficulty, focus widens
critical range to the skill rating, complications by level
(see Resolution below), optional ally assistance die selected
from the roster in the studio.

Archetype/faction entries in `datasets/dune.edn` `:character`
are structural placeholders; talent names/parameter types are
those named in ADR-001.

Procedural generation: `gen.jank` State[RNG,A] combinators
(`gen-unit`, `gen-map`, `gen-flat-map`, `gen-one-of`, `gen-shuffle`)
over the LCG. **Randomize Agent** constructively generates a
Planned character -- mandatory faction talent first, then distinct
legal talents; +5 skill points in +1 steps capped at 8 (sum 28);
primary focus first; drives a shuffled 8-4 permutation with
statements on 6-8; tangible asset first -- routed through
`finalize-planned-character`. CLI checks assert 100 seeds all
produce valid play-ready characters.

## Resolution (ADR-002)

Composable 2d20 skill tests: 2-5 dice (base pair, purchased
bonus dice, ally die), complication levels 1-5 widening the
complication range, focus criticals. Surplus successes bank
into group Momentum (cap 6); Difficulty 0 banks every success.
Bonus dice are bought before the roll at escalating cost
1/2/3, paid from Momentum or added to Threat; GM pool
adjustments clamp Momentum 0-6 and floor Threat at 0. A failed
Difficulty 1-5 test can succeed at a cost: bare pass, no
Momentum generated, +1 complication on the lead. The studio
exposes pool readouts with +/-, buy-bonus-die buttons,
complication-level and ally selectors, and a
Succeed-at-a-Cost button on failure.

`RollOutcome` is a monoid (successes/complications add,
complications attributed per character); CLI `checks` verify
the monoid laws and the generator State monad laws over 100
seeds each, alongside scenario asserts.

## Drive economy (ADR-003)

Each drive carries an explicit `:status` (`:active` /
`:crossed-out`; pre-ADR-003 saves migrate on load, Determination
clamps to 0-3). A crossed-out drive is locked: skill tests and
Determination spends against it are invalid before any dice or
pools move. `spend-determination` is a total transition
(`[:valid party]` / `[:invalid error]`) requiring Determination
>= 1, an active drive, and an aligned non-empty statement, with
four effects: Automatic 1 (`:auto-ones` on the skill-test setup,
prepended as literal 1s at roll time, only the remaining dice
drawn), Re-roll (selected dice redrawn, outcome re-folded,
Momentum moved by the net surplus delta clamped 0-6),
Declaration (add/edit/remove a declared trait), and Extra
Action (sets `:extra-action-granted?` on the conflict context).
Contradictions are one closed choice: Refuse (+0, must pick a
different drive), Comply (+1 capped, +1 complication), Challenge
(+1 capped, drive crossed out; that test proceeds freely).
Recovery is New Statement at the same rating, or Changing
Priorities: an atomic r <-> r-1 rating swap preserving the
{4 5 6 7 8} permutation and the rating-6 statement boundary
(statement cleared below 6, required when raised 5 -> 6). The
studio shows drive status badges, spend/contradiction buttons,
reroll-per-die buttons, and recovery controls.

## Traits, extended tests, conflicts (ADR-004 + ADR-005)

Trait/asset modifiers are descriptors on the test setup
(`:enable`, `:reduce-diff`, `:increase-diff`);
`effective-difficulty` clamps the shifted difficulty to 0-5 and
`validate-test-feasibility` blocks impossible actions without an
enabling modifier before RNG or Momentum is consumed. Extended
Tests accumulate monotonic progress toward a requirement and
derive `:complete` at >= requirement; negative points and
post-completion updates are invalid.

Conflicts span five domains (Dueling, Skirmish, Warfare,
Espionage, Intrigue) over one zone-adjacency graph. Moving an
asset is a Difficulty 2 test: 1 zone, or 2 zones for +2 Momentum
charged only on success. Subtly makes Keep the Initiative free;
Boldly unlocks shifting an opposing asset 1 zone. Failure keeps
the asset in place, forfeits Keep the Initiative, and leaves an
enemy shift pending; `shift-asset-one-zone` validates adjacency
and clears the pending flag.

Attack sequence (section 3.3, ADR-009): opposed Contest attacks where each
defensive asset in the target zone adds +1 Difficulty and its
Quality adds to the target's defeat-track requirement (Skill +
defensive Quality). Minor NPCs are defeated immediately;
Notable/Major/PC targets take 2 + attacking Asset Quality points
(+1 for 2 Momentum). Assets can be targeted directly (Difficulty 2
unwielded, Contest wielded) and removed on success. Keep the
Initiative (2 Momentum, or 2 Threat for enemies) grants an extra
action at +1 Difficulty or passes to an ally, never twice before
the opposing side acts. Resist Defeat once per scene costs
1 + attacking Quality (Momentum or Threat) plus a Complication;
Lasting Defeat costs 2 Momentum and adds a lasting Trait.
`conflict/step` is a `defmulti` on command `:type` (var-quoted
dispatch, `:default` invalid) with dispatch maps for closed
branches; guards short-circuit before pools/RNG. Enemy/PC turns
validate the acting combatant and clear the opposing initiative
lock symmetrically.

**Supersession (ADR-005 over ADR-004/003 where they conflict):**
conflict state and movement live in `src/depthcrawl/conflict.jank`,
not `character.jank` (ADR-004's `character/move-asset` examples
read as `conflict/move-asset`); graph primitives
(`neighbors`/`adjacent?`/`valid-path?`/`move-token`, plus
`result-bind`/`require-pred`) live in `kernel.jank`, shared
by crawl nodes and conflict zones, with no local
`valid-zone-path?`. `move-asset` validates the graph path via
`move-token` before resolving the test, so an illegal path
consumes no RNG or Momentum. `character.jank` has zero knowledge
of zones or conflict domains; the extra-action flag's shape is
owned by `conflict.jank` and set by plain `assoc-in` from the
ADR-003 spend. Extended tests and trait feasibility stay in
`character.jank` per ADR-004. The engine can seed a conflict
from the current crawl location (`:conflict/seed`).

## Architecture (ADR-006)

Unified command contract: every bounded context exposes
`step(dataset, state, cmd) -> [:valid next-state] | [:invalid errors]`
(engine, character, conflict). `kernel.jank` is the Shared Kernel
(validation, LCG/State combinators, graph primitives; domain-agnostic).
Character core is segregated into `character/rules` (shared
invariants leaf), `character/creation`, `character/advancement`,
`character/resolution`, `character/pools`, `character/drives` behind
the `character.jank` facade/router. Scenario checks are single-sourced
in `depthcrawl.scenarios`, run by both tests and CLI `checks`.
Studio panes receive `[slice emit!]` only: they render their
projected slice and emit command maps; the shell (`emit!`) owns
state, dice, and dispatch. `studio/projections.jank` holds pure
CQRS view-models (header, resource bar, character sheet, skill
roller, conflict, character, depthcrawl) supplying all derived
fields and placeholder defaults, cached in the atom and
recomputed on valid transitions, with aggregate invariants
(Momentum 0..6, Threat >= 0, drive ratings a permutation of
8-4) asserted in the scenario runner. Shared card/button/badge/
error helpers live in `studio/components.jank` as higher-order
layout helpers (`pane!`, `row!`, `section!`, `kv!`, `card!`) and
closure control factories (`action-btn`, `input-fn`, `combo-fn`,
`slider-fn`, `check-fn`, `toggle-fn`) binding `emit!` once per
pane; panes in `studio/panes.jank` are split at sub-slice
boundaries -- no spec interpreter.

Styling is stratified (ADR-011, kit 0.3.9): projections emit
semantic flags only; `ui/theme.jank` owns the closed token
vocabulary (`:surface/canvas`, `:ink/interactive`,
`:state/current`, `:signal/threat`, `:map/route-side`, ...),
both palettes, and try/finally stack macros; `ui/draw.jank`
renders drawlist geometry from resolved tokens. Studio code
does no raw Push/Pop or color math (grep-verified; bridge
bindings in the rename table excepted). `ImGuiCol_Header*`
stays neutral so headings never borrow the interactive
accent; Tab/TextLink slots use Dear ImGui 1.91.5 names
(`TabSelected`/`TabDimmed`/`TabDimmedSelected`). Ibad Night
canvas/inset are explicit (warm parchment saturation defeats
HSV value inversion) and muted ink carries a contrast/V
floor. Multi-column layout uses the Tables API, never
Columns; repeated rows are `with-id`-scoped; header controls
right-align via SameLine + content-region avail. Current and
locked states are dual-cue (fill/border + `>>`/YOU ARE HERE;
seal medallion + label); filigree is outer-container only.
Skeuomorphism via the bridge: gradient panels/badges, offset
shadows, bevels, ChannelsSplit seal medallion, InvisibleButton
hitboxes. Documented gaps, not faked: GPU textures
(parchment grain, die faces), custom shaders, FreeType,
merged icon fonts -- kit v1 has no asset embedding.
Static copy lives in `studio/labels.jank` lookup maps. The scenario
catalog currently holds 15 scenarios (including the five section 3.4
advancement entries); migrating the remaining duplicated CLI/test
assertions is outstanding.

## Graph node types (ADR-007)

Depthcrawl nodes, Pointcrawl POIs, and Conflict Zones are distinct
GraphNode types -- `DepthNode` (`:id :tier :exits :hazard`, engine),
`PointPOI` (`:id :label :routes :faction`, engine, hydrated from the
dataset macro hubs/routes), `ConflictZone` (`:id :domain
:adjacent-ids`, conflict) -- constructed only through
`make-depth-node` / `make-point-poi` / `make-conflict-zone`
(`conflict/zone-graph` hydrates an adjacency spec) and traversed
uniformly via `kernel/node-id`, `kernel/neighbors`,
`kernel/adjacent?`, `kernel/valid-path?`, `kernel/move-token` over
`{id node}` maps. Generated crawl nodes are DepthNodes whose `:exits`
carry parent and map links; seeding a conflict builds ConflictZones
from them. There is no plain-map fallback: dispatch on an
unconstructed map throws, `start-conflict` rejects plain-map or
raw-adjacency zones, and dissoc'ing a declared field fails loudly
(update via `assoc`); auxiliary keys assoc/dissoc freely.

**Runtime verdict:** the pinned jank (cljn-cosmo 0.3.2) resolves
neither `defprotocol` nor `defrecord` (verified in CI on a probe
branch: `analyze/unresolved-symbol` for both), so the protocol is a
kernel registry: factories tag nodes in metadata
(`{:graph-node/type ...}`), each owning namespace registers its
type(s) at load (the `extend-protocol`/`extend-type` analogue), and
dispatch throws on untagged maps. Metadata does not print, so EDN
party save/load yields plain maps that `normalize-party` re-hydrates
into ConflictZones through the registered factory (legacy
adjacency-set zones hydrate too). Known delta from real records:
`=` ignores metadata, so a node equals a plain map with the same
entries -- `kernel/graph-node?` and dispatch are the type test. When
jank gains records/protocols, the factories and registrations are
the only seams to swap.

## Advancement and retraining (ADR-008, section 3.4)

`character/advancement.jank` owns post-creation progression behind
the unified `step` contract (`:advancement/earn`,
`:advancement/new-session`, `:advancement/spend`,
`:advancement/retrain`, routed by the character facade), with
`defmulti` dispatch on command and on `:upgrade`. Shared invariants
(dataset accessors, entry validity, the creation-complete gate) live
in the `character/rules.jank` leaf beneath both creation and
advancement. Only creation-complete characters (`:complete`, or
`:play-ready` for Planned) earn or spend AP; `:draft`/`:in-play`
are locked out. Earn triggers: Pain +1, Failure +1 (Difficulty 3+),
Peril +1 (GM spends 4+ Threat at once), Ambition minor +1 / major
+3, Impressing the Group +1 once per session (reset by
`:advancement/new-session`). Spend formulas: Skill `10 + prior
advances` (max 8, once per Skill), Focus `1 x focus count` (Skill
6+), Talent `3 x talent count` (duplicate rule respects dataset
`:allow-duplicates?`), Asset permanent 3 (not temporary), Asset
Quality `2 x new Quality` (permanent Assets only). Retraining
costs half, rounded up, plus a sacrifice (Skill point above 4,
Focus, or Talent); Assets are not retrainable. Skill retraining is
asymmetric: the raised Skill consumes its once-per-Skill slot and
escalates future costs, the sacrificed Skill keeps its slot.
Drives can never be bought with AP. Projections precompute `:ap`,
`:next-skill-cost`, `:next-focus-cost`, `:next-talent-cost`,
`:retrain-talent-cost`, and `:can-impress-group?` on the character
sheet slice; the studio advancement pane emits earn/spend commands
from that slice (retraining stays command/scenario-driven pending a
sacrifice picker). Aggregate invariants assert AP >= 0, skills
4..8, and advanced count <= prior advances after every scenario.

## Local Development & Testing

No Java or Leiningen: kit 0.6 builds and tests through host jank
(the kit's `bin/cosmo` CLI bootstraps it).

```bash
# Install pinned host tools (cmake, ninja)
mise install

# Fetch and SHA-256-verify the pinned cljn-cosmo kit + host jank (~/.cache/cljn-cosmo) and link ./.kit
mise run bootstrap

# Run all clojure.test unit suites in a single --no-debug host jank process
mise run test

# Run a single focused test namespace (test-runner takes namespace args after --)
"$JANK_BIN" --no-debug -O 0 -I "$KIT_DIR/cpp" \
  --module-path "src:test:$KIT_DIR/src" \
  run-main depthcrawl.test-runner -- depthcrawl.engine-test

# Persistent host jank REPL for ~1-2s warm TDD loops:
mise run repl
# => (require 'depthcrawl.test-runner)
# => (depthcrawl.test-runner/run-all)
```

> **Note:** `scripts/bootstrap-kit.sh` fetches the pinned kit release
> tarball with committed per-host SHA-256 pins and links `./.kit`, so
> `mise run test`/`mise run repl` work without a cljn-cosmo checkout.
> Add the verified SHA-256 to `pinned_sha256_for` when bumping
> `:kit/version` in `app.edn`.
