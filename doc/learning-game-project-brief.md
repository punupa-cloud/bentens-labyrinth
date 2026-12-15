# Project Brief: Benten's Labyrinth

Summary of the planning chat from 8 to 20 November 2026. Use this together with `learning-game-concept.md` (the full design doc) and `learning-game-requirements.md` (the formal requirements, the reference for all details).

## Background

- I study Informatik (BSc, part-time) at HSLU and have one Claude project per subject (e.g. DMATH, CODE, PMB) with access to the lecture folders.
- I create lecture summaries with my summary skill. Each summary contains the Lernziele (LZ), a summary with LZ and page references, and a control summary of every page.
- My study method: check the Claude summary against the slides and write the important parts into my own summary.
- The game should not replace writing my own summary. It is for practicing recall afterwards.

## The Idea

A dungeon-crawler study game built from the summaries:

- **Floor = semester week**, **room = Lernziel**, **boss = all Lernziele of the week mixed together**.
- **Learning phase:** explore the floor room by room. Each room opens a book with content cards from the summary; closing it summons a small enemy asking 2 to 3 questions on that Lernziel.
- **Fights:** short, easy questions one after another, each with a time limit. Every failure shows the answer with the summary passage and page reference. Missed questions come back later in the same fight, and you win when every question has been answered correctly once. One HP bar per run, across rooms and boss. Optional phases: harder questions become more common below 50% boss HP.
- **Skill tree:** one node per Lernziel. Nodes light up when learned and fade when due for review.
- **Spaced repetition:** every session of a subject starts with a review of its due questions, then the new week's floor. The review has no HP. Only the first answer to a question per run counts for its review step, and correct answers to questions that aren't due don't move them up. Exam mode practices everything regardless of due dates, plus an optional final boss across all weeks.

## Decisions Made

- **Platform:** runs locally on my laptop only, for now.
- **Scheduling unit:** sessions per subject, because I study each subject once per week. Each subject has its own session counter (max one per day). Leitner steps: next session, 2, 4, 8 sessions (cap). No running timer is needed.
- **Full failure cost S:** a wrong answer, a timeout and a skip all cost S, so guessing never pays off. Fill in the blank gets 2 tries at S/2 each.
- **Mistake budget:** S is calculated once per run from player HP 100, the fail ratio (0.3 until the first clear, 0.2 on replays) and the number of room and boss questions. All fights use the same S. On replays every room entered is a fight, so rushing means a short path and quick wins. Enemies look like veterans on replays.
- **Second-try correct** keeps a question on its Leitner step; first-try correct moves it up, a failure resets it.
- **Multiple choice:** a pool of 5 to 6 distractors (3 shown at random), each with a why-wrong explanation.
- **Movement:** walk freely through rooms (11×8 tiles) and corridors with the arrow keys. Entering a room opens a book with the Lernziel's cards; closing it summons the room enemy in a puff of smoke and switches to the fight screen. Special rooms trigger on entry.
- **Fight screen:** separate screen with Kagari left, the enemy right, HP bars, item slots, the question section with a clock-style countdown, and a top bar with HP, credits, location and the menu (Continue, Manual save, Main menu). After each fight a result screen lists all questions (correct, failed, skipped) with explanations.
- **Saving a run:** a run in progress can be saved manually from the menu.
- **Visual style:** pixel art at 480×270 (×4 to 1920×1080) in three detail grades: top-down exploration sprites (Kagari 32×44) like Torneko's Great Adventure with neighbouring rooms dimmed, combat sprites on the fight screen (about 64×104), and illustrations for the result screen, shop and other screens (up to about 144×216). The countdown pauses during a cut-in, and illustrations are always optional. ChatGPT draws the source art, Claude converts it into pixel art (`art-assets.md`).
- **Hero:** Kagari, the Ink-Brush Lancer, the only playable character (design sheet exists).
- **Maze:** a grid of rooms with random connections and Lernziel placement every run, dark unexplored rooms, adjacent rooms lit, hidden boss room. Boss sealed until all rooms are cleared on the first clear, open on replays.
- **Items:** health potion, speed boots, sword (free skip, counts as failed for spaced repetition), glasses (see the Lernziel's cards under time pressure, counts like a second-try answer). Dropped by golden enemies or found in the shop and special rooms, max 3, last one run. Items never let you win without knowing the answers.
- **Credits:** earned by correct answers, spent in the shop, last one run.
- **Special rooms:** one shop plus 1 to 3 random rooms per floor: archive (earlier weeks for credits), treasure room, elite room, altar, rest room (study by the fire, max one per floor), trap room. Optional, and only ask about Lernziele already learned.
- **Extras:** records per floor, feedback effects, themed bosses per subject category.
- **Content cards:** generated by the summary skill, one key point each (title plus 40 to 80 words), with source document and page. Text in Markdown, formulas in Unicode math, no LaTeX. No images: diagrams are ASCII art drawn by the summary skill. Every question links to its card, which the answer screen shows after a failure.
- **Fill in the blank:** accepted-answers list, normalization, typo tolerance by length with an `exact` flag, numeric answers, and an "I was right" button. No autocomplete or letter hints.
- **Question types:** only auto-gradable formats, with different time limits: true/false ~5 s, multiple choice ~10 s, matching ~15 s, fill in the blank ~15 s.
- **Name:** Benten's Labyrinth (after Benten, the Japanese goddess of knowledge and learning). Repository: `bentens-labyrinth`.
- **Engine:** Godot 4 with GDScript.
- **Tests:** GUT (Godot Unit Test) for the core logic.
- **Storage:** JSON file in the Godot user data folder.
- **Difficulty scale:** 1 to 3 (recall, understanding, application).
- **Mastered:** a Lernziel is mastered when all its questions are at Leitner step 3 or higher.
- **Review cap:** off by default, decided after testing.
- **Data source:** the summary skill will be extended to also write a JSON question bank into the game's content folder. The game only reads the JSON. The format is in the requirements, section 5.2.
- **I build the game myself.** Claude acts as a mentor, not as the builder (see below).

## Still Open

- Done: data model (`data-model.md`), architecture (`architecture.md`) and the fight state machine (`fight-state-machine.md`). Next: project setup and milestone 1. The game flow state machine follows at milestone 3.
- Whether a run in progress is saved when the game is closed.
- The actual pixel art: drawn myself or from asset packs.
- Fine-tuning after testing: Leitner intervals, HP, fail ratios and time limits.
- Subject-specific mechanics later (e.g. ordering proof steps for DMATH, code tracing for CODE).

## Things to Get Right Early

- **Stable question IDs** (e.g. subject + week + LZ + number) so progress survives regenerating a question bank.
- **A fixed, versioned JSON schema** as the contract between the summary skill and the game.
- **Checking generated questions,** because a wrong answer in the bank gets drilled in.
- **Game logic separate from the UI,** so rules can be tested without graphics.
- **Tunable numbers in a config file,** not hardcoded.
- Git and a private repo from day one, a short README, and tests for the scheduling logic.

## Milestones

1. Hand-write a small JSON question bank (5 to 10 questions, one Lernziel).
2. Simple fight scene in Godot: timed questions, damage, HP, answer screen.
3. Save progress locally and add session-based scheduling.
4. Full boss fight for one week.
5. Dungeon floor: random room grid, walking, book, room enemies and saving a run.
6. Items, credits, special rooms and records.
7. Skill tree.
8. Extend the summary skill to generate the JSON automatically.
9. Polish: feedback effects, themed bosses, final pixel art.

Each milestone should be usable for studying on its own.

## How I Want Claude to Help

- Explain concepts instead of writing code for me.
- Give hints when I am stuck, not full solutions, unless I ask.
- Review code I wrote myself and point out problems or cleaner approaches.
- If code is needed to explain something, show a small standalone example, not code for my project.
- Exception: generating question content through the summary skill is fine, since that is content, not code.

## Suggested Project Instructions

> I'm building Benten's Labyrinth, a learning game, myself (see the project files). Act as a mentor: explain, ask questions, give hints and review my code. Don't write code for my project unless I explicitly ask. If an example helps, keep it small and standalone. Keep answers short and concrete.
