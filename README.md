# Depthcrawl Manager

Desktop tool for TTRPG GMs, built on the
[cljn-cosmo](https://github.com/gavmor/cljn-cosmo) kit. The engine
is setting-agnostic; a setting is a pluggable pure-data dataset.
First dataset: Dune (Arrakis, Ix, Kaitain, Salusa Secundus) —
table entries are **placeholders** pending real content.

![Depthcrawl studio](docs/depthcrawl-gm.png)

## Architecture

```
src/depthcrawl/schema.jank        dataset contract + validation
src/depthcrawl/engine.jank        pure (step dataset state event)
src/depthcrawl/validation.jank    accumulating validation + LCG d20
src/depthcrawl/character.jank     character creation + 2d20 resolution (ADR-001/002)
src/depthcrawl/gen.jank           State[RNG,A] generator combinators
src/depthcrawl/loader.jank       EDN dataset loader (read-eval off)
datasets/dune.edn                 pure data, placeholder tables
src/cli/core.jank                 headless validate / simulate / party / checks
src/studio/core.jank              ImGui shell, hydrates from dataset
```

Dependencies point inward: the engine knows the dataset contract,
never a setting name. The GUI reads title, labels, and worlds from
the active dataset.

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
(events 20, placeholder) auto-rolls two encounters inline.
`depthcrawl-cli.com` with no args runs the scenario checks.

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

Same binary, **Characters** mode beside Depthcrawl. Stratified
pure core: `validation.jank` (accumulating field-keyed errors,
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
`*read-eval*` false; CLI `party [file]` validates a roster).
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
seeds each, alongside scenario asserts. Deferred per ADR-002:
Determination, Drive Challenges, Conflicts,
Advancement.
