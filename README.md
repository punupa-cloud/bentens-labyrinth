# Benten's Labyrinth

A pixel-art dungeon crawler for studying. Questions come from my lecture summaries; fights are won by answering them correctly.

Built with Godot 4.7.2 (GDScript) as part of the COACH module at HSLU.

## Status

The first build (December 2026) has a playable version with fights, spaced repetition and a weekly boss. The second build reworks it step by step, starting again from milestone 1.

| Milestone (second build) | Status |
|---|---|
| 1. Content: bank format, content objects, validation, config, fonts, input actions | Done |
| 2. Fight: overlay fight screen, answer screen with card and why-wrong | Next |
| 3. Progress and spaced repetition | Works from the first build, to be reworked |
| 4. Boss fight and result screen | Works from the first build, to be reworked |
| 5. Real content from the summary skill | Open |
| 6. Dungeon floor | Open |
| 7. Items, credits, special rooms, records | Open |
| 8. Skill tree | Open |
| 9. Polish | Open |

Full plan: [doc/learning-game-requirements.md](doc/learning-game-requirements.md), section 9.

## Running it

1. Open the project in Godot 4.7.2 and press F5.
2. Question banks are read from the content folder. "Content-Ordner öffnen" in the main menu opens it (on Windows `%APPDATA%\BentensLabyrinth\content`).
3. A sample bank is in `tests/fixtures/DMATH-W1.json`. Copy it into the content folder to try the game.
4. Banks moved into `content/archive/` are ignored, and come back when moved out again.

## Tests

Unit tests use GUT. Open the GUT panel at the bottom of the editor and click "Run All".

## Structure

| Folder | Contents |
|---|---|
| `core/` | Game rules as plain classes: content, questions, bank validation, damage, fight, scheduler. No nodes, tested |
| `autoload/` | Services that live for the whole game: `Config`, `ContentDB`, `ProgressStore`, `GameFlow` |
| `scenes/` | Screens: main menu, fight and result. Layout in the editor, behaviour in the scripts |
| `tests/` | GUT tests and the sample bank |
| `data/` | `config.json` with all tunable values |
| `ui/` | Shared theme and fonts (Departure Mono, plus a small math font for missing symbols) |
| `art/` | Sprites used in the game |
| `doc/` | Requirements, architecture, design notes |