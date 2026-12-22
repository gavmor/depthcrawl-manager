# GM usability test — 20 minutes, silent

One GM, one build, real tasks. The facilitator stays quiet:
no clues, no explaining, no defending the design. Krug's rule:
watching one person muddle through beats any amount of armchair
polish. Fix only where they actually stall.

## Setup (before the clock)

- Fresh copy: `depthcrawl-gm.com` + `datasets/dune.edn` beside
  it, no `campaign.edn` / `party.edn` present.
- Participant: someone who has run (or would run) a tabletop
  session. No prior walkthrough of this app.
- Say only: *"Think aloud. I'm testing the app, not you. I
  can't answer questions during the tasks — do what you'd do
  at the table."*
- Record screen + audio if they consent; otherwise take
  timestamped notes. Note every hesitation over ~5 seconds,
  every wrong click, every question they ask the screen.

## Tasks (read verbatim, one at a time)

1. **Setup (target ≤ 4 min).** "Start a new campaign on Ix.
   Get a character ready to play — however you'd normally do
   it — then begin the delve."
   *Watch:* launchpad entry point, dataset/world/Seeking
   choices, Randomize vs. manual creation, Start Campaign /
   Entrance discoverability.
2. **Delve (≤ 5 min).** "You're running the session. Take the
   party deeper twice, read aloud whatever you'd read to the
   table, and tell me how close they are to what they're
   seeking. Then go back to somewhere you've already been."
   *Watch:* read-aloud vs. GM-notes confusion (the expensive
   error), Go deeper/around affordances, map current-node
   finding, Progress/Seeking legibility.
3. **Pin (≤ 4 min).** "An encounter is brewing. Set it up the
   way you'd want it at the table and pin the scene so it
   stays in front of you."
   *Watch:* Encounter Builder discovery, slot controls
   (Table # / Re-roll), Pin prominence. If no builder
   triggers naturally, note that as a finding — do not force
   dice.
4. **Run Conflict (≤ 5 min).** "It kicks off. Start the
   conflict, have the hero attack a foe, keep the initiative
   if you can, and show me how close each foe is to defeat."
   *Watch:* Run Conflict payoff (does the seeded conflict
   match the pinned scene?), turn-action finding, initiative
   lock comprehension, defeat-track reading, Momentum/Threat
   location.
5. **Wrap (≤ 2 min).** "End the scene and save the campaign
   so you could resume next week."
   *Watch:* End Scene / Save finding in header utilities.

Stop a task at 2× its target; mark it failed, move on. A
failed task is data, not a participant error.

## Debrief (5 min, after tasks)

- "Where did you hesitate? What were you looking for?"
- "What did you expect Run Conflict to do? What did it do?"
- "Anything you read aloud that you shouldn't have, or
  nearly did?"
- "What one thing would you remove?"

## Scoring sheet

| Task | Done? | Time | Hesitations | Wrong clicks | Verbatim quote |
|---|---|---|---|---|---|
| Setup | | | | | |
| Delve | | | | | |
| Pin | | | | | |
| Run Conflict | | | | | |
| Wrap | | | | | |

## After

Rank stalls by (frequency × table cost): read-aloud/GM-notes
confusion and Run Conflict payoff outrank cosmetics. Fix the
top stall, retest with a *different* GM. Do not batch-fix
from one session, and do not add explanatory prose as a fix —
change the affordance, label, or hierarchy.
