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
      +int number
    }
    class Lernziel {
      +String id
      +String title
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
      +int version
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
      +AnswerMode mode
    }
    class LernzielProgress {
      +String lernzielId
      +bool learned
      +isMastered() bool
    }
    class FloorProgress {
      +String subjectCode
      +int week
      +bool firstClearDone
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
      +List~String~ queue
      +List~String~ answeredOnce
      +List~String~ failedThisRun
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
  }
  class AnswerMode {
    <<enumeration>>
    FIGHT
    REVIEW
    ARCHIVE
    EXAM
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
  Fight ..> Question : question IDs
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

- **IDs are Strings** following the ID scheme (`DMATH-W5-LZ1-Q1`, `DMATH-W5-LZ1-C2`). Progress and run state point to content only through them.
- **`type` is not an attribute of Question.** In the model the subclass is the type. In the JSON, `type` is the discriminator the loader uses to create the right subclass.
- **`check(answer)`** is implemented by every subclass. The fight logic calls it without knowing the question type. `drawOptions` picks 3 distractors at random (QT-02).
- **New questions have no QuestionProgress yet.** It is created with the first answer (SRS-14).
- **"Mastered" is calculated, not stored:** `isMastered()` checks whether all questions of the Lernziel are at step 3 or higher (TREE-03). Only `learned` is stored.
- **Cleared rooms before the first clear are not stored separately:** a room is cleared when its Lernziel is `learned` (DUN-09). `FloorProgress` only stores whether the first clear is done.
- **"Lit" is calculated:** a room is lit when it or a connected neighbour was visited (MAZE-03).
- **A room and its content are separate.** `Room` is the place in the maze (position, connections, visited). `RoomContent` is what happens there, with one subclass per room type. The maze generator builds the grid of rooms first and then assigns contents. Each content implements `enter(run)`, which triggers it on entry (ROOM-16): the Lernziel room opens the book, the shop opens its offers, the trap fires. In Godot, each content type becomes its own scene and script. There is no room type enum: the subclass is the type.
- **When a Lernziel room counts as cleared:** before the first clear, when its Lernziel is learned (DUN-09); on replays, only when its enemy was defeated in this run (DUN-10). `isCleared(run)` combines both. **The boss room is sealed** on a first-clear run until all Lernziel rooms are cleared (DUN-07), so `isSealed(run)` is calculated too.
- **`answeredOnce`** remembers which questions were already answered in this run, so only the first answer updates the step (SRS-13). **`failedThisRun`** feeds the rest room (ROOM-12).
- **A run can be saved manually** from the in-game menu (SAVE-07). Then the whole Run namespace (maze, rooms and their contents, player with position and HP, inventory, credits, cleared rooms) is written into the progress file, and continuing restores it exactly. Without a manual save, a run is lost when the game is closed.
- **Enemy type vs. enemy:** `EnemyType` is the fixed definition (name, kind, theme, sprites). `Enemy` is one instance in a run with its HP and whether it is golden or a veteran. `currentSprite()` picks the matching sprite from its type: golden, veteran or normal. The same split applies to `PlayerCharacter` (definition) and `Player` (HP in this run). The fight no longer stores enemy HP itself: it fights against one `Enemy`.
- **Themes** group enemy types, for example a math theme with its own boss (THEME-01). Which subject uses which theme is set in the config. An enemy type can appear in several themes (aggregation), for example general room enemies.
- **Animations** (idle, hit, defeated, appearing in smoke) are not part of the data model. They belong to the Godot scenes, which read the sprite from `currentSprite()`.
- **Config values** (HP, fail ratios, intervals, prices and so on) are not part of the data model.

## Expected later changes (art direction of 20.11.2026, not modeled yet)

- `PlayerCharacter` (Kagari, the only playable character) will need more than one sprite: walking sprites per direction, a portrait, and illustrations looked up by situation (for example shop, victory, defeat, one per item cut-in). It stays game data, separate from all game rules.
- Content, progress and run state are not affected. They live in the config file (CFG-01).
