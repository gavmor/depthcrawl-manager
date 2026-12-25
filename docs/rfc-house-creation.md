# RFC: House Creation — The First Hour Gets a Record

Status: implemented 2026-12-25 (this RFC and the implementation land together; see §9 for what shipped and the caveats that remain). House creation is the largest remaining gap by a wide margin: it is house-first in every recorded creation session — Apostates ep0, Inherit the Sand ep0, Garblag b2-s0, Shifting Sands E00–E01 — and absent in-app (gaps 37/47, both High). Session zero's first hour, and the fiction's central object for the whole campaign, has nowhere to live. This RFC gives it a record, a command surface, and a place in Setup & Party, reusing the mechanisms that already work: accumulating validation with a missing-items checklist, descriptor rows for priced application, explicit dice recorded with their results, and deferrable fields as owed items. No new tab, no new mode, no house-warfare engine. The house is created the way characters already are — a draft that tolerates being unfinished, because at both recorded tables it was.

## 1. Evidence

Two session zeros are pinned as scenarios; two more corroborate in the inventory. Apostates ep0 (0:15–0:52) chooses house type first — Nascent, Minor, Major, Great; the table picks a newly-elevated Major — then one primary and two secondary domains, with shipbuilding imposed as a must-have by the GM's story hook, then house traits Industrial (domain) and Hospitable (reputation), each applicable to a character for 1 Momentum for an extra d20 for the scene. Homeworld, name, banner, and moons follow; enemy houses are generated last, attitude rolled on a d20 — dislike, rival, loathe, kanly equally likely, roll 6 = Rival — producing a major-house rival and a minor-house enemy. The homeworld system is randomized with d4/d6/d10/d20/d100 (16 celestial bodies recorded) because the table explicitly prefers fate over choosing: "things we wouldn't have thought of."

Inherit the Sand ep0 independently reconfirms the shape and varies the details. The GM fixes House Minor: one primary and one secondary domain, chosen broad-then-granular — artistic/machinery narrowed to set design (primary), espionage narrowed to information and secrets (secondary), the secondary explicitly the contested one that guarantees enemies. House traits Meticulous (domain) and Elusive (reputation), each usable to lower Difficulty. Name (House Houdin) and banner (stylized H/butterfly) are chosen late; homeworld is skipped — "you won't be there" — and motto, ruler, consort, and heir are deferred into character creation. No enemy-house generation at all. The deferred half is normal: a house record must tolerate named-but-unfinished fields, and every field must be independently deferrable as an owed item (gaps 47/52).

Around the house sit the per-character attachments (gap 39): family relationship, house role (employee vs family; spymaster, warmaster, treasurer), Decuma-style relationship cards — one interparty, one NPC, answered aloud — and secret top-three loyalties (house, faction, ideal/person) written for the GM and explicitly expected to change. And the trait stack (gap 50): house traits under archetype trait, faction trait, and reputation trait, taught as possibility gates plus Difficulty shifters. Creation is asynchronous and unfinished at session's end at both tables (gaps 40/52); the checklist shape the app already has for characters is the right shape for the house.

Values the corpus does not state, which this RFC must not invent silently: Nascent and Great domain counts (only Major 1+2 and Minor 1+1 are stated); the Apostates domain names beyond shipbuilding, and its house name, homeworld, and banner; enemy-attitude band boundaries (only 6 = Rival among four equally likely attitudes); the Inherit Difficulty-reduction amount for house traits (contrast Apostates' priced 1 Momentum for an extra d20 — two application forms are on record); starting Threat by house type (gap 68 proposes the policy record, no values stated).

## 2. Design-language constraints

House creation lives in Setup & Party, above character creation, because that is the order the tables did it in and the order the tab already implies. It is between-session work, so nothing here appears in Delve or Conflict except the house traits' priced application rows inside the pending test, where the moment of use already lives. Tabs navigate and never act, so no House tab. Buttons name verb and price: applying a house trait is two labelled descriptor rows — "Apply Industrial (1 Momentum, +1 die)" and "Apply Industrial (Difficulty -1)" — because two tables evidenced two forms and the choice between labelled rows is how this app records a price-form divergence instead of forking on it. One loud primary per surface: START CAMPAIGN stays the launchpad's primary; house creation has no primary, because finishing a house is not a commit the fiction can fail. Clearing a house is destructive and takes confirm gravity. Toggles remain reversible booleans: the contested-domain flag and the secret-loyalty flag are checkboxes because unchecking them costs nothing; everything else is a field, a combo, or a priced button. Disabled rows carry reasons; irrelevant rows hide. Projections declare consequence through `kit.ui-facade` constructors and the grep gate applies unchanged. The existing header "House banner" livery cycle is presentation, not state; the house record's banner is fiction text, and the two are not conflated — the projection keeps them in separate keys so neither shadows the other.

## 3. The house record

The house lives in party state as `:house`, beside the roster it belongs to, so the trait stack, the pending test, and campaign save/load reach it without a new bounded context. Campaign saves surface it at the top level next to `:roster` and `:pools`, and old saves load with `:house nil` — no house is a legal state, because a delve can start before session zero finishes. The record is a draft by construction:

```edn
{:name "Houdin"                 ; "" until named, late is normal
 :type :minor                    ; :nascent :minor :major :great, or nil
 :domains [{:role :primary :field :machinery
            :specialty "Set design" :contested? false}
           {:role :secondary :field :espionage
            :specialty "Information and secrets"
            :contested? true}]
 :traits {:domain "Meticulous" :reputation "Elusive"}
 :homeworld {:name "" :description "" :system nil}  ; deferrable
 :banner {:description "Stylized H / butterfly"}
 :motto "" :ruler "" :consort "" :heir ""
 :enemy-houses [{:id :enemy-1 :name "" :type :major
                 :attitude :rival :attitude-roll 6 :notes ""}]
 :next-enemy-id 2}
```

Domains record broad field plus granular specialty, because that is how the second table chose them; the field comes from a dataset list, the specialty is free text, and either may be blank while the other is filled. The contested flag marks the secondary domain that guarantees enemies. Traits are exactly two slots, domain and reputation, because both tables produced exactly those two; the character's own reputation trait stays a separate field and is never overwritten by the house's. Homeworld carries name, description, and an optional generation record (§6); banner is a description, not an image. Motto, ruler, consort, and heir are plain deferrable text. Enemy houses are a list, because Apostates generated two and Inherit generated none; each carries its own type, attitude, the explicit roll that produced it, and notes.

Validation accumulates like character validation and never blocks play. The checklist asks for: a type; exactly one primary domain with field and specialty; as many secondary domains as the type allows, each with field and specialty; both traits; a name. Everything else — homeworld, banner, motto, ruler, consort, heir, enemy houses — is owed, listed but not required, because the corpus shows tables skipping or deferring each of them. A house with an empty checklist is `:complete`; otherwise it is a draft with missing items, and the missing-items list is the owed-items surface for the house (gap 52), grouped with per-character owed items in the projection. Changing type never deletes domains: a Major demoted to Minor keeps both secondaries and the checklist flags the excess, because silent data loss is worse than an honest flag.

Domain counts by type are dataset data. Minor (1 primary + 1 secondary) and Major (1 + 2) are stated. Nascent (1 + 0) and Great (1 + 3) are structural placeholders extending the stated pattern by one step in each direction, labelled as placeholders in the dataset so a table with the book can correct them in data, not code.

## 4. Commands

House commands are `:house/*`, routed with the party commands, each returning the usual valid/invalid contract with structured reasons and leaving state untouched on invalid. The surface is deliberately boring — fields, slots, and lists, mirroring character creation:

| Command | Effect |
|---|---|
| `:house/create` | Seed an empty house draft (invalid if one exists) |
| `:house/clear` | Remove the house record (destructive; confirm in UI) |
| `:house/set-field` | `:name`, `:type`, `:motto`, `:ruler`, `:consort`, `:heir` |
| `:house/set-domain` | Set domain slot by index: role, field, specialty, contested |
| `:house/add-domain` / `:house/remove-domain` | Grow/shrink the domain list |
| `:house/set-trait` | `:domain` or `:reputation` trait label |
| `:house/set-homeworld` | Name/description, independently deferrable |
| `:house/generate-homeworld` | Explicit dice in, system record out (§6) |
| `:house/set-banner` | Banner description |
| `:house/add-enemy` / `:house/set-enemy` / `:house/remove-enemy` | Enemy-house list |
| `:house/roll-enemy-attitude` | Explicit d20 in, attitude recorded with the roll |
| `:house/set-role` | A character's house role + family relationship |
| `:house/add-relationship` / `:house/set-relationship` / `:house/remove-relationship` | Relationship cards on a character |
| `:house/set-loyalties` | Ranked top-three loyalties, secret flag, history appended |

Unknown types, fields, domain fields, and out-of-range dice are invalid with reasons, never coerced. Loyalties keep history: setting a new top three appends the previous ranking to `:loyalty-history`, because the corpus says loyalties are expected to change and the change is the story. Secret loyalties are marked `:secret?` and projected with a GM-only label; the GM screen is the only screen, so secrecy here is a label discipline, not an access control.

## 5. House traits in play

House traits join the derived trait stack: `effective-traits` gains the two house traits under role, faction, and reputation traits, derived from party state, never copied onto characters — clearing the house leaves no orphan trait, exactly as clearing a faction does. Application is priced descriptor rows in the declared phase of the pending test, relevant only when the house has a named trait, one pair of rows per trait:

- **Extra die form (Apostates):** "Apply Industrial (1 Momentum, +1 die)" — buys a bonus die through the same priced-op machinery as the bonus-die menu, ledgered with the trait named in the label and source, refundable on cancel like every declared-phase purchase.
- **Difficulty form (Inherit):** "Apply Meticulous (Difficulty -1)" — a difficulty contribution of -1 with the trait as provenance, removable like other contributions. The amount is -1 because the corpus does not state it and -1 is the trait-stack's ordinary shift; the row label states the amount so a table that reads it differently sees the assumption instead of inheriting it silently.

Both forms are offered for both traits. That is the labelled-rows discipline: the divergence stays visible as a choice, and neither table's form is translated away. Enabler use — a trait making an action possible — already exists as feasibility state on the declared test; the trait picker naming the justifying trait in the test record is the remaining gap-50 slice and is not faked here.

## 6. Generation tables

Enemy attitude and homeworld generation are dataset tables with explicit dice, recorded into the house record — the same mechanism as delve generation, dice in the command, never rolled inside the core. Attitude bands are dataset data: four equally likely attitudes over a d20. The band boundaries (1–5 dislike, 6–10 rival, 11–15 loathe, 16–20 kanly) are the unique equal-width reading consistent with the stated 6 = Rival, and are labelled in the dataset as inferred, correctable in data. The roll is stored beside the attitude so the record shows its provenance; re-rolling overwrites both, visibly.

Homeworld generation records the dice the table rolled and the system they produced: moons, celestial bodies, habitable planets, day and year length, continents, landmass. The dataset carries placeholder bands for each; the one stated result (16 celestial bodies) is reproducible from the recorded dice in the acceptance scenario. Generation is optional and repeatable — Inherit skipped the homeworld entirely, and the record tolerates that as an owed item rather than a hole.

## 7. Dataset placeholders

The dataset gains a `:house` section under the same discipline as talents: structural placeholders with concise functional summaries, no verbatim rulebook prose, transcribed content strictly local-only. It carries house types with domain counts and summaries, broad domain fields with example specialties (the corpus's own: set design under machinery/artistic, information and secrets under espionage, shipbuilding), enemy-attitude bands, and homeworld generation bands. Schema validation checks the section when present — distinct ids, domain counts sane, attitude bands covering 1–20 without gaps — accumulating errors like every other section. A dataset without `:house` still loads; house creation then offers free-text fields with no type or domain vocabulary, degraded honestly rather than crashing.

## 8. Observation laws and acceptance

New observation laws, checked over projections: the house checklist in Setup agrees with the house record (missing items are exactly the unfilled required slots); house traits in the character sheet's trait stack are exactly the house record's two traits; every house-trait descriptor label's price equals the ledger movement its command writes; owed items list every deferred house field and no filled one. Acceptance flips the four absence-asserting gap scenarios into positive ones asserting the stated values — Major with 1+2 domains including shipbuilding, Industrial and Hospitable applied at 1 Momentum; roll 6 recorded as Rival with a major rival and minor enemy; Minor Houdin with set design and information/secrets, Meticulous and Elusive, H/butterfly banner, homeworld and motto and heir owed; relationship cards one interparty and one NPC with ranked secret loyalties — each carrying provenance distinguishing stated values from reconstructed ones. The naive ledger has no house entries, so nothing there reclassifies; that absence is itself recorded, since house creation was never packeted for a blind author.

## 9. What shipped, and caveats

Shipped with this RFC: the house record, command surface, checklist, and owed items; Setup & Party house section above character creation, through facade constructors; house traits in the derived stack with both priced application forms; enemy houses with explicit attitude rolls; homeworld generation with explicit dice; relationships, house roles, and ranked loyalties with history; dataset `:house` placeholders with schema validation; flipped acceptance scenarios with provenance; observation laws; user-guide and gaps updates. Caveats, honestly: Nascent and Great domain counts are placeholders extending the stated pattern; attitude band boundaries are inferred from 6 = Rival; the Difficulty form's -1 is unstated in the corpus and labelled in the row; starting Threat by house type (gap 68) is recorded nowhere because no values are stated — the type summary names the policy question instead of answering it; architect-scale house play (the house as a shared character) remains absent, as does the trait-picker provenance slice of gap 50. House warfare was not evidenced as a mechanic at either table and is not invented here.
