# Conventions: Benten's Labyrinth

Practical rules for building the game, collected from the first build (December 2026). `architecture.md` says what the parts are; this file says how to build them without repeating old mistakes.

## Names

- **Autoload names must match the code exactly.** Godot suggests a name from the file name (`content_db.gd` → `ContentDb`), but the code calls `ContentDB`. GDScript is case-sensitive, so always type the name yourself when registering an autoload.
- **Don't name nodes after Godot types or properties.** A node called `MenuButton` reads like the Godot class of that name, and a variable called `name` hides the `name` property every node has. Use `BackButton`, `opponent` and so on.
- **IDs follow the scheme in the requirements (5.3)** and are never reused for different content.

## Screens and UI

- **Layout in the editor, behaviour in the script.** Panels, labels, buttons and bars are placed in the scene. The script fills in text, creates the dynamic parts and connects input.
- **Find nodes with `%` unique names.** Right-click a node → "Als eindeutigen Namen verwenden", then `@onready var label: Label = %Label`. If an `@onready` variable is `null` when the game runs, the `%` is missing or the name doesn't match. The Remote tab in the scene dock shows which variables are empty.
- **Placeholders** in the editor (for example four "Option" buttons) show the real size. The script removes them with `remove_child` and `queue_free` before adding the real entries.
- **Panels at the screen edge** use an anchor preset (for example Bottom Wide) with a grow direction towards the inside, so long content grows into the screen instead of out of it.
- **Containers start at 40×40** when created. Set the size to (0, 0) so they shrink to their content.
- **One shared theme:** `ui/main_theme.tres`, set in the project settings as the custom theme. Never set a theme on a single node unless it really needs to differ.
- **Reusable parts are their own scenes** (`QuestionPanel`, `CardView`) and report to their parent with signals.
- **Input through actions** in the Input Map (`answer_1` to `answer_4`, `confirm`, movement). Never check fixed keys in a script.
- **Test a single screen with F6**, the whole game with F5.

## Communication

- **Scenes call `GameFlow` and services directly** (commands).
- **Inside a scene, a child reports to its parent with a signal** ("call down, signal up").
- **Services that change a value many displays show** (HP, credits) send a signal, and the displays listen.
- **Core classes never use autoloads.** They get everything passed in, which keeps them testable.

## Data

- **JSON numbers come back as floats.** Convert with `int()` once, where the data enters the game (constructors, `ProgressStore`), not in every script.
- **Parse JSON with `JSON.new().parse(text)`**, which returns an error code. `JSON.parse_string()` prints an engine error on invalid input, which GUT counts as a failing test.
- **Save files safely:** write to a temporary file, then rename it over the real one. Keep a `.bak` copy of a damaged file instead of overwriting it.
- **Store enum values by name** (`"FIRST_TRY"`), never as numbers.
- **Progress refers to content only by ID** and is never deleted when a question disappears from a bank.
- **Return copies** (`duplicate(true)`) from stores and pure functions, so nobody changes stored data by accident.

## Tests

- **Core classes are written test-first:** write the test, see it fail (red), then write the code (green). A test that was never red may test nothing.
- **Random output is tested by properties** (size, coverage, no duplicates), and a test that can only fail occasionally runs several times.
- **Tests use their own files** (`tests/fixtures/`, `user://test_…`) and clean up after themselves. They never touch real content or real progress.
- **No engine errors in tests.** Expected problems are reported with `push_warning`, not `push_error`.
- **Measure before optimizing.** For example, saving takes well under a frame, so it doesn't need a thread.

## Git

- One commit per finished step, with a message that says what changed.
- A tag per finished milestone (`git tag -a v2-milestone-N -m "…"`, then `git push --tags`). The tags without `v2-` belong to the first build.
- Godot's generated folders (`.godot/`, `.import/`) stay ignored. `doc/` is versioned, including the art versions in `doc/Art/` (Godot ignores that folder through `doc/.gdignore`).
