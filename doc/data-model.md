# Data Model: Benten's Labyrinth

Four areas, connected only by IDs:

- **Content:** read-only, loaded from the question bank JSON files. Can be regenerated at any time.
- **Progress:** saved in the progress JSON file. Refers to content only by ID (SAVE-03).
- **Game data:** fixed definitions that ship with the game (enemy types, themes, the player character and their sprites). Not generated, not saved.
- **Run:** the state of a run in progress. Saved into the progress file only when the player saves manually (SAVE-07).

```mermaid
classDiagram
  namespace Content {
    class Subject {
      +String code
    }
    class Week {
      +String subject
      +int number
      +questions() List~Question~
    }
    class Lernziel {
      +String id
      +String title
      +String description
      +card(id) Card
    }
    class Card {
      +String id
      +String title
      +String text
      +String source
      +int page
    }
    class Question {
      <<abstract>>
      +String id
      +int timeLimit
      +int difficulty
      +String question
      +String explanation
      +check(answer) AnswerResult
    }
    class MultipleChoice {
      +String answer
      +drawOptions(count) List~String~
    }
    class TrueFalse {
      +bool answer
    }
    class FillBlank {
      +List~String~ answers
      +bool exact
      +bool numeric
      +float tolerance
    }
    class Matching {
    }
    class Distractor {
      +String text
      +String whyWrong
    }
    class Pair {
      +String left
      +String right
    }
  }

  namespace Progress {
    class ProgressFile {
      +int schemaVersion
    }
    class SubjectProgress {
      +String subjectCode
      +int sessionCounter
      +Date lastSessionDate
    }
    class QuestionProgress {
      +String questionId
      +int step
      +int dueSession
      +isDue(sessionCounter) bool
    }
    class AnswerRecord {
      +int session
      +AnswerResult result
      +FightMode mode
    }
    class LernzielProgress {
      +String lernzielId
      +bool learned
      +isMastered() bool
    }
    class FloorProgress {
      +String subjectCode
      +int week
      +bool cleared
    }
    class FloorRecord {
      +int bestTimeSeconds
      +int fewestFailures
    }
    class Override {
      +String questionId
      +String givenAnswer
      +Date date
    }
  }

  namespace GameData {
    class Theme {
      +String id
      +String name
    }
    class EnemyType {
      +String id
      +String name
      +EnemyKind kind
      +String sprite
      +String veteranSprite
      +String goldenSprite
    }
    class PlayerCharacter {
      +String id
      +String sprite
    }
  }

  namespace Run {
    class RunState {
      +String subjectCode
      +int week
      +bool isReplay
      +int failureCost
      +int credits
      +float startTime
      +int failures
      +Vector2 playerPosition
      +Dictionary runResults
      +toDict() Dictionary
      +fromDict(data) RunState
    }
    class Maze {
      +int columns
      +int rows
    }
    class Room {
      +int x
      +int y
      +bool visited
      +isLit() bool
    }
    class RoomContent {
      <<abstract>>
      +enter(run)
    }
    class LernzielRoom {
      +String lernzielId
      +bool defeatedThisRun
      +isCleared(run) bool
    }
    class BossRoom {
      +bool defeated
      +isSealed(run) bool
    }
    class ShopRoom {
    }
    class ShopOffer {
      +ItemType item
      +int price
      +bool sold
    }
    class ArchiveRoom {
      +List~String~ questionIds
      +int answered
    }
    class TreasureRoom {
      +String questionId
      +bool opened
    }
    class EliteRoom {
      +List~String~ questionIds
      +bool defeated
    }
    class AltarRoom {
      +bool used
    }
    class RestRoom {
      +bool used
    }
    class TrapRoom {
      +String questionId
      +TrapVariant variant
      +bool triggered
    }
    class Player {
      +int hp
      +int maxHp
      +currentSprite() String
    }
    class Enemy {
      +int hp
      +bool golden
      +bool veteran
      +currentSprite() String
    }
    class Fight {
      +FightState state
      +List~Question~ queue
      +Question current
      +int heroHp
      +int failureCost
      +Dictionary firstResults
      +submit(answer)
      +timeout()
      +skip()
      +continueAfterAnswer()
      +timeLimit() int
    }
    class FightSetup {
      +FightMode mode
      +List~Question~ questions
      +int failureCost
      +String intro
      +String opponent
      +bool showHp
    }
    class Inventory {
      +int capacity
    }
    class Item {
      +ItemType type
    }
  }

  class AnswerResult {
    <<enumeration>>
    FIRST_TRY
    SECOND_TRY
    FAILED
    SKIPPED
  }
  class FightMode {
    <<enumeration>>
    LERNZIEL
    REVIEW
    BOSS
    ROOM
    ELITE
    ARCHIVE
    EXAM
  }
  class FightState {
    <<enumeration>>
    AWAITING_ANSWER
    ANSWER_SCREEN
    WON
    LOST
  }
  class EnemyKind {
    <<enumeration>>
    ROOM
    ELITE
    BOSS
  }
  class TrapVariant {
    <<enumeration>>
    HALF_TIME
    BLIND
  }
  class ItemType {
    <<enumeration>>
    POTION
    BOOTS
    SWORD
    GLASSES
  }

  %% Content
  Subject "1" *-- "1..*" Week : contains
  Week "1" *-- "1..*" Lernziel : contains
  Lernziel "1" *-- "1..*" Card : contains
  Lernziel "1" *-- "1..*" Question : contains
  Question "*" --> "1" Card : based on
  Question <|-- MultipleChoice
  Question <|-- TrueFalse
  Question <|-- FillBlank
  Question <|-- Matching
  MultipleChoice "1" *-- "3..*" Distractor : contains
  Matching "1" *-- "2..*" Pair : contains

  %% Progress
  ProgressFile "1" *-- "*" SubjectProgress : contains
  ProgressFile "1" *-- "*" QuestionProgress : contains
  ProgressFile "1" *-- "*" LernzielProgress : contains
  ProgressFile "1" *-- "*" FloorProgress : contains
  ProgressFile "1" *-- "*" Override : contains
  QuestionProgress "1" *-- "*" AnswerRecord : history
  FloorProgress "1" *-- "0..1" FloorRecord : record

  %% Progress refers to content by ID only
  SubjectProgress ..> Subject : subjectCode
  QuestionProgress ..> Question : questionId
  LernzielProgress ..> Lernziel : lernzielId
  FloorProgress ..> Week : subjectCode + week
  Override ..> Question : questionId

  %% Run (in memory only)
  RunState "1" *-- "1" Maze : contains
  Maze "1" *-- "*" Room : contains
  Room "*" -- "*" Room : connected to (max 4)
  RunState "1" --> "1" Room : current room
  RunState "1" *-- "0..1" Fight : current fight
  RunState "1" *-- "1" Player : contains
  Fight "*" --> "1" Enemy : against
  LernzielRoom "1" *-- "1" Enemy : room enemy
  EliteRoom "1" *-- "1" Enemy : elite
  BossRoom "1" *-- "1" Enemy : boss

  %% Game data
  Theme "1" o-- "*" EnemyType : enemies
  Enemy "*" --> "1" EnemyType : is a
  Player "*" --> "1" PlayerCharacter : looks like
  RunState "1" *-- "1" Inventory : contains
  Inventory "1" *-- "0..3" Item : holds
  Fight ..> Question : queue
  FightSetup ..> Question : questions
  RunState ..> Question : runResults (IDs)
  Room "1" *-- "1" RoomContent : contains
  RoomContent <|-- LernzielRoom
  RoomContent <|-- BossRoom
  RoomContent <|-- ShopRoom
  RoomContent <|-- ArchiveRoom
  RoomContent <|-- TreasureRoom
  RoomContent <|-- EliteRoom
  RoomContent <|-- AltarRoom
  RoomContent <|-- RestRoom
  RoomContent <|-- TrapRoom
  ShopRoom "1" *-- "2..3" ShopOffer : offers
  LernzielRoom ..> Lernziel : lernzielId
  ArchiveRoom ..> Question : questionIds
  TreasureRoom ..> Question : questionId
  EliteRoom ..> Question : questionIds
  TrapRoom ..> Question : questionId
```

## Notes on the decisions

- **IDs are Strings** following the ID scheme (`DMATH-W5-LZ1-Q1`, `DMATH-W5-LZ1-C2`). Progress and a saved run point to content only through them. In memory, content objects reference each other directly.
- **`type` is not an attribute of Question.** In the model the subclass is the type. In the JSON, `type` is the discriminator the loader uses to create the right subclass.
- **`check(answer)`** is implemented by every subclass. The fight logic calls it without knowing the question type. `drawOptions` picks 3 distractors at random (QT-02).
- **New questions have no QuestionProgress yet.** It is created with the first answer (SRS-14).
- **"Mastered" is calculated, not stored:** `isMastered()` checks whether all questions of the Lernziel are at step 3 or higher (TREE-03). Only `learned` is stored.
- **Cleared rooms before the first clear are not stored separately:** a room is cleared when its Lernziel is `learned` (DUN-09). `FloorProgress` only stores whether the first clear is done.
- **"Lit" is calculated:** a room is lit when it or a connected neighbour was visited (MAZE-03).
- **A room and its content are separate.** `Room` is the place in the maze (position, connections, visited). `RoomContent` is what happens there, with one subclass per room type. The maze generator builds the grid of rooms first and then assigns contents. Each content implements `enter(run)`, which triggers it on entry (ROOM-16): the Lernziel room opens the book, the shop opens its offers, the trap fires. In Godot, each content type becomes its own scene and script. There is no room type enum: the subclass is the type.
- **When a Lernziel room counts as cleared:** before the first clear, when its Lernziel is learned (DUN-09); on replays, only when its enemy was defeated in this run (DUN-10). `isCleared(run)` combines both. **The boss room is sealed** on a first-clear run until all Lernziel rooms are cleared (DUN-07), so `isSealed(run)` is calculated too.
- **`firstResults` and `runResults`:** a fight keeps the first result of every question in `firstResults`. A run keeps the first result of every question across all its fights in `runResults`. After each fight, only questions not yet in `runResults` update their step (SRS-13), so the boss does not overwrite what the room fights of the same run counted. The questions with `FAILED` or `SKIPPED` in `runResults` feed the rest room (ROOM-12). Outside a run (fights from the main menu) only `firstResults` applies.
- **A run can be saved manually** from the in-game menu (SAVE-07). Then the whole Run namespace (maze, rooms and their contents, player with position and HP, inventory, credits, cleared rooms) is written into the progress file, and continuing restores it exactly. Without a manual save, a run is lost when the game is closed.
- **Enemy type vs. enemy:** `EnemyType` is the fixed definition (name, kind, theme, sprites). `Enemy` is one instance in a run with its HP and whether it is golden or a veteran. `currentSprite()` picks the matching sprite from its type: golden, veteran or normal. The same split applies to `PlayerCharacter` (definition) and `Player` (HP in this run). The fight no longer stores enemy HP itself: it fights against one `Enemy`.
- **Themes** group enemy types, for example a math theme with its own boss (THEME-01). Which subject uses which theme is set in the config. An enemy type can appear in several themes (aggregation), for example general room enemies.
- **Animations** (idle, hit, defeated, appearing in smoke) are not part of the data model. They belong to the Godot scenes, which read the sprite from `currentSprite()`.
- **Config values** (HP, fail ratios, intervals, prices and so on) are not part of the data model.
- **Content is loaded into objects** (updated 21.12.2026). `ContentDB` validates a bank first and then builds `Week`, `Lernziel`, `Card` and `Question` objects. A question holds a direct reference to its card, but only the ID of its Lernziel, because two `RefCounted` objects that reference each other are never freed. Numbers from JSON are converted to `int` once, in the constructors. Progress still refers to content only by ID.
- **Progress stays plain dictionaries** with the shape shown in the Progress namespace. It is exactly what is saved as JSON, and `Scheduler` works on it as pure functions that return new dictionaries. `ProgressFile.schemaVersion` is checked when loading, and older files are upgraded step by step (SAVE-08).
- **Answer results and modes are stored by name** (`"FIRST_TRY"`, `"REVIEW"`), never as numbers, so the saved history keeps its meaning when an enum changes. `SKIPPED` counts like `FAILED` for spaced repetition but is shown separately on the result screen (FIGHT-15). A timeout counts as `FAILED`.
- **`FightSetup`** describes one fight before it starts. `GameFlow` builds it, the fight screen runs it. Review, exam and archive are fights with failure cost 0 (SRS-16), so `LOST` cannot happen there. `FightSetup.mode` is also the `mode` stored in the answer history.
- **Recorded from the first build on, even before the floor and the skill tree exist** (SAVE-09): `LernzielProgress.learned` when a Lernziel fight is won, and `FloorProgress.cleared` plus `FloorRecord` when a boss is defeated. These cannot be reconstructed later.
- **Game data as Godot resources:** `EnemyType`, `Theme` and `PlayerCharacter` are custom `Resource` classes, created as `.tres` files and edited in the Inspector.

## Expected later changes (art direction of 20.11.2026, not modeled yet)

- `PlayerCharacter` (Kagari, the only playable character) will need more than one sprite: walking sprites per direction, a portrait, and illustrations looked up by situation (for example shop, victory, defeat, one per item cut-in). It stays game data, separate from all game rules.
- Content, progress and run state are not affected. They live in the config file (CFG-01).
