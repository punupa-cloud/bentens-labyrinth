# Architecture Overview: Learning Game

How the game is structured in Godot 4 with GDScript: layers, components, scenes, signals and folders. Details will be refined while building the first milestones.

## 1. Layers

The game is split into four layers. Each layer may only use the layers below it.

| Layer | What it contains | Godot form |
|---|---|---|
| **Presentation** | Everything you see and click: screens, map, book, question panel, animations | Scenes (`.tscn`) with scripts |
| **Flow** | Which screen is active, starting and ending sessions and runs | One autoload (`GameFlow`) |
| **Services** | Access to content, progress, config and game data | Autoloads (singletons) |
| **Core logic** | All game rules: scheduling, answer checking, damage, fights, maze generation | Plain classes (`extends RefCounted`), no nodes |

**The key rule:** core logic knows nothing about scenes, nodes or autoloads (NFR-03). It gets everything it needs passed in. That makes it testable without starting the game, and the rules stay in one place.

## 2. Components

### Services (autoloads)

| Component | Responsibility | Key functions |
|---|---|---|
| `Config` | Loads the config file with all tunable values (CFG-01) | `get_value(key)` |
| `ContentDB` | Loads and validates all question banks at startup (DATA-01 to DATA-11), keeps them in memory, answers lookups by ID | `subjects()`, `week(subject, number)`, `question(id)`, `card(id)`, `load_errors()` |
| `ProgressStore` | Loads and saves the progress file safely (SAVE-01 to SAVE-06, NFR-06) | `load()`, `save()`, `question_progress(id)`, `subject_progress(code)` |
| `GameData` | Enemy types, themes and the player character (THEME-03) | `enemy_type(id)`, `theme_for(subject)` |
| `GameFlow` | Switches screens and owns the current session and run | `start_session(subject)`, `start_run(week)`, `end_run(won)` |

### Core logic (plain classes)

| Component | Responsibility | Key functions |
|---|---|---|
| `Scheduler` | Leitner steps, due questions, session counter (SRS-01 to SRS-16) | `record_answer(progress, result, is_due)`, `due_questions(subject)`, `start_session(subject_progress, today)` |
| `AnswerChecker` | Normalization, typo tolerance, numeric answers (QT-09 to QT-13) | `matches(given, accepted, exact, numeric, tolerance)` |
| `Question` + subclasses | One class per question type, each checks its own answer | `check(answer)`, `draw_options(count)` |
| `QuestionFactory` | Creates the right `Question` subclass from JSON by its `type` | `from_json(data)` |
| `DamageCalculator` | The failure cost S for a run (FIGHT-14, FIGHT-17) | `failure_cost(max_hp, n, fail_ratio)` |
| `Fight` | One fight: question queue, returning failed questions, win and loss (FIGHT-01 to FIGHT-16) | `next_question()`, `submit(answer)`, `skip()`, `timeout()`, `is_won()` |
| `MazeGenerator` | Builds the grid of rooms and assigns contents (MAZE-01, MAZE-02, ROOM-01) | `generate(week, is_replay, rng)` |
| `RunState` | Player, maze, inventory, credits, current room of one run | `move(direction)`, `use_item(slot)` |
| `RoomContent` + subclasses | What happens in each room type (ROOM-06 to ROOM-16) | `enter(run)` |

The core classes match the data model (`data-model.md`). `Fight`, `RunState` and the room contents hold run state, while `Scheduler` only works on progress objects it is given.

## 3. Dependencies

```mermaid
flowchart TD
  subgraph Presentation
    MainMenu
    ReviewScreen
    FloorScene["Floor (map, book, question panel)"]
    SkillTreeScreen
  end
  subgraph Flow
    GameFlow
  end
  subgraph Services
    Config
    ContentDB
    ProgressStore
    GameData
  end
  subgraph Core["Core logic"]
    Scheduler
    Fight
    AnswerChecker
    DamageCalculator
    MazeGenerator
    RunState
  end

  MainMenu --> GameFlow
  ReviewScreen --> GameFlow
  FloorScene --> GameFlow
  SkillTreeScreen --> ProgressStore
  GameFlow --> ContentDB
  GameFlow --> ProgressStore
  GameFlow --> Config
  GameFlow --> GameData
  GameFlow --> Scheduler
  GameFlow --> MazeGenerator
  GameFlow --> RunState
  FloorScene --> RunState
  FloorScene --> Fight
  Fight --> AnswerChecker
  RunState --> DamageCalculator
```

Arrows mean "uses". No arrow points from core logic to a service or a scene.

## 4. Scenes

```
Main (scene switcher, keeps one screen active)
├── MainMenu            subject selection, due count per subject (NAV-01, NAV-02)
├── ReviewScreen        review at session start, no HP (SRS-07, SRS-16)
├── Floor               one run
│   ├── MapView         top-down rooms, dimmed neighbours, camera slide (VIS-03, MOVE-02)
│   │   └── RoomView    one per room, shows its RoomContent scene
│   ├── Hud             HP, credits, floor label, minimap (CRED-04, VIS-06)
│   ├── BookOverlay     the Lernziel's cards, one per open book (DUN-03 to DUN-05)
│   ├── QuestionPanel   question, options, countdown, skip, inventory (VIS-05)
│   └── AnswerOverlay   correct answer, explanation, card, "I was right" (FIGHT-09, QT-14)
├── ResultScreen        fight and run results, records (FIGHT-15, REC-02)
├── SkillTreeScreen     Lernziel nodes and states (TREE-01 to TREE-05)
└── ExamScreen          exam mode (SRS-09)
```

Each room content type (shop, altar, trap, and so on) has its own small scene inside `RoomView`.

## 5. Signals

Scenes report what happened through signals and never change game state directly.

| Signal | Sent by | Received by | Meaning |
|---|---|---|---|
| `direction_pressed(dir)` | MapView | Floor | Arrow key pressed |
| `room_entered(room)` | Floor | RoomView, Hud | Movement finished, room content triggers |
| `book_closed` | BookOverlay | Floor | Start the room enemy fight (DUN-05) |
| `answer_submitted(answer)` | QuestionPanel | Floor | Passed to `Fight.submit()` |
| `skip_pressed`, `item_used(slot)` | QuestionPanel | Floor | Skip or item |
| `question_resolved(result)` | Floor | AnswerOverlay, Hud | Show the answer screen or continue |
| `override_pressed` | AnswerOverlay | Floor | "I was right" (QT-14) |
| `fight_ended(won)` | Floor | GameFlow | Save progress (SAVE-05), continue or end the run |
| `run_ended(won)` | Floor | GameFlow | Back to the menu, update records |

## 6. Flow: answering a question

```mermaid
sequenceDiagram
  participant P as QuestionPanel
  participant F as Floor
  participant Fi as Fight
  participant Q as Question
  participant S as Scheduler
  participant PS as ProgressStore

  P->>F: answer_submitted(answer)
  F->>Fi: submit(answer)
  Fi->>Q: check(answer)
  Q-->>Fi: FAILED
  Fi->>Fi: damage player by S, requeue question
  Fi-->>F: result
  F->>S: record_answer(progress, FAILED, is_due)
  F->>P: hide panel
  F->>F: show AnswerOverlay
  Note over F,PS: when the fight ends
  F->>PS: save()
```

## 7. Folder structure

```
res://
├── autoload/      config.gd, content_db.gd, progress_store.gd, game_data.gd, game_flow.gd
├── core/          scheduler.gd, answer_checker.gd, fight.gd, maze_generator.gd, run_state.gd
│   ├── questions/ question.gd, multiple_choice.gd, true_false.gd, fill_blank.gd, matching.gd
│   └── rooms/     room_content.gd, lernziel_room.gd, boss_room.gd, shop_room.gd, ...
├── scenes/        main.tscn, floor.tscn, book_overlay.tscn, question_panel.tscn, ...
├── data/          config.json, enemy_types.json, themes.json
├── art/           sprites, fonts, tiles
└── tests/         GUT unit tests for core/
```

- **Question banks live outside `res://`**, in a content folder whose path is set in the config. Then a new week is just a new file (DATA-03), without touching the Godot project.
- **Progress** is saved in `user://` (SAVE-01).
- **Tests:** GUT (Godot Unit Test) runs the unit tests for `core/` inside Godot, from the editor panel or the command line (NFR-04). Test scripts extend `GutTest` and live in `tests/`. Use the GUT version that matches the Godot version.

## 8. What this means for milestones 1 and 2

Milestone 1 and 2 only need a small part of this:

- `Config`, `ContentDB` (loading and validating one file), `QuestionFactory` and the question classes
- `Fight`, `DamageCalculator`, `AnswerChecker` (for multiple choice and true/false only)
- One scene with the `QuestionPanel` and `AnswerOverlay`

Everything else can be added milestone by milestone without changing these parts.
