# State Machine: Fight (Benten's Labyrinth)

One fight against one enemy (room enemy, elite or boss), or a review, exam or archive round against the training dummy. Formalized from the hand-drawn version of 20.11.2026, updated on 21.12.2026 with the lessons from the first build.

## Who owns what

- **`Fight` (core)** holds the states `AWAITING_ANSWER`, `ANSWER_SCREEN`, `WON` and `LOST` and gets four calls: `submit(answer)`, `timeout()`, `skip()` and `continue_after_answer()`. It decides how much time the current question gets (`time_limit()`: the question's limit, changed by the boots or a trap room) and keeps the first result of every question (`FIRST_TRY`, `SECOND_TRY`, `FAILED`, `SKIPPED`). A timeout counts as `FAILED`.
- **The fight screen** shows the intro ("A … appeared!") before the first question, counts the time down, pauses the countdown during cut-ins (VIS-11) and calls `timeout()` at 0. `Intro` in the diagram is therefore a state of the screen, not of `Fight`.
- **Review, exam and archive** run the same machine with failure cost 0 (SRS-16). The hero's HP never drops, so `Lost` cannot be reached.
- **At the end** the fight screen hands `first_results` to `GameFlow`, which records them and opens the result screen (see `architecture.md`, section 6).

Notation on transitions: `event [guard] / action`. The diagram uses short labels (for example `enemy −1` means the enemy takes 1 damage); the transition table below has the full wording. Diamonds are choice pseudostates: they are passed through immediately and pick the outgoing transition whose guard is true.

```mermaid
stateDiagram-v2
  direction TB

  state "Intro" as Intro
  state "Awaiting answer" as AwaitingAnswer
  state "Answer screen" as AnswerScreen
  state "Won" as Won
  state "Lost" as Lost
  state checkAnswer <<choice>>
  state halfDamage <<choice>>
  state fullDamage <<choice>>
  state enemyCheck <<choice>>

  [*] --> Intro : fight started
  note left of Intro
    The enemy appears in a puff of smoke
    and the game switches to the fight screen
  end note

  Intro : entry / show "A {enemy name} appeared!"
  Intro --> AwaitingAnswer : continue / next question

  AwaitingAnswer : entry / show question, start timer
  AwaitingAnswer : use_item(potion) / heal 25% of max HP
  AwaitingAnswer : use_item(boots) / +50% time for 5 questions
  AwaitingAnswer : use_item(glasses) / show the Lernziel's cards
  note right of AwaitingAnswer
    Items need to be in the inventory.
    The timer keeps running while they are used,
    except during an item's cut-in (VIS-11).
  end note

  AwaitingAnswer --> checkAnswer : submit(answer)
  AwaitingAnswer --> fullDamage : timeout or skip / hero −rest of S
  AwaitingAnswer --> AnswerScreen : use_item(sword) / no damage

  checkAnswer --> enemyCheck : [correct] / enemy −1
  checkAnswer --> halfDamage : [fill-in, 1st try wrong] / hero −S/2
  checkAnswer --> fullDamage : [else] / hero −rest of S

  halfDamage --> AwaitingAnswer : [hero HP > 0] / second try
  halfDamage --> Lost : [hero HP = 0]

  fullDamage --> AnswerScreen : [hero HP > 0]
  fullDamage --> Lost : [hero HP = 0]

  AnswerScreen : entry / show answer, explanation and card
  AnswerScreen : entry / requeue question
  AnswerScreen --> AwaitingAnswer : continue / next question
  AnswerScreen --> enemyCheck : i_was_right / refund, enemy −1

  enemyCheck --> AwaitingAnswer : [enemy HP > 0] / next question
  enemyCheck --> Won : [enemy HP = 0]

  Won : entry / open the result screen
  Lost : entry / open the result screen, end run
  Won --> [*] : continue
  Lost --> [*] : continue
```

## States

| State | Meaning | What is visible |
|---|---|---|
| Intro | The enemy has appeared, the fight has not started | "A Graph Slime appeared!" |
| Awaiting answer | A question is shown and the timer is running | Question panel, countdown, inventory, skip button |
| Answer screen | A question was failed | Correct answer, explanation, card with source and page, "I was right" for fill in the blank |
| Won | Enemy HP reached 0 | Results |
| Lost | Hero HP reached 0 | Results, the run ends |

## Transitions

| From | Event | Guard | Action | To |
|---|---|---|---|---|
| (start) | fight started | | | Intro |
| Intro | continue | | draw next question, start timer | Awaiting answer |
| Awaiting answer | submit(answer) | correct | enemy takes 1 damage, give credits | enemy check |
| Awaiting answer | submit(answer) | wrong, fill in the blank, first try | hero takes S/2 | half damage check |
| Awaiting answer | submit(answer) | wrong, otherwise | hero takes the rest of S | full damage check |
| Awaiting answer | timeout | | hero takes the rest of S | full damage check |
| Awaiting answer | skip | | hero takes the rest of S | full damage check |
| Awaiting answer | use_item(sword) | has sword | no damage, question counts as failed | Answer screen |
| Awaiting answer | use_item(potion / boots / glasses) | has the item | play cut-in with the countdown paused, then item effect (internal, state does not change) | Awaiting answer |
| half damage check | | hero HP > 0 | second try, timer keeps running | Awaiting answer |
| half damage check | | hero HP = 0 | | Lost |
| full damage check | | hero HP > 0 | | Answer screen |
| full damage check | | hero HP = 0 | | Lost |
| Answer screen | continue | | draw next question, start timer | Awaiting answer |
| Answer screen | i_was_right | fill in the blank | refund damage, remove from queue, enemy takes 1 damage | enemy check |
| enemy check | | enemy HP = 0 | | Won |
| enemy check | | enemy HP > 0 | draw next question, start timer | Awaiting answer |
| Won / Lost | continue | | | (end) |

## Rules behind the details

- **"The rest of S":** failing a question costs exactly S in total (FIGHT-03). After a wrong first try on a fill-in-the-blank question the hero has already taken S/2, so a second wrong try, a timeout or a skip only costs the other S/2.
- **The enemy takes 1 damage per correct answer,** not S. Enemy HP is the number of questions (FIGHT-02).
- **Every answer also updates spaced repetition** (first answer per question and run only, SRS-13). This happens in the same actions and is left out of the diagram to keep it readable. A sword skip counts as failed, a glasses-assisted correct answer like a second try.
- **Cut-ins pause the countdown.** Every item use first plays a short cut-in (at most about 1 second). The countdown is paused and input is blocked while it plays, so items never cost question time (VIS-11). The sword's cut-in plays before the answer screen.
- **"Draw next question"** applies the boots: if boots are active, the time limit is 1.5 times longer and the boots counter goes down by one.
