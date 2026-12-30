# Actual-Play Gaps — Apostates of Dune, Episode 1

Evidence base: Happy Jacks RPG, **“DUNE01 | Apostates of Dune”** (2h43m), downloaded from the show's public feed and transcribed locally. Timestamps below are episode time. The transcript is kept local and is not redistributed; this doc records observations, not transcript text.

## The headline finding

In 2h43m of real play there was **no conflict, no zones, no initiative, no defeat tracks, no assets in play, and not one Momentum or Threat spend**. The GM explicitly deferred Momentum and Threat at 1:26:42 (“we'll get into that later”) and never returned to them. Forty-minute stretches (roughly 1:00–1:40) ran with zero mechanics: relationship scenes, house politics, travel.

What the session *did* consist of, mechanically, was a handful of skill tests, each one taught at its first appearance and negotiated conversationally — which skill, which drive and why, whether a drive statement applies, whether a focus crits. The gaps below are ordered by how directly they would have helped *this* table.

Each gap: **evidence** (timestamped), **current app state**, **proposed change**, **priority**.

**Update 2026-12-26:** the trait-state cluster shipped named trait records with scope, Difficulty contribution, expiry (scene-end/pin/next-round), provenance and price, created by GM Threat spend, talent, declaration, or surplus spend; person-asset benefits, Face Dance form state, and Mind Palace / Hidden Motives / Face Dance catalog rows landed with it (gaps 55/60 closed, 68/69/71 partial as noted per gap, 72 closed structurally). Gap entries keep their original evidence as the historical record.

**Update 2026-12-25:** the remaining-affordances RFC shipped the banked-items lifecycle (gaps 5/11/24/33/63: pending complications auto-created on resolve, manifest at 1 or 2 Threat, hold, buy-off menu 2 Momentum / 1 Momentum + 1 Threat / 2 Threat, pin, End Scene expiry of exactly the unpinned, range widening), obtain-information banked questions, initiative keep/seize/extra-move price forms, talent effects, carrier placement, group/opposed participants, and the advancement ledger/catalog/history. Gap entries below keep their original evidence and current-state text as the historical record; where they say no banked list exists, that state is superseded by this note.

---

## 1. Teach-as-you-go roller

**Status (2026-12-24): largely closed.** Pending-test roller sequences declare, statement ruling, price menu, resolve, and surplus spends, with teach copy on price descriptors; remaining work is copy coverage, not the surface.

**Evidence.** First roll at 0:31:30 is explicitly a teaching roll: GM names the skill (Communicate), the player chooses the drive (Duty), GM explains target number, Difficulty 1, and success counting, framing it as easing into the system. Every later mechanic gets the same treatment at first appearance — Determination at 1:50:39, ally assistance at 2:16:00 (explained from scratch: one die, own target number, successes add).

**Current state.** The roller (`skill-roller` in `src/studio/projections.jank`) presents skill, drive, difficulty, modifiers, assist, and bonus dice as a flat control cluster. It assumes the GM already knows the sequence and the vocabulary. There is no first-use explanation anywhere; the user guide explains, but nobody reads a guide mid-scene.

**Proposed change.** Sequence the roller as a prompt chain — skill → drive → statement applies? → focus? → difficulty — with a one-line explanation attached to each step the first time it is used in a campaign, dismissible and thereafter silent. This is just-in-time cueing, the same principle as the creation checklist, applied to resolution. Track “seen” flags in campaign state so the teaching happens once per table, not once per session.

**Priority: High.** This is how the game is actually taught at the table; the tool should carry that load instead of the GM's memory.

## 2. Statement-applicability adjudication

**Status (2026-12-24): closed.** Statement ruling is pending-test state (`:applies`/`:neither`/`:contradicts`), contradicted gate blocks rolling until Refuse/Comply/Challenge.

**Evidence.** Drive choice was never a silent list pick. At 0:41:23 the sparring contest's drive is negotiated through motivation (“duty to my mentor, not the house”). At 1:49:32, the group Understand roll, each player argues drive + statement applicability — “does ‘those who have true power seldom need use it’ apply?” — the table negotiates and the GM rules. This was the longest negotiation in every roll that had one. At 1:50:39 a statement ruling positive is what unlocks the Determination spend.

**Current state.** The roller takes a drive keyword; the character's statement text for that drive is not shown in the roller slice, and there is no applies / contradicts / neither state. Determination spends exist in the drive panel, disconnected from the roll being built.

**Proposed change.** Show the selected drive's statement text inline in the roller, with a three-way toggle: **applies** (enables Determination spend, set a die to 1), **contradicts** (offers Drive Challenge), **neither**. The toggle records the GM's ruling; it does not adjudicate. This puts the app's one interactive element exactly where the table's longest conversation already happens.

**Priority: High.** Highest-frequency friction observed.

## 3. Focus crit threshold display

**Evidence.** 0:42:40–0:43:42: the table spends roughly a minute unsure whether focus crits trigger at or under the *skill* or at or under the *target number*, and whether a natural 1 stacks on top. This is a real hesitation point in the first contest of the campaign.

**Current state.** The core computes it correctly (`src/depthcrawl/character/resolution.jank`: crit threshold is the skill rating with focus, else 1; a die at or under threshold scores 2 successes — no stacking question arises because it is one comparison). But the roller projection exposes `:target-number` and `:focus?` without exposing the crit threshold, so the UI cannot show the number the table was arguing about.

**Proposed change.** Project `:crit-threshold` (and `:complication-min`, already projected as `:comp-min`) and render one quiet line in the roller: “Crit ≤ Skill 7 · Complication ≥ 20”. After a roll, mark each die with why it scored what it scored.

**Priority: High.** Cheap, and it deletes a minute of table confusion verbatim.

## 4. Difficulty 0 / graded outcomes

**Evidence.** 1:52:24: the GM calls a Difficulty 0 roll because he wants *degree of revelation*, not pass/fail — successes grade how much opens up.

**Current state.** The core already supports this: `effective-difficulty` clamps 0..5, Difficulty 0 passes, and `:surplus` (successes − difficulty) is computed. But the UI frames every result as passed/failed plus momentum gained, so a graded roll reads as a trivial pass and the interesting number — how many successes — is demoted.

**Proposed change.** When difficulty is 0, label the roll “graded” in the roller and present the result as a success count with surplus framing (“3 successes — how much does that reveal?”), not pass/fail. No core change; projection + label only.

**Priority: Medium.** Core is done; this is presentation honesty.

## 5. Deferred complication bank

**Evidence.** Twice the GM banks a complication instead of resolving it: 1:56:00 (natural 20 on a success — “need not play out immediately”) and 2:20:03 (zero successes plus a natural 20, banked as a vision for later). Deferred is the GM's default, not the exception.

**Current state.** Complications are counted per roll (`:complications`, `:complications-by-char`) and characters carry `:active-complications`, but there is no list of *what* was banked, for whom, or since when. A banked complication is invisible the moment the next roll happens — exactly when the GM needs the reminder.

**Proposed change.** A banked-complications list in campaign state: each entry records character, originating roll, timestamp/scene, and a free-text GM note; surfaced as a quiet strip (like the pinned scene) with resolve/dismiss. Rolling a complication offers “bank” as the default action, “play now” as the alternative — matching observed GM behavior rather than the book's implied immediacy.

**Priority: Medium-High.** Matches real GM workflow; prevents dropped threads across sessions (it persists in campaign save).

## 6. Determination vs Momentum disambiguation

**Status (2026-12-24): largely closed.** Pool ledger projection labels Momentum (group), Threat, and Determination (personal, statement) with per-pool audit.

**Evidence.** 2:17:22: a player asks where Determination is on the sheet; the GM accidentally calls it “your one point of momentum per session.” If the GM conflates them, players have no chance. The two pools also differ in kind: Momentum is a shared group pool (cap 6), Determination is per-character (max 3) and statement-gated.

**Current state.** The app already separates them spatially — Momentum/Threat in the persistent utilities bar, Determination in the drive panel — and semantically by token color (`:signal/momentum` vs `:signal/determination`). But both are bare numbers with similar names, and nothing states the difference at the point of use.

**Proposed change.** Never show either pool as a bare number: “Momentum (group) 3/6” in the utilities bar, “Determination (personal, statement) 1/3” in the drive panel, with the qualifier dropped only after first use (see gap 1). Keep the color separation; add shape/label separation so color is not the only channel.

**Priority: Medium.** Cheap labeling fix for a demonstrated confusion.

## 7. No-roll affordance / scene notes as primary surface

**Evidence.** The default is *no roll*: at 0:13:55 a player asks to roll for Mentat recall and the GM declines — that is simply what Mentats do. At 2:11:07 the GM again says no roll is needed; the player asks to roll anyway and the GM converts it to a Difficulty 2 Understand. Most of the episode needed scene, NPC, and relationship notes, not mechanics. The conflict machinery — the largest part of this app — would have gone untouched for the entire session.

**Current state.** The app's primary surfaces are delve cards (read-aloud + GM notes) and, on escalation, conflict. There is no free-form scene/NPC note surface; a GM running a politics scene has nowhere in the app to put the thing they are actually tracking. Read-aloud + GM notes cards are the right *shape* — they just only exist for generated delve nodes.

**Proposed change.** A scene card the GM can create by hand: title, read-aloud, GM notes, attached NPCs — same three-zone card, no generation required. Plus a “no roll needed” outcome in the roller that records the ruling (who, what, why) so declined rolls are visible as decisions rather than absences. Do not build more conflict surface until a session actually reaches conflict.

**Priority: Medium.** Directionally important — it rebalances the app toward where session time actually goes — but larger than gaps 1–3.

## 8. Creation in Play is a real table pattern

**Evidence.** 0:33:27: one player missed session zero; the GM explains their undefined talents, assets, and drives will be defined during play. This is Story C happening unprompted at a real table.

**Current state.** Already built: lock-once in-play slot filling, auto-promotion to complete, creation checklist that vanishes on completion, advancement gated until complete (Gap 1, Story C).

**Proposed change.** None. Recorded here as validation: the feature matches observed practice, including the GM explaining it in one sentence — which is the bar its UI copy should meet.

**Priority: —** (closed; evidence only)

---

## What this episode does *not* evidence

No conflict, zones, initiative, defeat tracks, asset play, or Momentum/Threat economy occurred, so this episode says nothing — good or bad — about the Conflict workspace, Run Conflict hand-off, or pool tuning. Those remain validated only by rules text and scenario tests until an episode (or a live GM test per `docs/gm-usability-test.md`) exercises them. Episode 2 is being pulled for the same treatment; expect this doc to gain a companion or a revision once it lands.

---

# Episode 2 — pools arrive, and accounting is the game

Evidence base: **“DUNE02 | Apostates of Dune”** (2h50m), same feed, transcribed locally in 15-minute chunks; timestamps are episode time. Episode 2 inverts episode 1's headline: Momentum, Threat, and Determination are now spent constantly, an extended test carries the set-piece, and a duel finally starts. What it exposes is not missing machinery so much as *bookkeeping load* — the table's friction is tracking, remembering, and re-deriving numbers the app already knows.

Revised ordering, by observed friction: **pool accounting first**, then the extended test as workhorse, the banked-items list, missing assets, crit threshold, difficulty negotiation, teach moments, and the mechanic-free stretches that still frame it all.

## 9. Pool accounting is the #1 friction

**Status (2026-12-24): closed as bookkeeping surface.** Append-only pool ledger is sole pool writer; surplus, spends, awards, refunds, overflow, and lifecycle carry reasons and before/after arithmetic.

**Evidence.** Pools enter at 0:20:02 (3 successes build 3 Momentum on a Difficulty 0 teaching roll) and never leave. The GM slips pools mid-sentence at 0:26:46 — “spend momentum to up that to three… or I mean spend a threat” — raising Difficulty 2→3 with Threat. A player asks “it costs one momentum or one determination?” at 0:37:03. Momentum spends need a menu recited aloud (0:37:54–0:39:35: extra die, create trait/asset for 2, obtain information at one question per point, refund if the GM cannot answer, 0:39:18). Determination count is unknown at 0:27:46 (“I don't know how many I have”), triggering a book lookup (0:27:50–0:28:16: one at adventure start, max three). At 1:54:16 the table notes “a decent stack of momentum” and the GM coaches spending freely because hoarded Momentum does nothing (1:54:29–1:54:47). At 2:18:18 the GM admits “I forgot to put the two additional momentum from Cassandra's” roll. Threat buys dice escalatingly in the duel (2:18:51, then two more at 2:19:04).

**Current state.** Pools exist and are persistent in the utilities bar, but gains/spends are manual adjustments; nothing prompts “+2 Momentum from that roll,” records *why* a point moved, or shows the spend menu at the moment of decision. Episode 1 gap 6 (disambiguation) is confirmed and upgraded: the pools are not merely confusable, they are *unaudited*.

**Proposed change.** Make every pool movement a ledger entry attached to its cause (roll, talent, GM spend) with one-tap confirm on gains the roller already computed; show the Momentum spend menu (extra die / create asset / obtain information / refund rule) inline post-roll; Determination count on the sheet face, never a lookup. Forgotten gains (2:18:18) should be impossible by construction: surplus successes propose the gain, the GM only declines.

**Priority: Highest.** This is the session's continuous tax.

## 10. Extended test is the workhorse — and it's improvised

**Evidence.** The set-piece chase runs 1:46:51–2:14:22 (~27 minutes): extended test to 7 successes, anyone may contribute, failure subtracts, the infiltrator's successes undo progress one-for-one, three-round limit (1:48:14–1:49:43). Initiative order is itself negotiated — leaving the infiltrator last lets them keep the initiative and act twice (1:47:34–1:47:50). The scoring rule is renegotiated mid-test: all successes count, then only *extra* successes count (1:53:04–1:54:08), and re-litigated for the opponent at 2:00:51. Tracking is physical improvisation: “I don't know how to keep track of this on hash marks… I'm using a die” (2:01:02–2:01:13). The GM self-balances aloud at 1:57:14–1:57:40, noting the book's requirement-from-skill guidance. It ends at exactly 7 (2:14:22) and hands straight into the duel.

**Current state.** Extended tests exist in core (`start-extended-test` / `advance-extended-test`, progress vs requirement) but as a quiet register, not a scene: no rounds, no opponent subtraction, no contributor list, no initiative-order choice, no mid-test rule toggle.

**Proposed change.** Promote the extended test to a first-class scene card like the pinned scene: requirement, progress, rounds remaining, whose turn, opponent clock, and the scoring rule (all vs extra successes) as an explicit, changeable setting — because this GM changed it live. Progress display replaces the hash-mark die. Keep-initiative risk (acting last) shown on the order picker.

**Priority: High.** It carried the episode's climax; conflict machinery got the last fifteen minutes.

## 11. Banked list: complications and questions persist

**Evidence.** At 1:50:18 the GM spends the complication banked in episode 1: “I banked a complication from you last round or last session. I'm going to use that complication now.” Banking also applies to information: at 0:52:01 a player banks their second obtain-information question for later in the conversation, and the GM allows it. Deferred items survive across sessions and are redeemed at dramatically chosen moments.

**Current state.** Episode 1 gap 5 stands, now with cross-session proof. No banked list exists; complications are counts.

**Proposed change.** As gap 5, generalized: one banked-items list (complications, unanswered questions, owed answers) persisted in campaign save, each with origin and a redeem action. This is now evidenced twice, in two forms, across two episodes.

**Priority: High** (upgraded from Medium-High).

## 12. Assets are missing at the table

**Evidence.** At 0:37:25 the GM reminds players assets can be pulled in; responses: “I don't think we do” / “I have assets” / “I don't have any” / “You should have three” / “I think I have one… none of mine apply here because I can't shield or stab” (0:37:31–0:37:49). Creating an asset costs a rules search (0:37:54–0:38:44). When assets finally matter in the duel, the GM must teach that a blade *enables* the conflict rather than adding a bonus, and a shield forces extra successes to reach the personal zone (2:19:09–2:20:47).

**Current state.** Assets exist on sheets and in conflict zones, but nothing surfaces “you have 3 assets, 1 tangible, none chosen” as a creation-completeness cue in play, and the roller does not prompt applicable assets (episode 1's applied-modifiers strip is manual).

**Proposed change.** Asset slots as visible creation state (chosen/blank, tangible flagged) until filled — Creation in Play again — plus an asset prompt in the roller (“applicable asset?”) and plain-language asset effect lines (“enables attack”, “+1 success to reach you”) instead of bare names.

**Priority: High.** A whole character-sheet section was absent from play until the duel forced it.

## 13. Crit threshold: taught wrong, repeatedly

**Evidence.** The GM teaches focus crit as “anything you roll at or below your target number” at 0:27:32, 1:24:31, and 1:51:56; a player repeats it at 1:56:52 (“if it's both of them just being under the target number, then that's four”) and is not corrected. Episode 1's minute of confusion (gap 3) has resolved into a confidently wrong rule at this table.

**Current state.** Core computes crit ≤ skill with focus; the roller still does not display the threshold.

**Proposed change.** Gap 3, unchanged and now urgent: project and render “Crit ≤ Skill N” in the roller and mark dice post-roll. The app is the only participant who knows the rule; it should say so quietly on every roll.

**Priority: High** (cheap; correctness, not convenience).

## 14. Difficulty is negotiated, not declared

**Status (2026-12-24): closed.** Difficulty is base plus ordered provenance contributions; Threat raise is priced and ledgered before bonus dice, floor 0 and no upper clamp.

**Evidence.** Difficulty is argued into existence: Threat raises it (0:26:40, 0:36:14–0:36:25, 1:52:37), a talent lowers it to 0 (2:02:05–2:02:12), a player asks “what is the difficulty?” (2:12:57) and the GM reasons aloud from the operative's elite status to Difficulty 2 (2:13:16–2:13:29). Drive choice is likewise negotiated (Duty vs Power, 0:35:41–0:36:11) and statement applicability ruled conversationally (0:36:32–0:37:01; neutral ruling at 1:56:31–1:56:43).

**Current state.** Difficulty is a number input; its provenance (base, Threat raise, talent reduction) is not recorded, and statement ruling has no toggle (gap 2).

**Proposed change.** Difficulty as a small ledger too: base ± modifiers with reasons, Threat spend attached. Statement toggle per gap 2, including the observed third state, *neutral* — neither applies nor contradicts.

**Priority: Medium-High.** Same ledger pattern as pools; build once, use twice.

## 15. Teach moments are the UI copy

**Evidence.** Determination gets a full teach (0:27:50–0:30:11: set a die to 1, re-roll, declaration, extra action, how it is earned). Momentum spends are recited as a menu (0:38:32–0:39:18). The extended test is taught before it runs (1:46:51–1:49:43). Talents are read aloud from the sheet (0:50:16–0:50:35 hyper awareness; 2:17:35–2:18:12 duel talents). Conflict asset rules are taught at first contact (2:19:09–2:20:47).

**Current state.** Gap 1 (teach-as-you-go) confirmed at scale: every mechanic's first appearance carries a spoken tutorial the app could have carried.

**Proposed change.** Gap 1, with the episode's actual scripts as the copy source: one line per mechanic at first use, then silent. Talent text must be one tap from the roller — players read it aloud because the table needs the exact wording.

**Priority: High**, merged with gap 1.

## 16. Mechanic-free stretches still frame everything

**Evidence.** Rolls cluster: opening tests 0:19–0:46, an information spend at 0:50, one test at 1:23, then the extended test and duel 1:46–2:36. Between them, roughly 0:52–1:23 and 1:25–1:46 are pure politics, family, and exposition; the GM explicitly declines a roll at 1:40:35. Even in the “mechanical” episode, most minutes need scene notes, not machinery (gap 7).

**Current state / proposed change.** Gap 7 stands: hand-made scene cards and a no-roll ruling record remain the surface for the majority of session time. Episode 2 adds that when mechanics *do* arrive, they arrive as a sustained set-piece (extended test → duel), so entering that mode should be one gesture with pools, banked items, and assets already in view.

**Priority: Medium**, unchanged.

---

## What episode 2 does not evidence

Delve generation, macro travel, advancement, and defeat-track conflict (the duel is a single contested roll plus asset-zone teaching, resolved narratively) remain unexercised. The extended test, not conflict, is this system's observed set-piece engine.

---

---
# Episode 3 (DUNE03, 2h48m)

Mechanics sparser than ep2: first roll 0:30:42, roughly eight test events, no conflict/zones/initiative/defeat/extended test/ complications — third episode with conflict machinery unexercised. Long stretches are politics and exposition. Acceptance scenarios: `ap/ep3-*` in `src/depthcrawl/scenarios.jank`; table in `docs/actual-play-acceptance.md`.

## 17. Pool ledger and session lifecycle

**Status (2026-12-24): closed.** Ledger plus End Scene Momentum decay and New Adventure Threat/Determination reset, distinct from New Session.

**Evidence.** Momentum retro-reconstructed aloud from three earlier rolls, 3+1+1, to a total of 5 (0:49:28); whether it expires at session end asked on the spot (0:49:51). Determination refill negotiated the same way: two carried in, one per session, spends confused (1:10:38–1:11:12).

**Current state.** Pools are bare numbers (gap 9); no ledger, no session-boundary expiry/carryover rule in state, no refill.

**Proposed change.** Gap 9 ledger plus explicit lifecycle: session start/end transitions for Momentum, Threat, and Determination, with the audit the table performed by hand available as a view.

**Priority: High** (gap 9 upgraded).

## 18. Statement adjudication and its price

**Status (2026-12-24): closed.** See gap 2; Determination price is on the descriptor and statement ruling is in the pending test.

**Evidence.** Drive choice argued in character terms before nearly every roll (Duty as *not* going beyond the job, 0:32:28; Truth torn against Duty, 1:29:10). Statement activation priced as "burn one of those momentum" (1:09:22), then reroll cost — Momentum or Determination — negotiated (1:10:26).

**Current state.** `:aligned?` asserted by caller; no statement toggle or cost label in the roller (gap 2).

**Proposed change.** Gap 2 statement toggle with statement text and Determination cost on the control itself.

**Priority: High** (gap 2 upgraded).

## 19. Crit threshold: self-corrected, boundary still bites

**Evidence.** Table corrects itself: focus crit is under the skill number, not under target (0:31:41), and recounts a roll from 6 successes to 4 under the corrected rule (0:33:51). Boundary language stays "under", and natural-1 stacking is queried again at 1:21:13 (5 corrected to 4).

**Current state.** Core computes crit ≤ Skill; projection does not expose it (gap 3).

**Proposed change.** Display "Crit ≤ Skill N; natural 1 always 2, never 4" in the roller (gap 3).

**Priority: High** (gap 3 reconfirmed).

## 20. Surplus successes converted to a granted trait

**Evidence.** Difficulty 0 research roll (1:28:37) with surplus converted by the GM into a granted trait, "General science literate", easing later scientist interactions (1:30:26). Earlier, 4 successes converted into answered questions (0:34:17).

**Current state.** Surplus banks as Momentum only (capped 6, so surplus at cap is lost); trait declaration exists but costs Determination; no question bank (gap 11).

**Proposed change.** Surplus spend menu at roll time: bank Momentum, grant temporary trait, or bank questions — recorded in the banked-items list.

**Priority: Medium-High.** New flow, observed twice in one episode in two currencies.

## 21. Assets and talents as enablers, improvised

**Evidence.** Asset allowed to add a d20, GM unsure that is how it works (0:33:00). Hyperawareness questioned, then ruled to enable participation in secret-language communication rather than modify the roll (1:20:41).

**Current state.** Assets are sheet entries; no applicability prompt in the roller, no enabler state (gap 12).

**Proposed change.** Asset/talent applicability prompt in the roller: enables / extra die / reduces Difficulty, recorded with the roll.

**Priority: Medium-High.**

## 22. Parallel rolls, different skills per character

**Evidence.** Discipline and Understand rolled in parallel for one scene (0:33:19); children scene split Discipline+Power (double 18) against Communicate+Power (3 successes) after per-character skill negotiation (2:06:11).

**Current state.** Sequential single tests with manual selects; no parallel/group test command, no shared outcome.

**Proposed change.** Group/parallel test card: roster, per-character skill/drive/Difficulty, pooled Momentum accounting, per-character outcome.

**Priority: Medium-High.**

## 23. Difficulty 0 and mechanic-free stretches, again

**Evidence.** Zero-Difficulty research roll as Momentum primer and trait source (1:28:37); GM wishes he had spent Threat to make a casual test harder (1:21:32). Most of the episode — roughly 0:00–0:30, 0:52–1:09, 1:37–2:06, 2:08–end — is mechanic-free politics and exposition.

**Current state.** Difficulty 0 supported, framed as trivial pass (gap 4); scene notes surface absent (gap 7).

**Proposed change.** Gaps 4 and 7 stand; Difficulty 0 framed as graded/surplus-generating, notes primary.

**Priority: Medium**, unchanged.

## What episode 3 does not evidence

Conflict, zones, initiative, defeat tracks, extended tests, complications, delve generation, macro travel, and advancement remain unexercised. Pool accounting and statement adjudication are now the two best-evidenced frictions in the corpus.

# Episode 4 (DUNE04, 2h16m)

Mechanics cluster early (0:13–0:47), one Communicate set-piece (1:30–1:37), contested + self-roll (1:49–1:54); roughly 0:52–1:30 and 1:55–end are mechanic-free. No conflict, zones, extended test, delve, or advancement. Acceptance scenarios: `ap/ep4-*` in `src/depthcrawl/scenarios.jank`; table in `docs/actual-play-acceptance.md`.

## 24. Complications must be bought with Threat to manifest

**Evidence.** Self-roll Discipline+Duty, natural 20 (1:53:14– 1:53:28); GM spends his *last* Threat to "buy that complication" (1:53:36) and admits forgetting the rule last time a 20 was rolled: Threat must be spent to engage/manifest a complication (1:53:43–1:53:53). Earlier banked complications (ep1/ep2) are the same object from the other side.

**Current state.** Complications are counted automatically in `:last-skill-test`; no pending/banked/activated state, no Threat activation command (scenario asserts `(:banked-items p)` nil).

**Proposed change.** Banked-items list (gap 11) with complication entries in *pending* state; GM activates by spending Threat, or lets it lapse. Prompt at roll time so the rule is never forgotten again.

**Priority: High.** Third episode evidencing the bank; now with the activation price attached.

## 25. Talent rerolls (Bolster) have no command

**Evidence.** Failed Communicate test at the press conference (1:30:38–1:32:46): ally spends 2 Momentum on Bolster, failed pool rerolls, may substitute bolsterer's Discipline 6 for the skill (declined, Communicate 8 kept), reroll scores 2 vs Diff 2.

**Current state.** Manual pool adjust + fresh skill test; the failed roll is overwritten, no reroll/talent provenance.

**Proposed change.** Talent-aware reroll command: spend, optional skill substitution, both rolls retained in the ledger.

**Priority: Medium-High.** First talent with a mechanical trigger in anger; talents otherwise read aloud (gap 15).

## 26. Group tests with per-character Difficulty

**Evidence.** Everyone rolls Move to slip through the hotel (0:38:22): Diff 2 for all except Pyrrha, Diff 3 via Threat spend; cross-skill focus applicability negotiated (danger sense on a Move roll, 0:40:43); drive changed after rolling, target 11 vs 9, GM keeps the rolled-against number (0:41:58–0:42:13); Pyrrha separated, surplus Momentum pooled (0:43:26).

**Current state.** Sequential single tests with manual character selects; no group roster, per-character Difficulty, or shared outcome.

**Proposed change.** Group-test card: roster, per-character Difficulty/focus, one pooled Momentum accounting, separation/ failure consequences recorded per character.

**Priority: Medium-High.** Group rolls recur (ep1 1:49, ep4 0:38); the negotiation is the friction, not the dice.

## 27. Contested tests outside conflict

**Evidence.** Understand vs NPC (1:49:03): GM spends Threat for NPC extra die, player spends Momentum for own extra die, NPC 3 successes vs PC 2 (Justice) — PC fails to read him.

**Current state.** No opposed-test command; scenario fakes NPC successes as Difficulty 3. Conflict attack is the only contest.

**Proposed change.** Opposed test: both pools, both spends, margin recorded; reusable for sparring (ep1) and social reads.

**Priority: Medium-High.**

## 28. Pool ledger, again — starting Threat and verbal audits

**Status (2026-12-24): closed.** See gaps 9/17; verbal audit is a ledger projection.

**Evidence.** GM announces starting Threat 8 (0:13:48), spends it down across the episode to "this last threat" (1:53:36); players audit Momentum aloud before spending ("do we have two?", 1:37:13). Statement activation again mistakenly priced in Momentum instead of Determination (0:24:58–0:25:12); determination-vs-focus confusion recurs (0:40:12).

**Current state.** Pools are bare numbers; spends are manual adjusts with no reason (gap 9).

**Proposed change.** Gap 9 ledger, with session-start Threat seeding and spend reasons; statement button labelled with its Determination cost (gap 6).

**Priority: High** (gap 9, reconfirmed).

## 29. Momentum awarded for roleplay

**Status (2026-12-24): largely closed.** Award-with-reason is ledgered; scene-card one-tap placement remains presentation.

**Evidence.** GM awards 1 Momentum for a sibling connection moment (0:19:52) and again for Pyrrha choosing to stay in the room (1:18:39) — no roll involved either time.

**Current state.** Manual pool adjust, indistinguishable from corrections.

**Proposed change.** Award action with reason, in the ledger; one tap from the scene card (gap 7).

**Priority: Medium.** Cheap; makes the economy's social half visible.

## 30. Difficulty provenance, reconfirmed

**Status (2026-12-24): closed.** See gap 14.

**Evidence.** Diff 3 raised to 4 by Threat, lowered back by composure focus (0:13:57–0:15:00); Diff 1 raised to 3 by three Threat (0:23:35–0:23:44) with stakes stated aloud (success = plan works, failure = plan proceeds badly); targeted Diff raise for one character (0:38:51).

**Current state.** Modifiers exist (`:increase-diff`/ `:reduce-diff`) but carry no Threat cost or stakes text.

**Proposed change.** Gap 14 difficulty ledger: base, Threat spends attached, stakes line recorded before rolling.

**Priority: Medium-High** (gap 14, reconfirmed).

## What episode 4 does not evidence

Conflict/zones/defeat tracks, extended tests, delve generation, macro travel, advancement, and asset use in anger remain unexercised. The observed set-pieces are still social: a press conference, a contested read, a self-roll against conscience.

---
# Episode 5 (DUNE05, 2h43m)

Twelve player rolls plus one GM contested roll; every substantive roll is information-gathering Understand except one group scene. Difficulty stated only twice, both Difficulty 2. Momentum earned 4, never spent; Threat spent twice. No extended test, conflict, zones, initiative, defeat, or Battle/Communicate rolls. Acceptance scenarios: `ap/ep5-*`; table in `docs/actual-play-acceptance.md`.

## 31. Determination awarded as a bennie

**Evidence.** GM awards 1 Determination for a disguise detail (0:54:45), explicitly acknowledging the house rule: used "more like bennies" for interesting choices, because RAW would require rolling constantly.

**Current state.** No award command; `gain-determination` is internal (drive recovery). Awards indistinguishable from edits.

**Proposed change.** Award action with reason for Determination and Momentum (gap 29), in the pool ledger (gap 17).

**Priority: Medium-High.** The GM is telling us the economy he actually wants.

## 32. Contested margin and assist accounting

**Evidence.** Contested Understand+Power read (0:22:21): etiquette focus rejected, GM spends 1 Threat for extra die, assist success taught as adding to main pool, 2 vs 1 earns 2 Momentum.

**Current state.** No opposed-test command (gap 27); scenario fakes margin as Difficulty 0 surplus. Assist exists.

**Proposed change.** Opposed test with both pools, spends, margin-to-Momentum rule explicit.

**Priority: Medium-High** (gap 27 reconfirmed).

## 33. Complication activation needs the prompt

**Evidence.** Natural 1 + 20 complication manifests immediately (0:45:43), counting ambiguous. Group sneak complication bought for 1 Threat only after a chat-mod reminder; GM teaches he would otherwise have imposed it unpaid (1:21:52).

**Current state.** Complications counted automatically; no pending/activated state or prompt (gap 24).

**Proposed change.** Banked complication in pending state with Threat-activation prompt at roll time (gaps 11/24).

**Priority: High.** The reminder came from chat; the app should be the reminder.

## 34. Assets granted, declined, conspicuous

**Evidence.** Hidden stiletto granted in fiction, added to sheet, no roll/cost (0:35:49). Ixian damper offered then declined because visibly shimmering (2:16:28). Danger sense activates narratively, no roll/cost (~1:52:20).

**Current state.** Asset add exists; no provenance, no conspicuousness/enabler state (gap 21).

**Proposed change.** Asset provenance (granted/found/bought) and applicability prompt including downside/conspicuousness.

**Priority: Medium.**

## 35. Understand-only information economy, unstated Difficulty

**Evidence.** Nearly every roll is Understand for information; Difficulty unstated in most, focus applicability ruled case by case (etiquette rejected, deductive reasoning/canny ruled out at 2:12:53), failure sometimes not declared. Payoff is intel and memorized floor plans, unformalized (1:02:33).

**Current state.** Roller requires Difficulty; no intel/ question bank (gap 20), no focus-applicability record.

**Proposed change.** Information-roll framing: question, focus ruling, Difficulty provenance (gap 30), payoff recorded as banked intel/trait.

**Priority: Medium-High.** This is the observed core loop.

## 36. Momentum earned, never spent; mechanic-free majority

**Evidence.** Momentum +4 across episode, zero spends; Determination spend taught at first use (1:02:33). Mechanic- free stretches include 1:24–1:55 and 2:17–end.

**Current state.** Pools bare numbers, spend menu absent at roll time (gaps 9/17); scene notes absent (gap 7).

**Proposed change.** Spend-menu affordance beside pools; notes primary surface.

**Priority: Medium.**

## What episode 5 does not evidence

Conflict, zones, initiative, defeat tracks, extended tests, delve generation, macro travel, advancement, and Battle/Communicate rolls remain unexercised — fifth episode. The observed game is social information-gathering with pool accounting; the machinery built for set-pieces remains unvalidated by play and justified, if at all, by the activities complexity currently deletes.

# Episode 0 (DUNE00 Character Creation, 2h52m)

Session zero. House creation first (~1h), then archetypes/ skills/focuses/drives/talents, then relationship cards and secret loyalties. No skill tests; the only dice are random generation tables. Fourth player absent all session; talents, assets, and ambition deferred off-camera; nobody finalizes a character on mic. Acceptance scenarios: `ap/ep0-*`; table in `docs/actual-play-acceptance.md`.

## 37. House creation is absent entirely

**Status (2026-12-25): closed.** House record in party state with type, primary/secondary domains (broad field + granular specialty), domain + reputation traits, homeworld, banner, motto/ruler/consort/heir, and enemy houses; Setup & Party house section above character creation; house traits apply in the pending test as two labelled rows (1 Momentum for +1 die, or Difficulty -1) with the trait named in ledger/provenance. Nascent/Great domain counts are labelled placeholders. See `docs/rfc-house-creation.md`.

**Evidence.** House type chosen first (Nascent/Minor/Major/ Great; table picks newly-elevated Major, 0:15–0:25), one primary + two secondary domains with a shipbuilding must-have imposed by the GM's story hook (0:25–0:40), house traits Industrial (domain) + Hospitable (reputation), each applicable to a character for 1 Momentum for an extra d20 for the scene (0:52:30). Homeworld, name, banner, moons follow. Enemy houses generated last (gap 41).

**Current state.** No house entity in party or campaign state; characters have a reputation trait and faction, but nothing records the house they belong to, its domains, or its traits. House-trait application is indistinguishable from a generic bonus-die purchase.

**Proposed change.** House record in campaign state: type, primary/secondary domains, domain + reputation traits, homeworld, enemy houses; apply-house-trait action spending Momentum with the trait named in the ledger (gap 17).

**Priority: High.** Session zero's first hour, and the fiction's central object for sixteen episodes, has nowhere to live in the app.

## 38. Archetype/faction/talent content is placeholder

**Evidence.** Warrior (Battle/Discipline), Spy (Understand/Move), courtier archetypes discussed by name (1:48–2:00); focus count negotiated from the book — archetype two, skill-over-6, two more — with visible confusion (2:02–2:08); 54 talents, faction mandatory talent counts in the three, faction-restricted talents, Bold parameterized per skill (2:08–2:13). Drive-statement threshold (6+) confused with focus threshold (5+).

**Current state.** Creation mechanics work (skill total 28, four focuses, three talents, mandatory talent, duplicate id+parameter rejected), but dataset archetypes are 20 numbered placeholders with wrong secondary skills, factions 5 placeholders, talents 12 of 54. A Warrior cannot be built as narrated.

**Proposed change.** Real archetype/faction/talent tables in the dataset (or a dataset-authoring path for them); creation checklist stating focus/statement thresholds at the slot, not in a book lookup.

**Priority: High.** Creation is the one subsystem session zero exercises end to end, and it is running on scaffolding.

## 39. Relationships, loyalties, and house roles absent

**Status (2026-12-25): closed.** Per-character house role and family relationship, relationship cards (interparty/NPC, prompt + answer), and ranked secret top-three loyalties with previous rankings kept as history; projected GM-only in Setup & Party.

**Evidence.** Each character picks family relationship + house role (employee vs family, spymaster/warmaster/ treasurer) + faction (1:04–1:18). Decuma-style relationship cards, one interparty + one NPC each, answered aloud (2:20–2:38). Secret top-three loyalties — house, faction, ideal/person — written for the GM, explicitly expected to change over the campaign (2:38–2:45).

**Current state.** No relationship, loyalty, role, or family state on characters or party; concept/background free text only.

**Proposed change.** Relationship entries (who, card/ prompt, answer), ranked loyalties with history, house role field; GM-only visibility for secret loyalties.

**Priority: Medium-High.** This is the material the mechanic-free stretches run on (gap 7); the finale's decisions are loyalty decisions.

## 40. Creation does not finish in the session

**Evidence.** Talents/assets/ambition deferred off-camera (2:13), drives to be finished later, fourth player absent and folded in afterwards, loyalties handed in at the end (2:42–end). The table's creation is asynchronous and partial by design.

**Current state.** Draft checklist shows missing slots and advancement stays locked — the right shape — but there is no per-player hand-off state (who owes what), and no absent-player slot in the roster flow.

**Proposed change.** Creation checklist grouped by owner with deferred items marked; roster slot for an absent player's unfinished character (Creation in Play already covers the mechanics, gap 8).

**Priority: Medium.**

## 41. Random generation tables: enemy houses and homeworld

**Status (2026-12-25): closed.** Enemy attitude from an explicit d20 recorded beside the result (bands inferred equal-width, labelled in the dataset); homeworld system generation from explicit d4/d6/d10/d20/d100 dice recorded with the system. Bands are dataset placeholders.

**Evidence.** Enemy-house attitude rolled on d20 — dislike/ rival/loathe/kanly equally likely — roll 6 = Rival, with read-aloud consequences (1:24–1:33). Homeworld system randomized with d4/d6/d10/d20/d100: moons, 16 celestial bodies, habitable planets, day/year length, continents, landmass (1:33–1:48). Table explicitly prefers fate over choosing: "things we wouldn't have thought of."

**Current state.** Engine tables exist for delves, but no house/enemy/world generation tables or recorded results.

**Proposed change.** Dataset-driven generation tables with explicit dice, results recorded into the house record (gap 37); same table mechanism as delve generation.

**Priority: Medium.** Cheap, and session zero reaches for it twice.

## What episode 0 does not evidence

Skill tests, pools in play, conflict, extended tests, and advancement — by design. What it does evidence is that creation is house-first, social, asynchronous, and unfinished at session's end.

# Episode 16 (DUNE16 Finale, 2h22m)

Eight roll events, every one Communicate or Understand; Determination spent twice, Momentum and Threat spent throughout, complications bought with Threat twice. No conflict, zones, initiative, defeat tracks, extended tests, Battle/Move/Discipline rolls, or advancement. Last ~35 minutes are epilogue. Acceptance scenarios: `ap/ep16-*`.

## 42. Automatic-success talents have no representation

**Status (2026-12-24): mechanism closed, content open.** Priced automatic-success entries exist (Voice, Determination +2, generic talent/asset kinds); Other Memory and most talent content/effects remain dataset work (gap 49).

**Evidence.** Other Memory: "whenever you attempt a test to recall past events… you score three automatic successes" (0:31:46). Understand 6 + Faith 5, dice 20 + 9, Determination rerolls the 20, total 4 successes against Difficulty 3, +1 Momentum. Applicability negotiated narratively before rolling.

**Current state.** Resolution has auto-ones (Determination) but no automatic successes; the same dice fail Difficulty 3 in the scenario. Talents are creation entries with no mechanical triggers (gap 25).

**Proposed change.** Talent-trigger layer in resolution: automatic successes with provenance, applicability prompt at roll time (gap 21), counted separately from dice successes so surplus/Momentum accounting stays honest.

**Priority: High.** A finale-defining talent is currently unrepresentable, not merely unprompted.

## 43. Opposed and group-assist margin accounting, finale edition

**Evidence.** Opposed Communicate+Power: NPC 1 success, Determination auto-1, 4 successes, +3 Momentum (1:01:40). Group opposed Communicate: lead Charm, allies Discipline+Composure and Communicate+Charm, Momentum spends, Threat extra NPC die, 7 vs 4 (1:17:15). Parallel Diff 1 code rolls across three characters (1:45:50).

**Current state.** No opposed/group/parallel command (gaps 22/26/27); scenarios fake margins as Difficulty and assert ally skill/focus from the caller.

**Proposed change.** Opposed test (both pools, spends, margin-to-Momentum) with assist and parallel modes; ally rolls drawn from ally sheets, not caller-asserted numbers.

**Priority: High** (gaps 22/26/27 reconfirmed at the campaign's climax; this is the observed set-piece form).

## 44. Pool spends as narrative purchases

**Status (2026-12-24): largely closed.** Narrative purchases are dataset surplus descriptors ledgered by reason; complication activation state remains gaps 5/11/24.

**Evidence.** GM spends 1 Threat "to create a very big problem" — Sardaukar broadcast (1:41:20). Player spends Momentum to make the transmission a video message (1:44:00). Complications bought with Threat at 0:53:20 and 1:47:30, promptly this time.

**Current state.** Pool adjusts carry no reason, command, or ledger entry (gaps 9/17); complication activation still has no state (gap 24).

**Proposed change.** Spend actions with reasons in the ledger: create-problem (Threat), narrative purchase (Momentum), activate-complication (Threat) — one spend menu at the pools (gap 36).

**Priority: Medium-High.** The finale's economy is mostly this.

## 45. Graded Difficulty and focus negotiation persist

**Evidence.** Evacuation Communicate+Duty, Charm ruled out, Diff 2 graded — more successes, more complete loading — dice 1/1/6 for 5 successes (1:48:26). Secret languages focus negotiated for a password roll (0:53:20); Deductive reasoning ruled out (0:18:58); Difficulty unstated or revised aloud twice.

**Current state.** Graded surplus banks as Momentum; focus applicability and Difficulty provenance unrecorded (gaps 14/30/35).

**Proposed change.** Difficulty ledger with stakes line and focus ruling recorded before rolling (gap 30).

**Priority: Medium** (reconfirmed).

## 46. The finale exercises no set-piece machinery

**Evidence.** Sixteen episodes in, the climax is social rolls, pool spends, and epilogue. Conflict/zones/defeat/ initiative/extended tests/advancement remain unexercised in every transcribed episode (0, 1–5, 16); the one duel (ep2) was a single contested roll.

**Current state.** That machinery is covered only by rules-text scenarios.

**Proposed change.** None to the machinery on this evidence; keep it, labelled unvalidated, justified by the activities complexity deletes — and let the acceptance suite keep stating the ceiling plainly.

**Priority: —.** A coverage fact, not a defect.

# Inherit the Sand Episode 0 (Begin the Houdin, 2h07m)

Second series, second session zero: Glass Cannon, two GMs splitting the series, house creation then characters. Downloaded from the show's public Acast feed, transcribed locally (faster-whisper base.en, 15-minute chunks); transcript kept local, not redistributed. No skill tests are rolled; mechanics are taught prospectively. Acceptance scenarios: `ap/its-ep0-*`. Gaps continue at 47; where this episode reconfirms an Apostates gap, that is stated rather than renumbered away.

## 47. House creation, second table: domains are granular, traits named, half deferred

**Status (2026-12-25): closed.** Domains record broad field + granular specialty with a contested flag; every house field is independently deferrable as an owed item; a named-but-unfinished house is a legal draft.

**Evidence.** GM fixes House Minor (0:16:30): one primary + one secondary domain. Domains are chosen broad-then-granular — artistic/machinery → set design (primary), espionage → information and secrets (secondary, 0:17:40–0:31:30) — and the secondary is explicitly the contested one that guarantees enemies. House traits Meticulous (domain) + Elusive (reputation), each usable to lower Difficulty (0:24:14, 0:36–0:40:50). Name House Houdin and banner (stylized H/butterfly) chosen late (0:41–0:43:30); homeworld skipped ("don't stress too much… you won't be there"), motto, ruler/consort/heir left to develop during character creation. No enemy-house generation at all — contrast Apostates ep0.

**Current state.** Gap 37 stands unchanged: no house entity, domains, traits, banner, or homeworld in party/campaign state. This table also shows the deferred half is normal: a house record must tolerate named-but-unfinished fields.

**Proposed change.** As gap 37, with domain recorded as broad field + granular specialty, and every house field independently deferrable (homeworld/banner/motto/heir as owed items, gap 52).

**Priority: High** (gap 37 reconfirmed by an independent table; house-first is the game's shape, not one GM's habit).

## 48. Archetype/faction content, with mandatory-talent choice lists

**Evidence.** Four archetypes by name with primary/secondary skills: Commander Communicate/Battle, Warrior Battle/ Discipline, Spy Understand/Move, Envoy Communicate/Move (1:02–1:15); archetype categories (Warmaster/Socialite/ Disciple/Adept/Academic), recommended-not-mandatory faction archetypes, faction optional. Mandatory talents: Bene Gesserit Prana-Bindu Conditioning fixed; Fremen mandatory *chosen from a list of six* (Dedication, Driven, Master at Arms, Rapid Recovery, Resilience, Subtle Step, The Reason I Fight — table reads seven names, 1:00–1:38); Tleilaxu has no player talent at all, so the GM grants the NPC talent Face Dance by fiat (0:52–0:54, 1:38). Skill spend legality checked against the book when Understand overtakes primary Communicate (1:15:20) — legal.

**Current state.** Gap 38 stands: 20 numbered placeholder archetypes (Commander/Envoy pairings absent), 5 placeholder factions, mandatory talent fixed per faction, no choice list, no GM-granted/custom talent path. Skill baseline rule does permit primary-overtaken spends, as narrated.

**Proposed change.** Real archetype/faction tables; faction mandatory as fixed-or-choice-list; a GM-grant talent action for NPC/custom talents, recorded as granted (provenance, gap 51).

**Priority: High** (gap 38 reconfirmed; the choice-list and GM-grant are new shape, not just missing rows).

## 49. Talent effects are the creation payload, and none are representable

**Status (2026-12-24): partial.** Automatic-success and difficulty-contribution shapes landed; talent catalog, rerolls, once-per-scene limits, and most named effects remain open.

**Evidence.** Talents are chosen by their effects, read aloud (1:33–1:45): Voice (add 1–3 Threat, that many automatic Communicate successes), Always Watching (−2 Difficulty to detect danger, possibly to 0, where successes still build Momentum), Mind Palace (Difficulty 0 Understand recall, Momentum buys facts), Binding Promise (spend Momentum; NPC must spend Threat to break it), Mask of Power (once/scene create blackmail asset; exposure complication if defeated), Master at Arms (spend Momentum to raise asset Quality at conflict start), Hidden Motives (opponent fails Understand/Communicate against you → create mistaken-belief trait), Advisor (ally rerolls a die), To Fight Someone Is to Know Them (+2 Momentum on conflict win, spendable on information/trait), Prana-Bindu (reroll Discipline/Move body tests).

**Current state.** Dataset has 12 talents, most narrated ones absent (scenarios assert rejection); no talent has an effect in resolution — automatic successes (gap 42), difficulty reduction (only as generic modifiers), rerolls, trait/asset creation, and once-per-scene limits are all unmodelled.

**Proposed change.** Talent definitions carry an effect descriptor (auto-successes-for-Threat, difficulty delta with scope, reroll grant, create trait/asset, pool grant on trigger) executed by the roller/conflict step, with once-per-scene state in the banked-items list (gap 11).

**Priority: High.** Creation's third slot is currently a label; at this table it was the most mechanical choice made.

## 50. Trait stack: house, archetype, faction, reputation — as enablers

**Status (2026-12-25): partial.** House traits join the derived stack and apply with provenance; archetype/faction labels remain dataset placeholders, and the roller trait picker naming the justifying trait for enabler use remains open.

**Evidence.** Traits taught as possibility gates plus Difficulty shifters (1:08:40: "allows something to be possible or impossible… aid or take away from your roll"), then stacked per character: archetype trait (Commander/ Swordmaster/Spy/Envoy of House Houdin), faction trait (Bene Gesserit/Fremen/Mentat/Face Dancer), one reputation trait (Master of Innuendo, Obsequious, Underhanded, Passionate, 1:57–2:03), on top of the two house traits (gap 47).

**Current state.** Character stack shape exists — role trait + faction bonus trait + reputation trait + declared traits, derived in `effective-traits` — but role/faction labels are placeholders, house traits absent, and trait application in a test is only the generic `:enable`/`:reduce-diff` modifier with a free-text label, unlinked to the trait that justified it.

**Proposed change.** Real trait labels from archetype/faction tables; roller trait picker listing house + character traits, applying enable/reduce/increase with the trait named in the test record (difficulty provenance, gap 30).

**Priority: Medium-High.**

## 51. Assets: people, quality, and provenance

**Evidence.** Three starting assets, any mix (1:45–1:57): equipment (gom jabbar, crysknife, personal shield, Ixian damper, ornithopter, coded dots), people (hostage/lover from a rival house, political spy, courtesan), intangibles (blackmail, old friendship, favors). Assets lower Difficulty and make actions possible; start Quality 0, Momentum boosts Quality; some are faction-gated in fiction (only a Fremen crysknife/stillsuit, and the stillsuit's Fremen make beats copies mechanically).

**Current state.** Asset is label + tangible flag; no kind (equipment/person/intangible), no Quality at creation, no provenance or gating. Conflict assets have Quality, creation assets do not connect to it.

**Proposed change.** Asset kind + Quality + provenance (faction/archetype/granted/created) on the creation record, carried into conflict seeding.

**Priority: Medium.**

## 52. Creation as performance and hand-off: secretary GM, owed items, two GMs

**Status (2026-12-25): partial.** House owed items and per-character relationship/loyalty records landed; per-player owed-items grouping, GM hand-off notes, and co-GM record remain open.

**Evidence.** Lists (focuses, talents, assets, drive statements) sent to players beforehand; choices deferred between sessions ("if you hate how it works… change it later", talents/assets/ambition finished later, ambition may wait until ep1/ep4, 1:33, 2:03–end); personal details emailed for character art; GM "played secretary", recorded traits, missed statements, asks players to check their own sheets. Two GMs split the series front/back half, exquisite-corpse style (0:01:48).

**Current state.** Gap 40 stands: checklist shows missing slots, no per-player owed-items/hand-off state, no GM-notes capture, no co-GM/session-boundary record. Ambition is a free-text field unlinked to the highest drive it must come from.

**Proposed change.** Owed-items grouped by owner (including house fields, gap 47), ambition linked to top drive, campaign record carrying GM hand-off notes.

**Priority: Medium** (gap 40 reconfirmed, plus co-GM shape).

## What this episode does not evidence

Skill tests, pools in play, conflict, extended tests, advancement, enemy houses, homeworld generation — by design or deferral. What it does evidence, independently of Apostates: creation is house-first, trait-stacked, talent-effect-driven, and unfinished at session's end.

## Inherit the Sand ep9 (Escape from Dune) — conflict candidate 1

1h49m, Jared Logan GM. House Houdin escapes Atreides forces: sandworm riding, ornithopter takeoff, patron reveal. **No conflict machinery**: no zones, initiative, defeat tracks, resist, or Keep Initiative. Combat-adjacent beats resolve as trait/asset creation rolls (weapons online, clear takeoff) and pool spends. Scenarios `ap/its-ep9-*`.

## 53. Pool prices are negotiated aloud, every time

**Status (2026-12-24): largely closed.** Bonus-die price menu, Threat payment, narrative purchase, scene decay, and audit are ledgered; prices are shown on controls.

**Evidence.** Spend 3 Momentum = 2 dice (0:33:28); give GM 2 Threat instead of spending last Momentum (0:38:35); GM spends 4 Threat to fill sky with ornithopters (0:46:19); new scene decay 2→1 Momentum vs 8 Threat (1:26:29); verbal pool audit before nearly every roll.

**Current state.** Escalating bonus-die price exists; threat-for-dice, narrative purchases, scene decay are manual `:pool/adjust` with no record.

**Proposed change.** Pool ledger (gap 9/17) with priced commands: threat-for-die, narrative purchase with label, scene-boundary decay.

**Priority: High** (third table, same friction).

## 54. Determination adds two automatic successes

**Status (2026-12-24): closed.** Determination +2 automatic successes is a priced pending-test entry gated on statement applies.

**Evidence.** Diff 3 cargo-bag roll, 1 success rolled, Determination spent for +2 automatic successes (0:49:41).

**Current state.** App Determination is automatic-1 die only; same dice fail Diff 3.

**Proposed change.** Determination effect menu incl. +2 successes, priced/recorded (gap 42 family).

**Priority: Medium-High.**

## 55. Traits are created, opposed, and priced — no trait state

**Status (2026-12-26): closed.** Named trait records (`src/depthcrawl/character/traits.jank`) carry label, scope (scene/zone/character/combatant), Difficulty contribution, expiry (scene-end default, pin, next-round), provenance, and price; creation routes are GM Threat spend (2 Threat), talent-created, declared, and the surplus create-trait spend unified onto the same record. Traits apply as named Difficulty provenance from descriptor rows on the pending-test surface; End Scene expires the unpinned, pinned traits persist visibly. Scenarios flipped: Rough Takeoff, leaking fuel, fractured leg.

**Evidence.** Create trait needs 2 successes (0:56:03); asset creation Diff 2 (1:08:53); complication creates opposite trait Rough Takeoff raising Difficulty to 3 (1:13:41); advantageous traits lower later Difficulty.

**Current state.** No scene-trait state; modifiers are per-roll labels, creation roll unlinked to asset.

**Proposed change.** Scene traits list with polarity, created by roll/spend/complication, applied as named difficulty provenance.

**Priority: High** — this table's conflict substitute.

## What this episode does not evidence

Conflict/zones/initiative/defeat/extended/advancement. Escape set-piece ran entirely on skill tests + traits + pools.

## Garblag Kanly ep7 finale — conflict candidate 2: EXERCISED

2h26m. **Conflict machinery exercised in anger**, first in the corpus: skirmish vs Sardaukar (0:56–1:14), second skirmish/duel (1:27–2:15). Zones named (asset in same zone, 1:01:00), retain/keep/steal initiative for Momentum repeatedly, target-asset (grab neutralizes body armor), exposed state, 6 successes to kill outright, lasting gut wound widening complication range, Determination refresh. Scenarios `ap/kanly-ep7-*`. Search stops here per plan; Shifting Sands E16 not mined.

## 56. Keep Initiative price: table pays 1, app charges 2

**Evidence.** "Spend a point of momentum to retain the initiative" (0:56:38), "cost you one to hold the initiative" (0:57:02), free drug Momentum spent to steal initiative (2:04:16).

**Current state.** App keep-initiative charges 2 Momentum (0 after subtly). Either house rule or rules-reading divergence; recorded, not silently matched.

**Proposed change.** Price as dataset/config value with provenance, default per rules text; scenario flips when configured to 1.

**Priority: Medium.**

## 57. Lasting wounds widen complication range

**Evidence.** Battle restored after fight, horrifying gut wound retained, complication range 18–20 (1:20:47), later 19–20 (1:52:53); GM reminds player mid-roll (1:35:53).

**Current state.** Lasting defeat trait exists in conflict; roller complication is natural-20 only, no wound state.

**Proposed change.** Lasting wound record with complication range applied in roller and displayed before rolling.

**Priority: Medium-High.**

## 58. Determination refresh mid-session

**Status (2026-12-24): closed by ruling.** Determination resets to 1 at New Adventure, not scene/session; talent-bonus seam remains unpopulated.

**Evidence.** Everybody refreshes Determination (1:13:14), spent again in second fight (1:42:21).

**Current state.** No refresh command; End Scene/New Session do not restore Determination.

**Proposed change.** Refresh command + lifecycle policy (scene/session/act) in pool ledger (gap 17).

**Priority: Medium.**

## What this episode does not evidence

Advancement, delve/macro travel, house warfare at architect scale (kanly resolved as personal skirmishes), extended tests. Conflict itself: validated.

## Shifting Sands E01/E02/E04+E05 (Batch A promotion)

Role To Cast, edited actual play (~55–69 min/episode): intrigue and supporting characters (E01), 3-zone skirmish ambush (E02), abstract-zone espionage conflict across E04–E05. Promoted per `promotion-shortlist.md` Batch A; scenarios `ap/ss-e01-*`, `ap/ss-e02-*`, `ap/ss-e04-*`, `ap/ss-e05-*` (21). Counters below are what survives the edit — a floor, not table truth.

## 59. Supporting characters: minor/notable pool absent

**Evidence.** Minor supporting character free, quality 4–8 replacing drive, one skill at 6 + invented focus, fades at scene end (E01 0:26:21, serving-boy spy; E02 0:03:01 infiltrator). Notable Kathan built for 3 Threat at Momentum 0 with drives/skills/focuses/statement, +1 options declined, talent deferred and revealed later (E01 0:30:08–0:34:06, 1:03:18); re-entry in E04 costs 2 Threat (half of 3, rounded up, 0:30:53). Notables form a shared anyone-plays pool (E00 teach, exercised E01/E04).

**Current state.** No supporting-character state at all: a minor/notable can only be faked as a full roster character or a manual pool adjust. Scenarios assert `(:supporting-characters p)` nil and roster count unchanged.

**Proposed change.** Supporting pool in campaign state: minor (quality/skill/focus/trait, scene-scoped fade) and notable (priced creation, abbreviated build, deferred slots, half-cost re-entry, anyone-plays), priced through the pool ledger.

**Priority: High** — exercised in three of four Batch A episodes, unique to this series in the deep-mined set, entirely Absent in-app.

## 60. Scene/zone traits: state shell, no creation or effect

**Status (2026-12-26): closed for trait state.** Scene and zone traits are canonical records (the old `:scene-traits` and conflict `:zone-traits` are derived mirrors); declared/talent-chain creation is free with provenance, zone traits contribute inside conflict move/attack provenance, and scene traits apply from the declared-phase picker. The Passive Scrutiny / Putting Theory Into Practice talent content itself remains gap 49.

**Evidence.** Scene trait written on a card and copied by a player to remember it (E01 0:11:38); Passive Scrutiny → Putting Theory Into Practice creates "Negotiation" (E01), "Mind Your Own Business" and "Mercenary" (E02) with no dice or spend; zone traits Dim/Precarious/Clouded modify Difficulty and are argued at episode end (E02 0:35:50–0:59:43); Crowded/Bustling and Chaos traits in E05. Trait-to-make-possible rulings recur (E04 Council in, Decisive out).

**Current state.** `:scene-traits []` exists in party state and projections, but no command creates, removes, or applies one; zone maps can carry `:traits` labels that nothing reads. Every trait effect in the scenarios is a hand-written per-roll modifier. Gap 55 stands, now with zone form.

**Proposed change.** Trait records (scene/zone/combatant scope, polarity, provenance: talent chain, roll, complication, declaration) created by command, applied as named difficulty provenance, expired at scene end.

**Priority: High** — this table's primary conflict vocabulary.

## 61. Intrigue defeat math diverges from attack-points track

**Evidence.** Mask of Power creates a fake blackmail asset to initiate intrigue conflict against an unaware target; opposed Discipline roll, 5 successes defeats a requirement of 4 derived from Discipline 7, surplus banked (E01 0:55:00–0:58:48). Extended multi-scene intrigue contemplated, one attack defeats.

**Current state.** App attack scores 2 + asset Quality points toward a track of Skill + defensive Quality: same dice give progress 3/7 and the target stays active. The scenario pins the divergence rather than matching it silently.

**Proposed change.** Conflict-type defeat rules as dataset/config: intrigue (and espionage) success-count defeat vs skirmish points track, with provenance per rules text; fake/declared asset creation linked to conflict start.

**Priority: Medium-High.**

## 62. NPC Momentum conversion and reinforcements unpriced

**Evidence.** NPC unspent Momentum converts to Threat, rule read aloud (E02 0:52:22); GM spends 2 Threat on reinforcements mid-skirmish (0:53:57); NPC surplus → +1 Threat again in E05 bold-move sequence (0:04:08).

**Current state.** No NPC Momentum pool, conversion command, or reinforcement command; both are manual `:pool/adjust` with no record of what arrived or why.

**Proposed change.** NPC pool in conflict state with automatic surplus conversion to Threat, and a priced reinforcements command that adds combatants/assets with provenance in the pool ledger.

**Priority: Medium-High.**

## 63. Complication buy-off / ignore price menu

**Status (2026-12-24): still open.** Buy-off can be ledgered as a spend, but complication pending/bought-off/banked/manifested lifecycle state does not exist.

**Evidence.** Natural-20 complication bought off with 2 Threat instead of manifesting (E02 0:55:21) — inverse of Apostates gap 24, where the GM pays Threat to manifest. E04 prices ignoring a complication as a menu: 2 Momentum, or 1 Momentum + 1 Threat, or 2 Threat, with retroactive spend asked (0:55:41). Complications also stack and move patrols in E05.

**Current state.** Complications are counted automatically; buy-off is a manual pool adjust and the complication remains counted in `:last-skill-test`. No pending/bought-off/banked state (gaps 5/11/24/33 family, now with player-paid form and price menu).

**Proposed change.** Complication lifecycle in the banked-items list: pending → bought off (price menu, any pool mix) / banked / manifested, recorded with the originating roll.

**Priority: High** — three price forms across two tables.

## 64. Asset carrier/attachment and zone-as-asset transformation

**Evidence.** Bribe asset created for 2 Momentum instead of rolling, attaches to a character to move through abstract zones, carrier matters if caught (E04 0:43:10–0:49:41); corrupt-guard asset created in the rival zone must move to become available (E04 0:34:49); final abstract zone "house secrets" discovered and converted to an asset attached to a character for 2 Momentum (E05 0:20:46–0:27:08); bold moves move opponent assets and separate the party so assist becomes impossible (E05 0:04:08); patrol complication destroys/picks up assets (E05 0:15:25).

**Current state.** Assets have owner/quality/zone only: no carrier, attachment, creation price/provenance, zone discovery, or zone-as-asset conversion. Move-asset and target-asset themselves are representable and validated by these scenarios; everything around them is hand-folded into init pools or asserted nil.

**Proposed change.** Asset record gains carrier/attachment, provenance (created by roll/spend/zone conversion, price paid), and abstract-zone discovery state; assist eligibility derives from carrier/zone co-location.

**Priority: High** for espionage/intrigue conflict forms.

## What Batch A does not evidence

Determination spends (near-unused at this table until E18), advancement, delve/macro travel, house warfare. Keep Initiative price is contextual, not divergent: free after subtle move (E02), 2 Momentum otherwise, corrected live from 1 (E05 0:24:59) — gap 56's Kanly price of 1 remains the outlier. Momentum scene-end decay is assumed throughout (E01/E02/E05) with no lifecycle state (gap 17/53).


## Inherit the Sand Batch B (ep2, ep5, ep4, ep6 segment)

Glass Cannon: first full conflict taught from scratch (ep2), sandworm zone escape (ep4), duel-zone conflict with Difficulty/quality density (ep5), and the ten-year advancement segment (ep6). Promoted per `promotion-shortlist.md` Batch B after the remaining-affordances release `main-531b20f`; 21 new scenarios `ap/its-ep{2,5,4,6}-*`, provenance-tagged per field. Stated divergences stay red in the naive ledgers and are asserted as current app behaviour under divergence names, not accommodated. Transcripts remain local; timestamps and paraphrase only.

## 65. Voice price, direction, transfer, and resist: four forms, one priced

**Evidence.** Voice priced explicitly as add 1–3 Threat for that many automatic Communicate successes (ep2 1:15:12), then read as replacing dice: Determination critical (2) + Voice (1) + one rolled die, Advisor reroll free, 20→17, 3 successes fails Difficulty 4 (ep2 1:13:30–1:17:15). GM Difficulty raises cost 2 Threat for +1 (ep2 1:13:41) and 3 Threat for +2 (ep2 2:19:20). Voice automatic successes transfer to an ally's test (ep4 0:23:43), and an NPC spends 3 Threat on Voice to set a resist Difficulty of 3, failure compelling the target to attack an ally (ep5 1:47:22–1:50:02).

**Current state.** App Voice gains Threat for the lead actor's Communicate test and automatic successes add to a full dice pool; Difficulty raise is 1 Threat per +1; Advisor reroll is actor-held and Momentum-priced; there is no ally-transfer entry, no NPC-spend Voice form, and no compelled-action state. Scenarios assert the app totals (Threat ending 5/8/5/4 where the table had 4/7/6/1) under divergence names.

**Proposed change.** Automatic-success entries carry source actor, beneficiary, and direction (PC gain / NPC spend); Difficulty-raise price as dataset/config with provenance; ally reroll as a talent effect on another actor's pending test; compelled action as a banked pending item with a named target.

**Priority: High** — Voice is this table's signature mechanic and every form diverges.

**Status 2026-12-25: closed.** Automatic-success entries carry source actor, beneficiary, and direction; Voice transfer (`:source-actor-id`/`:beneficiary-id`) and the NPC-spend compulsion form (`:test/voice-compulsion`, failed resist banks an active compelled-action item naming its target, obey row clears it) are implemented. Difficulty-raise pricing and the dice-replacement reading are party pool policy (`:pool-policy {:difficulty-raise-pricing :delta-plus-one :automatic-successes-replace-dice? true}`), defaulting to 1 Threat per +1 and additive automatic successes. Advisor is an ally reroll, free once per test, source recorded. The four divergence scenarios flipped to stated totals (`ap/its-ep2-voice-determination-advisor`, `ap/its-ep2-getaway-threat-bump-drive-challenge`, `ap/its-ep4-voice-transfer-assist`, `ap/its-ep5-alenia-voice-resist`).

## 66. Duel asset Difficulty, Quality raise, and enemy free keep

**Evidence.** Move Difficulty taught as base 2 + assets in the destination zone + their Quality (bodkin Quality 0 zone Difficulty 3, crysknife Quality 1 zone Difficulty 4, ep5 0:46:48); shield adds +1 to body moves, Quality cancels it (ep5 0:48:37, 0:53:04). Quality raise costs 2 Momentum, lasts the scene, and can be kept through advancement (ep5 0:55:37). Enemy subtle move keeps initiative free (ep5 0:50:18); Master at Arms pricing is argued as 1 Threat instead of 2, starter card vs sheet (ep5 1:54:17).

**Current state.** App move Difficulty is base 2 plus zone traits; destination assets/Quality contribute nothing automatically. Master at Arms quality raise costs 1 Momentum (fallback +2 Threat) and is test-local, not scene-long or advancement-keepable; move Difficulty also ignores the keep extra-action +1 modifier that attack and target-asset forms include, so the ep5 keep/quality/subtle sequence ends at Momentum 5 where the table had 4. Enemy keep charges 2 Threat even after a subtle move set the keep cost to 0, so the free enemy keep is invalid at Threat 0.

**Proposed change.** Destination-zone asset contributions in move difficulty provenance (asset + Quality, defensive flag deciding sign); scene-scoped Quality raise with an advancement-keep path; enemy keep descriptor honouring the subtle-move zero cost.

**Priority: High** for duel/conflict-as-built validation at a second table.

**Status 2026-12-25: closed.** In dueling, wielded opposing assets in the destination zone contribute 1 + Quality to move Difficulty in provenance; a defensive asset contributes 1 − Quality (shield +1, Quality cancels). Master at Arms costs 2 Momentum (fallback +2 Threat), the raise lands scene-long on the conflict asset with an advancement-keep marker, and cancelling the declared test reverts it with the refund. All keep forms honour the subtle move's zero keep cost, enemy spend form included. The three divergence scenarios flipped to stated totals (`ap/its-ep5-asset-in-zone-move-difficulty`, `ap/its-ep5-dresden-seizes-subtle-body-keep`, `ap/its-ep5-corrin-keep-quality-subtle`). Move Difficulty does not take the keep extra-action modifier, matching the stated Difficulty 2 in the Corrin sequence.

## 67. Defeat requirement source and conflict-win talent trigger

**Evidence.** Major extended totals are GM-assigned from different ratings: Corrin 8 Battle, Dalessa 7 Justice (explicitly not Power 8), Faris 7 Truth, Aurelius 8 Duty (ep5 1:12:06–1:12:51); Dresden's total is 5 against Corrin's 8 (ep5 0:46:18). To Fight Someone Is to Know Them grants 2 bonus Momentum on a conflict win with the chosen skill, spendable immediately on information or a trait, not bankable (ep5 1:13:13).

**Current state.** Defeat requirement is combatant Skill + defensive Quality with no recorded source; totals match only when Skill is seeded with the stated total. No conflict-win trigger grants bonus Momentum; the talent's surplus menu prices a read at 1 Momentum after a test, a different shape.

**Proposed change.** Requirement provenance (skill/drive/GM-assigned, rating named) on the defeat track; conflict-end trigger descriptors granting spend-now Momentum with a restricted spend menu.

**Priority: Medium-High.**

## 68. Environmental opponent, GM trait spends, and session pool policy

**Status (2026-12-26): trait half closed, rest open.** GM Threat-spend trait creation (2 Threat, ledger reason `:create-trait`) and named character traits (fractured leg +1) are state with provenance; worm sign is a GM-spend zone trait. Environmental-opponent turn economy, grid geometry, and session-start pool policy remain unbuilt.

**Evidence.** Sandworm conflict on a 5×3 zone grid: worm sign created for 2 Threat, fractured leg +1 Difficulty, worm one action per round, GM can spend Threat to move it two zones, extra move 2 Momentum or +2 Threat (ep4 0:34:23–0:45:28). GM spends 2 Threat to add the trait "leaking fuel" (ep4 0:26:25). Session opens Threat 6 / Momentum 0 with scene decay, then a 2-Momentum GM gift because zero-Difficulty checks were under-supplied (ep4 0:11:20).

**Current state.** Zones and price forms exist; there is no environmental-opponent turn economy, no grid geometry, no named trait state for the leg or the fuel leak (scene traits come only from a 2-Momentum surplus spend), and pool gifts are ledgered awards with no session-start policy surface.

**Proposed change.** Conflict opponent kind (environmental: fixed actions/round, Threat-priced extra movement, devour zone), GM trait creation priced in Threat with scope/expiry, named character traits carrying difficulty contributions, and a session-start pool policy record (starting Threat by house type, decay, gifts with reason).

**Priority: High** — the environmental conflict form is otherwise unpinned.

## 69. Person assets and declared assets: benefit without state

**Status (2026-12-26): benefit closed, supporting pool open.** Created assets carry kind and provenance; a person asset (2 Momentum surplus spend, or declared with kind) links to a scoped −1 Difficulty benefit trait expiring next round, applicable only from its benefit round inside a conflict. Supporting-character pool/placement (gap 59) remains absent; the asset itself persists after the benefit expires.

**Evidence.** Sandworm hooks declared as an asset with no price or roll (ep4 1:34:27); sympathetic siech dweller created for 2 Momentum, benefit −1 Difficulty next round for everyone moving toward them, stacking with rocky terrain (ep4 1:36:24). Create-asset price menu recited as 2 Momentum or 2 Threat (ep4 0:50:41), and a duplicate asset created on the far side of the lights (ep2 2:02:11).

**Current state.** Created assets are character labels (or carrier-placed conflict assets); no person/supporting state, placement, scoped benefit, expiry, or declaration provenance. Gap 51/59/64 family, now with a priced person asset at a second table.

**Proposed change.** Asset record gains kind (equipment/person/intangible), placement, benefit descriptor (scoped difficulty contribution with expiry), and provenance (declared/rolled/spent, price paid).

**Priority: Medium-High.**

## 70. Advancement: reported purchases pin spend forms, not earning

**Evidence.** Ten-year timeskip, 10 AP each: Other Memory talent 9 AP with agony requirement (ep6 0:13:17), Corrin Discipline 6→7 decided on mic after the teach that drives cannot be bought (ep6 0:18:55), Aurelius Advisor (Understand) augmenting Advisor (Communicate) 9 AP reported (ep6 0:30:33), Faris Discipline skill 10 AP reported (ep6 0:31:21). Statement changes and drive rearrangement ride the same segment. Shortlist verification: purchases were mostly off-camera and reported, so this pins spend forms/prices/leftovers, not AP earning triggers.

**Current state.** Grant/spend/ledger, param-variant talents, statement history, drive rearrangement, and ambition outcome are representable and now scenario-pinned for all four characters. Earning triggers and the timeskip itself (years elapsed as a campaign event) remain unmodelled.

**Proposed change.** Timeskip/act-boundary event carrying AP grants, statement/drive changes, and ambition outcomes as one auditable bundle; earning-trigger prompts remain the open half.

**Priority: Medium** — spend side validated, earning side still unexercised.

## 71. Waived rolls, face-dance form, and non-lethal intent

**Status (2026-12-26): form closed, waive/non-lethal open.** Face Dance creates form state (a form trait mirrored on the character, replaced by a new form, cleared at scene end unless pinned, applicable as a feasibility enabler). The waived-roll record (gap 7) and non-lethal intent remain unbuilt.

**Evidence.** Move roll waived because the guard would not know, +1 Momentum for the face-dance, keep declined (ep2 1:05:25); face-dance into Aurelius and into a mother as social moves (ep4 0:21:56, 0:28:15), healing improvisation from body control (ep4 0:51:16). Non-lethal attack with an accidental-kill branch on a natural 20 (ep2 1:19:50).

**Current state.** No waive/no-roll record (gap 7), no form/disguise state, no non-lethal intent or outcome-branch state; the guard's app status is generic minor defeat. Place-asset plus a ledgered award is the representable route and is asserted as such.

**Proposed change.** Ruling record in the banked-items surface (waived test, reason, award), declared form trait with scope, and attack intent (lethal/non-lethal) recorded on the pending test without outcome-branch machinery.

**Priority: Medium.**

## 72. Talent catalog: Mind Palace, Hidden Motives, Face Dance absent

**Status (2026-12-26): closed structurally.** All three are catalog rows with closed-vocabulary effect kinds (`:recall-enabler`, `:opponent-failure-trait`, `:form`) and concise summaries, no verbatim prose. Mind Palace enables recall at the declared Difficulty (facts bought via obtain-information); Hidden Motives creates the mistaken-belief trait on opponent failure or a waived opponent roll, invalid without that trigger; Face Dance is GM-granted with grant provenance recorded on the talent. The wider talent catalog remains gap 49.

**Evidence.** Mind Palace recall at Difficulty 2 (ep2 0:25:20) and layout recall in the dark (ep2 2:05:25); Hidden Motives creates a mistaken-belief trait when an opponent fails, opponent roll waived by the GM (ep2 2:01:00); Face Dance granted by fiat in ep0 and used as identity, healing, and social leverage throughout ep2/ep4. Always Watching, Mask of Power, Voice, Master at Arms, and To Fight Someone are in the catalog with effects; these three are not.

**Current state.** Applying Mind Palace or Hidden Motives is invalid (`:talent/unknown`); no opponent-failure trigger, recall enabler, or form state exists. Gap 48/49 reconfirmed with named missing rows.

**Proposed change.** Catalog entries with closed-vocabulary effects: recall enabler (Difficulty 0 Understand, Momentum buys facts), opponent-failure trait creation, and GM-granted custom talent recorded with provenance.

**Priority: Medium-High.**


## 73. Multi-faction warfare turns and allied pools

**Evidence.** Shifting Sands E15 runs four factions (Ikshana, independents, PC-directed Harkonnens, Fremen) with initiative passing faction to faction and remote command with no asset (2:43-37:36); E18 adds an allied faction with its own last Momentum point spent on defence (8:23), "only move your own assets" (1:07), allied turns that "don't count as ours" (1:10), and a worm acting at round end. Determination is refused on a non-PC defence (E18 8:13).

**Current state.** Conflict is two-sided (`:pc`/`:enemy`) with one Momentum pool and one Threat pool. Allied-but-not-owned factions, per-faction pools and turn order, and remote command have no state.

**Proposed change.** Faction as a first-class conflict participant with side, owner/controller, pool, and turn slot; two-sided conflicts are the two-faction special case.

**Priority: High** — it is the finale pair's whole structure.

## 74. Hidden assets, scouting search, and resource income

**Evidence.** E15 Fremen assets are hidden until scouted (25:21); searching costs 2 in colossal zones and 1 elsewhere (18:34), revealing fighters, sappers, a 3-load spice blow, and a worm-rider across two scout turns; a dropped harvester harvests one load per turn with a worm chance, no action cost (37:51). E18 strands harvesters and counts loads aloud (2:01, 29:39).

**Current state.** Assets are visible state; obtain-information spends can label a search, but searched-zone state, hidden reveal, secret GM rolls, and passive resource income do not exist.

**Proposed change.** Hidden flag plus searched state per zone with trait-priced search descriptors; resource tracks with per-turn income and hazard as banked items.

**Priority: High** for warfare-scale play; Medium otherwise.

## 75. Asset speed, normal move, and grid adjacency

**Evidence.** E15 thopter and carryall move two zones baseline, 2 Momentum for a third (4:59, 12:16, 35:30); a normal move exists beside subtle/bold, and its failure grants no enemy shift (49:33-50:12); diagonal movement is allowed on the 3x3 grid.

**Current state.** Move path is one zone, or two with `:extra-zone?` at 2 Momentum; approach must be `:subtly` or `:boldly`; adjacency is graph edges with no geometry.

**Proposed change.** Asset speed as data, `:normally` approach with no keep discount and no failure shift, optional grid coordinates deriving adjacency.

**Priority: Medium-High.**

## 76. Trait and asset die economy in conflict

**Evidence.** E15 Passive Scrutiny automatic success restricted to once per conflict, converted to a Determined trait on the thopter granting a die across turns (13:57-15:00); Sappho asset grants a die for a few turns; a personality trait lowers Difficulty (28:09); the overclocked complication is +1 Difficulty removable only by the whole team's action (27:26), beside the 2 Momentum/2 Threat buy-off declined twice (17:16, 41:31).

**Current state.** Named traits and banked complications exist; once-per-conflict talent budgets, trait-on-asset die grants with duration, and team-action complication removal do not.

**Proposed change.** Trait records gain die-grant effect kind and remaining-duration; talent uses carry a per-conflict budget; complication removal gains an action-cost descriptor row.

**Priority: Medium-High.**

## 77. Environmental opponent round economy

**Evidence.** E18 worm ends rounds in harvester zones, random target proposed and declined for GM fiat (13:08-14:01), thumpers redirect it by owed-aid declaration with no roll or price (16:23-19:28), worm moves south at round end (23:49). E15 harvester worm chance per turn (37:51).

**Current state.** Extends gap 68: no environmental actor, round-end move, target selection, or owed-aid expenditure state.

**Proposed change.** Environmental combatant with round-end descriptor rows (move, target, redirect) priced or fiat-labelled, never silent.

**Priority: Medium.**

## 78. One asset move per turn; free attach/detach

**Evidence.** E15 teach: "You move one asset" per turn, characters attached to assets, attach/detach in the same zone costs no action (4:09-4:26). Naive E15 M1 guessed exactly this limit.

**Current state.** **Closed (Batch C Cluster A, 2026-12-29).** `:asset-moves-this-turn` and `:asset-move-limit` (default `1`) live on `:conflict`; a second move in the same turn rejects with `:conflict/asset-move-limit` unless priced `:extra-move-payment` (`:momentum` or `:threat`, **2 Momentum**, or **1** under `:remote-command? true`, surfaced by `:extra-move-momentum`) is paid through `apply-prices`, while same-zone attach/detach stays free and turn/round/initiative transitions reset the counter. Verified by `ap/ss-e15-one-asset-attach-zone-traits-gap`.

**Proposed change.** Landed in Cluster A.

**Priority: Medium-High (Closed).**

## 79. Commanded-unit defeat math

**Evidence.** E15 commanded unit: overcome the commander's Discipline 5 as HP, every success worth 2 points, 3 successes destroys it; opposed 5 v 5 is a standstill, unit intact (43:56-48:41). Quality 1 would add a die, negated by complication.

**Current state.** Attack defeat track is Skill + defensive Quality with points 2 + attacking Quality; target-asset removal is outright on success; ties are plain failures with no standstill state. Asserted by `ap/ss-e15-commanded-unit-standstill-divergence`.

**Proposed change.** Commanded-unit combatant kind with commander-skill requirement and points-per-success, tie recorded as standstill.

**Priority: Medium-High.**

## 80. Subtle-move third die; raised keep cost paid in bonus successes

**Evidence.** E18 subtle move rolls 3 dice at Difficulty 2 (4:27-5:19; rule stated E17); enemy keep cost raised +2 by talent (E16), paid as 1 spare success + 1 Threat with Threat audited at 1, warning adds Difficulty paid the same way (19:28-22:23). E15 keep ladder: free after subtle, 2 Momentum standard, +2 Threat offered and declined twice.

**Current state.** **Closed (Batch C Cluster A, 2026-12-29).** RAW subtle moves zero Keep Initiative cost only; `:subtle-step` makes the **first purchased extra d20 free** via explicit `:test/apply-talent` on sneaking (`:move`) or `:subtly` moves, consuming slot `0` of `[1 2 3]` so the next extra die costs `2` (max 3 extra total; verified by `ap/ss-e18-saba-subtle-retreat-third-die-gap`). Raised Keep Initiative uses a real side-scoped `:fresh-momentum` balance (no phantom `:bonus-successes`, zero double-spend, PC Momentum untouched on enemy rolls, enemy remainder banks to Threat on window close) and a single multi-price `apply-prices` pipeline with auto-derived `:keep-mixed` (`:table-divergence? true`, verified by `ap/ss-e18-raised-keep-mixed-payment-divergence`, Threat 1 → 0 and PC Momentum 0).

**Proposed change.** Landed in Cluster A.

**Priority: High (Closed).**

## 81. Allied-faction Momentum, interference, vehicle cargo

**Evidence.** E18 allied faction spends its last Momentum on defence, bomber interference die rolls 20 with complication unmanifested, equal successes 2 v 2 take out a carryall which drops a 3-load harvester (7:20-9:30); carried-by-other-faction harvester is shift-immune (23:07-23:14).

**Current state.** One Momentum pool, no interference-asset complication route, no vehicle defeat track or cargo state, shift has no carrier-faction immunity. Extends gaps 61/63/64/73.

**Proposed change.** Faction pools (gap 73), interference as a banked complication source, cargo as carrier placement with drop on defeat.

**Priority: Medium-High.**

## 82. Determination +1 automatic success (table policy)

**Evidence.** E18 Determination spent for one automatic success after season-expiry pressure stated aloud (8:11, 25:56); Garblag b1-s4 "make it four by spending a determination" from 3 successes (2:32:44-2:33:59). Third table form beside Inherit +2 and Kanly automatic-1 die.

**Current state.** **Closed (Batch C Cluster A, 2026-12-30).** Party `:pool-policy {:determination-form ...}` dispatches via `determination-strategies` (`:plus-two-aligned` default, `:plus-one` opt-in marked `:table-divergence? true`, `:convert-die-auto-one` opt-in marked `:table-divergence? true`). Under the 2026-12-30 rulings, every Determination spend (all policies and Determination `:reroll`) requires an aligned Drive statement (`[:statement :ruling] = :applies`), multiple Determination spends on one test are allowed, and post-roll `:test/convert-die` rejects already-rerolled dice (`:test/die-already-rerolled`). Pre-roll conversion routes through dedicated `:pending-conversion` (no placeholder successes), post-roll conversion runs in `:rolled` (`evaluate-test`), and non-PC actors are rejected with `:determination/non-pc-actor` (RAW). Verified by `ap/ss-e18-determination-plus-one-divergence` (total 6) and `ap/garblag-b1s4-determination-plus-one-divergence` (total 4).

**Proposed change.** Landed in Cluster A.

**Priority: Medium-High (Closed).**

## 83. Driven regain, Determination convert-a-die, talent effect kinds

**Evidence.** Kanly ep2 Caelan spends Determination three times: preload automatic 1 converting a rolled 20 so no complication (0:21:54-0:24:02 — transcript verification note: confirm whether declared pre-roll or converted post-roll), strike critical with Driven regain (0:51:06-0:55:35), Prana-Bindu critical on a stated 17 with no regain stated (1:05:37-1:07:07). Driven regain is 1d20 at or under Discipline, twice stated. Passive Scrutiny free question on entering a scene, Subtle Step first extra die free, Crysknife Master Momentum-on-success (table/custom talent), Slow Blade Momentum-only ignore enemy asset, Prana-Bindu as free enabler alongside priced reroll.

**Current state.** **Closed for rulebook talents & engine effects (Batch C Cluster A, 2026-12-30); Crysknife Master data entry deferred to `#3`.** Added pre-commit `:rolled` phase (`:test/roll` → `:test/convert-die` / `:test/reroll` → `:test/commit`) sharing pure `evaluate-test`, `:convert-die-auto-one` (dedicated `:pending-conversion` + `:rolled` conversion requiring aligned statement and un-rerolled die, clearing rolled-20 complications with `0 <= die-idx < n` bounds check), `:test/driven-regain` (1d20 <= Discipline, capped at 3, one roll per Determination point spent including prepaid `:automatic-1`), and flat `talent-effect-handlers` for `:scene-free-question` (`:passive-scrutiny`, `:scene/free-question`, 1/scene resetting on `:pool/end-scene`), `:free-bonus-die` (`:subtle-step`, first purchased extra die free), `:ignore-enemy-asset` (`:slow-blade`, Momentum-only melee attack), dual-effect `:pranabindu` (`:enabler` + `:reroll` with optional single-die `:die-idx`), and `:momentum-on-success` (with optional `:weapon-label` guard). `:crysknife-master` is kept out of rulebook `datasets/dune.edn` pending layered datasets (`#3`). Verified by `ap/kanly-ep2-determination-converts-twenty-driven-gap` and `ap/kanly-ep2-pranabindu-enabler-determination-seventeen-gap` (`ap/kanly-ep2-crysknife-master-momentum-on-success-gap` stays a data-layer gap pending `#3`).

**Proposed change.** Landed in Cluster A (Crysknife Master data entry tracked under `#3`).

**Priority: High (Closed; Crysknife Master data deferred to #3).**

## 84. Espionage contest as plain tests; architect asset handoff

**Evidence.** Kanly ep2 espionage combat framed as a contest with no zones, initiative, or defeat track; Baron disarm Difficulty 4 exactly met with complication bite and Poisoned trait; gola does not stop after a successful strike; Quality 1 blade enables without plain-test effect or Momentum refund (0:43:23-0:55:35). Mind Palace Difficulty 0 recall, Sappho improvised extra die, surplus called equivalent to four successes, investigator asset handed between owners (1:21:57-1:29:27). Garblag volunteer escalation/complication to reduce Threat is taught with no amount (0:06:31-0:11:48).

**Current state.** Plain tests, named traits, and recall enabler represent the pieces; notable non-stop, Quality in plain tests, consumable adjuncts, asset owner handoff outside conflict, and volunteer-to-reduce-Threat do not exist. Extends gaps 51/61/64/67.

**Proposed change.** Attack intent and defeat progress outside conflict, asset transfer command with provenance, volunteer descriptor rows with stated amounts required.

**Priority: Medium.**

## 85. Mixed conflict type declaration and breakdown

**Evidence.** Garblag b1-s4 mixed skirmish/espionage/intrigue declared, run initially as espionage, breakdown conditional and never formally re-declared on mic (0:13:02-0:13:28), though fighting erupts later.

**Current state.** Conflict type is one keyword; no secondary types or breakdown transition. Naive M1 overstates the transcript as a breakdown event and stays red; Batch C gap-asserts the declaration only.

**Proposed change.** Primary plus secondary conflict types with a breakdown command preserving zones, assets, and tracks.

**Priority: Medium** — single-table evidence.

## 86. Post-resolution die purchase; rerolled complication retained

**Evidence.** Garblag b1-s4 Prana-Bindu hearing: Difficulty 4, dice 1+10+14 = 3 successes, reroll 14 to 20 complication, GM allows buying another die after the roll for 1 Threat, extra die 10 makes the fourth success, complication retained (0:59:53-1:03:16).

**Current state.** Pending test buys dice before resolve; post-roll purchase is invalid, asserted by `ap/garblag-b1s4-pranabindu-hearing-postroll-threat-die`.

**Proposed change.** GM-discretion post-resolution die descriptor, priced in Threat, labelled as discretion in provenance, complication state unchanged.

**Priority: Medium-High.**

## 87. Distributed-success allocation

**Evidence.** Garblag b1-s4 leader roll dice two 6s = 4 successes distributed 1 to self, 3 across everybody else so allies converge on time (1:25:19-1:26:44); excess successes converted to +10 minutes each earlier (1:19:02-1:20:31).

**Current state.** Group/ally dice pool successes into the lead total and surplus banks as Momentum; allocation to named actors or time has no state.

**Proposed change.** Surplus spend descriptor allocating successes to named participants or a clock, ledgered per recipient.

**Priority: Medium.**

## 88. GM Threat spend as consequence-severity escalation

**Evidence.** Garblag b1-s4 rescue roll 2 successes; GM spends 2 Threat not to cancel successes but to mangle Morgan's leg, tourniquet and prosthetic follow (2:43:57-3:00:41). Apricot asset price negotiated 1 versus 2 Momentum by scale in the same episode (0:25:09-0:25:41).

**Current state.** Threat debit and pinned wound trait are representable; price-to-severity mapping and narrative-purchase price rationale have no state. Extends gaps 44/53/57.

**Proposed change.** Consequence-escalation descriptor rows with severity labels; narrative purchases record negotiated price rationale.

**Priority: Medium.**

## What Batch C does not evidence

Delve generation, macro travel, house creation in play, and AP earning triggers remain unexercised. E15 contains no Determination mention; E18 has one Determination spend and two refusals, correcting the shortlist's plural. Kanly ep2 M1 teach/demo and Garblag apricot negotiation are counters/gap evidence without scenarios. Keep Initiative price ladder is now pinned across tables: free after subtle everywhere, 2 Momentum standard, +2 Threat form declined at Shifting Sands, raised +2 paid mixed at E18, Kanly 1 Momentum remains the outlier (gap 56).


## What Batch B does not evidence

Delve generation, macro travel, house creation in play, supporting characters, and AP earning triggers. Enemy seize declined (ep5 1:30:43) and the ep4 "defeat one, two, or three" line (2:11:02, dialogue fiction) are recorded without scenarios. Keep Initiative price at this table is the app price (2 Momentum, free after subtle, +2 Threat form); gap 56's Kanly price of 1 remains the outlier. Determination audit at ep2 2:20:41 confirms spend-then-challenge-to-regain as the lifecycle the pending test implements.



---

## Bookkeeping counters — standing scoreboard

Adopted 2026-12-23. Legacy bookkeeping cost is a core concept: state and prices living in heads and hash marks instead of in the tool. Every newly mined episode is scored on five counters, each observable in a transcript with timestamps, so episodes score the concept instead of illustrating it:

1. **Verbal audits** — pool/state totals recited aloud to re-establish them.
2. **Retro-reconstructions** — forgotten gains, unknown counts, numbers re-derived from memory.
3. **Price/menu recitations** — spend options or prices stated aloud before a decision.
4. **Rule lookups / teach pauses** — book consulted or rule re-taught mid-resolution.
5. **Owed items carried** — banked complications, questions, deferred creation slots still open at episode end.

Counting rules: one count per distinct timestamped instance; recurring recitation of the same price in one decision counts once. Scores below for already-mined episodes are **lower bounds (≥)** reconstructed from the timestamped evidence recorded in gaps 1–58, not a recount of the transcripts; Shifting Sands rows are scored during extraction from edited audio, so they are floors. "—" means no instance recorded in the evidence, not proven absence.

| Episode | Audits | Retro | Prices | Teach | Owed | Note |
|---|---:|---:|---:|---:|---:|---|
| Apostates ep0 (creation) | — | — | ≥1 | ≥3 | ≥3 | House-trait price; talents/assets/ambition deferred off-camera (gaps 37–41) |
| Apostates ep1 | — | — | — | ≥4 | ≥2 | Pools deferred all episode; two complications banked (gaps 1–8) |
| Apostates ep2 | ≥1 | ≥1 | ≥2 | ≥3 | ≥1 | Forgotten +2 Momentum; spend menu taught mid-roll; banked question (gaps 9–16) |
| Apostates ep3 | ≥1 | ≥1 | ≥1 | ≥2 | ≥1 | Pool retro-audited to Momentum 5; crit self-corrected (gaps 17–23) |
| Apostates ep4 | ≥1 | — | ≥2 | ≥1 | ≥1 | Verbal pool audit; statement mispriced in Momentum (gaps 24–30) |
| Apostates ep5 | — | — | ≥1 | ≥1 | ≥1 | Complication activation needed chat reminder (gaps 31–36) |
| Apostates ep16 (finale) | — | — | ≥2 | ≥1 | — | Pool spends as narrative purchases at climax (gaps 42–46) |
| Inherit the Sand ep0 | — | — | ≥1 | ≥3 | ≥2 | Mandatory-talent choices; ambition/hand-off deferred (gaps 47–52) |
| Inherit the Sand ep9 | ≥3 | — | ≥3 | ≥1 | ≥1 | Verbal audit before nearly every roll; prices negotiated aloud (gaps 53–55) |
| Garblag Kanly ep7 (finale) | — | — | ≥2 | ≥1 | ≥1 | Conflict machinery present and working; costs are price divergence, wound state, refresh lifecycle (gaps 56–58) |

| Shifting Sands E01 | 5 | 2 | 6 | 6 | 3 | Supporting-character prices; trait on a card; Kathan talent deferred (gaps 59–61) |
| Shifting Sands E02 | 6 | 2 | 8 | 7 | 2 | Skirmish unresolved into E03; buy-off menu; decay discovered after the fact (gaps 60/62/63) |
| Shifting Sands E04 | 5 | 2 | 6 | 5 | 2 | Difficulty ledger re-derived aloud; blackmail asset still owed (gaps 59/63/64) |
| Shifting Sands E05 | 5 | 3 | 7 | 4 | 2 | Spy reduction forgotten; keep-initiative price corrected 1 → 2 (gaps 60/64) |
| Inherit the Sand ep2 | ≥9 | ≥4 | ≥12 | ≥10 | ≥3 | Conflict taught from scratch; producer arbitrates Momentum audit (2:19:36); banked complications and hostage carried out (gaps 65/71/72) |
| Inherit the Sand ep5 | ≥10 | ≥4 | ≥14 | ≥10 | ≥2 | Duel Difficulty/quality prices recited per move; enemy seize declined; compelled attack owed into next round (gaps 65–67) |
| Inherit the Sand ep4 | ≥12 | ≥5 | ≥16 | ≥12 | ≥3 | Worm zone conflict; pool audit before most moves; fractured leg and leaking fuel carried (gaps 65/68/69) |
| Inherit the Sand ep6 (advancement segment) | ≥4 | ≥2 | ≥4 | ≥3 | ≥1 | 10 AP recounted per character; Aurelius purchase forgotten then recalled; 1 AP leftovers (gap 70) |

| Shifting Sands E15 | ≥7 | ≥5 | ≥11 | ≥12 | ≥6 | Warfare turns, hidden assets, pool arithmetic unreconciled (gaps 73-79) |
| Shifting Sands E18 (finale) | ≥6 | ≥5 | ≥10 | ≥9 | ≥3 | Edited 35-minute finale; multi-faction pools, mixed keep payment, Determination +1 (gaps 73/80-82) |
| Garblag Kanly ep2 | ≥7 | ≥6 | ≥10 | ≥11 | ≥5 | Determination chain x3, Driven regain x2, conflation correction opens episode (gaps 83-84) |
| Garblag b1-s4 | ≥8 | ≥5 | ≥10 | ≥7 | ≥3 | Mixed conflict, post-roll Threat die, distributed successes, leg wound owed (gaps 85-88) |

Falsification shape: a conflict- or delve-heavy episode with low counters weakens the thesis that bookkeeping, not missing machinery, is the legacy cost; high counters in an episode whose machinery is fully present strengthen it. Kanly ep7 is the first such data point. The counters also give the pool-ledger build a before/after measure: same counters, app-assisted table, per `docs/gm-usability-test.md`.
