# Architecture Overview: Benten's Labyrinth

How the game is structured in Godot 4 with GDScript: layers, components, scenes, communication and folders. Updated on 21.12.2026 for the second build, with the lessons from the first build.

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

The interfaces below are the target for the second build. They include what proved itself in the first build (milestones 1 to 4, December 2026) and the decisions of 21.12.2026. Names and responsibilities are fixed here; parameter details live in the code and the tests. The milestone column refers to the milestone plan of the second build (section 9).

### Services (autoloads)

| Component | Responsibility | Key functions | Milestone |
|---|---|---|---|
| `Config` | Loads the config file with all tunable values (CFG-01) | `get_value(key, default)` | 1 |
| `ContentDB` | Loads every question bank in the content folder at startup, validates it (DATA-01 to DATA-12), builds the content objects and answers lookups. Skips the `archive` subfolder. | `subjects()`, `weeks(subject)`, `week(subject, number)` → `Week`, `lernziel(id)`, `question(id)`, `load_errors()` | 1 |
| `ProgressStore` | Loads and saves the progress file safely (write to a temporary file, then rename) and upgrades older files to the current `schema_version` (SAVE-01 to SAVE-09, NFR-06). Keeps a `.bak` copy of a damaged file. | `load_file(path)`, `save()`, `question_progress(id)`, `subject_progress(code)`, `lernziel_progress(id)`, `floor_progress(id)` and the matching `set_…` functions; later `save_run(data)`, `saved_run()` | 1 to 4, run saving at 6 |
| `GameData` | Enemy types, themes and the player character as custom Godot `Resource`s (`.tres`), edited in the Inspector (THEME-03) | `enemy_type(id)`, `theme_for(subject)` | 6 |
| `GameFlow` | Owns the base screen and the overlays (section 4), builds a `FightSetup` for every fight, records answers after each fight and owns the current session and run | `start_lernziel(subject, id)`, `start_review(subject)`, `start_boss(subject, week)`, `end_fight(results, won, seconds)`, `show_result()`, `due_count(subject)`, `to_main_menu()`; later `start_run(week)`, `save_run()`, `continue_run()`, `end_run(won)` | 2 to 4, runs at 6 |
| `Audio` | The only place that plays sound effects and music. Uses one audio bus for music and one for effects, so each has its own volume (FX-01 to FX-03) | `play_sound(name)`, `play_music(name)`, `set_music_volume(value)`, `set_effects_volume(value)` | 9 |

### Core logic (plain classes)

| Component | Responsibility | Key functions | Milestone |
|---|---|---|---|
| `Week`, `Lernziel`, `Card` | The content as objects, created by `ContentDB` from a validated bank. A question knows its Lernziel and its card. | `week.questions()`, `lernziel.card(id)` | 1 |
| `Question` + subclasses | One class per question type, each checks its own answer | `check(answer)`, `draw_options(count)` | 1 (true/false, multiple choice), 6 (fill in the blank, matching) |
| `QuestionFactory` | Creates the right `Question` subclass from JSON by its `type` | `from_json(data)` | 1 |
| `BankValidator` | Checks a bank against the schema in 5.2 before any object is created | `validate(bank)` | 1 |
| `Scheduler` | Leitner steps, dueness and the session counter (SRS-01 to SRS-16). Works on progress dictionaries and returns new ones. | `record_answer(progress, result, session, mode)`, `is_due(progress, session)`, `start_session(subject_progress, today)` | 3 |
| `DamageCalculator` | The failure cost S (FIGHT-14, FIGHT-17) | `failure_cost(max_hp, n, fail_ratio)` | 2 |
| `FightSetup` | Everything about one fight, built by `GameFlow`: mode, questions, failure cost, intro text, opponent, whether HP is shown | fields only | 2 |
| `Fight` | One fight: question queue, returning failed questions, win and loss, first result per question, the time limit of the current question (FIGHT-01 to FIGHT-16) | `submit(answer)`, `timeout()`, `skip()`, `continue_after_answer()`, `time_limit()`, `state`, `current`, `first_results` | 2 |
| `BossSampler` | Draws the boss questions: all Lernziele of the week, at least one per Lernziel, at most the configured maximum, interleaved (BOSS-01, BOSS-02) | `sample(groups, max_count)` | 4 |
| `AnswerChecker` | Normalization, typo tolerance, numeric answers (QT-09 to QT-13) | `matches(given, accepted, exact, numeric, tolerance)` | 6 |
| `MazeGenerator` | Builds the grid of rooms and assigns contents (MAZE-01, MAZE-02, ROOM-01) | `generate(week, is_replay, rng)` | 6 |
| `RunState` | Player, maze, inventory, credits, current room, position and `run_results` of one run. Serializable from the first line (SAVE-07). | `enter_room(room)`, `use_item(slot)`, `to_dict()`, `from_dict(data)` | 6 |
| `RoomContent` + subclasses | What happens in each room type (ROOM-06 to ROOM-16) | `enter(run)` | 6, 7 |

The core classes match the data model (`data-model.md`). Progress stays plain dictionaries with a documented shape, because it is exactly what is saved as JSON and `Scheduler` works on it as pure functions.

**Review, exam and archive are fights.** They follow the same rules as a fight, except that a failure costs nothing (SRS-16). `GameFlow` builds a `FightSetup` with failure cost 0, so the hero's HP never drops and `Fight` can never reach `LOST`. The fight screen hides the HP and shows a training dummy as the opponent. There is no separate review screen.

**Time:** `Fight` decides how much time a question gets (`time_limit()`: the question's limit, changed by the boots or a trap room). The fight screen counts this time down, pauses it during cut-ins (VIS-11) and calls `timeout()` at 0. The intro ("A … appeared!") is shown by the fight screen only and is not a state of `Fight`.

## 3. Dependencies

```mermaid
flowchart TD
  subgraph Presentation
    MainMenu
    FloorScene["Floor (map, book, HUD)"]
    FightScene["FightScreen (overlay)"]
    ResultScene["ResultScreen (overlay)"]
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
    Audio
  end
  subgraph Core["Core logic"]
    Content["Week, Lernziel, Card, Question"]
    Scheduler
    FightSetup
    Fight
    BossSampler
    DamageCalculator
    AnswerChecker
    MazeGenerator
    RunState
  end

  MainMenu --> GameFlow
  FloorScene --> GameFlow
  FightScene --> GameFlow
  ResultScene --> GameFlow
  SkillTreeScreen --> ProgressStore
  FloorScene --> RunState
  FightScene --> Fight
  FightScene --> Audio
  GameFlow --> ContentDB
  GameFlow --> ProgressStore
  GameFlow --> Config
  GameFlow --> GameData
  GameFlow --> Audio
  GameFlow --> Scheduler
  GameFlow --> BossSampler
  GameFlow --> DamageCalculator
  GameFlow --> FightSetup
  GameFlow --> MazeGenerator
  GameFlow --> RunState
  ContentDB --> Content
  Fight --> Content
  Content --> AnswerChecker
```

Arrows mean "uses". No arrow points from core logic to a service or a scene.

## 4. Scenes

`Main` is the only scene Godot starts. It holds one **base screen** and, on top of it, a layer for **overlays**. `GameFlow` swaps the base screen and opens and closes overlays. While an overlay is open, the base screen below is paused (`process_mode`), so the floor keeps its exact state during a fight. `RunState` stays the source of truth for a run anyway, because saving a run needs it.

```
Main
├── BaseScreen (exactly one)
│   ├── MainMenu        subjects with due count, review, Lernziele, boss per week, open content folder (NAV-01, NAV-02, NAV-04)
│   └── Floor           exploration during a run
│       ├── MapView     top-down rooms, dimmed neighbours, camera (VIS-03, MOVE-02)
│       │   ├── RoomView   one per room, walls and doors, shows its RoomContent scene
│       │   └── Player     Kagari, CharacterBody2D, free walking (MOVE-01)
│       ├── Hud         HP, credits, location, menu, minimap (CRED-04, VIS-06, NAV-03)
│       └── BookOverlay the Lernziel's cards, one per open book (DUN-03 to DUN-05)
└── Overlays (zero or more, top one has input)
    ├── FightScreen     runs one FightSetup: combatants, top bar, QuestionPanel, answer screen (VIS-05)
    ├── ResultScreen    Victory or Defeat, time, score, question list, illustration (FIGHT-15, REC-02)
    ├── InGameMenu      Continue, Manual save, Main menu (NAV-03, SAVE-07)
    └── SkillTreeScreen Lernziel nodes and states (TREE-01 to TREE-05)
```

**Reusable scenes:** parts that appear in several places are their own small scenes.

| Scene | Used by |
|---|---|
| `QuestionPanel` | fight screen, trap room, treasure chest |
| `CardView` | book, glasses overlay, answer screen |

Each room content type (shop, altar, trap, and so on) has its own small scene inside `RoomView`.

### Building screens

- **Layout in the editor, behaviour in the script.** Everything that sits in the same place every time (panels, labels, buttons, bars) is placed in the scene. The script fills in text, creates the dynamic parts and reacts to input.
- The script finds nodes through **`%` unique names**.
- **Placeholders** in the editor show the real size of dynamic parts. The script removes them before adding the real ones.
- **One shared theme** (`ui/main_theme.tres`, set in the project settings as the custom theme) applies to every screen.
- **Input** goes through actions in the Input Map (`answer_1` to `answer_4`, `confirm`, movement), never through fixed keys in a script.

Details and pitfalls are in `conventions.md`.

## 5. Communication

The rule is "call down, signal up":

- **Scenes → `GameFlow` and services: direct calls.** `GameFlow` is an autoload that always exists, so a signal would hide the dependency without removing it, and someone would have to connect it after every screen change.
- **Inside a scene, child → parent: signals.** A child does not know where it is placed.
- **Services → many displays: signals on the service.** For example, several displays react when HP or credits change.

| Signal | Sent by | Received by | Meaning |
|---|---|---|---|
| `answer_submitted(answer)` | QuestionPanel | its parent (FightScreen, trap room, chest) | The player picked or typed an answer |
| `skip_pressed`, `item_used(slot)` | QuestionPanel, TopBar | FightScreen | Skip or item |
| `book_closed` | BookOverlay | Floor | The enemy appears in smoke, then the Floor asks `GameFlow` for the fight (DUN-05) |
| `room_entered(room)` | MapView | Floor | The player walked into a room, its content triggers |
| `hp_changed`, `credits_changed` | RunState / GameFlow | Hud, shop, other displays | Update every display that shows the value |

**Sound (milestone 9)** follows the same rules: a screen that receives a signal such as `answer_submitted` calls `Audio` directly, and `GameFlow` changes the music when the screen changes. Small parts such as `QuestionPanel` only send their signals, and core logic never plays sounds.

## 6. Flow: one fight

```mermaid
sequenceDiagram
  participant S as Screen (menu or floor)
  participant G as GameFlow
  participant FS as FightScreen
  participant F as Fight
  participant Sc as Scheduler
  participant PS as ProgressStore

  S->>G: start_lernziel / start_review / start_boss
  G->>G: start the session, build FightSetup
  G->>FS: open overlay with the FightSetup
  FS->>F: Fight.new(questions, hp, cost)
  loop every question
    FS->>F: submit(answer) / timeout() / skip()
    F-->>FS: state (next question, answer screen, won, lost)
  end
  FS->>G: end_fight(first_results, won, seconds)
  G->>G: keep only questions not yet in run_results
  G->>Sc: record_answer(progress, result, session, mode)
  G->>PS: set progress, learned, floor cleared, records
  G->>PS: save()
  G->>FS: close, open ResultScreen
```

- **Answers are recorded at the end of each fight**, not per answer. `Fight` keeps only the first result per question (`first_results`), so "only the first answer counts" (SRS-13) is handled in one place.
- **Per run, not only per fight:** a run remembers the first result of every question in `run_results`. After each fight, `GameFlow` records only the questions that are not in `run_results` yet and adds them. The boss therefore does not overwrite what the room fights of the same run already counted. Outside a run (fights from the main menu) every fight stands on its own.
- **Saved after every fight** (SAVE-05), so a crash loses at most the current fight.

## 7. Folder structure

```
res://
├── autoload/      config.gd, content_db.gd, progress_store.gd, game_data.gd, game_flow.gd, audio.gd
├── core/          scheduler.gd, fight.gd, fight_setup.gd, boss_sampler.gd, damage_calculator.gd,
│   │              bank_validator.gd, answer_checker.gd, maze_generator.gd, run_state.gd
│   ├── content/   week.gd, lernziel.gd, card.gd
│   ├── questions/ question.gd, question_factory.gd, true_false.gd, multiple_choice.gd, fill_blank.gd, matching.gd
│   └── rooms/     room_content.gd, lernziel_room.gd, boss_room.gd, shop_room.gd, ...
├── scenes/        main.tscn, main_menu.tscn, fight_screen.tscn, result_screen.tscn, floor.tscn, ...
│   └── parts/     question_panel.tscn, card_view.tscn, ...
├── ui/            main_theme.tres, fonts
├── data/          config.json
├── game_data/     enemy types, themes, player character (.tres)
├── art/           sprites, tiles
├── audio/         sound effects, fallback music
└── tests/         GUT tests, fixtures/ with test banks
```

- **Question banks live in `user://content/`** (on Windows `AppData\Roaming\BentensLabyrinth\content`), one file per subject and week, for example `DMATH-W1.json`. The folder is set in the config (`content_dir`). A new week is just a new file (DATA-03). Banks in `user://content/archive/` are ignored (DATA-12). The main menu has a button that opens the content folder (NAV-04). Tests use their own banks in `tests/fixtures/`.
- **Progress** is saved in `user://progress.json` (SAVE-01), path set in the config (`progress_file`).
- **Your own music lives in `user://music/`**, outside git, because the repo is public and copyrighted tracks must not be committed. `audio/` holds free fallback tracks whose licence allows redistribution. `Audio` plays the track from `user://music/` if it exists, otherwise the fallback (milestone 9).
- **Tests:** GUT (Godot Unit Test) runs the unit tests for `core/` inside Godot (NFR-04). Test scripts extend `GutTest` and live in `tests/`.

## 8. Art direction and the core

The art direction of 20.11.2026 adds illustrations of the hero and item cut-ins (VIS-08 to VIS-12). They are presentation only:

- Illustrations and cut-ins are their own scenes and react to what already happens (an item used, a fight ended, a room entered).
- **Cut-ins do not touch the core.** The countdown runs in the fight screen, so the fight screen pauses it while a cut-in plays (VIS-11). `Fight` only decides how long a question may take.
- **GameData:** the player character grows from one sprite to sprites per direction, a portrait and illustrations by situation.
- **Assets:** a folder per character, for example `art/kagari/` with combat, exploration and illustration sprites.

## 9. Milestones of the second build

The first build (December 2026, Git tags `milestone-2` to `milestone-4` and `lernportfolio-abgabe`) delivered milestones 1 to 4 of the original plan. The second build starts again from milestone 1 with the decisions above. Much of the first build is reused and refactored: `Fight`, `Scheduler`, `ProgressStore`, `BossSampler` and their tests.

| # | Milestone | New components and changes |
|---|---|---|
| 1 | Content | Bank format 5.2, `Week`/`Lernziel`/`Card`, `BankValidator` with DATA-10, `ContentDB` returning objects, config, font, input actions |
| 2 | Fight | `FightSetup`, `Fight` with `time_limit()`, `Main` with base screen and overlays, `QuestionPanel` and `CardView`, answer screen with `why_wrong` and card, interim main menu, Lernziel "learned" |
| 3 | Progress and spaced repetition | Answer result enum, `Scheduler` with mode, `ProgressStore` with schema upgrade, day boundary, review with the training dummy |
| 4 | Boss and result screen | `BossSampler`, floor cleared, floor records, `ResultScreen` |
| 5 | Real content | The summary skill writes banks according to 5.2 into the content folder (GEN-*) |
| 6 | Dungeon floor | `MazeGenerator`, `RunState` (serializable, `run_results`), Floor scenes, book, room enemies, fill in the blank, matching, `AnswerChecker`, saving a run |
| 7 | Items, credits, special rooms, records | `Inventory`, `Item`, the other room contents, `GameData` resources |
| 8 | Skill tree | `SkillTreeScreen` |
| 9 | Polish | Feedback effects, `Audio` with music and volume settings, themed bosses, illustrations, cut-ins |
