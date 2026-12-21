# Depthcrawl Manager

Desktop tool for TTRPG GMs, built on the
[cljn-cosmo](https://github.com/gavmor/cljn-cosmo) kit. The engine
is setting-agnostic; a setting is a pluggable pure-data dataset.
First dataset: Dune (Arrakis, Ix, Kaitain, Salusa Secundus) —
table entries are **placeholders** pending real content.

![Depthcrawl studio](docs/depthcrawl-studio.png)

## Architecture

```
src/depthcrawl/schema.jank        dataset contract + validation
src/depthcrawl/engine.jank        pure (step dataset state event)
src/depthcrawl/datasets/dune.jank pure data, placeholder tables
src/cli/core.jank                 headless validate / simulate
src/studio/core.jank              ImGui shell, hydrates from dataset
```

Dependencies point inward: the engine knows the dataset contract,
never a setting name. The GUI reads title, labels, and worlds from
the active dataset.

## Use

```
./depthcrawl.com validate
./depthcrawl.com simulate 42 5 arrakis   # seed, turns, world
./depthcrawl-studio.com
```

## Turn loop (scenario 1)

Roll all: each of locations/details/encounters/events rolls 2d20
(explicit dice pairs in the event; shells generate dice).
Resolved key = clamp(raw + depth x depth-mult, min, max):
locations/details/encounters depth-mult 2, keys 2..52;
events depth-mult 0 (flat), keys 2..40. Entries are
`{:title :read-aloud :notes}`; studio shows result cards with
roll math, a distinct read-aloud pane, and muted GM notes.

Still provisional: Advance increments progress and depth;
progress bar fills over 10.
