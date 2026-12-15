# Architecture Overview: Benten's Labyrinth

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
| `ProgressStore` | Loads and saves the progress file safely, including a manually saved run (SAVE-01 to SAVE-07, NFR-06) | `load()`, `save()`, `question_progress(id)`, `subject_progress(code)`, `save_run(data)`, `saved_run()` |
| `GameData` | Enemy types, themes and the player character (THEME-03) | `enemy_type(id)`, `theme_for(subject)` |
| `GameFlow` | Switches screens (Floor, FightScreen, ResultScreen) and owns the current session and run, including saving and continuing a run | `start_session(subject)`, `start_run(week)`, `start_fight(enemy)`, `end_fight(won)`, `save_run()`, `continue_run()`, `end_run(won)` |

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
| `RunState` | Player, maze, inventory, credits, current room and position of one run; can be saved and restored (SAVE-07) | `enter_room(room)`, `use_item(slot)`, `to_dict()`, `from_dict(data)` |
| `RoomContent` + subclasses | What happens in each room type (ROOM-06 to ROOM-16) | `enter(run)` |

The core classes match the data model (`data-model.md`). `Fight`, `RunState` and the room contents hold run state, while `Scheduler` only works on progress objects it is given.

## 3. Dependencies

```mermaid
flowchart TD
  subgraph Presentation
    MainMenu
    ReviewScreen
    FloorScene["Floor (map, book, menu)"]
    FightScene["FightScreen (combatants, questions)"]
    ResultScene["ResultScreen"]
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
  FightScene --> Fight
  FightScene --> GameFlow
  ResultScene --> GameFlow
  Fight --> AnswerChecker
  RunState --> DamageCalculator
```

Arrows mean "uses". No arrow points from core logic to a service or a scene.

## 4. Scenes

```
Main (scene switcher, keeps one screen active)
├── MainMenu            subject selection, due count per subject (NAV-01, NAV-02)
├── ReviewScreen        review at session start, no HP (SRS-07, SRS-16)
├── Floor               exploration during a run
│   ├── MapView         top-down rooms, dimmed neighbours, camera (VIS-03, MOVE-02)
│   │   ├── RoomView    one per room, walls and doors, shows its RoomContent scene
│   │   └── Player      Kagari, CharacterBody2D, free walking (MOVE-01)
│   ├── Hud             HP, credits, location, menu, minimap (CRED-04, VIS-06, NAV-03)
│   ├── BookOverlay     the Lernziel's cards, one per open book (DUN-03 to DUN-05)
│   └── InGameMenu      Continue, Manual save, Main menu (NAV-03, SAVE-07)
├── FightScreen         separate screen, reached by a transition (VIS-05)
│   ├── Combatants      Kagari left, enemy right, HP bars (combat sprites, VIS-13)
│   ├── TopBar          HP, credits, location, menu, item slots
│   ├── QuestionPanel   question, options, clock-style countdown, skip (VIS-05)
│   └── AnswerOverlay   correct answer, explanation, card, "I was right" (FIGHT-09, QT-14)
├── ResultScreen        Victory or Defeat, time, score, question list, illustration (FIGHT-15, REC-02)
├── SkillTreeScreen     Lernziel nodes and states (TREE-01 to TREE-05)
└── ExamScreen          exam mode (SRS-09)
```

Each room content type (shop, altar, trap, and so on) has its own small scene inside `RoomView`.

## 5. Signals

Scenes report what happened through signals and never change game state directly.

| Signal | Sent by | Received by | Meaning |
|---|---|---|---|
| `room_entered(room)` | MapView | Floor, Hud | The player walked into a room, its content triggers |
| `book_closed` | BookOverlay | Floor | Enemy appears in smoke, then GameFlow opens the FightScreen (DUN-05) |
| `answer_submitted(answer)` | QuestionPanel | FightScreen | Passed to `Fight.submit()` |
| `skip_pressed`, `item_used(slot)` | QuestionPanel, TopBar | FightScreen | Skip or item |
| `question_resolved(result)` | FightScreen | AnswerOverlay, TopBar | Show the answer screen or continue |
| `override_pressed` | AnswerOverlay | FightScreen | "I was right" (QT-14) |
| `fight_ended(won)` | FightScreen | GameFlow | Save progress (SAVE-05), show the ResultScreen |
| `result_closed` | ResultScreen | GameFlow | Back to the Floor, or end the run after a loss or the boss |
| `save_requested` | InGameMenu | GameFlow | Save the run in progress (SAVE-07) |
| `run_ended(won)` | GameFlow | MainMenu | Back to the menu, update records |

## 6. Flow: answering a question

```mermaid
sequenceDiagram
  participant P as QuestionPanel
  participant F as FightScreen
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

- **Question banks live in `user://content/`** (on Windows `AppData\Roaming\BentensLabyrinth\content`), one file per subject and week, for example `DMATH-W1.json`. The folder is set in the config (`content_dir`). Then a new week is just a new file (DATA-03), without touching the Godot project. The main menu gets an "Open content folder" button. Tests use their own files in `tests/fixtures/`.
- **Progress** is saved in `user://` (SAVE-01).
- **Tests:** GUT (Godot Unit Test) runs the unit tests for `core/` inside Godot, from the editor panel or the command line (NFR-04). Test scripts extend `GutTest` and live in `tests/`. Use the GUT version that matches the Godot version.

## 8. Expected later changes from the art direction

The art direction of 20.11.2026 adds larger pixel-art illustrations of the hero for UI moments (requirements VIS-08 to VIS-12). Nothing changes for the early milestones. What it will touch later:

- **Presentation only:** illustrations and cut-ins become their own scenes (for example a reusable illustration view and a cut-in overlay). They react to signals that already exist, such as `item_used`, `fight_ended` and `room_entered`, so core logic does not change.
- **GameData:** the character definition grows from one sprite to sprites per direction, a portrait and illustrations by situation.
- **One change touches the core:** cut-ins pause the countdown (VIS-11), so `Fight` needs a way to pause and resume its timer.
- **Assets:** a folder per character, for example `art/characters/kagari/` with `sprites/`, `portraits/` and `illustrations/`.

## 9. What this means for milestones 1 and 2

Milestone 1 and 2 only need a small part of this:

- `Config`, `ContentDB` (loading and validating one file), `QuestionFactory` and the question classes
- `Fight`, `DamageCalculator`, `AnswerChecker` (for multiple choice and true/false only)
- The `FightScreen` with the `QuestionPanel` and `AnswerOverlay`, plus a simple `ResultScreen`

Everything else can be added milestone by milestone without changing these parts.
