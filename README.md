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
src/depthcrawl/datasets/dune.jank pure data, placeholder tables 2..52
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

## Provisional, pending Gherkin

The d20 turn loop is a placeholder seam, not final rules:
table key = clamp(roll + depth, 2, 52); one key looks up
location/detail/encounter; Advance increments progress and depth;
progress bar fills over 10. Events: `:roll` (explicit value),
`:advance-progress`, `:select-world`, `:reset`.
