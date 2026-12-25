# Depthcrawl Manager — User Guide

Desktop tool for tabletop GMs: a depthcrawl / pointcrawl generator,
encounter builder, character creation and advancement, 2d20 skill
tests, and conflict resolution — in one offline binary. The engine
is setting-agnostic; settings are pluggable EDN datasets. The
bundled dataset is Dune (Arrakis, Ix, Kaitain, Salusa Secundus, plus
Abstract Imperium). Planetary tables are fully populated (768
entries); Abstract Imperium table text and archetype/faction
entries are placeholders.

![Depthcrawl studio](depthcrawl-gm.png)

## Visual modes: Parchment / Ibad Night

Header buttons toggle **Parchment** (warm desert folio, day/prep)
and **Ibad Night** (deep blue-obsidian, live table), and cycle the
**House banner** tint (None / Atreides green / Harkonnen crimson /
Corrino gold) across the header. Semantic colors hold in both
modes: Momentum spice-amber, Threat sapho crimson, Determination
Corrino gold, defensive shields Holtzman blue-violet (shimmering).
Read-aloud text always sits on a dark memocorder slate inset;
GM notes sit on a folio-margin inset. The current delve node
and active tab carry a highlighted fill plus `>>` markers
(YOU ARE HERE on the map); locked slots and a locked Keep
the Initiative carry a wax-seal medallion; wiped ever-shifting
nodes (opt-in per world, off by default) render dimmed and
unclickable. Decorative folio framing appears only on outer
containers (header, utilities bar), never inside cards. Dice show
`[1 CRIT]` / `[20 COMPLICATION]` marks; challenged Drive
statements are struck through; a lasgun in a shielded conflict
raises an atomic-hazard warning. `DEPTHCRAWL_THEME=ibad` and
`DEPTHCRAWL_HOUSE=atreides` set the opening look.

![Ibad Night conflict](depthcrawl-ibad-conflict.png)

## Install

Download from the
[latest release](https://github.com/gavmor/depthcrawl-manager/releases):

- `depthcrawl-gm.com` — the GUI (about 28 MB)
- `depthcrawl-cli.com` — headless validator/simulator (about 23 MB)
- `dune.edn` — the setting dataset
- `SHA256SUMS` — checksums

Each `.com` is a Cosmopolitan APE: the same file runs on Linux,
macOS, and Windows (x86_64 and aarch64). No installer, no runtime
dependencies.

**Keep the dataset beside the binary.** The app looks for
`datasets/dune.edn` first, then `dune.edn` beside the binary
(the release layout), relative to the working directory:

```
depthcrawl-gm.com
depthcrawl-cli.com
dune.edn
```

With no dataset at all it still launches and explains where to
put one; drop `dune.edn` in and click Rescan.

Run from that directory:

```sh
chmod +x depthcrawl-gm.com depthcrawl-cli.com   # Linux/macOS, once
./depthcrawl-gm.com
```

On Windows, rename to `depthcrawl-gm.exe` if your shell insists, or
run `depthcrawl-gm.com` from a terminal.

Environment variables:

| Variable | Effect |
|---|---|
| `DEPTHCRAWL_DATASETS` | Directory scanned for `.edn` datasets (default `datasets`) |
| `DEPTHCRAWL_VIEW=delve` / `=conflict` | Open in that phase (default: Setup & Party) |
| `KIT_WINDOW_W` / `KIT_WINDOW_H` | Initial window size in pixels |

## The screen

On launch, Setup & Party is a **launchpad**: New Campaign
(dataset, world, Seeking, initial party) beside Load Saved
Campaign (`campaign.edn`), with the live tabs hidden. Starting
or loading a campaign turns Setup into the between-session
**hub** (return button, campaign save/load, roster, Transit
Lounge) and reveals the three chronological phase tabs:
**1 Setup & Party** → **2 Delve** → **3 Conflict**. In
Delve and Conflict a persistent utilities bar sits under the
header: **Momentum (0–6)**, **Threat**, and the active PC's
**2d20 skill roller**, one glance away in both phases. The loud
primary button follows the state: **Entrance** alone before the
delve, **Go deeper / Go around** mid-delve (Entrance demoted to a
quiet reset), **Pin scene card / Run Conflict** on escalation.

The header tabs are modes only — **1 Setup & Party**, **2 Delve**, **3 Conflict** — because tabs navigate and should never act. Below them, plain action buttons: **Save**, **End Scene** (−1 Momentum, min 0), **New Session** (advancement only; pools carry), **New Adventure** (Threat reset, Determination refresh), and the theme toggle.
Pinned scene strip shows faction names, **Run Conflict** and
**Unpin**; squad/traits/notes hide behind **Details**.

Priced choices appear as descriptor rows on the surface where the moment happens, and every row label names the verb and the price including direction: **Keep Initiative (+2 Threat)** for PCs, **Seize Initiative (spend 2 Threat)** for enemies, **Manifest complication (spend 1 Threat)**, **Buy off complication (2 Momentum)**. Disabled rows stay visible with the reason. Complications rolled on a test become pending banked items under the resolved test and in the ledger drawer; manifest, hold, buy off, or pin them there, and **End Scene** expires exactly the unpinned complications. Talent effects appear only for the actor who has the talent, including **Re-roll** after resolution, which keeps the superseded result in history. Group and opposed tests stack participant rows under the lead, each with its own difficulty breakdown; assistant successes pool only when the lead scores at least one success. In Conflict, assets can attach to a carrier and follow them, zone traits add difficulty where they sit, and extra moves carry their price form. Advancement is a catalog of priced rows on the Setup sheet — requirement text with an acknowledgement checkbox where a talent demands one — with a per-character Advancement Points history behind its disclosure.

Every generated result is a card with three zones: title, a
distinct **read-aloud** pane (safe to read to players verbatim),
and muted **GM notes**. Roll math hides behind **Roll math**.

## Depthcrawl loop

Pick a world and Seeking preset on the launchpad, hit
**START CAMPAIGN**, then **Entrance**.

**Seeking / Progress.** Presets: Quick (3–4) target 3, Standard
(5–6) target 5, Deep (7–8) target 7. Progress is shown as X/Y;
**+1** / **−1** adjust it; a badge appears when the
target is reached. Staying never awards Progress automatically.

**Actions:**

| Action | Depth | Generates node? | Encounter check |
|---|---|---|---|
| Entrance | resets to 0, Progress 0 | yes | 1–6 |
| Go deeper | +1 (cap 6) | yes | 1–6 |
| Go around | unchanged | yes | 1–6 |
| Stay | unchanged | no | 1–3 |
| Go back (click a visited node) | that node's depth | no | 1–3 |
| Getting Lost | +0–3 by 1d20 (cap 6), Progress −1 | yes, unconnected | — |

Entrance asks for confirmation first if Progress > 0, so a misclick
can't wipe a delve. Getting Lost displacement: roll 1–5 → +0,
6–10 → +1, 11–15 → +2, 16–20 → +3. The new node is tagged
unconnected on the delve map.

**Delve map.** The rail shows visited nodes on a fixed Depth 0–6
grid: each row is a depth, siblings sit in visit order, and an
unconnected Getting Lost node sits in its row with a dashed
`[unconnected]` tag and no incoming edge. The current node is
marked YOU ARE HERE; clicking any node button goes back to it and
loads its cards (button label = location card title). **Expand
Map** widens the rail into depth-banded swimlanes: each node
shows a muted badge (`D<depth>-<branch>`, e.g. `D2-B`) and
domain tag above its prominent label button, with connectors
listed under it -- quiet `->` for standard progression,
`- - > Pivot: <Domain>` for a lateral domain pivot, and
`.. > Loop` / `Repeated location` for loops. Special edges
carry inline labels; progression needs no legend. Persistence is rock-anchored by default. Nodes are never
wiped between expeditions unless Ever-Shifting Ways is
explicitly opted into for that world (see Macro pointcrawl).

**Rolls.** Generating actions roll Location, Detail, and Event,
each 2d20. Locations/Details/Encounters add Depth × 2, clamped to
table keys 2–52; Events are flat 2d20, keys 2–40. The Encounter
Check is 1d20: an Encounter card appears only when the roll is at
or under the threshold (6 generating, 3 staying/returning).

**Two Factions Engage.** That event (two entries per world:
Arrakis events 11/21, others 10/21) automatically rolls two
Encounters at the current Depth modifier and shows them inline,
and populates the Encounter Builder.

Dice in the studio come from a deterministic seed input, so a
session is reproducible; the engine itself takes explicit dice.

## Encounter Builder

When Two Factions Engage fires (or you load an encounter manually),
the builder holds two encounter slots. You can swap a slot (by
index or re-roll), adjust squad size / traits / GM notes with the
builder controls, and **Pin scene card** so the combined encounter
stays visible as a strip under the header during the scene (Unpin on the strip). **Run Conflict** (on the builder, the pinned strip, or a
triggered encounter card) starts the Conflict in one click and jumps
to phase 3: the active PC on party ground with a wielded Quality 1
asset, one Notable foe per encounter slot (Skill 6, squad size and
traits carried over) in the contested zone behind a defensive asset,
across party-ground / contested / foe-ground zones. An already
active Conflict is left untouched.

## Macro pointcrawl

Inter-planetary travel lives in the **Guild Heighliner
Transit Lounge**, inside the Setup & Party hub only -- never
in the live Delve or Conflict screens. Four planet hubs plus
the lounge itself; routes are standard, Hidden (masked until
the GM marks them discovered, then selectable), or Simple
Side Routes, with layover dots.

**Transit.** Pick a destination route in the lounge: each
dot rolls 1d20, and any 1-4 holds arrival behind a layover
complication card (green read-aloud, amber GM notes) until
you click **Complete Arrival**. Clean rolls (5-20) arrive
immediately. The **Simple Side Route bypass** skips routes
entirely: a 1-6 encounter check and a
Move/Communicate/Understand prompt; failure burns +1
interval and repeats.

**Return delves.** **Enter <world> delve** in the lounge
restores that world's stored map -- nodes, edges, Progress,
and current node -- intact, and lands you in Delve. Pointmaps
are also preserved per entrance: entering from a new entrance
starts a fresh pointmap, optionally linked to existing
nodes. Pointmaps are never pruned.

**Ever-Shifting Ways (opt-in, off by default).** The lounge
has a per-world Ever-shifting toggle, off for every world
unless you turn it on (a dataset can also declare
`:macro :ever-shifting-worlds`). Off means return maps are
always preserved intact. On means returning to that world
rolls 1d20 for each non-anchored node: 1-3 keeps it, 4-20
wipes it -- the node stays on the map dimmed and marked
`[wiped]`, not clickable, its edges dimmed -- while
rock-anchored landmarks (including the Depth 0 entrance) are
never rolled. If your current node is wiped, you resume at
the deepest intact rock-anchored node. The lounge reports
the last return (retained vs wiped) after you enter.

![Setup hub with Transit Lounge](depthcrawl-gap3.png)

**Campaign save/load.** **Save Campaign** writes
`campaign.edn` beside the binary: macro state (current
world, discovered routes, pending layover, ever-shifting
opt-ins), every world's delve, the roster, and
Momentum/Threat pools. **Load Campaign** (launchpad or hub)
reads it back; load errors appear inline in the load card.
Older files still load: a bare `party.edn` roster or a
pre-macro session gets macro defaults, ever-shifting off.

## Abstract Imperium & Domain Pivot

Select **Abstract Imperium** in the world switcher for
non-geographical delves (intrigue, institutions). Same tables and
scaling (Nodes/Details/Encounters 2–52 at Depth × 2, Events flat),
but each node is framed through a **domain lens** — Social,
Political, Economic, Cultural, Scientific, Psychological — without
shifting table rows. Table text is placeholder; replace it in
`dune.edn` (see Dataset authoring).

- **Targeted Pivot**: requires an active lead (Gain lead button).
  Depth unchanged, no skill check, generates a node in the target
  domain. The lead is consumed.
- **Blind Pivot**: 1d20 picks the domain (Social 1–3, Political
  4–7, Economic 8–11, Cultural 12–15, Scientific 16–17,
  Psychological 18–20), then a Difficulty 2
  Understand/Communicate/Move check: success keeps Depth, failure
  Depth +1 (cap 6). Rolling your current domain lets you reroll
  once or accept a rival sub-network.
- **Lead-gated Progress**: arriving by pivot grants no Progress;
  uncovering a new lead grants +1 (**New Lead (+1 Progress)**).
- Go Around stays mapped-route bypass; it never pivots.

## House creation

House creation comes first in **Setup & Party**, above character creation, as it did at both recorded session zeros. **Create the house** seeds a draft record; nothing blocks play while it is unfinished. Choose a house type (Nascent, Minor, Major, Great), then domains as a broad field plus a granular specialty — one primary, and as many secondaries as the type allows (Minor one, Major two), with the contested secondary flagged because it guarantees enemies. Name the two house traits, domain and reputation, and name the house; those are the required slots on the **Remaining Requirements** checklist. Homeworld (with an optional generated system), banner, motto, ruler, consort, heir, and enemy houses are owed items: listed, deferrable, never blocking. Enemy-house attitude is an explicit d20 roll recorded beside the result (dislike, rival, loathe, kanly). Changing house type never deletes domains; the checklist flags any excess instead. **Clear house record** is confirm-gated.

House traits join every character's derived trait stack. In a declared skill test, each named trait offers two labelled rows: apply it for 1 Momentum for an extra d20, or apply it to lower Difficulty by 1; the ledger and the difficulty breakdown name the trait either way. The active character's house role, family relationship, relationship cards (one interparty, one NPC), and secret top-three loyalties (house, faction, ideal/person, GM only) live at the bottom of the house section; setting new loyalties keeps the previous ranking as history.

## Characters

Roster and creation live in **Setup & Party**; skill tests and
pools are in the persistent utilities bar (Delve + Conflict);
conflict, determination and extended tests are phase **3
Conflict**; advancement is on the Setup sheet. Save/load the roster alone as `party.edn`, or the whole
campaign as `campaign.edn` (EDN, read with `*read-eval*` off).

### Planned Creation

A complete, play-ready character before session one:

- Optional single faction template (derived bonus trait, mandatory
  talent enforced; clear before choosing another).
- Archetype sets Primary Skill 6, Secondary 5, others 4, with two
  editable Focuses and one editable Talent.
- 5 bonus Skill points, cap 8, total 28.
- 4 Focuses covering Primary/Secondary (or archetype defaults).
- 3 non-duplicate Talents (parameterized Talents may repeat with
  different parameters; e.g. Collaboration binds to a Skill 6+).
- Drives ranked uniquely 8/7/6/5/4 (swap to re-rank), statements
  required on 6–8.
- 3 Assets, at least 1 tangible. Reputation trait, Ambition linked
  to the 8 Drive.
- Finalize → play-ready, Determination 1, Advancement Points 0.

Validation errors accumulate and are shown per field; finalize
only succeeds when all pass. A **Remaining Requirements** checklist
with just-in-time cues (e.g. Choose Primary Focus, Add Drive
Statement (6–8), Add 1 Tangible Asset) sits atop the sheet until
complete, then disappears entirely.

### Creation in Play

A lean starting sheet that fills in during play: Concept, optional
faction (mandatory talents up front), Archetype with Primary 7 /
Secondary 6 and other Skills blank, 2 Focuses, 1+ Talents, one
Drive at 8 with statement, 1 Asset (may be intangible). Filled
slots lock (GM edit mode unlocks); blank Skill fills must keep
total 28 reachable. Advancement stays locked until the sheet
auto-promotes to complete when Planned rules pass; the checklist
and cues vanish and Advancement unlocks (its lock label counts the
remaining slots until then).

### Randomize Agent

Constructively generates a rules-legal Planned character
(mandatory faction talent first, distinct talents, +5 Skill points
in +1 steps capped at 8, primary Focus first, shuffled Drive
permutation, tangible Asset first). Names/concepts/statements are
placeholder text to edit.

Archetype/faction entries in the dataset are structural
placeholders (20 archetypes, 5 factions); talent names/parameter
types follow the design record.

## Skill tests, Momentum, Threat

2d20 vs Skill + Drive target number, against Difficulty 0–5.
Focus widens the critical range to the Skill rating (otherwise
crit on 1). Complication level 1–5 widens the complication range
(natural 20 at level 1, down to 16+ at level 5). An ally can add
one assistance die (select ally, ally Skill, and ally Focus from
the roller; ally successes count only
if the lead scored at least 1; ally complications are attributed
to both).

- Surplus successes bank into group **Momentum** (cap 6).
  Difficulty 0 banks every success.
- **Bonus dice** are bought before rolling at escalating cost
  1/2/3, paid from Momentum or added to **Threat**. Maximum 5 dice.
- GM pool controls adjust Momentum (0–6) and Threat (floor 0).
- **Succeed at a Cost**: a failed Difficulty 1–5 test becomes a
  bare pass — no Momentum generated, +1 complication on the lead.
- Trait/asset modifiers (enable, reduce/increase difficulty) shift
  effective Difficulty, floored at 0 and never clamped above. An impossible action without
  an enabling modifier is blocked before dice or pools move.
- **Pending test**: Declare a test to negotiate before rolling — statement ruling (Applies/Neither/Contradicts, with the contradiction gate resolved before any roll), difficulty contributions with provenance, price menu (bonus dice, GM Threat raise before dice are bought, Determination +2 automatic successes, Voice where the talent exists — including Voice transferred from an ally and an NPC Voice compulsion whose failed resist banks the compelled action — allies, then Roll. Automatic successes count as lead successes for the ally gate, and record their source, beneficiary, and Threat direction. Table pricing variants (a GM Difficulty raise at delta+1 Threat, automatic successes replacing rolled dice) are party pool policy. Cancelling refunds priced items by compensating ledger entries.
- **Pool ledger**: every Momentum, Threat, and Determination movement is recorded with reason and label; the roller shows per-pool opening/gained/spent/overflowed and recent movements. End Scene decays Momentum by 1 (floor 0); New Adventure resets Threat to 2× player count and Determination to 1.
- **Extended Tests** accumulate progress toward a requirement;
  complete at ≥ requirement.

## Determination and Drives

Determination 0–3. Spends require Determination ≥ 1, an active
Drive, and an aligned non-empty statement:

- **Automatic 1** — prepend literal 1s to the next test.
- **Re-roll** — redraw selected dice; Momentum adjusts by the net
  surplus delta.
- **Declaration** — add/edit/remove a declared trait.
- **Extra Action** — in a conflict.

When an action contradicts a Drive statement: **Refuse** (pick a
different Drive), **Comply** (+1 Determination capped, +1
complication), or **Challenge** (+1 capped, Drive crossed out,
test proceeds). A crossed-out Drive is locked for tests and
spends. Recovery: New Statement at the same rating, or Changing
Priorities (atomic rating swap with the Drive below, preserving
the 8–4 permutation and the statement boundary at 6).

## Conflict

Five domains — Dueling, Skirmish, Warfare, Espionage, Intrigue —
over one zone-adjacency graph. Assets sit in zones; combatants
have side, tier (Minor/Notable/Major/PC), Skill, and a defeat
track.

- **Move asset**: Difficulty 2 test, plus, in dueling, 1 + Quality for each wielded opposing asset in the destination zone (a defensive shield adds 1 − Quality instead), shown in the difficulty provenance; 1 zone, or 2 zones for +2 Momentum charged only on success. Illegal paths are refused
  before dice or Momentum move. **Subtly** makes Keep the
  Initiative free; **Boldly** unlocks shifting an opposing asset
  1 zone. Failure: asset stays, Keep the Initiative forfeited,
  enemy shift pending.
- **Attack** (opposed Contest): each defensive Asset in the
  target's zone adds +1 Difficulty, and its Quality adds to the
  defeat-track requirement (Skill + defensive Quality; unrated
  Quality is 0). Minor NPCs are defeated immediately on a win.
  Notable/Major/PC targets take 2 + attacking Asset Quality
  points, +1 more for 2 Momentum. Full track → pending defeat.
- **Target asset** directly: Difficulty 2 if unwielded, Contest if
  wielded; removed on success.
- **Keep the Initiative**: 2 Momentum (2 Threat for enemies; free after a Subtly move, both sides) for
  an extra action at +1 Difficulty or passing to an ally — never
  twice before the opposing side acts. Enemy/PC turn buttons clear
  the lock.
- **Resist Defeat**: once per scene, 1 + attacking Asset Quality
  paid in Momentum or Threat, plus a Complication; back to active.
- **Lasting Defeat**: victor spends 2 Momentum; defeated character
  gains a lasting Trait.

Zones render first as cards grouping their combatants (live
Defeat `progress / requirement`) and Assets; an initiative pill
reads **Locked until an enemy acts** when Keep the Initiative is
unavailable, and **Resist Defeat** appears only on the pending-
defeat combatant's zone card. The studio conflict pane seeds a demo conflict (hero/minor/notable
plus a defensive asset); there is no zone editor yet — zones come
from seeding a conflict from the current crawl location.

## Advancement

Only creation-complete characters earn/spend Advancement Points
(AP). Earn: Pain +1, Failure +1 (Difficulty 3+), Peril +1 (GM
spends 4+ Threat at once), Ambition minor +1 / major +3,
Impressing the Group +1 once per session (New session resets).

Spend: Skill `10 + prior advances` (max 8, once per Skill),
Focus `1 × focus count` (Skill 6+), Talent `3 × talent count`,
permanent Asset 3, Asset Quality `2 × new Quality`. Retraining
costs half rounded up plus a sacrifice (Skill point above 4,
Focus, or Talent; Assets not retrainable; sacrificed Skill keeps
its once-per-Skill slot, raised Skill consumes its own). Drives
can never be bought with AP (quiet note only, no buy control).
The studio pane shows exact costs and blocked reasons inline
(Max 8, Already advanced, Not enough AP); the **Retraining**
toggle halves costs (rounded up) and reveals a sacrifice picker
(Skill above 4 / Focus / Talent). Impress Group badges
**Used this session** once spent. Purchases sync to the 2d20
roller target immediately.

## CLI

```sh
./depthcrawl-cli.com validate [dataset.edn]   # default datasets/dune.edn
./depthcrawl-cli.com simulate [seed] [turns] [world]
./depthcrawl-cli.com party [party.edn]        # validate a saved roster
./depthcrawl-cli.com checks                   # scenario + law checks (default)
```

`simulate` defaults: seed 42, 3 turns, arrakis; it cycles
Entrance → Go deeper → Go around → Stay → Go deeper → Getting
Lost, printing each turn's rolls, read-aloud, and notes. Same seed
= same output. `checks` runs the full scenario catalog, generator
property test (100 seeds), and algebraic law checks; exit output
ends with the pass summary. Unknown commands print usage.

## Dataset authoring

A dataset is one EDN map. Copy `datasets/dune.edn` and edit, or
write your own and drop it in the datasets directory — the studio
switcher finds it (Rescan), and `validate` checks it:

```edn
{:setting/id    :my-setting
 :setting/title "My Setting"
 :ui/labels     {:world "World" :depth "Depth"
                 :progress "Progress" :seeking "Seeking Value"}
 :rules         {:max-depth 6 :die-sides 20}
 :table-specs   {:locations  {:label "Locations"  :min 2 :max 52 :depth-mult 2}
                 :details    {:label "Details"    :min 2 :max 52 :depth-mult 2}
                 :encounters {:label "Encounters" :min 2 :max 52 :depth-mult 2}
                 :events     {:label "Events"     :min 2 :max 40 :depth-mult 0}}
 :world-order   [:my-world]
 :worlds
 {:my-world
  {:label "My World"
   :tables
   {:locations  {2 {:title "..." :read-aloud "..." :notes "..."} ;; … through 52
                 }
    :details    {2 {:title "..." :read-aloud "..." :notes "..."}}
    :encounters {2 {:title "..." :read-aloud "..." :notes "..."}}
    :events     {2 {:title "..." :read-aloud "..." :notes "..."}}}}}} ;; … through 40
```

Rules the validator enforces: every world has all four tables with
every key in range; every entry has non-empty `:title`,
`:read-aloud`, `:notes`. Abstract worlds (`:abstract? true`) also
require `:domain-tag` per entry and declare `:domains` with
`:roll-range` bands. An entry may declare
`:follow-up {:table :encounters :count 2}` to auto-roll follow-ups
inline (that's how Two Factions Engage works — any entry can).
Seeking presets, macro hubs/routes, and `:character` data
(skills, drives, archetypes, factions, talents) are likewise data
in the same file; follow `dune.edn` as the reference. Macro
routes may declare `:kind :standard|:hidden|:side-route`;
`:macro :layover-complications` maps transit rolls 1-4 to
`{:title :read-aloud :gm-notes}` cards; `:macro
:ever-shifting-worlds` is the dataset-level Ever-Shifting
Ways opt-in (empty/absent = off everywhere).

Party files are plain EDN too (`party.edn`); validate with the
`party` CLI command before a session.

## Troubleshooting

- **Dataset not found / empty world list**: put `dune.edn` beside
  the binary (or in `datasets/`), click Rescan, or set
  `DEPTHCRAWL_DATASETS`.
- **Crash / blank stack trace**: release APEs are stripped (`-s`),
  so stack frames print empty. Run `DEPTHCRAWL_DEBUG=1
  ./depthcrawl-gm.com` (or `KIT_DEBUG=1`) and report the
  `[depthcrawl-debug]`/`[kit-debug]` milestones plus the last
  ui call line.
- **macOS won't launch / dlopen errors**: update the APE loader —
  current Cosmopolitan (5.1.0) needs a recent loader for its
  `cosmo_dlopen`. Re-download the latest release asset.
- **`LINUX_X11_QUERY_SYSTEM_DPI_FAILED` warning**: harmless; the
  app assumes 96 DPI. Set `KIT_WINDOW_W/H` if the window is the
  wrong size.
- **Window too big/small**: `KIT_WINDOW_W=1440 KIT_WINDOW_H=900
  ./depthcrawl-gm.com`.
- **Verify your download**: `sha256sum -c SHA256SUMS`.
- **Headless check**: `./depthcrawl-cli.com checks` should end
  with the pass summary; `./depthcrawl-cli.com validate` should
  print `valid` and the world list.
