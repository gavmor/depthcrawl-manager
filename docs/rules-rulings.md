# Rules rulings

What the engine does where a rule was in question, and why. Check this before changing
any behaviour listed here.

Page numbers are PDF pages of the Core Rulebook (`dune_digital_20-1-22`); printed
pages are about 9 lower.

- **Book**: the text decides it.
- **House**: the text is silent; we chose.
- A table that played otherwise gets a `:pool-policy` variant marked as table
  divergence. Actual-play (`ap/*`) scenarios keep the numbers observed at the table;
  do not rewrite them to fit a new default.

## Momentum, Threat and Determination

| Topic | Ruling | Basis | Status in code |
|---|---|---|---|
| Allied NPC and the group pool | Uses it only if the players agree. | Book, p249: "they can only use Momentum from the group pool if the players agree to it". | Implemented. |
| Unagreed ally's own Momentum | She may spend what her own test generated, before the test closes. The rest is lost. | House: only the group pool is restricted. | Not implemented: she can spend nothing (#15). |
| NPC Determination | NPCs have none; 3 Threat buys the benefit. | Book, p249. | NPC route in #23. |
| Determination automatic success | One die in the pool is a 1 and is not rolled. | Book, p166: "considered to have rolled a 1, and does not need to be rolled". | The "+2" path rolls every die (#25). |
| Drive statement for NPC Determination | Required. | House: the text does not say. | Implemented in #23. |
| Several Determination spends on one test | Allowed; each needs an aligned statement. | House: no limit is stated. | Implemented. |
| Determination extra action | Allowed even after keeping the initiative. | Book, p166. | Grant exists; not re-checked against this rule. |

## Skill tests

| Topic | Ruling | Basis | Status in code |
|---|---|---|---|
| Buying dice | Before the roll; at most three bonus dice. | Book, p161. | Implemented. |
| Buying a die after the roll | Not a rule. Opt-in house variant at the 1/2/3 ladder and cap. | Book, p161 (timing); House. Price is the owner's open call. | #24, #20. |
| Re-rolls | A die is re-rolled at most once, whatever the source. | Book, p151. | Implemented. |
| Succeed at a cost | No Momentum may improve that result, banked included. | Book, p163: "Momentum cannot be spent to improve the result of a skill test that succeeded at a cost". | Not enforced (#26). |
| Extended tasks | A passed test scores 2; Momentum adds points. | Book, p168. The rate of 1 point per Momentum comes from the Wormsign quickstart and has not been checked against a local copy. | 1 per Momentum (#24). |
| Splitting successes across tracks | Not a rule. Opt-in variant only. | Book gives no such spend. | #24, #21. |
| Spending Threat to worsen a consequence | No such spend. Use a trait or a narrative change. | Book gives no such spend. | #22. |

## Conflicts

| Topic | Ruling | Basis | Status in code |
|---|---|---|---|
| Keep the Initiative extra action | +1 Difficulty on **any** test in it, moves included. | Book, p174: "adding +1 Difficulty to any test they attempt". | Move tests omit it (#23). |
| Keeping it twice running | Not until an enemy has taken a turn. | Book, p174. | Implemented. |
| An ally taking a turn | No player character loses theirs; everyone acts once a round. | Book, p174. | Implemented in #23. |
| Ordinary movement | No test. Subtle and bold movement need a Difficulty 2 test. | Book, p175. A quick-reference sheet reads otherwise; the chapter wins. | #24. |
| Subtle success | Keeping the initiative costs 0. | Book, p175. | Implemented. |
| Failed subtle or bold move | No Keep, no extra movement, one enemy asset may move a zone. Your own asset stays. | Book, p175; the last sentence is House. | Implemented. |
| Fast and immobile assets | One extra zone; cannot move. | Book, p191. | #24. |
