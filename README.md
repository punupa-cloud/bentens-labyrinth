# Benten's Labyrinth

A pixel-art dungeon crawler for studying. Questions come from my lecture summaries; fights are won by answering them correctly.

Built with Godot 4.7.2 (GDScript) as part of the COACH module at HSLU.

## Status

| 1. Question bank format, loading and validation | Done |
| 2. Fight scene with timer, damage, HP and answer screen, main menu | Done |
| 3. Saving and session-based spaced repetition, review | Done |
| 4. Weekly boss fight and result screen | Done |
| 5. Dungeon floor | Next |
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
| `core/` | Game rules as plain classes: questions, bank validation, damage, fight. No nodes, fully tested |
| `autoload/` | Services that live for the whole game: `Config`, `ContentDB`, `GameFlow` |
| `scenes/` | Screens: main menu and fight. Layout in the editor, behaviour in the scripts |
| `tests/` | GUT tests and the sample bank |
| `data/` | `config.json` with all tunable values |
| `art/` | Sprites used in the game |
| `doc/` | Requirements, architecture, design notes |