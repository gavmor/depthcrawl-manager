# Actual-Play Gaps — Apostates of Dune, Episode 1

Evidence base: Happy Jacks RPG, **“DUNE01 | Apostates of Dune”**
(2h43m), downloaded from the show's public feed and transcribed
locally. Timestamps below are episode time. The transcript is kept
local and is not redistributed; this doc records observations, not
transcript text.

## The headline finding

In 2h43m of real play there was **no conflict, no zones, no
initiative, no defeat tracks, no assets in play, and not one
Momentum or Threat spend**. The GM explicitly deferred Momentum and
Threat at 1:26:42 (“we'll get into that later”) and never returned
to them. Forty-minute stretches (roughly 1:00–1:40) ran with zero
mechanics: relationship scenes, house politics, travel.

What the session *did* consist of, mechanically, was a handful of
skill tests, each one taught at its first appearance and negotiated
conversationally — which skill, which drive and why, whether a
drive statement applies, whether a focus crits. The gaps below are
ordered by how directly they would have helped *this* table.

Each gap: **evidence** (timestamped), **current app state**,
**proposed change**, **priority**.

---

## 1. Teach-as-you-go roller

**Evidence.** First roll at 0:31:30 is explicitly a teaching roll:
GM names the skill (Communicate), the player chooses the drive
(Duty), GM explains target number, Difficulty 1, and success
counting, framing it as easing into the system. Every later
mechanic gets the same treatment at first appearance — Determination
at 1:50:39, ally assistance at 2:16:00 (explained from scratch:
one die, own target number, successes add).

**Current state.** The roller (`skill-roller` in
`src/studio/projections.jank`) presents skill, drive, difficulty,
modifiers, assist, and bonus dice as a flat control cluster. It
assumes the GM already knows the sequence and the vocabulary. There
is no first-use explanation anywhere; the user guide explains, but
nobody reads a guide mid-scene.

**Proposed change.** Sequence the roller as a prompt chain —
skill → drive → statement applies? → focus? → difficulty — with a
one-line explanation attached to each step the first time it is
used in a campaign, dismissible and thereafter silent. This is
just-in-time cueing, the same principle as the creation checklist,
applied to resolution. Track “seen” flags in campaign state so the
teaching happens once per table, not once per session.

**Priority: High.** This is how the game is actually taught at the
table; the tool should carry that load instead of the GM's memory.

## 2. Statement-applicability adjudication

**Evidence.** Drive choice was never a silent list pick. At 0:41:23
the sparring contest's drive is negotiated through motivation
(“duty to my mentor, not the house”). At 1:49:32, the group
Understand roll, each player argues drive + statement applicability
— “does ‘those who have true power seldom need use it’ apply?” —
the table negotiates and the GM rules. This was the longest
negotiation in every roll that had one. At 1:50:39 a statement
ruling positive is what unlocks the Determination spend.

**Current state.** The roller takes a drive keyword; the character's
statement text for that drive is not shown in the roller slice, and
there is no applies / contradicts / neither state. Determination
spends exist in the drive panel, disconnected from the roll being
built.

**Proposed change.** Show the selected drive's statement text
inline in the roller, with a three-way toggle: **applies** (enables
Determination spend, set a die to 1), **contradicts** (offers Drive
Challenge), **neither**. The toggle records the GM's ruling; it does
not adjudicate. This puts the app's one interactive element exactly
where the table's longest conversation already happens.

**Priority: High.** Highest-frequency friction observed.

## 3. Focus crit threshold display

**Evidence.** 0:42:40–0:43:42: the table spends roughly a minute
unsure whether focus crits trigger at or under the *skill* or at or
under the *target number*, and whether a natural 1 stacks on top.
This is a real hesitation point in the first contest of the
campaign.

**Current state.** The core computes it correctly
(`src/depthcrawl/character/resolution.jank`: crit threshold is the
skill rating with focus, else 1; a die at or under threshold scores
2 successes — no stacking question arises because it is one
comparison). But the roller projection exposes `:target-number` and
`:focus?` without exposing the crit threshold, so the UI cannot
show the number the table was arguing about.

**Proposed change.** Project `:crit-threshold` (and
`:complication-min`, already projected as `:comp-min`) and render
one quiet line in the roller: “Crit ≤ Skill 7 · Complication ≥ 20”.
After a roll, mark each die with why it scored what it scored.

**Priority: High.** Cheap, and it deletes a minute of table
confusion verbatim.

## 4. Difficulty 0 / graded outcomes

**Evidence.** 1:52:24: the GM calls a Difficulty 0 roll because he
wants *degree of revelation*, not pass/fail — successes grade how
much opens up.

**Current state.** The core already supports this:
`effective-difficulty` clamps 0..5, Difficulty 0 passes, and
`:surplus` (successes − difficulty) is computed. But the UI frames
every result as passed/failed plus momentum gained, so a graded
roll reads as a trivial pass and the interesting number — how many
successes — is demoted.

**Proposed change.** When difficulty is 0, label the roll “graded”
in the roller and present the result as a success count with
surplus framing (“3 successes — how much does that reveal?”), not
pass/fail. No core change; projection + label only.

**Priority: Medium.** Core is done; this is presentation honesty.

## 5. Deferred complication bank

**Evidence.** Twice the GM banks a complication instead of resolving
it: 1:56:00 (natural 20 on a success — “need not play out
immediately”) and 2:20:03 (zero successes plus a natural 20, banked
as a vision for later). Deferred is the GM's default, not the
exception.

**Current state.** Complications are counted per roll
(`:complications`, `:complications-by-char`) and characters carry
`:active-complications`, but there is no list of *what* was banked,
for whom, or since when. A banked complication is invisible the
moment the next roll happens — exactly when the GM needs the
reminder.

**Proposed change.** A banked-complications list in campaign state:
each entry records character, originating roll, timestamp/scene,
and a free-text GM note; surfaced as a quiet strip (like the pinned
scene) with resolve/dismiss. Rolling a complication offers “bank”
as the default action, “play now” as the alternative — matching
observed GM behavior rather than the book's implied immediacy.

**Priority: Medium-High.** Matches real GM workflow; prevents
dropped threads across sessions (it persists in campaign save).

## 6. Determination vs Momentum disambiguation

**Evidence.** 2:17:22: a player asks where Determination is on the
sheet; the GM accidentally calls it “your one point of momentum per
session.” If the GM conflates them, players have no chance. The two
pools also differ in kind: Momentum is a shared group pool (cap 6),
Determination is per-character (max 3) and statement-gated.

**Current state.** The app already separates them spatially —
Momentum/Threat in the persistent utilities bar, Determination in
the drive panel — and semantically by token color
(`:signal/momentum` vs `:signal/determination`). But both are bare
numbers with similar names, and nothing states the difference at
the point of use.

**Proposed change.** Never show either pool as a bare number:
“Momentum (group) 3/6” in the utilities bar, “Determination
(personal, statement) 1/3” in the drive panel, with the qualifier
dropped only after first use (see gap 1). Keep the color separation;
add shape/label separation so color is not the only channel.

**Priority: Medium.** Cheap labeling fix for a demonstrated
confusion.

## 7. No-roll affordance / scene notes as primary surface

**Evidence.** The default is *no roll*: at 0:13:55 a player asks to
roll for Mentat recall and the GM declines — that is simply what
Mentats do. At 2:11:07 the GM again says no roll is needed; the
player asks to roll anyway and the GM converts it to a Difficulty 2
Understand. Most of the episode needed scene, NPC, and relationship
notes, not mechanics. The conflict machinery — the largest part of
this app — would have gone untouched for the entire session.

**Current state.** The app's primary surfaces are delve cards
(read-aloud + GM notes) and, on escalation, conflict. There is no
free-form scene/NPC note surface; a GM running a politics scene has
nowhere in the app to put the thing they are actually tracking.
Read-aloud + GM notes cards are the right *shape* — they just only
exist for generated delve nodes.

**Proposed change.** A scene card the GM can create by hand: title,
read-aloud, GM notes, attached NPCs — same three-zone card, no
generation required. Plus a “no roll needed” outcome in the roller
that records the ruling (who, what, why) so declined rolls are
visible as decisions rather than absences. Do not build more
conflict surface until a session actually reaches conflict.

**Priority: Medium.** Directionally important — it rebalances the
app toward where session time actually goes — but larger than
gaps 1–3.

## 8. Creation in Play is a real table pattern

**Evidence.** 0:33:27: one player missed session zero; the GM
explains their undefined talents, assets, and drives will be
defined during play. This is Story C happening unprompted at a real
table.

**Current state.** Already built: lock-once in-play slot filling,
auto-promotion to complete, creation checklist that vanishes on
completion, advancement gated until complete (Gap 1, Story C).

**Proposed change.** None. Recorded here as validation: the
feature matches observed practice, including the GM explaining it
in one sentence — which is the bar its UI copy should meet.

**Priority: —** (closed; evidence only)

---

## What this episode does *not* evidence

No conflict, zones, initiative, defeat tracks, asset play, or
Momentum/Threat economy occurred, so this episode says nothing —
good or bad — about the Conflict workspace, Run Conflict hand-off,
or pool tuning. Those remain validated only by rules text and
scenario tests until an episode (or a live GM test per
`docs/gm-usability-test.md`) exercises them. Episode 2 is being
pulled for the same treatment; expect this doc to gain a companion
or a revision once it lands.
