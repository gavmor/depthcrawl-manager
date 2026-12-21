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
src/depthcrawl/loader.jank       EDN dataset loader (read-eval off)
datasets/dune.edn                 pure data, placeholder tables
src/cli/core.jank                 headless validate / simulate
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
